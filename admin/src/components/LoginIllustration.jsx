/**
 * Decorative login artwork: ballots flowing into a hash-chained ledger that is
 * guarded by the VoteChain shield. Pure SVG so it ships with the bundle.
 */
const BLOCKS = [
  { x: 40, y: 300 },
  { x: 120, y: 340 },
  { x: 200, y: 300 },
];

export default function LoginIllustration() {
  return (
    <svg viewBox="0 0 400 400" role="img" aria-label="Ballots secured in a hash-chained vote ledger">
      <defs>
        <radialGradient id="li-glow" cx="50%" cy="45%" r="50%">
          <stop offset="0%" className="li-glow-stop" />
          <stop offset="100%" className="li-glow-stop-end" />
        </radialGradient>
      </defs>

      <circle cx="200" cy="170" r="170" fill="url(#li-glow)" />

      {/* Grid lines */}
      {[80, 140, 200, 260, 320].map((y) => (
        <line key={`h${y}`} x1="20" x2="380" y1={y} y2={y} className="li-grid" />
      ))}
      {[80, 140, 200, 260, 320].map((x) => (
        <line key={`v${x}`} y1="20" y2="380" x1={x} x2={x} className="li-grid" />
      ))}

      {/* Chain links between ledger blocks */}
      <path d="M78 318 L120 340 M158 340 L200 318 M238 318 L290 290" className="li-link" />

      {BLOCKS.map((block, index) => (
        <g key={index} transform={`translate(${block.x} ${block.y})`}>
          <rect width="38" height="38" rx="8" className="li-block" />
          <rect x="8" y="10" width="22" height="3" rx="1.5" className="li-block-line" />
          <rect x="8" y="18" width="16" height="3" rx="1.5" className="li-block-line" />
          <rect x="8" y="26" width="19" height="3" rx="1.5" className="li-block-line" />
        </g>
      ))}

      {/* Ballot box */}
      <g transform="translate(262 250)">
        <rect width="96" height="70" rx="12" className="li-box" />
        <rect x="26" y="-6" width="44" height="10" rx="5" className="li-slot" />
        <path d="M34 34 l10 10 l20 -22" className="li-check" />
      </g>

      {/* Ballots flowing in */}
      <g className="li-ballot" transform="translate(286 150) rotate(-8)">
        <rect width="46" height="58" rx="6" />
        <rect x="9" y="12" width="28" height="3" rx="1.5" className="li-ballot-line" />
        <rect x="9" y="22" width="20" height="3" rx="1.5" className="li-ballot-line" />
        <circle cx="13" cy="40" r="4" className="li-ballot-mark" />
      </g>

      {/* Shield */}
      <g transform="translate(118 50) scale(5)">
        <path d="M16 2 4 7v8c0 7.4 5.1 13.6 12 15 6.9-1.4 12-7.6 12-15V7L16 2Z" className="li-shield" />
        <path d="M16 5.2 7 9v6c0 5.8 3.8 10.7 9 11.9 5.2-1.2 9-6.1 9-11.9V9l-9-3.8Z" className="li-shield-inner" />
        <path d="m10.5 16.5 3.8 3.8 7.2-7.6" className="li-shield-check" />
      </g>
    </svg>
  );
}
