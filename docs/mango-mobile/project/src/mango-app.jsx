// mango-app.jsx — v2 NOIR app shell
// Sticky emergency bar at top so siniestro/SOS are ALWAYS reachable without scrolling.

function MangoApp({ initialRoute = 'home' }) {
  const [route, setRoute] = React.useState(initialRoute);
  const [polizaId, setPolizaId] = React.useState('p1');
  const [history, setHistory] = React.useState([initialRoute]);
  const [animKey, setAnimKey] = React.useState(0);
  const { c } = useTheme();

  React.useEffect(() => {
    setRoute(initialRoute);
    setHistory([initialRoute]);
    setAnimKey((k) => k + 1);
  }, [initialRoute]);

  const go = React.useCallback((next, polId) => {
    if (polId) setPolizaId(polId);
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

  // Top-level chrome visible only on Home
  const onHome = route === 'home';

  const renderScreen = () => {
    switch (route) {
      case 'home':      return <HomeNoir
                                onOpenPoliza={(id) => go('detalle', id)}
                                onOpenPAS={() => go('perfil')}
                                onOpenDocs={() => go('docs')}
                                onOpenRec={() => go('recordatorios')}
                                onOpenCompartida={() => go('compartida')}
                                onOpenContactos={() => go('contactos')}/>;
      case 'detalle':   return <ScreenDetalle onBack={back} polizaId={polizaId} onSiniestro={() => go('siniestro')}/>;
      case 'siniestro': return <ScreenSiniestro onBack={back} onAyuda={() => go('ayuda')}/>;
      case 'alerta':    return <ScreenAlerta onBack={back}/>;
      case 'perfil':    return <ScreenPerfil onBack={back} onTheme={() => {}}
                                onContactos={() => go('contactos')}
                                onCompartida={() => go('compartida')}
                                onDocs={() => go('docs')}
                                onRec={() => go('recordatorios')}/>;
      case 'docs':      return <ScreenDocs onBack={back}/>;
      case 'recordatorios': return <ScreenRecordatorios onBack={back} onNew={() => go('recNew')}/>;
      case 'recNew':    return <ScreenRecordatorioNew onBack={back} onSave={back}/>;
      case 'contactos': return <ScreenContactos onBack={back}/>;
      case 'compartida':return <ScreenCompartida onBack={back}/>;
      case 'ayuda':     return <ScreenAyuda onBack={back} onTracking={() => go('tracking')}/>;
      case 'tracking':  return <ScreenTracking onBack={back} onStop={back}/>;
      default:          return <HomeNoir onOpenPoliza={(id) => go('detalle', id)}/>;
    }
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', height: '100%', background: c.ink, color: c.paper, overflow: 'hidden' }}>
      <PhoneStatusBar/>

      {/* Brand bar — only on home */}
      {onHome && <BrandBar onProfile={() => go('perfil')} onNotif={() => go('alerta')}/>}

      {/* EMERGENCY BAR — sticky, always above the fold on home */}
      {onHome && <EmergencyBar onSiniestro={() => go('siniestro')} onAyuda={() => go('ayuda')}/>}

      {/* Scrollable body — stable; animation on inner div */}
      <div style={{ flex: 1, overflowY: 'auto', overflowX: 'hidden' }}>
        <div key={animKey} style={{
          animation: animKey > 0 ? 'mango-screen-in .32s cubic-bezier(.2,.7,.3,1) both' : 'none',
          minHeight: '100%',
        }}>
          {renderScreen()}
        </div>
      </div>

      <PhoneNavBar/>

      <style>{`
        @keyframes mango-screen-in { from { opacity: 0; transform: translateY(8px); } to { opacity: 1; transform: translateY(0); } }
      `}</style>
    </div>
  );
}

Object.assign(window, { MangoApp });
