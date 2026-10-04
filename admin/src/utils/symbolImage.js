const MAX_SIDE = 256;
const MAX_CHARS = 120000;
const MAX_FILE_BYTES = 5 * 1024 * 1024;

function loadImage(file) {
  return new Promise((resolve, reject) => {
    const url = URL.createObjectURL(file);
    const image = new Image();
    image.onload = () => {
      URL.revokeObjectURL(url);
      resolve(image);
    };
    image.onerror = () => {
      URL.revokeObjectURL(url);
      reject(new Error('That file could not be read as a picture.'));
    };
    image.src = url;
  });
}

/**
 * Turns a picture file into the small "data:image/...;base64,..." string the
 * server stores: at most 256 px on the longer side, PNG so transparent
 * backgrounds stay transparent (WebP, then JPEG, if the PNG is too big).
 * @param {File} file
 * @returns {Promise<string>}
 */
export async function fileToSymbolImage(file) {
  if (!file || !file.type.startsWith('image/')) {
    throw new Error('Choose a picture (PNG, JPG, WebP or SVG).');
  }
  if (file.size > MAX_FILE_BYTES) {
    throw new Error('That picture is larger than 5 MB. Choose a smaller one.');
  }

  const image = await loadImage(file);
  const sourceWidth = image.naturalWidth || image.width || MAX_SIDE;
  const sourceHeight = image.naturalHeight || image.height || MAX_SIDE;
  const scale = Math.min(1, MAX_SIDE / Math.max(sourceWidth, sourceHeight));
  // SVGs without a size are drawn at the maximum size.
  const factor = sourceWidth === sourceHeight && scale === 1 ? 1 : scale || 1;
  const width = Math.max(1, Math.round(sourceWidth * factor));
  const height = Math.max(1, Math.round(sourceHeight * factor));

  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const context = canvas.getContext('2d');
  context.drawImage(image, 0, 0, width, height);

  for (const [type, quality] of [
    ['image/png', undefined],
    ['image/webp', 0.9],
    ['image/webp', 0.7],
    ['image/jpeg', 0.7],
  ]) {
    const url = canvas.toDataURL(type, quality);
    // The browser falls back to PNG for a type it cannot write.
    if (url.startsWith(`data:${type}`) && url.length <= MAX_CHARS) return url;
  }

  throw new Error('That picture is too detailed. Try a simpler or smaller one.');
}
