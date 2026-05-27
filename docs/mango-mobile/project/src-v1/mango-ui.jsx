// mango-ui.jsx — atoms shared across screens. All theme-aware via useTheme().

const ThemeCtx = React.createContext(null);
const useTheme = () => React.useContext(ThemeCtx);

// ─────── Phone Status bar (custom — replaces Android starter's) ───────
function PhoneStatusBar({ darkText }) {
  const c = darkText ? '#0F1B35' : '#FFFFFF';
  return (
    <div style={{
      height: 36, padding: '0 22px', display: 'flex', justifyContent: 'space-between',
      alignItems: 'center', position: 'relative', flexShrink: 0, fontFamily: FONTS.ui,
    }}>
      <span style={{ fontSize: 13.5, fontWeight: 600, color: c, letterSpacing: 0.2 }}>9:41</span>
      <div style={{
        position: 'absolute', left: '50%', top: 8, transform: 'translateX(-50%)',
        width: 22, height: 22, borderRadius: '50%', background: '#0a0a0a',
      }} />
      <div style={{ display: 'flex', alignItems: 'center', gap: 5, color: c }}>
        {/* signal */}
        <svg width="15" height="11" viewBox="0 0 15 11" fill={c}><rect x="0" y="7" width="2.5" height="4" rx=".5"/><rect x="3.5" y="5" width="2.5" height="6" rx=".5"/><rect x="7" y="3" width="2.5" height="8" rx=".5"/><rect x="10.5" y="0" width="2.5" height="11" rx=".5"/></svg>
        {/* wifi */}
        <svg width="14" height="11" viewBox="0 0 14 11" fill="none" stroke={c} strokeWidth="1.4" strokeLinecap="round"><path d="M1 4.5C2.6 3 4.7 2 7 2s4.4 1 6 2.5M3 6.5C4.1 5.5 5.5 5 7 5s2.9.5 4 1.5M5 8.5c.5-.5 1.2-.8 2-.8s1.5.3 2 .8"/><circle cx="7" cy="10" r=".9" fill={c}/></svg>
        {/* battery */}
        <svg width="22" height="11" viewBox="0 0 22 11"><rect x="0.5" y="0.5" width="18" height="10" rx="2.5" fill="none" stroke={c} strokeWidth="0.8"/><rect x="2" y="2" width="14" height="7" rx="1.2" fill={c}/><rect x="19.5" y="3.5" width="1.5" height="4" rx=".5" fill={c} opacity=".5"/></svg>
      </div>
    </div>
  );
}

// ─────── Nav pill (bottom) ───────
function PhoneNavBar({ darkPill }) {
  return (
    <div style={{ height: 28, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
      <div style={{ width: 130, height: 4, borderRadius: 2, background: darkPill ? '#fff' : '#0F1B35', opacity: 0.85 }} />
    </div>
  );
}

// ─────── Brand mark ───────
function MangoMark({ size = 28, color }) {
  const { c } = useTheme();
  const fill = color || c.mango;
  return (
    <svg width={size} height={size * (110/110)} viewBox="0 0 32 32" fill="none">
      <path d="M14 5c.3-1.6 1.2-2.8 2.6-3.2" stroke={c.ok} strokeWidth="1.6" strokeLinecap="round"/>
      <path d="M13.5 5.5c2-2 6.5-2.4 7 -1 0 1-3.5 2-7 1z" fill={c.ok}/>
      <path d="M12 8c3-1.4 7.3.4 9 5 1.8 4.7 0 11-4.2 13.5C12.6 29 7.3 27.5 6 23.2 4.7 19 5.5 13 7.2 10.4 8.4 8.5 10 7.5 12 8z"
        stroke={fill} strokeWidth="2.2" strokeLinejoin="round"/>
      <circle cx="20.5" cy="22.5" r="1.6" fill={fill}/>
    </svg>
  );
}

// ─────── Logotype (full lockup) ───────
function MangoLogo({ size = 22 }) {
  const { c } = useTheme();
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 8, fontFamily: FONTS.display }}>
      <MangoMark size={size + 6} />
      <span style={{
        fontSize: size, fontWeight: 700, letterSpacing: -0.5,
        color: c.text, lineHeight: 1,
      }}>
        MANGO<span style={{ color: c.mango }}>.</span>
      </span>
    </div>
  );
}

// ─────── Big tappable button ───────
function MButton({ children, variant = 'primary', icon, onClick, full = true, size = 'md', style }) {
  const { c, d } = useTheme();
  const styles = {
    primary: { bg: c.mango, fg: '#fff', border: 'transparent' },
    secondary:{ bg: c.surface, fg: c.text, border: c.divider },
    ghost:   { bg: 'transparent', fg: c.text, border: 'transparent' },
    danger:  { bg: c.bad, fg: '#fff', border: 'transparent' },
    success: { bg: c.ok, fg: '#0B2E22', border: 'transparent' },
    navy:    { bg: c.navy, fg: c.bg, border: 'transparent' },
  }[variant];
  const sz = size === 'sm' ? { h: 40, fs: 14, px: 16, r: 14 }
           : size === 'lg' ? { h: 60, fs: 17, px: 24, r: 20 }
           : { h: 50, fs: 15, px: 20, r: 16 };
  return (
    <button onClick={onClick} style={{
      height: sz.h, padding: `0 ${sz.px}px`, fontSize: sz.fs, fontFamily: FONTS.ui,
      borderRadius: sz.r, fontWeight: 600, letterSpacing: -0.1,
      background: styles.bg, color: styles.fg,
      border: `1px solid ${styles.border}`,
      display: 'inline-flex', alignItems: 'center', justifyContent: 'center', gap: 10,
      cursor: 'pointer', width: full ? '100%' : 'auto', boxSizing: 'border-box',
      transition: 'transform .12s ease, box-shadow .15s', flexShrink: 0,
      boxShadow: variant === 'primary' ? '0 6px 20px rgba(255,107,0,0.28)' : 'none',
      ...style,
    }}
    onMouseDown={(e) => e.currentTarget.style.transform = 'scale(0.97)'}
    onMouseUp={(e) => e.currentTarget.style.transform = 'scale(1)'}
    onMouseLeave={(e) => e.currentTarget.style.transform = 'scale(1)'}>
      {icon}
      {children}
    </button>
  );
}

// ─────── Subtle card ───────
function Card({ children, padding, style, onClick, raised }) {
  const { c, d } = useTheme();
  return (
    <div onClick={onClick} style={{
      background: c.surface, borderRadius: d.cardR,
      padding: padding ?? d.pad,
      boxShadow: raised ? '0 10px 32px rgba(15,27,53,0.08)' : '0 1px 0 ' + c.divider,
      border: raised ? 'none' : `1px solid ${c.divider}`,
      cursor: onClick ? 'pointer' : 'default',
      ...style,
    }}>
      {children}
    </div>
  );
}

// ─────── Avatar (initials chip) ───────
function Avatar({ initials, color = '#FF6B00', size = 40, ring }) {
  return (
    <div style={{
      width: size, height: size, borderRadius: '50%',
      background: color, color: '#fff',
      display: 'flex', alignItems: 'center', justifyContent: 'center',
      fontFamily: FONTS.ui, fontWeight: 600, fontSize: size * 0.36,
      letterSpacing: 0.4, flexShrink: 0,
      boxShadow: ring ? `0 0 0 3px ${ring}` : 'none',
    }}>{initials}</div>
  );
}

// ─────── Pill badge ───────
function Pill({ children, color, bg, style }) {
  const { c } = useTheme();
  return (
    <span style={{
      display: 'inline-flex', alignItems: 'center', gap: 4,
      padding: '3px 10px', borderRadius: 999,
      fontSize: 11.5, fontWeight: 600, letterSpacing: 0.2,
      textTransform: 'uppercase',
      background: bg ?? c.surfaceAlt, color: color ?? c.textMid,
      ...style,
    }}>{children}</span>
  );
}

// ─────── Section header (used in screens) ───────
function SectionHead({ overline, title, action }) {
  const { c } = useTheme();
  return (
    <div style={{ display: 'flex', alignItems: 'flex-end', justifyContent: 'space-between', marginBottom: 14, gap: 12 }}>
      <div>
        {overline && <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.6, color: c.textDim, textTransform: 'uppercase', marginBottom: 4 }}>{overline}</div>}
        <div style={{ fontFamily: FONTS.display, fontSize: 26, fontWeight: 700, color: c.text, letterSpacing: -0.5, lineHeight: 1.05 }}>{title}</div>
      </div>
      {action}
    </div>
  );
}

// ─────── Top bar within an app screen ───────
function ScreenTop({ onBack, title, action }) {
  const { c } = useTheme();
  return (
    <div style={{ display: 'flex', alignItems: 'center', padding: '8px 12px', height: 56, gap: 4 }}>
      {onBack ? (
        <button onClick={onBack} style={{
          width: 40, height: 40, borderRadius: 12, border: 'none',
          background: c.surface, color: c.text, cursor: 'pointer',
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          boxShadow: `0 0 0 1px ${c.divider}`,
        }}>
          <Icons.back size={20}/>
        </button>
      ) : <div style={{ width: 40 }}/>}
      <div style={{ flex: 1, textAlign: 'center', fontFamily: FONTS.ui, fontSize: 15, fontWeight: 600, color: c.text }}>
        {title}
      </div>
      {action ?? <div style={{ width: 40 }}/>}
    </div>
  );
}

// ─────── Striped image placeholder ───────
function ImagePh({ label, height = 100, style }) {
  const { c } = useTheme();
  return (
    <div style={{
      height, borderRadius: 16,
      background: `repeating-linear-gradient(135deg, ${c.surfaceAlt} 0 10px, transparent 10px 20px), ${c.surface}`,
      border: `1px dashed ${c.divider}`,
      display: 'flex', alignItems: 'center', justifyContent: 'center',
      color: c.textDim, fontFamily: FONTS.mono, fontSize: 11.5, letterSpacing: 0.5,
      ...style,
    }}>{label}</div>
  );
}

// ─────── PAS contact mini-row ───────
function PASContactRow({ pas, compact, dark }) {
  const { c } = useTheme();
  return (
    <div style={{
      display: 'flex', alignItems: 'center', gap: 12,
      padding: compact ? '8px 10px' : '12px 14px',
      borderRadius: 18,
      background: dark ? 'rgba(255,255,255,0.06)' : c.surfaceAlt,
    }}>
      <Avatar initials={pas.initials} color={pas.tone} size={compact ? 36 : 44}/>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.3, color: dark ? 'rgba(255,255,255,0.55)' : c.textDim, textTransform: 'uppercase' }}>Tu productor</div>
        <div style={{ fontFamily: FONTS.ui, fontSize: 14.5, fontWeight: 600, color: dark ? '#fff' : c.text, marginTop: 1 }}>{pas.name}</div>
      </div>
      <button style={iconBtn(dark ? '#fff' : c.text, c.surface)}><Icons.phone size={18}/></button>
      <button style={iconBtn('#fff', c.ok)}><Icons.wapp size={18}/></button>
    </div>
  );
}
function iconBtn(fg, bg) {
  return {
    width: 38, height: 38, borderRadius: 12, border: 'none', cursor: 'pointer',
    background: bg, color: fg, display: 'flex', alignItems: 'center', justifyContent: 'center',
  };
}

// ─────── Bottom tab bar ───────
function TabBar({ active, onChange }) {
  const { c } = useTheme();
  const tabs = [
    { id: 'home', label: 'Pólizas', icon: Icons.shield },
    { id: 'docs', label: 'Docs',    icon: Icons.doc },
    { id: 'rec',  label: 'Avisos',  icon: Icons.bell },
    { id: 'me',   label: 'Yo',      icon: Icons.user },
  ];
  return (
    <div style={{
      display: 'flex', padding: '6px 12px 8px',
      borderTop: `1px solid ${c.divider}`,
      background: c.surface, flexShrink: 0,
    }}>
      {tabs.map((t) => {
        const A = t.icon; const isActive = active === t.id;
        return (
          <button key={t.id} onClick={() => onChange?.(t.id)} style={{
            flex: 1, padding: '6px 0', border: 'none', background: 'transparent',
            display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4,
            cursor: 'pointer', color: isActive ? c.mango : c.textDim,
          }}>
            <div style={{
              padding: '5px 14px', borderRadius: 14,
              background: isActive ? c.mangoClaro : 'transparent',
              transition: 'background .2s',
            }}>
              <A size={21} color={isActive ? c.mango : c.textMid}/>
            </div>
            <span style={{ fontFamily: FONTS.ui, fontSize: 11, fontWeight: isActive ? 600 : 500 }}>{t.label}</span>
          </button>
        );
      })}
    </div>
  );
}

Object.assign(window, {
  ThemeCtx, useTheme,
  PhoneStatusBar, PhoneNavBar, MangoMark, MangoLogo,
  MButton, Card, Avatar, Pill, SectionHead, ScreenTop, ImagePh,
  PASContactRow, TabBar, iconBtn,
});
