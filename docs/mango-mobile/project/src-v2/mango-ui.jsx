// mango-ui.jsx — v2 NOIR atoms.

const ThemeCtx = React.createContext(null);
const useTheme = () => React.useContext(ThemeCtx);

// ─────── Phone status bar (white text on noir) ───────
function PhoneStatusBar() {
  const { c } = useTheme();
  return (
    <div style={{
      height: 38, padding: '0 24px', display: 'flex', justifyContent: 'space-between',
      alignItems: 'center', position: 'relative', flexShrink: 0,
      fontFamily: FONTS.ui, color: c.paper,
    }}>
      <span style={{ fontSize: 14, fontWeight: 600, letterSpacing: 0.3 }}>18:38</span>
      <div style={{
        position: 'absolute', left: '50%', top: 9, transform: 'translateX(-50%)',
        width: 22, height: 22, borderRadius: '50%', background: '#000',
      }}/>
      <div style={{ display: 'flex', alignItems: 'center', gap: 5 }}>
        <svg width="15" height="11" viewBox="0 0 15 11" fill={c.paper}><rect x="0" y="7" width="2.5" height="4" rx=".5"/><rect x="3.5" y="5" width="2.5" height="6" rx=".5"/><rect x="7" y="3" width="2.5" height="8" rx=".5"/><rect x="10.5" y="0" width="2.5" height="11" rx=".5"/></svg>
        <svg width="14" height="11" viewBox="0 0 14 11" fill="none" stroke={c.paper} strokeWidth="1.4" strokeLinecap="round"><path d="M1 4.5C2.6 3 4.7 2 7 2s4.4 1 6 2.5M3 6.5C4.1 5.5 5.5 5 7 5s2.9.5 4 1.5M5 8.5c.5-.5 1.2-.8 2-.8s1.5.3 2 .8"/><circle cx="7" cy="10" r=".9" fill={c.paper}/></svg>
        <svg width="22" height="11" viewBox="0 0 22 11"><rect x="0.5" y="0.5" width="18" height="10" rx="2.5" fill="none" stroke={c.paper} strokeWidth="0.8"/><rect x="2" y="2" width="14" height="7" rx="1.2" fill={c.paper}/><rect x="19.5" y="3.5" width="1.5" height="4" rx=".5" fill={c.paper} opacity=".5"/></svg>
      </div>
    </div>
  );
}

function PhoneNavBar() {
  const { c } = useTheme();
  return (
    <div style={{ height: 26, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
      <div style={{ width: 130, height: 4, borderRadius: 2, background: c.paper, opacity: 0.9 }}/>
    </div>
  );
}

// ─────── HairlineHeader — section label + horizontal hairline ───────
function HairlineHeader({ overline, label, count, action, style }) {
  const { c } = useTheme();
  return (
    <div style={{
      display: 'flex', alignItems: 'center', gap: 12,
      padding: '8px 0',
      borderTop: `1px solid ${c.hairline}`,
      ...style,
    }}>
      <div style={{ display: 'flex', alignItems: 'baseline', gap: 8 }}>
        {overline && <span style={{
          fontFamily: FONTS.mono, fontSize: 10, fontWeight: 500,
          color: c.paperDim, letterSpacing: 2, textTransform: 'uppercase',
        }}>{overline}</span>}
        <span style={{
          fontFamily: FONTS.ui, fontSize: 11, fontWeight: 600,
          color: c.paper, letterSpacing: 2.2, textTransform: 'uppercase',
        }}>{label}</span>
        {count !== undefined && (
          <span style={{
            fontFamily: FONTS.mono, fontSize: 10, color: c.paperDim,
            letterSpacing: 1.4, textTransform: 'uppercase',
          }}>· {String(count).padStart(2, '0')}</span>
        )}
      </div>
      <div style={{ flex: 1 }}/>
      {action}
    </div>
  );
}

// ─────── OutlinePill — outlined chip with text inside ───────
function OutlinePill({ children, filled, dot, style, onClick, size = 'md' }) {
  const { c } = useTheme();
  const sz = size === 'sm' ? { h: 26, fs: 10.5, px: 12 }
           : size === 'lg' ? { h: 42, fs: 13, px: 18 }
           : { h: 32, fs: 11.5, px: 14 };
  return (
    <button onClick={onClick} style={{
      height: sz.h, padding: `0 ${sz.px}px`,
      fontSize: sz.fs, fontFamily: FONTS.ui, fontWeight: 600,
      letterSpacing: 1, textTransform: 'uppercase',
      borderRadius: 999,
      background: filled ? c.mango : 'transparent',
      color: filled ? '#fff' : c.paper,
      border: filled ? '1px solid transparent' : `1px solid ${c.hairlineStrong}`,
      display: 'inline-flex', alignItems: 'center', gap: 8,
      cursor: onClick ? 'pointer' : 'default', whiteSpace: 'nowrap',
      flexShrink: 0,
      ...style,
    }}>
      {dot && <span style={{ width: 6, height: 6, borderRadius: '50%', background: filled ? '#fff' : c.mango }}/>}
      {children}
    </button>
  );
}

// ─────── BigNumber — the gigantic Playfair hero number ───────
function BigNumber({ value, unit, accent, size = 'hero', italicUnit, style }) {
  const { c, type } = useTheme();
  const fs = size === 'mega' ? type.mega : size === 'huge' ? type.huge : size === 'giant' ? type.giant : type.gigantic;
  return (
    <div style={{ display: 'flex', alignItems: 'flex-end', gap: 8, lineHeight: type.tightLead, ...style }}>
      <span style={{
        fontFamily: FONTS.display, fontWeight: 400,
        fontSize: fs, lineHeight: type.tightLead, letterSpacing: -4,
        color: accent ? c.mango : c.paper,
      }}>{value}</span>
      {unit && (
        <span style={{
          fontFamily: FONTS.display, fontWeight: 400,
          fontStyle: italicUnit ? 'italic' : 'normal',
          fontSize: fs * 0.18, color: c.paperDim,
          paddingBottom: fs * 0.12,
        }}>{unit}</span>
      )}
    </div>
  );
}

// ─────── Field row — label + value, vertical pair ───────
function FieldRow({ label, value, mono, accent, large, style }) {
  const { c, type } = useTheme();
  return (
    <div style={style}>
      <div style={{
        fontFamily: FONTS.mono, fontSize: type.tiny, color: c.paperDim,
        letterSpacing: 1.8, textTransform: 'uppercase',
      }}>{label}</div>
      <div style={{
        fontFamily: mono ? FONTS.mono : FONTS.ui,
        fontSize: large ? type.h2 : type.body,
        fontWeight: large ? 600 : 500,
        color: accent ? c.mango : c.paper,
        marginTop: 4, letterSpacing: mono ? 1 : 0,
      }}>{value}</div>
    </div>
  );
}

// ─────── Mono line — for codes/dates/numbers ───────
function MonoLine({ children, dim, color, size = 13, style }) {
  const { c } = useTheme();
  return (
    <span style={{
      fontFamily: FONTS.mono, fontSize: size,
      color: color || (dim ? c.paperDim : c.paper),
      letterSpacing: 1, ...style,
    }}>{children}</span>
  );
}

// ─────── Label — micro overline ───────
function Overline({ children, color, style }) {
  const { c } = useTheme();
  return (
    <span style={{
      fontFamily: FONTS.ui, fontSize: 10, fontWeight: 600,
      color: color || c.paperDim, letterSpacing: 2.2,
      textTransform: 'uppercase', ...style,
    }}>{children}</span>
  );
}

// ─────── CircleIcon — minimal icon inside a hairline circle ───────
function CircleIcon({ icon, size = 36, filled, style, onClick }) {
  const { c } = useTheme();
  return (
    <button onClick={onClick} style={{
      width: size, height: size, borderRadius: '50%',
      background: filled ? c.mango : 'transparent',
      border: filled ? 'none' : `1px solid ${c.hairlineStrong}`,
      color: filled ? '#fff' : c.paper,
      display: 'flex', alignItems: 'center', justifyContent: 'center',
      cursor: onClick ? 'pointer' : 'default', flexShrink: 0,
      ...style,
    }}>{icon}</button>
  );
}

// ─────── Brand mark (lockup) ───────
function MangoLogoText({ size = 22, color }) {
  const { c } = useTheme();
  return (
    <span style={{
      fontFamily: FONTS.display, fontSize: size, fontWeight: 700,
      letterSpacing: -0.5, color: color || c.paper,
    }}>
      MANGO<span style={{ color: c.mango }}>.</span>
    </span>
  );
}

// ─────── EMERGENCY BAR — sticky top, ALWAYS visible above the fold ───────
function EmergencyBar({ onSiniestro, onAyuda }) {
  const { c } = useTheme();
  return (
    <div style={{
      display: 'flex', gap: 8, padding: '10px 16px 12px',
      flexShrink: 0,
    }}>
      <button onClick={onSiniestro} style={{
        flex: 1.4, height: 52, borderRadius: 999,
        background: c.mango, color: '#fff',
        border: 'none', cursor: 'pointer',
        display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 10,
        fontFamily: FONTS.ui, fontSize: 13, fontWeight: 700,
        letterSpacing: 1.8, textTransform: 'uppercase',
        boxShadow: `0 0 0 1px ${c.mango}, 0 8px 24px rgba(255,107,0,0.25)`,
      }}>
        <Icons.alert size={18} color="#fff"/>
        Tuve un siniestro
      </button>
      <button onClick={onAyuda} style={{
        flex: 1, height: 52, borderRadius: 999,
        background: 'transparent', color: c.paper,
        border: `1px solid ${c.hairlineStrong}`, cursor: 'pointer',
        display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 8,
        fontFamily: FONTS.ui, fontSize: 13, fontWeight: 700,
        letterSpacing: 1.8, textTransform: 'uppercase',
      }}>
        <Icons.sos size={16}/>
        SOS
      </button>
    </div>
  );
}

// ─────── Top brand bar (logo + avatar + bell) ───────
function BrandBar({ onProfile, onNotif }) {
  const { c } = useTheme();
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '8px 22px 6px', flexShrink: 0 }}>
      <MangoLogoText size={20}/>
      <div style={{ display: 'flex', gap: 8 }}>
        <CircleIcon onClick={onNotif} size={36} icon={
          <span style={{ position: 'relative' }}>
            <Icons.bell size={17}/>
            <span style={{ position: 'absolute', top: -2, right: -2, width: 6, height: 6, borderRadius: '50%', background: c.mango }}/>
          </span>
        }/>
        <button onClick={onProfile} style={{
          width: 36, height: 36, borderRadius: '50%', border: `1px solid ${c.hairlineStrong}`,
          background: 'transparent', color: c.paper, cursor: 'pointer',
          fontFamily: FONTS.ui, fontSize: 11.5, fontWeight: 600, letterSpacing: 0.5,
        }}>TI</button>
      </div>
    </div>
  );
}

// ─────── ScreenTop (back + title) ───────
function ScreenTop({ onBack, title, action }) {
  const { c } = useTheme();
  return (
    <div style={{ display: 'flex', alignItems: 'center', padding: '10px 16px', height: 52, gap: 4, flexShrink: 0 }}>
      <CircleIcon size={36} icon={<Icons.back size={18}/>} onClick={onBack}/>
      <div style={{ flex: 1, textAlign: 'center', fontFamily: FONTS.ui, fontSize: 11, fontWeight: 600, color: c.paper, letterSpacing: 2.2, textTransform: 'uppercase' }}>
        {title}
      </div>
      <div style={{ width: 36 }}>{action}</div>
    </div>
  );
}

Object.assign(window, {
  ThemeCtx, useTheme,
  PhoneStatusBar, PhoneNavBar,
  HairlineHeader, OutlinePill, BigNumber, FieldRow, MonoLine, Overline, CircleIcon,
  MangoLogoText, EmergencyBar, BrandBar, ScreenTop,
});
