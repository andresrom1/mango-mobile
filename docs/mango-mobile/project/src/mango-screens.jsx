// mango-screens.jsx — v2 NOIR · Siniestro · Alerta meteo · Perfil · Detalle

// ════════════════════════════════════════════════════════════════
// SINIESTRO — call-in-progress + instructions
// ════════════════════════════════════════════════════════════════
function ScreenSiniestro({ onBack, onAyuda }) {
  const { c, type } = useTheme();
  const steps = [
    { n: '01', t: 'No muevas los vehículos',      s: 'En lo posible, dejá todo donde está.' },
    { n: '02', t: 'Sacá fotos de todo',            s: 'Daños, escena, frenadas, marcas en el pavimento.' },
    { n: '03', t: 'Pedí datos al tercero',         s: 'DNI, autorización para circular, datos del seguro, patente, teléfono.' },
    { n: '04', t: 'No firmes nada en el lugar',    s: 'Cualquier acuerdo lo resuelve Lucía.' },
    { n: '05', t: 'Tenés 72hs para la denuncia',   s: 'La hacés con ella. Sin apuro.' },
  ];
  return (
    <Screen onBack={onBack} title="Siniestro · 18:38">
      {/* HERO */}
      <div style={{ padding: '8px 22px 24px' }}>
        <Overline color={c.mango}>¿Qué debo hacer?</Overline>
        <div style={{
          marginTop: 16, fontFamily: FONTS.display, fontSize: 56,
          fontWeight: 400, color: c.paper, letterSpacing: -2, lineHeight: 0.92,
        }}>
          Respirá.<br/>
          <span style={{ fontStyle: 'italic', color: c.mango }}>Lucía ya sabe.</span>
        </div>
        <div style={{ marginTop: 16, fontSize: 13.5, color: c.paperDim, lineHeight: 1.5 }}>
          Le avisamos a tu Productor. Si necesitás, no dudes en contactarlo por teléfono o WhatsApp.
        </div>
      </div>

      {/* ESCALAR — 911 + Avisar contactos */}
      <div style={{ padding: '0 22px' }}>
        <HairlineHeader label="Primero · si es grave"/>
      </div>
      <EscalateRow
        icon={<Icons.sos size={20} color="#fff"/>}
        accent={c.bad}
        title="¿Alguien está herido?"
        sub="Llamar al 911 · ahora"
        cta="911"
        href="tel:911"
      />
      <EscalateRow
        icon={<Icons.pin size={20} color="#fff"/>}
        accent={c.mango}
        title="Avisá a tus contactos"
        sub="Compartir tu ubicación"
        cta="Avisar"
        onClick={onAyuda}
      />

      {/* PRIMEROS PASOS */}
      <div style={{ padding: '32px 22px 0' }}>
        <HairlineHeader label="Después · paso a paso" count={steps.length}/>
      </div>

      {/* Big steps — editorial list */}
      <div style={{ padding: '0 0 24px' }}>
        {steps.map((s) => (
          <div key={s.n} style={{
            padding: '18px 22px',
            borderTop: `1px solid ${c.hairline}`,
            display: 'flex', gap: 18, alignItems: 'flex-start',
          }}>
            <span style={{
              fontFamily: FONTS.mono, fontSize: 13, color: c.paperDim,
              letterSpacing: 2, flexShrink: 0, paddingTop: 4,
            }}>{s.n}</span>
            <div style={{ flex: 1 }}>
              <div style={{
                fontFamily: FONTS.display, fontSize: 24, fontWeight: 400,
                color: c.paper, letterSpacing: -0.5, lineHeight: 1.1,
              }}>{s.t}</div>
              <div style={{ marginTop: 6, fontSize: 13, color: c.paperDim, lineHeight: 1.5 }}>
                {s.s}
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* CTA */}
      <div style={{ padding: '8px 22px 24px', borderTop: `1px solid ${c.hairline}` }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', padding: '14px 0' }}>
          <Overline>Cuando puedas</Overline>
          <MonoLine size={10} dim>FASE 02</MonoLine>
        </div>
        <button style={{
          width: '100%', height: 56, borderRadius: 999,
          background: c.paper, color: c.ink, border: 'none', cursor: 'pointer',
          fontFamily: FONTS.ui, fontSize: 13, fontWeight: 700,
          letterSpacing: 2, textTransform: 'uppercase',
        }}>
          Documentar el siniestro →
        </button>
      </div>
    </Screen>
  );
}

// ─── EscalateRow — prominent action row inside Siniestro ──────
function EscalateRow({ icon, accent, title, sub, cta, onClick, href }) {
  const { c } = useTheme();
  const handle = (e) => { if (onClick) { onClick(); } };
  const Tag = href ? 'a' : 'div';
  return (
    <Tag href={href} onClick={handle} style={{
      padding: '18px 22px',
      borderTop: `1px solid ${c.hairline}`,
      display: 'flex', alignItems: 'center', gap: 16,
      cursor: 'pointer', textDecoration: 'none', color: 'inherit',
    }}>
      <div style={{
        width: 48, height: 48, borderRadius: '50%',
        background: accent, color: '#fff',
        display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0,
        boxShadow: `0 6px 18px ${accent}40`,
      }}>{icon}</div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{
          fontFamily: FONTS.display, fontSize: 22, fontWeight: 400,
          color: c.paper, letterSpacing: -0.4, lineHeight: 1.05,
        }}>{title}</div>
        <div style={{ marginTop: 4, fontSize: 12.5, color: c.paperDim, lineHeight: 1.4 }}>{sub}</div>
      </div>
      <span style={{
        height: 32, padding: '0 14px', borderRadius: 999,
        border: `1px solid ${accent}`, color: accent, background: 'transparent',
        display: 'inline-flex', alignItems: 'center',
        fontFamily: FONTS.ui, fontSize: 11, fontWeight: 700,
        letterSpacing: 1.4, textTransform: 'uppercase', flexShrink: 0,
      }}>{cta}</span>
    </Tag>
  );
}

// ════════════════════════════════════════════════════════════════
// ALERTA METEO — aviso activo
// ════════════════════════════════════════════════════════════════
function ScreenAlerta({ onBack }) {
  const { c, type } = useTheme();
  const a = ALERTA_ACTIVA;

  return (
    <Screen onBack={onBack} title="Alerta meteorológica">
      {/* HERO — countdown */}
      <div style={{ padding: '4px 22px 28px' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
          <span style={{
            width: 8, height: 8, borderRadius: '50%', background: c.mango,
            animation: 'mango-pulse 1.6s ease-out infinite',
          }}/>
          <Overline color={c.mango}>{a.severityLabel}</Overline>
        </div>
        <div style={{
          marginTop: 16, fontFamily: FONTS.display, fontSize: 52,
          fontWeight: 400, color: c.paper, letterSpacing: -1.5, lineHeight: 0.9,
        }}>
          Granizo<br/>
          <span style={{ fontStyle: 'italic' }}>aproximándose.</span>
        </div>

        {/* Big window countdown */}
        <div style={{ marginTop: 28 }}>
          <Overline>Dentro de los próximos</Overline>
          <div style={{ marginTop: 4 }}>
            <BigNumber value={a.windowMinutes} unit="min" size="huge" italicUnit accent/>
          </div>
        </div>
        <div style={{ height: 2, background: c.mango, width: 56, marginTop: 6 }}/>
      </div>

      {/* Polygon map */}
      <div style={{ padding: '0 22px' }}>
        <HairlineHeader label="Área del aviso"/>
      </div>
      <div style={{ padding: '14px 22px' }}>
        <div style={{
          height: 200, borderRadius: 4, position: 'relative',
          background: c.inkSofter, overflow: 'hidden',
          border: `1px solid ${c.hairline}`,
        }}>
          <svg viewBox="0 0 400 200" style={{ position: 'absolute', inset: 0, width: '100%', height: '100%' }}>
            <defs>
              <pattern id="grid-noir" width="20" height="20" patternUnits="userSpaceOnUse">
                <line x1="0" y1="0" x2="0" y2="20" stroke={c.hairline} strokeWidth="1"/>
                <line x1="0" y1="0" x2="20" y2="0" stroke={c.hairline} strokeWidth="1"/>
              </pattern>
            </defs>
            <rect width="100%" height="100%" fill="url(#grid-noir)"/>
            {/* polygon */}
            <path d="M50 60 L 140 35 L 240 50 L 340 70 L 320 145 L 220 160 L 100 145 L 40 100 Z"
              fill="rgba(255,107,0,0.18)" stroke={c.mango} strokeWidth="1.5" strokeDasharray="0"/>
            {/* user */}
            <circle cx="190" cy="100" r="20" fill={c.mango} opacity="0.18"/>
            <circle cx="190" cy="100" r="5" fill={c.mango}/>
            <circle cx="190" cy="100" r="5" fill="none" stroke={c.paper} strokeWidth="1.5"/>
            {/* label */}
            <text x="200" y="98" fill={c.paper} fontFamily="DM Mono, monospace" fontSize="9" letterSpacing="1">TÚ</text>
          </svg>
        </div>
        <div style={{ marginTop: 10, display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
          <MonoLine size={11} dim>{a.area}</MonoLine>
          <MonoLine size={11} color={c.mango}>● dentro del área</MonoLine>
        </div>
      </div>

      {/* Action */}
      <div style={{ padding: '24px 22px 8px' }}>
        <HairlineHeader label="Qué hacer ahora"/>
      </div>
      <div style={{ padding: '8px 22px 0' }}>
        <div style={{
          fontFamily: FONTS.display, fontStyle: 'italic', fontSize: 22,
          color: c.paper, letterSpacing: -0.4, lineHeight: 1.3,
        }}>
          {a.instruction}
        </div>
      </div>

      {/* Meta */}
      <div style={{ padding: '24px 22px 0' }}>
        <HairlineHeader label="Detalle"/>
      </div>
      <div style={{ padding: '14px 22px 24px', display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 18 }}>
        <FieldRow label="Emitido" value="17:48" mono/>
        <FieldRow label="Vence" value="22:30" mono/>
        <FieldRow label="Severidad" value="Severe" />
        <FieldRow label="Fuente" value="SMN · CAP" mono/>
      </div>

      {/* Attribution */}
      <div style={{ padding: '0 22px 28px' }}>
        <div style={{
          padding: 14, border: `1px solid ${c.hairline}`, borderRadius: 4,
          fontSize: 10.5, color: c.paperDim, lineHeight: 1.6,
          fontFamily: FONTS.mono, letterSpacing: 0.5,
        }}>
          Datos: Servicio Meteorológico Nacional · CC BY 4.0
        </div>
      </div>

      <style>{`@keyframes mango-pulse { 0%{transform:scale(1);opacity:1} 100%{transform:scale(3.5);opacity:0} }`}</style>
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// PERFIL
// ════════════════════════════════════════════════════════════════
function ScreenPerfil({ onBack, onTheme, onContactos, onCompartida, onDocs, onRec }) {
  const { c, dark } = useTheme();

  return (
    <Screen onBack={onBack} title="Cuenta">
      {/* Identity hero */}
      <div style={{ padding: '4px 22px 32px' }}>
        <Overline>Cliente</Overline>
        <div style={{
          marginTop: 8, fontFamily: FONTS.display, fontSize: 56,
          fontWeight: 400, color: c.paper, letterSpacing: -2, lineHeight: 0.9,
        }}>
          {USER.firstName}<br/>
          <span style={{ fontStyle: 'italic', color: c.paperDim }}>Iglesias.</span>
        </div>
        <div style={{ height: 2, background: c.mango, width: 56, marginTop: 12 }}/>
        <div style={{ marginTop: 16, display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 18 }}>
          <FieldRow label="Miembro desde" value={USER.miembroDesde}/>
          <FieldRow label="DNI" value={USER.dni} mono/>
          <FieldRow label="Teléfono" value={USER.phone.replace('+549', '+54 9 ')} mono/>
          <FieldRow label="Email" value={USER.email}/>
        </div>
      </div>

      {/* Licencia */}
      <div style={{ padding: '0 22px' }}>
        <HairlineHeader label="Tu licencia de conducir"/>
      </div>
      <div style={{ padding: '18px 22px 8px' }}>
        <div style={{ display: 'flex', alignItems: 'flex-end', gap: 18 }}>
          <BigNumber value={daysUntil(USER.licencia.vence)} unit="días" size="giant"/>
        </div>
        <div style={{ marginTop: 8, display: 'flex', gap: 20, flexWrap: 'wrap' }}>
          <FieldRow label="Clase" value={USER.licencia.clase}/>
          <FieldRow label="Vence" value={fmtDate(USER.licencia.vence)} mono/>
        </div>
      </div>

      {/* Menu */}
      <div style={{ padding: '24px 22px 0' }}>
        <HairlineHeader label="Cuenta"/>
      </div>
      <MenuRow label="Productor asesor" value={PAS.name}/>
      <MenuRow label="Documentos"               value="03 cargados · 01 falta" onClick={onDocs}/>
      <MenuRow label="Recordatorios"            value={`${RECORDATORIOS.length} activos`} onClick={onRec}/>
      <MenuRow label="Cuenta compartida"        value={`${COMPARTIDA.reduce((n,s)=>n+s.conductores.length,0)} conductores`} onClick={onCompartida}/>
      <MenuRow label="Contactos de emergencia" value={`${CONTACTOS.length} configurados`} onClick={onContactos}/>
      <MenuRow label="Notificaciones" value="Recordatorios · Alertas"/>
      <MenuRow label="Modo" value={dark ? 'Noir' : 'Claro'} onClick={onTheme}/>

      <div style={{ padding: '24px 22px 12px' }}>
        <HairlineHeader label="App"/>
      </div>
      <MenuRow label="Invitá a un amigo" value="Ganan los dos"/>
      <MenuRow label="Términos · privacidad" value="v1.0 · build 24"/>

      {/* Foot */}
      <div style={{ padding: '32px 22px 8px', textAlign: 'center' }}>
        <button style={{
          height: 44, padding: '0 22px', borderRadius: 999,
          background: 'transparent', color: c.bad,
          border: `1px solid ${c.hairline}`, cursor: 'pointer',
          fontFamily: FONTS.ui, fontSize: 11, fontWeight: 600,
          letterSpacing: 2, textTransform: 'uppercase',
        }}>Cerrar sesión</button>
      </div>
      <div style={{ padding: '12px 22px 0', textAlign: 'center' }}>
        <MonoLine size={10} dim>MANGO · M·24·05·26</MonoLine>
      </div>
    </Screen>
  );
}

function MenuRow({ label, value, onClick }) {
  const { c } = useTheme();
  return (
    <div onClick={onClick} style={{
      padding: '16px 22px',
      borderTop: `1px solid ${c.hairline}`,
      display: 'flex', alignItems: 'center', gap: 16,
      cursor: onClick ? 'pointer' : 'default',
    }}>
      <div style={{ flex: 1 }}>
        <div style={{ fontFamily: FONTS.ui, fontSize: 14, color: c.paper, fontWeight: 500 }}>{label}</div>
        <div style={{ marginTop: 2, fontFamily: FONTS.mono, fontSize: 11, color: c.paperDim, letterSpacing: 0.5 }}>{value}</div>
      </div>
      <Icons.chev size={14} color={c.paperDim}/>
    </div>
  );
}

// ════════════════════════════════════════════════════════════════
// DETALLE PÓLIZA
// ════════════════════════════════════════════════════════════════
function ScreenDetalle({ onBack, polizaId = 'p1', onSiniestro }) {
  const { c, type } = useTheme();
  const p = POLIZAS.find((x) => x.id === polizaId) || POLIZAS[0];
  const events = allEventsForPoliza(p);

  return (
    <Screen onBack={onBack} title={`Póliza ${spacedPatente(p.asset)}`}>
      {/* HERO patente */}
      <div style={{ padding: '6px 22px 24px' }}>
        <Overline>Vehículo asegurado</Overline>
        <div style={{
          marginTop: 8, fontFamily: FONTS.mono, fontWeight: 500,
          fontSize: 44, letterSpacing: 4, color: c.paper, lineHeight: 1, whiteSpace: 'nowrap',
        }}>
          {spacedPatente(p.asset)}
        </div>
        <div style={{ marginTop: 12, fontFamily: FONTS.display, fontSize: 24, color: c.paperDim, fontStyle: 'italic', letterSpacing: -0.3 }}>
          {p.brand} {p.model} <span style={{ color: c.mango }}>{p.year}</span>
        </div>
        <div style={{ marginTop: 4 }}>
          <MonoLine size={11} dim>{p.color} · {p.motor}</MonoLine>
        </div>
      </div>

      {/* Cobertura */}
      <div style={{ padding: '0 22px' }}>
        <HairlineHeader label="Cobertura"/>
      </div>
      <div style={{ padding: '14px 22px', display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 18 }}>
        <FieldRow label="Plan" value={p.coverage} large/>
        <FieldRow label="Compañía" value={p.company.replace(' Seguros', '')} large/>
        <div style={{ gridColumn: '1 / -1' }}>
          <FieldRow label="Detalle" value={p.coverageDetail}/>
        </div>
        <FieldRow label="Suma asegurada" value={`$ ${(p.sumAsegurada/1e6).toFixed(1)} M`} mono accent/>
        <FieldRow label="Cuota mensual" value={`$ ${p.cuota.toLocaleString('es-AR')}`} mono/>
        <FieldRow label="N° póliza" value={p.polizaNumber} mono/>
        <FieldRow label="Vigencia" value={`${fmtDate(p.inicio)} → ${fmtDate(p.vigencia)}`} mono/>
      </div>

      {/* Próximos eventos */}
      <div style={{ padding: '14px 22px 0' }}>
        <HairlineHeader label="Próximos eventos" count={events.length}/>
      </div>
      <div>
        {events.map((e) => {
          const days = daysUntil(e.date);
          return (
            <div key={e.kind} style={{
              padding: '16px 22px', borderTop: `1px solid ${c.hairline}`,
              display: 'flex', alignItems: 'center', gap: 18,
            }}>
              <div style={{ minWidth: 72, display: 'flex', alignItems: 'baseline', gap: 4 }}>
                <span style={{
                  fontFamily: FONTS.display, fontSize: 42, lineHeight: 0.9,
                  color: days <= 21 ? c.mango : c.paper, letterSpacing: -1.5, fontWeight: 400,
                }}>{days}</span>
                <span style={{
                  fontFamily: FONTS.display, fontStyle: 'italic', fontSize: 16,
                  color: c.paperDim,
                }}>{days === 1 ? 'día' : 'días'}</span>
              </div>
              <div style={{ flex: 1 }}>
                <Overline>{e.label}</Overline>
                <div style={{ marginTop: 2, fontFamily: FONTS.ui, fontSize: 14, color: c.paper, fontWeight: 500 }}>
                  {fmtDate(e.date)}
                </div>
              </div>
              <Icons.chev size={16} color={c.paperDim}/>
            </div>
          );
        })}
      </div>

      {/* Actions */}
      <div style={{ padding: '24px 22px 8px' }}>
        <HairlineHeader label="Acciones"/>
      </div>
      <div style={{ padding: '14px 22px 24px', display: 'flex', flexDirection: 'column', gap: 8 }}>
        <OutlinePill size="lg" onClick={onSiniestro} style={{ background: c.mango, color: '#fff', border: 'none', width: '100%' }}>
          <Icons.alert size={14} color="#fff"/>
          Tuve un siniestro
        </OutlinePill>
        <OutlinePill size="lg" style={{ width: '100%' }}>
          Ver documentos
        </OutlinePill>
      </div>
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// Screen frame helper
// ════════════════════════════════════════════════════════════════
function Screen({ children, onBack, title, action }) {
  const { c } = useTheme();
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minHeight: '100%', background: c.ink, color: c.paper }}>
      <ScreenTop onBack={onBack} title={title} action={action}/>
      <div style={{ flex: 1 }}>{children}</div>
    </div>
  );
}

Object.assign(window, {
  ScreenSiniestro, ScreenAlerta, ScreenPerfil, ScreenDetalle, Screen, MenuRow,
});
