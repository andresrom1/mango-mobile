// mango-canvas.jsx — v2 NOIR · canvas root with tweaks

const TWEAK_DEFAULTS = /*EDITMODE-BEGIN*/{
  "dark": true,
  "accent": "#FF6B00",
  "fontDisplay": "Playfair Display",
  "fontUI": "DM Sans"
}/*EDITMODE-END*/;

// Phone shell — noir bezel
function MangoPhone({ children, width = 412, height = 892 }) {
  return (
    <div style={{
      width: width + 16, height: height + 16,
      borderRadius: 60, padding: 8,
      background: 'linear-gradient(160deg, #1a1a1a, #050505)',
      boxShadow: '0 30px 80px rgba(0,0,0,0.45), 0 0 0 1.5px rgba(0,0,0,0.6), inset 0 0 0 1px rgba(255,255,255,0.04)',
      display: 'flex', alignItems: 'center', justifyContent: 'center',
      boxSizing: 'border-box',
    }}>
      <div style={{
        width, height, borderRadius: 52, overflow: 'hidden',
        position: 'relative', boxShadow: 'inset 0 0 0 1px rgba(255,255,255,0.06)',
      }}>
        {children}
      </div>
    </div>
  );
}

function FontLoader({ ui, display }) {
  React.useEffect(() => {
    const families = [
      display && `family=${display.replace(/ /g, '+')}:ital,wght@0,400;0,500;0,600;0,700;1,400;1,500`,
      ui && `family=${ui.replace(/ /g, '+')}:wght@400;500;600;700`,
      `family=JetBrains+Mono:wght@400;500;600`,
    ].filter(Boolean).join('&');
    const id = 'mango-fonts-' + families.length;
    if (document.getElementById(id)) return;
    const link = document.createElement('link');
    link.id = id; link.rel = 'stylesheet';
    link.href = `https://fonts.googleapis.com/css2?${families}&display=swap`;
    document.head.appendChild(link);
  }, [ui, display]);
  return null;
}

function MangoRoot() {
  const [t, setTweak] = useTweaks(TWEAK_DEFAULTS);
  const theme = React.useMemo(() => buildTheme({ dark: t.dark, accent: t.accent }), [t.dark, t.accent]);

  // Live-override font names
  const fonts = React.useMemo(() => ({
    ...FONTS,
    display: `"${t.fontDisplay}", Georgia, serif`,
    ui: `"${t.fontUI}", system-ui, sans-serif`,
  }), [t.fontDisplay, t.fontUI]);
  window.FONTS.display = fonts.display;
  window.FONTS.ui = fonts.ui;
  theme.fonts = fonts;

  return (
    <ThemeCtx.Provider value={theme}>
      <FontLoader ui={t.fontUI} display={t.fontDisplay}/>
      <div style={{ fontFamily: fonts.ui }}>
        <DesignCanvas minScale={0.08} maxScale={2}>
          {/* ── 1 · Prototype ─────────────────────────────────── */}
          <DCSection id="proto" title="Prototipo navegable · v2 NOIR" subtitle="Siniestro y SOS están siempre arriba — no hace falta scrollear para llegar. Tocá una póliza, tocá el productor, tocá la campanita.">
            <DCArtboard id="proto-main" label="App · noir" width={428} height={908}>
              <MangoPhone>
                <MangoApp initialRoute="home"/>
              </MangoPhone>
            </DCArtboard>
          </DCSection>

          {/* ── 2 · Home explored ────────────────────────────── */}
          <DCSection id="home" title="Home — departures board" subtitle="Tipografía gigante, hairlines, monocromo + Mango como único acento. La patente vive en mono extendido como código de aerolínea.">
            <DCArtboard id="home-noir" label="Home v2 — noir" width={428} height={908}>
              <MangoPhone>
                <StaticScreen route="home"/>
              </MangoPhone>
            </DCArtboard>
          </DCSection>

          {/* ── 3 · Key screens ─────────────────────────────── */}
          <DCSection id="screens" title="Pantallas clave" subtitle="Mismo lenguaje editorial aplicado a los tres momentos: siniestro, alerta meteo, perfil.">
            <DCArtboard id="siniestro" label="Tuve un siniestro" width={428} height={908}>
              <MangoPhone>
                <StaticScreen route="siniestro"/>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="alerta" label="Alerta meteo · activa" width={428} height={908}>
              <MangoPhone>
                <StaticScreen route="alerta"/>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="perfil" label="Perfil" width={428} height={908}>
              <MangoPhone>
                <StaticScreen route="perfil"/>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="detalle" label="Detalle de póliza" width={428} height={908}>
              <MangoPhone>
                <StaticScreen route="detalle"/>
              </MangoPhone>
            </DCArtboard>
          </DCSection>
        </DesignCanvas>

        {/* Tweaks */}
        <TweaksPanel title="MANGO · v2 Tweaks">
          <TweakSection label="Tema"/>
          <TweakToggle label="Modo noir" value={t.dark} onChange={(v) => setTweak('dark', v)}/>
          <TweakColor label="Acento" value={t.accent} options={[
            '#FF6B00', '#FFA040', '#E84A1C', '#FF3D00', '#FFD400', '#3CD6A1',
          ]} onChange={(v) => setTweak('accent', v)}/>

          <TweakSection label="Tipografía"/>
          <TweakSelect label="Display" value={t.fontDisplay} options={[
            'Playfair Display', 'Fraunces', 'DM Serif Display', 'Cormorant Garamond', 'Bricolage Grotesque',
          ]} onChange={(v) => setTweak('fontDisplay', v)}/>
          <TweakSelect label="UI sans" value={t.fontUI} options={[
            'DM Sans', 'Geist', 'Inter Tight', 'Plus Jakarta Sans', 'Manrope',
          ]} onChange={(v) => setTweak('fontUI', v)}/>
        </TweaksPanel>
      </div>
    </ThemeCtx.Provider>
  );
}

// Static screen wrapper — for artboards that show one screen statically
function StaticScreen({ route }) {
  const { c } = useTheme();
  const inner = (() => {
    switch (route) {
      case 'home':      return <HomeNoir/>;
      case 'siniestro': return <ScreenSiniestro/>;
      case 'alerta':    return <ScreenAlerta/>;
      case 'perfil':    return <ScreenPerfil/>;
      case 'detalle':   return <ScreenDetalle/>;
      default:          return null;
    }
  })();
  const isHome = route === 'home';
  return (
    <div style={{ display: 'flex', flexDirection: 'column', height: '100%', background: c.ink, color: c.paper }}>
      <PhoneStatusBar/>
      {isHome && <BrandBar/>}
      {isHome && <EmergencyBar/>}
      <div style={{ flex: 1, overflow: 'auto' }}>{inner}</div>
      <PhoneNavBar/>
    </div>
  );
}

Object.assign(window, { MangoRoot, MangoPhone, StaticScreen });
