// mango-app.jsx — navigable prototype shell (router + page transitions)

function MangoApp({ initialRoute = 'home', homeVariant = 'tipografico', showPush = false }) {
  const [route, setRoute] = React.useState(initialRoute);
  const [polizaId, setPolizaId] = React.useState('p1');
  const [history, setHistory] = React.useState([initialRoute]);
  const [animKey, setAnimKey] = React.useState(0);
  const theme = useTheme();

  // External nav from tweaks → reflect.
  React.useEffect(() => {
    setRoute(initialRoute);
    setHistory([initialRoute]);
    setAnimKey((k) => k + 1);
  }, [initialRoute]);

  const go = React.useCallback((next) => {
    setRoute(next);
    setHistory((h) => [...h, next]);
    setAnimKey((k) => k + 1);
  }, []);
  const back = React.useCallback(() => {
    setHistory((h) => {
      if (h.length <= 1) return h;
      const next = h.slice(0, -1);
      setRoute(next[next.length - 1]);
      setAnimKey((k) => k + 1);
      return next;
    });
  }, []);

  const handlers = {
    onOpenPoliza: (id) => { setPolizaId(id); go('detalle'); },
    onTriggerSiniestro: () => go('siniestroInst'),
    onOpenHelp: () => go('ayuda'),
    onOpenContactos: () => go('contactos'),
    onOpenCompartida: () => go('compartida'),
    onOpenDocs: () => go('docs'),
    onOpenRecord: () => go('recordatorios'),
  };

  const renderScreen = () => {
    switch (route) {
      case 'home':
        if (homeVariant === 'editorial') return <HomeEditorial {...handlers}/>;
        if (homeVariant === 'dashboard') return <HomeDashboard {...handlers}/>;
        return <HomeTipografico {...handlers}/>;
      case 'docs':       return <ScreenDocumentacion onBack={back}/>;
      case 'detalle':    return <ScreenDetallePoliza onBack={back} polizaId={polizaId} onSiniestro={() => go('siniestroInst')} onShare={() => go('compartida')}/>;
      case 'siniestroInst': return <ScreenSiniestroInstructions onBack={back} onForm={() => go('siniestroForm')}/>;
      case 'siniestroForm': return <ScreenSiniestroForm onBack={back}/>;
      case 'recordatorios': return <ScreenRecordatorios onBack={back} onNew={() => go('recNew')}/>;
      case 'recNew':     return <ScreenRecordatorioNew onBack={back} onSave={back}/>;
      case 'contactos':  return <ScreenContactos onBack={back}/>;
      case 'ayuda':      return <ScreenAyuda onBack={back} onTracking={() => go('tracking')}/>;
      case 'tracking':   return <ScreenTracking onBack={back} onStop={back}/>;
      case 'alerta':     return <ScreenAlertaActiva onBack={back}/>;
      case 'compartida': return <ScreenCompartida onBack={back}/>;
      case 'perfil':     return <ScreenPerfil onBack={back} onContactos={() => go('contactos')} onCompartida={() => go('compartida')} onTheme={handlers.onTheme}/>;
      default:           return <HomeTipografico {...handlers}/>;
    }
  };

  // Map app routes to bottom-tab id
  const tabFor = (r) => {
    if (r === 'home') return 'home';
    if (r === 'docs') return 'docs';
    if (r === 'recordatorios' || r === 'recNew' || r === 'alerta') return 'rec';
    if (r === 'perfil' || r === 'contactos' || r === 'compartida') return 'me';
    return null;
  };
  const tabRoute = (id) => {
    if (id === 'home') return 'home';
    if (id === 'docs') return 'docs';
    if (id === 'rec')  return 'recordatorios';
    if (id === 'me')   return 'perfil';
  };

  const showTopBrand = route === 'home';
  const tab = tabFor(route);

  return (
    <div style={{
      display: 'flex', flexDirection: 'column', height: '100%',
      background: theme.c.bg, color: theme.c.text, position: 'relative', overflow: 'hidden',
    }}>
      <PhoneStatusBar darkText={!theme.dark}/>

      {/* Brand bar on home only */}
      {showTopBrand && (
        <div style={{
          display: 'flex', alignItems: 'center', justifyContent: 'space-between',
          padding: '8px 18px 4px',
        }}>
          <MangoLogo size={20}/>
          <div style={{ display: 'flex', gap: 8 }}>
            <button onClick={() => go('alerta')} style={{
              width: 40, height: 40, borderRadius: 12, border: 'none',
              background: theme.c.mangoClaro, color: theme.c.mango, cursor: 'pointer',
              display: 'flex', alignItems: 'center', justifyContent: 'center', position: 'relative',
            }}>
              <Icons.bell size={20}/>
              <span style={{ position: 'absolute', top: 8, right: 8, width: 8, height: 8, borderRadius: '50%', background: theme.c.mango, boxShadow: `0 0 0 2px ${theme.c.bg}` }}/>
            </button>
            <button onClick={() => go('perfil')} style={{
              width: 40, height: 40, borderRadius: 12, border: 'none',
              background: theme.c.navy, color: '#fff', cursor: 'pointer',
              fontFamily: FONTS.ui, fontWeight: 600, fontSize: 13,
            }}>{USER.initials}</button>
          </div>
        </div>
      )}

      {/* Push notification overlay */}
      <PushPreview visible={showPush}/>

      {/* Scrollable body — stable; animation lives on inner div so html-to-image
          captures don't freeze at opacity:0 mid-fade-in. */}
      <div style={{ flex: 1, overflowY: 'auto', overflowX: 'hidden' }}>
        <div key={animKey} style={{
          animation: animKey > 0 ? 'mango-screen-in .35s cubic-bezier(.2,.7,.3,1) both' : 'none',
        }}>
          {renderScreen()}
        </div>
      </div>

      {/* Bottom tab bar — hidden on full-screen flows */}
      {tab && <TabBar active={tab} onChange={(id) => go(tabRoute(id))}/>}

      <PhoneNavBar darkPill={!theme.dark}/>
      <style>{`
        @keyframes mango-screen-in { from { opacity: 0; transform: translateY(6px); } to { opacity: 1; transform: translateY(0); } }
      `}</style>
    </div>
  );
}

Object.assign(window, { MangoApp });
