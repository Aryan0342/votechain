/**
 * Compares the faces in two photos. Runs as its own short-lived process (see
 * faceMatchService): the models need far more memory than the API, and it is all
 * given back when the process ends.
 *
 * YuNet finds the face and its five landmarks, SFace turns the straightened
 * face into a vector; the score is the cosine between two vectors (-1 to 1).
 */
const path = require('node:path');
const ort = require('onnxruntime-node');
const sharp = require('sharp');

const MODELS = path.resolve(__dirname, '../../assets/models');
const DETECT_SIZE = 640;
const FACE_SIZE = 112;
const MIN_CONFIDENCE = 0.7;
/** Where SFace expects eyes, nose and mouth corners in its 112 x 112 input. */
const TEMPLATE = [
  [38.2946, 51.6963],
  [73.5318, 51.5014],
  [56.0252, 71.7366],
  [41.5493, 92.3655],
  [70.7299, 92.2041],
];
// Arenas and extra threads trade memory for speed we do not need.
const SESSION = { logSeverityLevel: 3, intraOpNumThreads: 1, interOpNumThreads: 1, enableCpuMemArena: false, enableMemPattern: false };

sharp.cache(false);
sharp.concurrency(1);

const load = (name) => ort.InferenceSession.create(path.join(MODELS, name), SESSION);

/** Upright RGB pixels, large photos scaled down. */
async function decode(buffer) {
  const { data, info } = await sharp(buffer, { limitInputPixels: 50e6 })
    .rotate()
    .resize({ width: 1280, height: 1280, fit: 'inside', withoutEnlargement: true })
    .flatten({ background: '#808080' })
    .toColourspace('srgb')
    .removeAlpha()
    .raw()
    .toBuffer({ resolveWithObject: true });
  return { data, width: info.width, height: info.height };
}

/** The largest face as five [x, y] landmarks in photo coordinates, or null. */
async function findFace(detector, photo, fit) {
  const scale = fit / Math.max(photo.width, photo.height);
  const width = Math.max(1, Math.round(photo.width * scale));
  const height = Math.max(1, Math.round(photo.height * scale));
  const small = await sharp(photo.data, { raw: { width: photo.width, height: photo.height, channels: 3 } })
    .resize(width, height, { fit: 'fill' })
    .raw()
    .toBuffer();

  // The model takes blue, green, red planes; the unused area stays black.
  const plane = DETECT_SIZE * DETECT_SIZE;
  const input = new Float32Array(plane * 3);
  for (let y = 0; y < height; y += 1) {
    for (let x = 0; x < width; x += 1) {
      const from = (y * width + x) * 3;
      const to = y * DETECT_SIZE + x;
      input[to] = small[from + 2];
      input[to + plane] = small[from + 1];
      input[to + plane * 2] = small[from];
    }
  }
  const output = await detector.run({
    [detector.inputNames[0]]: new ort.Tensor('float32', input, [1, 3, DETECT_SIZE, DETECT_SIZE]),
  });

  let best = null;
  for (const stride of [8, 16, 32]) {
    const columns = DETECT_SIZE / stride;
    const [cls, obj, bbox, kps] = ['cls', 'obj', 'bbox', 'kps'].map((name) => output[`${name}_${stride}`].data);
    for (let i = 0; i < cls.length; i += 1) {
      if (Math.sqrt(Math.max(0, cls[i]) * Math.max(0, obj[i])) < MIN_CONFIDENCE) continue;
      const area = Math.exp(bbox[i * 4 + 2]) * Math.exp(bbox[i * 4 + 3]) * stride * stride;
      if (best && area <= best.area) continue;
      const column = i % columns;
      const row = Math.floor(i / columns);
      best = {
        area,
        landmarks: TEMPLATE.map((_, k) => [
          ((kps[i * 10 + k * 2] + column) * stride) / scale,
          ((kps[i * 10 + k * 2 + 1] + row) * stride) / scale,
        ]),
      };
    }
  }
  return best && best.landmarks;
}

/** Rotates, scales and moves the face onto TEMPLATE; returns the model input. */
function align(photo, landmarks) {
  const mean = (points, axis) => points.reduce((sum, p) => sum + p[axis], 0) / points.length;
  const [tx, ty, px, py] = [mean(TEMPLATE, 0), mean(TEMPLATE, 1), mean(landmarks, 0), mean(landmarks, 1)];
  // Least-squares similarity transform from the template back to the photo.
  let a = 0;
  let b = 0;
  let norm = 0;
  TEMPLATE.forEach(([x, y], i) => {
    const [u, v, s, t] = [x - tx, y - ty, landmarks[i][0] - px, landmarks[i][1] - py];
    a += u * s + v * t;
    b += u * t - v * s;
    norm += u * u + v * v;
  });
  a /= norm;
  b /= norm;

  const { data, width, height } = photo;
  const plane = FACE_SIZE * FACE_SIZE;
  const input = new Float32Array(plane * 3);
  for (let y = 0; y < FACE_SIZE; y += 1) {
    for (let x = 0; x < FACE_SIZE; x += 1) {
      const sx = a * (x - tx) - b * (y - ty) + px;
      const sy = b * (x - tx) + a * (y - ty) + py;
      const x0 = Math.floor(sx);
      const y0 = Math.floor(sy);
      if (x0 < 0 || y0 < 0 || x0 + 1 >= width || y0 + 1 >= height) continue;
      const fx = sx - x0;
      const fy = sy - y0;
      const at = (y0 * width + x0) * 3;
      for (let c = 0; c < 3; c += 1) {
        input[y * FACE_SIZE + x + plane * c] =
          (data[at + c] * (1 - fx) + data[at + 3 + c] * fx) * (1 - fy) +
          (data[at + width * 3 + c] * (1 - fx) + data[at + width * 3 + 3 + c] * fx) * fy;
      }
    }
  }
  return new ort.Tensor('float32', input, [1, 3, FACE_SIZE, FACE_SIZE]);
}

/** Face vector of a photo, or null when no face is found. */
async function describe(models, buffer) {
  const photo = await decode(buffer);
  // A face filling the whole photo is only found when shown smaller.
  const landmarks =
    (await findFace(models.detector, photo, DETECT_SIZE)) || (await findFace(models.detector, photo, DETECT_SIZE / 2));
  if (!landmarks) return null;
  const output = await models.recognizer.run({ [models.recognizer.inputNames[0]]: align(photo, landmarks) });
  return output[models.recognizer.outputNames[0]].data;
}

function cosine(a, b) {
  let dot = 0;
  let aa = 0;
  let bb = 0;
  for (let i = 0; i < a.length; i += 1) {
    dot += a[i] * b[i];
    aa += a[i] * a[i];
    bb += b[i] * b[i];
  }
  return dot / Math.sqrt(aa * bb);
}

async function loadModels() {
  return {
    detector: await load('face_detection_yunet_2023mar.onnx'),
    recognizer: await load('face_recognition_sface_2021dec.onnx'),
  };
}

/** @returns {Promise<{ score: number } | { missing: 'portrait' | 'selfie' }>} */
async function compare({ portrait, selfie }) {
  const models = await loadModels();
  const a = await describe(models, portrait);
  if (!a) return { missing: 'portrait' };
  const b = await describe(models, selfie);
  if (!b) return { missing: 'selfie' };
  return { score: cosine(a, b) };
}

if (require.main === module) {
  process.once('message', (photos) => {
    compare(photos)
      .catch((error) => ({ error: error.message }))
      .then((result) => process.send(result, () => process.exit(0)));
  });
}

module.exports = { loadModels, describe, cosine };
