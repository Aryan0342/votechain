const PDFDocument = require('pdfkit');

const GREEN = '#0f7a3d';
const AMBER = '#b45309';
const RED = '#b91c1c';
const GREY = '#4b5563';
const INK = '#111827';

const VERDICT = {
  verified: { label: 'VERIFIED', color: GREEN, text: 'Every check passed. The result matches the public blockchain.' },
  review: { label: 'VERIFIED WITH NOTES', color: AMBER, text: 'No tampering was found, but some points need a human look (see the notes below).' },
  discrepancy: { label: 'DISCREPANCY FOUND', color: RED, text: 'At least one check failed. The result must not be trusted until it is investigated.' },
};
const LEVEL = { ok: { tag: 'PASS', color: GREEN }, warn: { tag: 'NOTE', color: AMBER }, fail: { tag: 'FAIL', color: RED } };

const date = (value) =>
  value
    ? new Date(value).toLocaleString('en-GB', { timeZone: 'Asia/Karachi', dateStyle: 'medium', timeStyle: 'short' }) + ' PKT'
    : '-';

/**
 * Renders an audit report (see auditService.build) as a PDF.
 * @param {object} report
 * @returns {Promise<Buffer>}
 */
function toPdf(report) {
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument({ size: 'A4', margin: 50, bufferPages: true, info: { Title: `Audit report - ${report.election.title}`, Author: 'VoteChain' } });
    const chunks = [];
    doc.on('data', (chunk) => chunks.push(chunk));
    doc.on('end', () => resolve(Buffer.concat(chunks)));
    doc.on('error', reject);

    const width = doc.page.width - 100;
    const heading = (text) => {
      if (doc.y > doc.page.height - 140) doc.addPage();
      doc.moveDown(0.8).font('Helvetica-Bold').fontSize(12).fillColor(GREEN).text(text.toUpperCase(), 50, doc.y);
      doc.moveTo(50, doc.y + 2).lineTo(50 + width, doc.y + 2).strokeColor('#d1d5db').lineWidth(0.7).stroke();
      doc.moveDown(0.5).fillColor(INK).font('Helvetica').fontSize(10);
    };
    const row = (label, value) => {
      if (doc.y > doc.page.height - 90) doc.addPage();
      const y = doc.y;
      doc.font('Helvetica').fillColor(GREY).text(label, 50, y, { width: 190 });
      doc.font('Helvetica-Bold').fillColor(INK).text(String(value), 245, y, { width: width - 195 });
      doc.moveDown(0.25);
    };

    // Header
    doc.font('Helvetica-Bold').fontSize(20).fillColor(GREEN).text('VoteChain', 50, 50);
    doc.font('Helvetica').fontSize(10).fillColor(GREY).text('Election Audit Report', 50, 74);
    doc.font('Helvetica').fontSize(9).fillColor(GREY).text(`Generated ${date(report.generatedAt)}`, 50, 52, { width, align: 'right' });
    doc.moveDown(2);
    doc.font('Helvetica-Bold').fontSize(16).fillColor(INK).text(report.election.title, 50, 100, { width });
    if (report.election.description) doc.font('Helvetica').fontSize(10).fillColor(GREY).text(report.election.description, { width });

    // Verdict box
    const verdict = VERDICT[report.verdict] || VERDICT.review;
    doc.moveDown(0.8);
    const boxTop = doc.y;
    doc.roundedRect(50, boxTop, width, 58, 6).lineWidth(1.5).strokeColor(verdict.color).stroke();
    doc.font('Helvetica-Bold').fontSize(14).fillColor(verdict.color).text(verdict.label, 64, boxTop + 9);
    doc.font('Helvetica').fontSize(9.5).fillColor(INK).text(report.summary || verdict.text, 64, boxTop + 29, { width: width - 28 });
    doc.y = boxTop + 70;

    heading('In simple words');
    report.findings.forEach((finding) => {
      const level = LEVEL[finding.level] || LEVEL.warn;
      const y = doc.y;
      doc.font('Helvetica-Bold').fontSize(9).fillColor(level.color).text(level.tag, 50, y, { width: 36 });
      doc.font('Helvetica-Bold').fontSize(10).fillColor(INK).text(finding.plainTitle || finding.title, 90, y, { width: width - 40 });
      doc.font('Helvetica').fontSize(9.5).fillColor(GREY).text(finding.plain || finding.detail, 90, doc.y, { width: width - 40 });
      doc.moveDown(0.45);
    });

    heading('Election');
    row('Voting period', `${date(report.election.startDate)}  to  ${date(report.election.endDate)}`);
    row('Phase', report.election.phase);
    row('Who could vote', report.election.eligibleGroups.length ? `Only: ${report.election.eligibleGroups.join(', ')}` : 'Everyone on the voter list');

    heading('Result');
    const cols = [50, 270, 340, 400, 470];
    const headY = doc.y;
    doc.font('Helvetica-Bold').fontSize(9).fillColor(GREY);
    ['Candidate', 'Votes', '%', 'On chain', 'Match'].forEach((h, i) => doc.text(h, cols[i], headY, { width: 90 }));
    doc.y = headY + 16;
    report.tally.forEach((entry, index) => {
      const y = doc.y;
      doc.font(index === 0 && entry.votes > 0 ? 'Helvetica-Bold' : 'Helvetica').fontSize(10).fillColor(INK);
      doc.text(`${entry.name}${entry.party ? ` (${entry.party})` : ''}`, cols[0], y, { width: 215 });
      doc.text(String(entry.votes), cols[1], y, { width: 60 });
      doc.text(`${entry.percentage}%`, cols[2], y, { width: 55 });
      doc.text(entry.onChain === null ? '-' : String(entry.onChain), cols[3], y, { width: 65 });
      doc.fillColor(entry.matchesChain === false ? RED : GREEN).text(entry.matchesChain === null ? '-' : entry.matchesChain ? 'yes' : 'NO', cols[4], y, { width: 60 });
      doc.y = Math.max(doc.y, y + 14);
      doc.moveDown(0.15);
    });
    doc.font('Helvetica-Bold').fillColor(INK).text(`Total votes: ${report.totalVotes}`, 50, doc.y + 2);

    heading('Reconciliation (voters and votes)');
    const rec = report.reconciliation;
    row('Eligible, approved voters', rec.eligibleVoters);
    row('Votes cast', `${rec.votesCast}  (turnout ${rec.turnoutPercent}%)`);
    row('Voters with more than one vote', rec.duplicateVoters);
    row('Votes outside the voting period', rec.votesOutsideWindow);
    row('Votes from non-voter accounts', rec.votesFromNonVoters);
    row('Votes from no-longer-approved voters', rec.votesFromUnapproved);
    row('Votes from outside the allowed groups', rec.votesOutsideGroups);

    doc.addPage();
    doc.font('Helvetica').fontSize(9).fillColor(GREY).text('The rest of this report is technical and meant for an IT person or an independent auditor.', 50, 50, { width });
    heading('Technical details (for an IT person or auditor)');
    report.findings.forEach((finding) => {
      doc.font('Helvetica-Bold').fontSize(9).fillColor(INK).text(`${finding.title}: `, 50, doc.y, { continued: true });
      doc.font('Helvetica').fillColor(GREY).text(finding.detail, { width });
      doc.moveDown(0.15);
    });

    heading('Tamper evidence');
    row('Hash chain', report.ledger.valid ? `Valid, ${report.ledger.length} votes linked` : `BROKEN at vote #${report.ledger.brokenAt}`);
    doc.font('Helvetica').fillColor(GREY).text('Latest chain hash', 50, doc.y);
    doc.font('Courier').fontSize(8).fillColor(INK).text(report.ledger.latestHash || '-', 50, doc.y, { width });
    doc.fontSize(10);
    doc.moveDown(0.3);
    doc.moveDown(0.2);
    const b = report.blockchain;
    row('Blockchain', b.enabled ? b.network : 'Not configured');
    if (b.enabled) {
      row('Contract address', b.contractAddress || '-');
      row('Votes on the blockchain', b.onChainTotal === null ? 'not available' : b.onChainTotal);
      row('Votes in the database', b.databaseTotal);
      row('Confirmed / waiting', `${b.confirmedVotes} / ${b.pendingVotes}`);
      if (b.explorerUrl) {
        doc.font('Helvetica').fillColor(GREY).text('Public contract page: ', 50, doc.y, { continued: true });
        doc.fillColor('#1d4ed8').text(b.explorerUrl, { link: b.explorerUrl, underline: true });
      }
    }

    heading('How to check this yourself');
    doc.font('Helvetica').fontSize(9.5).fillColor(INK);
    [
      'Open the contract page above. It is public: anyone can read it without the VoteChain admin.',
      'The vote list (CSV) holds one line per vote with its transaction hash. Paste a transaction hash on the blockchain explorer to see it was recorded there.',
      'The list has no voter names and no times, so it proves the count without showing who voted for whom.',
      'The report fingerprint below changes if any number in it changes. Run the audit again later: an unchanged fingerprint means nothing changed since.',
    ].forEach((line) => doc.text(`-  ${line}`, 50, doc.y, { width }).moveDown(0.25));

    doc.moveDown(0.6).font('Helvetica-Bold').fontSize(8.5).fillColor(GREY).text('Report fingerprint (SHA-256)', 50, doc.y);
    doc.font('Courier').fontSize(8).fillColor(INK).text(report.reportHash, 50, doc.y, { width });

    // Footer on every page (margin removed while writing, or pdfkit adds a blank page)
    const range = doc.bufferedPageRange();
    for (let i = range.start; i < range.start + range.count; i += 1) {
      doc.switchToPage(i);
      const bottom = doc.page.margins.bottom;
      doc.page.margins.bottom = 0;
      doc.font('Helvetica').fontSize(8).fillColor(GREY).text(
        `VoteChain audit report - ${report.election.title} - page ${i + 1} of ${range.count}`,
        50,
        doc.page.height - 36,
        { width, align: 'center', lineBreak: false },
      );
      doc.page.margins.bottom = bottom;
    }
    doc.end();
  });
}

const csvCell = (value) => {
  const text = String(value ?? '');
  return /[",\n]/.test(text) ? `"${text.replace(/"/g, '""')}"` : text;
};

/**
 * The anonymous vote list as CSV.
 * @param {Array<object>} rows from auditService.ledgerRows
 * @returns {string}
 */
function toCsv(rows) {
  const header = ['receipt_hash', 'candidate', 'blockchain_status', 'transaction_hash', 'block_number'];
  const lines = rows.map((row) => [row.receiptHash, row.candidate, row.chainStatus, row.txHash, row.blockNumber].map(csvCell).join(','));
  return `${[header.join(','), ...lines].join('\r\n')}\r\n`;
}

module.exports = { toPdf, toCsv };
