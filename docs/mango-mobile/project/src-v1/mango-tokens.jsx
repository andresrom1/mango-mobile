// mango-tokens.jsx — design tokens, helpers, density scales.

const MANGO_LIGHT = {
  // brand
  mango: '#FF6B00',
  mangoSoft: '#FFA040',
  mangoClaro: '#FFF3E8',
  navy: '#0F1B35',
  black: '#0D0D0D',
  ok: '#00C48C',
  warn: '#E8A100',
  bad: '#D43F3F',
  // surfaces
  bg: '#FAF7F2',          // warm off-white instead of pure white
  surface: '#FFFFFF',
  surfaceAlt: '#F3F0EA',
  divider: 'rgba(15,27,53,0.08)',
  // text
  text: '#0F1B35',
  textMid: '#4A5266',
  textDim: '#8C93A3',
};

const MANGO_DARK = {
  mango: '#FF7A1A',
  mangoSoft: '#FFA040',
  mangoClaro: '#2A1E12',
  navy: '#E6E9F2',
  black: '#F2EFE9',
  ok: '#3CD6A1',
  warn: '#F0B82F',
  bad: '#F26B6B',
  bg: '#0B0F1A',
  surface: '#13192A',
  surfaceAlt: '#1B2236',
  divider: 'rgba(255,255,255,0.08)',
  text: '#F2EFE9',
  textMid: '#A8AEBE',
  textDim: '#6E7488',
};

// Density: spacing scale multipliers
const DENSITY = {
  compact: { pad: 14, gap: 10, cardR: 20, bigR: 28 },
  regular: { pad: 18, gap: 14, cardR: 24, bigR: 32 },
  comfy:   { pad: 22, gap: 18, cardR: 28, bigR: 36 },
};

// Font stacks. Display is the serif moment.
const FONTS = {
  display: '"Playfair Display", "Cormorant Garamond", Georgia, serif',
  ui: '"DM Sans", -apple-system, BlinkMacSystemFont, system-ui, sans-serif',
  mono: '"DM Mono", "JetBrains Mono", ui-monospace, Menlo, monospace',
};

// Build a theme from tweaks.
function buildTheme({ dark, density, accent }) {
  const c = dark ? { ...MANGO_DARK } : { ...MANGO_LIGHT };
  if (accent) c.mango = accent;
  const d = DENSITY[density] || DENSITY.regular;
  return { c, d, dark, fonts: FONTS };
}

// Convenience: ddmmyyyy formatter for Argentine dates.
function fmtDate(d) {
  if (!(d instanceof Date)) d = new Date(d);
  const dd = String(d.getDate()).padStart(2, '0');
  const mm = String(d.getMonth() + 1).padStart(2, '0');
  return `${dd}/${mm}/${d.getFullYear()}`;
}
function daysUntil(target) {
  if (!(target instanceof Date)) target = new Date(target);
  const today = new Date();
  today.setHours(0, 0, 0, 0);
  const t = new Date(target); t.setHours(0, 0, 0, 0);
  return Math.round((t - today) / (1000 * 60 * 60 * 24));
}
function relativeDays(n) {
  if (n === 0) return 'hoy';
  if (n === 1) return 'mañana';
  if (n < 0) return `hace ${-n} días`;
  return `en ${n} días`;
}

Object.assign(window, {
  MANGO_LIGHT, MANGO_DARK, DENSITY, FONTS,
  buildTheme, fmtDate, daysUntil, relativeDays,
});
