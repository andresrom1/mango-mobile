// mango-canvas.jsx — root layout: tweaks panel + design canvas with all screens.

const TWEAK_DEFAULTS = /*EDITMODE-BEGIN*/{
  "dark": false,
  "density": "regular",
  "accent": "#FF6B00",
  "homeVariant": "tipografico",
  "showPush": false,
  "fontDisplay": "Playfair Display",
  "fontUI": "DM Sans"
}/*EDITMODE-END*/;

// Phone shell — modern Android, Pixel-like.
function MangoPhone({ children, width = 412, height = 892, label }) {
  return (
    <div style={{
      width: width + 16, height: height + 16,
      borderRadius: 60, padding: 8,
      background: 'linear-gradient(160deg, #1a1a1a, #0a0a0a)',
      boxShadow: '0 30px 80px rgba(15,27,53,0.18), 0 0 0 1.5px rgba(0,0,0,0.5)',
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
      display && `family=${display.replace(/ /g, '+')}:ital,wght@0,400;0,500;0,600;0,700;0,800;1,400;1,500`,
      ui && `family=${ui.replace(/ /g, '+')}:wght@400;500;600;700`,
      `family=DM+Mono:wght@400;500`,
    ].filter(Boolean).join('&');
    const id = 'mango-fonts-' + families.length;
    if (document.getElementById(id)) return;
    const link = document.createElement('link');
    link.id = id;
    link.rel = 'stylesheet';
    link.href = `https://fonts.googleapis.com/css2?${families}&display=swap`;
    document.head.appendChild(link);
  }, [ui, display]);
  return null;
}

function MangoRoot() {
  const [t, setTweak] = useTweaks(TWEAK_DEFAULTS);
  const theme = React.useMemo(() => buildTheme({ dark: t.dark, density: t.density, accent: t.accent }), [t.dark, t.density, t.accent]);

  // Override font names in tokens at runtime if user changes them
  const fonts = React.useMemo(() => ({
    ...FONTS,
    display: `"${t.fontDisplay}", Georgia, serif`,
    ui: `"${t.fontUI}", system-ui, sans-serif`,
  }), [t.fontDisplay, t.fontUI]);
  // Mutate global FONTS so children see the override (cheap shortcut for prototype)
  window.FONTS.display = fonts.display;
  window.FONTS.ui = fonts.ui;
  theme.fonts = fonts;

  return (
    <ThemeCtx.Provider value={theme}>
      <FontLoader ui={t.fontUI} display={t.fontDisplay}/>
      <div style={{ fontFamily: fonts.ui, color: theme.c.text }}>
        <DesignCanvas minScale={0.08} maxScale={2}>
          {/* ── 1. Prototipo navegable ──────────────────────── */}
          <DCSection id="proto" title="Prototipo navegable" subtitle="Tocá los botones. La app está viva.">
            <DCArtboard id="proto-main" label="App navegable" width={428} height={908}>
              <MangoPhone>
                <MangoApp initialRoute="home" homeVariant={t.homeVariant} showPush={t.showPush}/>
              </MangoPhone>
            </DCArtboard>
          </DCSection>

          {/* ── 2. Home · 3 variantes (the hero) ────────────── */}
          <DCSection id="home-variants" title="Home — 3 variantes" subtitle="El stack de pólizas, explorado en tres direcciones. Variante activa en el prototipo: ajustable desde Tweaks.">
            <DCArtboard id="home-a" label="A · Tipográfico (números editoriales)" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><HomeTipografico/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="home-b" label="B · Editorial (featured + strips)" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><HomeEditorial/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="home-c" label="C · Dashboard (status-led)" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><HomeDashboard/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
          </DCSection>

          {/* ── 3. Pólizas y documentos ─────────────────────── */}
          <DCSection id="polizas" title="Pólizas & documentos" subtitle="Detalle de una póliza y los slots de documentación digital.">
            <DCArtboard id="detalle" label="Detalle de póliza" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenDetallePoliza onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="docs" label="Documentación digital" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenDocumentacion onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
          </DCSection>

          {/* ── 4. Siniestro ────────────────────────────────── */}
          <DCSection id="siniestro" title="Tuve un siniestro" subtitle="Llamada al PAS + instrucciones. El formulario es posterior, en calma.">
            <DCArtboard id="sin-inst" label="1 · Instrucciones (en el momento)" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenSiniestroInstructions onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="sin-form" label="2 · Documentar (post)" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenSiniestroForm onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
          </DCSection>

          {/* ── 5. Necesito ayuda ───────────────────────────── */}
          <DCSection id="ayuda" title="Necesito ayuda" subtitle="Estados 1-4 colapsados en una pantalla, tracking en vivo, y contactos pre-configurados.">
            <DCArtboard id="ay-menu" label="Estados 1-3 + opción discreta" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenAyuda onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="ay-track" label="Estado 2 · tracking activo" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenTracking onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="ay-contactos" label="Contactos de emergencia" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenContactos onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
          </DCSection>

          {/* ── 6. Alertas meteorológicas & recordatorios ───── */}
          <DCSection id="meteo" title="Alertas meteorológicas & recordatorios" subtitle="Push silencioso + point-in-polygon en el cliente. Recordatorios configurables (Fase 1).">
            <DCArtboard id="push" label="Push entrando (heads-up)" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen homePush><HomeTipografico/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="alerta" label="Aviso activo" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenAlertaActiva onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="rec-list" label="Recordatorios" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenRecordatorios onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="rec-new" label="Nuevo recordatorio" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenRecordatorioNew onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
          </DCSection>

          {/* ── 7. Cuenta compartida & perfil ──────────────── */}
          <DCSection id="cuenta" title="Cuenta compartida & perfil" subtitle="Compartir por vehículo (no por cuenta) y el panel del usuario.">
            <DCArtboard id="compartida" label="Cuenta compartida" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenCompartida onBack={() => {}}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
            <DCArtboard id="perfil" label="Perfil" width={428} height={908}>
              <MangoPhone>
                <MangoStaticScreen><ScreenPerfil onBack={() => {}} onTheme={() => setTweak('dark', !t.dark)}/></MangoStaticScreen>
              </MangoPhone>
            </DCArtboard>
          </DCSection>
        </DesignCanvas>

        {/* ── Tweaks panel ────────────────────────────────── */}
        <TweaksPanel title="MANGO · Tweaks">
          <TweakSection label="Navegación rápida"/>
          <TweakSelect label="Variante de Home" value={t.homeVariant} options={[
            ['tipografico', 'A · Tipográfico'],
            ['editorial',   'B · Editorial'],
            ['dashboard',   'C · Dashboard'],
          ]} onChange={(v) => setTweak('homeVariant', v)}/>
          <TweakToggle label="Push entrando (heads-up)" value={t.showPush} onChange={(v) => setTweak('showPush', v)}/>

          <TweakSection label="Tema"/>
          <TweakToggle label="Modo oscuro" value={t.dark} onChange={(v) => setTweak('dark', v)}/>
          <TweakColor label="Color de marca" value={t.accent} options={[
            '#FF6B00', // mango original
            '#E84A1C', // mango profundo
            '#FFA040', // mango suave
            '#0F1B35', // navy invertido
            '#00C48C', // ok green (alt)
          ]} onChange={(v) => setTweak('accent', v)}/>

          <TweakSection label="Densidad"/>
          <TweakRadio label="Espaciado" value={t.density} options={['compact', 'regular', 'comfy']}
            onChange={(v) => setTweak('density', v)}/>

          <TweakSection label="Tipografía"/>
          <TweakSelect label="Display (serif)" value={t.fontDisplay} options={[
            'Playfair Display', 'Cormorant Garamond', 'Fraunces', 'DM Serif Display', 'Bricolage Grotesque',
          ]} onChange={(v) => setTweak('fontDisplay', v)}/>
          <TweakSelect label="UI (sans)" value={t.fontUI} options={[
            'DM Sans', 'Plus Jakarta Sans', 'Geist', 'Manrope', 'Outfit',
          ]} onChange={(v) => setTweak('fontUI', v)}/>
        </TweaksPanel>
      </div>
    </ThemeCtx.Provider>
  );
}

// Static screen wrapper — used in artboards that don't need full router/state.
// Renders a single screen with the proper phone chrome (status bar + nav bar).
function MangoStaticScreen({ children, homePush }) {
  const theme = useTheme();
  return (
    <div style={{ display: 'flex', flexDirection: 'column', height: '100%', background: theme.c.bg, position: 'relative' }}>
      <PhoneStatusBar darkText={!theme.dark}/>
      {/* Brand bar when child is a Home (heuristic: peek by checking children type's name) */}
      {isHomeChild(children) && <StaticBrandBar/>}
      {homePush && <PushPreview visible/>}
      <div style={{ flex: 1, overflow: 'auto' }}>
        {children}
      </div>
      <PhoneNavBar darkPill={!theme.dark}/>
    </div>
  );
}
function isHomeChild(children) {
  const c = React.Children.only(children);
  return c?.type === HomeTipografico || c?.type === HomeEditorial || c?.type === HomeDashboard;
}
function StaticBrandBar() {
  const theme = useTheme();
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '8px 18px 4px' }}>
      <MangoLogo size={20}/>
      <div style={{ display: 'flex', gap: 8 }}>
        <button style={{ width: 40, height: 40, borderRadius: 12, border: 'none', background: theme.c.mangoClaro, color: theme.c.mango, cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center', position: 'relative' }}>
          <Icons.bell size={20}/>
          <span style={{ position: 'absolute', top: 8, right: 8, width: 8, height: 8, borderRadius: '50%', background: theme.c.mango, boxShadow: `0 0 0 2px ${theme.c.bg}` }}/>
        </button>
        <button style={{ width: 40, height: 40, borderRadius: 12, border: 'none', background: theme.c.navy, color: '#fff', cursor: 'pointer', fontFamily: FONTS.ui, fontWeight: 600, fontSize: 13 }}>TI</button>
      </div>
    </div>
  );
}

Object.assign(window, { MangoRoot, MangoPhone, MangoStaticScreen });
