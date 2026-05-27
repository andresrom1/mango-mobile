// mango-tokens.jsx — v2 NOIR · dark-first editorial system.

// One canonical palette. Dark-first; light is just an inversion for contrast.
const PALETTE = {
  ink:        '#0A0908',       // warm black — the void
  inkSoft:    '#161412',       // raised surface
  inkSofter:  '#1F1B17',       // softest dark surface
  paper:      '#F2EFE9',       // warm off-white
  paperDim:   'rgba(242,239,233,0.55)',
  paperFaint: 'rgba(242,239,233,0.15)',
  hairline:   'rgba(242,239,233,0.14)',
  hairlineStrong: 'rgba(242,239,233,0.28)',
  mango:      '#FF6B00',
  mangoSoft:  '#FFA040',
  mangoDeep:  '#E84A1C',
  warn:       '#F0B82F',
  ok:         '#3CD6A1',
  bad:        '#F26B6B',
};

// Light flip — paper becomes bg, ink becomes fg. Same accent.
function flipForLight(c) {
  return {
    ...c,
    ink: '#F7F4EE',
    inkSoft: '#EFEBE3',
    inkSofter: '#E3DED4',
    paper: '#16110D',
    paperDim: 'rgba(22,17,13,0.65)',
    paperFaint: 'rgba(22,17,13,0.2)',
    hairline: 'rgba(22,17,13,0.14)',
    hairlineStrong: 'rgba(22,17,13,0.3)',
  };
}

// Editorial type scale — display sizes are LOUD on purpose.
const TYPE = {
  // hero numbers / display
  gigantic: 196,   // the "days left" hero
  mega: 140,
  huge: 96,
  giant: 72,
  display: 48,
  h1: 32,
  h2: 24,
  body: 14,
  small: 12,
  tiny: 10.5,      // labels, uppercase, tracking
  // line heights
  tightLead: 0.85,
  snug: 1.05,
};

const FONTS = {
  display: '"Playfair Display", Georgia, serif',
  ui: '"DM Sans", system-ui, sans-serif',
  mono: '"JetBrains Mono", "DM Mono", ui-monospace, Menlo, monospace',
};

function buildTheme({ dark = true, accent } = {}) {
  let c = { ...PALETTE };
  if (!dark) c = flipForLight(c);
  if (accent) c.mango = accent;
  return { c, dark, fonts: FONTS, type: TYPE };
}

// Pretty Argentine date: "26.05.2026"
function fmtDateDots(d) {
  if (!(d instanceof Date)) d = new Date(d);
  const dd = String(d.getDate()).padStart(2, '0');
  const mm = String(d.getMonth() + 1).padStart(2, '0');
  return `${dd}.${mm}.${d.getFullYear()}`;
}
function fmtDate(d) { return fmtDateDots(d); }
function daysUntil(target) {
  if (!(target instanceof Date)) target = new Date(target);
  const today = new Date(); today.setHours(0,0,0,0);
  const t = new Date(target); t.setHours(0,0,0,0);
  return Math.round((t - today) / 86400000);
}
function monthName(d, opts = { short: true }) {
  if (!(d instanceof Date)) d = new Date(d);
  const months = opts.short
    ? ['ENE','FEB','MAR','ABR','MAY','JUN','JUL','AGO','SEP','OCT','NOV','DIC']
    : ['enero','febrero','marzo','abril','mayo','junio','julio','agosto','septiembre','octubre','noviembre','diciembre'];
  return months[d.getMonth()];
}
// Format a patente like "AE 428 LM" → "AE · 428 · LM" (editorial spacing)
function spacedPatente(p) {
  return p.replace(/\s+/g, ' · ');
}

Object.assign(window, {
  PALETTE, TYPE, FONTS, buildTheme,
  fmtDate, fmtDateDots, daysUntil, monthName, spacedPatente,
});
