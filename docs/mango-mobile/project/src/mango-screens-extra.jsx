// mango-screens-extra.jsx — v2 NOIR · Docs, Recordatorios, Ayuda menu+Tracking, Contactos, Compartida

// ════════════════════════════════════════════════════════════════
// DOCUMENTACIÓN DIGITAL
// ════════════════════════════════════════════════════════════════
function ScreenDocs({ onBack }) {
  const { c } = useTheme();
  const slots = [
    { n: '01', title: 'Póliza',                  sub: 'AE 428 LM · Toyota',  filled: true,  date: '15.12.2025', size: '1.2 MB' },
    { n: '02', title: 'Tarjeta de circulación',  sub: 'Art. 68 · Ley 24.449',    filled: true,  date: '10.10.2024', size: '420 KB' },
    { n: '03', title: 'Autorización para circular',  sub: 'Cédula verde o azul · AE 428 LM',  filled: true,  date: '08.03.2024', size: '380 KB' },
    { n: '04', title: 'Licencia de conducir',    sub: 'Clase B1 · vence 14.02.2027', filled: false },
  ];
  const filledCount = slots.filter((s) => s.filled).length;
  return (
    <Screen onBack={onBack} title="Documentación">
      {/* HERO */}
      <div style={{ padding: '8px 22px 24px' }}>
        <Overline>Sin nube · offline</Overline>
        <div style={{
          marginTop: 12, fontFamily: FONTS.display, fontSize: 52,
          fontWeight: 400, color: c.paper, letterSpacing: -1.8, lineHeight: 0.9,
        }}>
          Tus papeles.<br/>
          <span style={{ fontStyle: 'italic', color: c.paperDim }}>Siempre con vos.</span>
        </div>
      </div>

      <div style={{ padding: '0 22px' }}>
        <HairlineHeader label="Documentos" count={`${filledCount}/${slots.length}`}/>
      </div>

      {/* Slots — editorial rows */}
      <div>
        {slots.map((s) => (
          <div key={s.n} style={{
            padding: '20px 22px',
            borderTop: `1px solid ${c.hairline}`,
            display: 'flex', gap: 18, alignItems: 'flex-start',
            cursor: 'pointer',
          }}>
            <span style={{
              fontFamily: FONTS.mono, fontSize: 13, color: c.paperDim,
              letterSpacing: 2, flexShrink: 0, paddingTop: 8,
            }}>{s.n}</span>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{
                fontFamily: FONTS.display, fontSize: 22, fontWeight: 400,
                color: c.paper, letterSpacing: -0.4, lineHeight: 1.1,
              }}>{s.title}</div>
              <div style={{ marginTop: 6 }}>
                <MonoLine size={11} dim>{s.sub}</MonoLine>
              </div>
              <div style={{ marginTop: 10, display: 'flex', alignItems: 'center', gap: 8 }}>
                {s.filled ? (
                  <>
                    <span style={{
                      width: 6, height: 6, borderRadius: '50%', background: c.ok,
                    }}/>
                    <MonoLine size={10.5} dim>{s.date} · {s.size}</MonoLine>
                  </>
                ) : (
                  <>
                    <span style={{
                      width: 6, height: 6, borderRadius: '50%', background: c.mango,
                    }}/>
                    <span style={{
                      fontFamily: FONTS.ui, fontSize: 10.5, fontWeight: 600,
                      color: c.mango, letterSpacing: 1.6, textTransform: 'uppercase',
                    }}>Falta cargar</span>
                  </>
                )}
              </div>
            </div>
            <div style={{ paddingTop: 6 }}>
              {s.filled ? <Icons.chev size={16} color={c.paperDim}/> : <Icons.plus size={20} color={c.mango}/>}
            </div>
          </div>
        ))}
      </div>

      {/* Note */}
      <div style={{ padding: '24px 22px 0' }}>
        <HairlineHeader label="Cómo funciona"/>
      </div>
      <div style={{ padding: '16px 22px 28px' }}>
        <div style={{
          fontFamily: FONTS.display, fontStyle: 'italic', fontSize: 18,
          color: c.paperDim, letterSpacing: -0.3, lineHeight: 1.4,
        }}>
          Los documentos se almacenan en este dispositivo.<br/>
          Están disponibles sin conexión.
        </div>
      </div>
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// RECORDATORIOS — lista
// ════════════════════════════════════════════════════════════════
function ScreenRecordatorios({ onBack, onNew }) {
  const { c } = useTheme();
  const sorted = [...RECORDATORIOS].sort((a, b) => new Date(a.date) - new Date(b.date));
  const cli = sorted.filter((r) => r.cat === 'cliente');
  const veh = sorted.filter((r) => r.cat === 'veh');

  return (
    <Screen onBack={onBack} title="Recordatorios" action={
      <CircleIcon size={36} icon={<Icons.plus size={18}/>} onClick={onNew}/>
    }>
      {/* HERO */}
      <div style={{ padding: '8px 22px 24px' }}>
        <Overline>Sin trámites · sin nube</Overline>
        <div style={{
          marginTop: 12, fontFamily: FONTS.display, fontSize: 52,
          fontWeight: 400, color: c.paper, letterSpacing: -1.8, lineHeight: 0.9,
        }}>
          Vos cargás.<br/>
          <span style={{ fontStyle: 'italic', color: c.mango }}>Mango avisa.</span>
        </div>
      </div>

      {/* Cliente */}
      <div style={{ padding: '0 22px' }}>
        <HairlineHeader label="Para vos" count={cli.length}/>
      </div>
      {cli.map((r) => <RecordatorioRow key={r.id} r={r}/>)}

      {/* Vehículo */}
      <div style={{ padding: '24px 22px 0' }}>
        <HairlineHeader label="Por vehículo" count={veh.length}/>
      </div>
      {veh.map((r) => <RecordatorioRow key={r.id} r={r}/>)}

      <div style={{ padding: '32px 22px 12px', textAlign: 'center' }}>
        <button onClick={onNew} style={{
          height: 48, padding: '0 26px', borderRadius: 999,
          background: c.paper, color: c.ink, border: 'none', cursor: 'pointer',
          fontFamily: FONTS.ui, fontSize: 12, fontWeight: 700,
          letterSpacing: 2, textTransform: 'uppercase',
        }}>+ Nuevo recordatorio</button>
      </div>
    </Screen>
  );
}

function RecordatorioRow({ r }) {
  const { c } = useTheme();
  const days = daysUntil(r.date);
  const urgent = days <= 15;
  return (
    <div style={{
      padding: '18px 22px',
      borderTop: `1px solid ${c.hairline}`,
      display: 'flex', alignItems: 'center', gap: 18,
    }}>
      <div style={{ minWidth: 64 }}>
        <div style={{
          fontFamily: FONTS.display, fontSize: 44, lineHeight: 0.9, fontWeight: 400,
          color: urgent ? c.mango : c.paper, letterSpacing: -1.5,
        }}>{Math.abs(days)}</div>
        <MonoLine size={10} dim>{days < 0 ? 'venció' : 'días'}</MonoLine>
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontFamily: FONTS.ui, fontSize: 14, fontWeight: 600, color: c.paper, display: 'flex', alignItems: 'center', gap: 8 }}>
          {r.title}
          {r.auto && (
            <span style={{
              fontFamily: FONTS.mono, fontSize: 9, fontWeight: 600,
              color: c.ok, letterSpacing: 1.4, textTransform: 'uppercase',
              padding: '2px 6px', border: `1px solid ${c.ok}`, borderRadius: 3,
            }}>AUTO</span>
          )}
        </div>
        <div style={{ marginTop: 4 }}>
          <MonoLine size={11} dim>{fmtDate(r.date)} · avisar {r.notify}d antes</MonoLine>
        </div>
      </div>
      <ToggleSwitch on={r.on}/>
    </div>
  );
}

function ToggleSwitch({ on }) {
  const { c } = useTheme();
  return (
    <div style={{
      width: 38, height: 22, borderRadius: 14,
      background: on ? c.mango : 'transparent',
      border: on ? 'none' : `1px solid ${c.hairlineStrong}`,
      position: 'relative', flexShrink: 0,
      transition: 'background .2s, border-color .2s',
    }}>
      <div style={{
        position: 'absolute', top: 3, left: on ? 18 : 3,
        width: 16, height: 16, borderRadius: '50%',
        background: on ? '#fff' : c.paper,
        transition: 'left .2s',
      }}/>
    </div>
  );
}

// ════════════════════════════════════════════════════════════════
// RECORDATORIO — alta
// ════════════════════════════════════════════════════════════════
function ScreenRecordatorioNew({ onBack, onSave }) {
  const { c } = useTheme();
  return (
    <Screen onBack={onBack} title="Nuevo recordatorio">
      <div style={{ padding: '8px 22px 24px' }}>
        <Overline>Paso 02 · 03</Overline>
        <div style={{
          marginTop: 12, fontFamily: FONTS.display, fontSize: 44,
          fontWeight: 400, color: c.paper, letterSpacing: -1.5, lineHeight: 0.95,
        }}>
          ¿Qué te tengo<br/>
          <span style={{ fontStyle: 'italic' }}>que recordar?</span>
        </div>
      </div>

      {/* Categoría */}
      <div style={{ padding: '0 22px' }}><HairlineHeader label="Categoría"/></div>
      <div style={{ padding: '14px 22px 0', display: 'flex', gap: 8 }}>
        <OutlinePill size="lg" style={{ flex: 1 }}>Persona</OutlinePill>
        <OutlinePill size="lg" filled style={{ flex: 1 }}>Vehículo</OutlinePill>
      </div>

      {/* Tipo */}
      <div style={{ padding: '24px 22px 0' }}><HairlineHeader label="Tipo"/></div>
      <div style={{ padding: '14px 22px 0', display: 'flex', gap: 8, flexWrap: 'wrap' }}>
        <OutlinePill filled>VTV / RTO</OutlinePill>
        <OutlinePill>Autorización para circular</OutlinePill>
        <OutlinePill>Patente</OutlinePill>
        <OutlinePill>Otro</OutlinePill>
      </div>

      {/* Vehículo */}
      <div style={{ padding: '24px 22px 0' }}><HairlineHeader label="Vehículo"/></div>
      <div style={{ padding: '16px 22px 0' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
          <Icons.car size={20} color={c.mango}/>
          <div style={{ flex: 1 }}>
            <div style={{ fontFamily: FONTS.mono, fontSize: 16, fontWeight: 500, color: c.paper, letterSpacing: 2 }}>
              AE 428 LM
            </div>
            <MonoLine size={10.5} dim>Toyota Corolla 2021</MonoLine>
          </div>
          <Icons.chevDn size={16} color={c.paperDim}/>
        </div>
      </div>

      {/* Fecha */}
      <div style={{ padding: '24px 22px 0' }}><HairlineHeader label="Fecha"/></div>
      <div style={{ padding: '18px 22px 0', display: 'flex', alignItems: 'flex-end', gap: 14 }}>
        <BigNumber value="12" unit="JUN" italicUnit size="huge"/>
        <div style={{ paddingBottom: 14 }}>
          <MonoLine size={11} dim>viernes</MonoLine>
          <div style={{ marginTop: 2 }}>
            <MonoLine size={11}>2026</MonoLine>
          </div>
        </div>
      </div>
      <div style={{ height: 2, background: c.mango, width: 56, margin: '6px 22px 0' }}/>

      {/* Avisar antes */}
      <div style={{ padding: '24px 22px 0' }}><HairlineHeader label="Avisame"/></div>
      <div style={{ padding: '14px 22px 0', display: 'flex', gap: 8 }}>
        {['30d', '15d', '7d', 'el día'].map((opt, i) => (
          <OutlinePill key={opt} filled={i === 1} size="md" style={{ flex: 1, padding: 0, justifyContent: 'center' }}>
            {opt}
          </OutlinePill>
        ))}
      </div>

      <div style={{ padding: '34px 22px 8px' }}>
        <button onClick={onSave} style={{
          width: '100%', height: 56, borderRadius: 999,
          background: c.paper, color: c.ink, border: 'none', cursor: 'pointer',
          fontFamily: FONTS.ui, fontSize: 13, fontWeight: 700,
          letterSpacing: 2, textTransform: 'uppercase',
        }}>Guardar recordatorio</button>
      </div>
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// NECESITO AYUDA — menu
// ════════════════════════════════════════════════════════════════
function ScreenAyuda({ onBack, onTracking }) {
  const { c } = useTheme();
  const opts = [
    { n: '01', t: 'Estoy bien.\npero algo pasó', s: 'Les mandamos tu ubicación. Sin tracking.', accent: false, italic: 'algo pasó' },
    { n: '02', t: 'Necesito\nque vengan', s: 'Tracking en tiempo real por 4 horas.', accent: true, italic: 'que vengan', onClick: onTracking },
    { n: '03', t: 'Llamar al\n911', s: 'Y avisamos a tus contactos en paralelo.', accent: false, italic: '911', danger: true },
  ];
  return (
    <Screen onBack={onBack} title="SOS">
      <div style={{ padding: '8px 22px 18px' }}>
        <Overline color={c.mango}>● 03 contactos listos</Overline>
        <div style={{
          marginTop: 12, fontFamily: FONTS.display, fontSize: 50,
          fontWeight: 400, color: c.paper, letterSpacing: -1.8, lineHeight: 0.9,
        }}>
          Decinos qué pasa.<br/>
          <span style={{ fontStyle: 'italic', color: c.mango }}>Avisamos a tu gente.</span>
        </div>
        <div style={{ marginTop: 14 }}>
          <MonoLine size={11} dim>Carolina · Mamá · Diego</MonoLine>
        </div>
      </div>

      {opts.map((o) => (
        <div key={o.n} onClick={o.onClick} style={{
          padding: '24px 22px',
          borderTop: `1px solid ${c.hairline}`,
          display: 'flex', gap: 16, alignItems: 'flex-start',
          cursor: o.onClick ? 'pointer' : 'default',
        }}>
          <span style={{
            fontFamily: FONTS.mono, fontSize: 13, color: c.paperDim,
            letterSpacing: 2, paddingTop: 8, flexShrink: 0,
          }}>{o.n}</span>
          <div style={{ flex: 1 }}>
            <div style={{
              fontFamily: FONTS.display, fontSize: 30, fontWeight: 400,
              color: c.paper, letterSpacing: -0.6, lineHeight: 1.05,
              whiteSpace: 'pre-line',
            }}>
              {o.t.split(o.italic)[0]}<span style={{ fontStyle: 'italic', color: o.accent ? c.mango : c.paper }}>{o.italic}</span>
            </div>
            <div style={{ marginTop: 10, fontSize: 13, color: c.paperDim, lineHeight: 1.5 }}>
              {o.s}
            </div>
            {o.danger && (
              <div style={{ marginTop: 14, display: 'flex', alignItems: 'center', gap: 8 }}>
                <span style={{ width: 16, height: 16, border: `1px solid ${c.hairlineStrong}`, borderRadius: 3 }}/>
                <span style={{ fontSize: 11.5, color: c.paperDim }}>No avisar a mis contactos</span>
              </div>
            )}
          </div>
          <Icons.chev size={18} color={c.paperDim} style={{ marginTop: 12 }}/>
        </div>
      ))}
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// TRACKING ACTIVO (estado 2)
// ════════════════════════════════════════════════════════════════
function ScreenTracking({ onBack, onStop }) {
  const { c } = useTheme();
  return (
    <Screen onBack={onBack} title="SOS · activo">
      <div style={{ padding: '8px 22px 20px' }}>
        <Overline color={c.mango}>Compartiendo en tiempo real</Overline>
        <div style={{
          marginTop: 14, fontFamily: FONTS.display, fontSize: 38,
          fontWeight: 400, color: c.paper, letterSpacing: -1, lineHeight: 0.95,
        }}>
          Carolina, Mamá y Diego<br/>
          <span style={{ fontStyle: 'italic', color: c.paperDim }}>te ven en vivo.</span>
        </div>
      </div>

      {/* Countdown + last ping */}
      <div style={{ padding: '0 22px 18px', display: 'flex', alignItems: 'flex-end', gap: 22, justifyContent: 'space-between' }}>
        <div>
          <Overline>Vence en</Overline>
          <div style={{ marginTop: 4, display: 'flex', alignItems: 'baseline', gap: 6 }}>
            <span style={{ fontFamily: FONTS.display, fontSize: 64, fontWeight: 400, color: c.paper, letterSpacing: -2.5, lineHeight: 0.9 }}>3</span>
            <MonoLine size={14} dim>h</MonoLine>
            <span style={{ fontFamily: FONTS.display, fontSize: 64, fontWeight: 400, color: c.paper, letterSpacing: -2.5, lineHeight: 0.9 }}>41</span>
            <MonoLine size={14} dim>m</MonoLine>
          </div>
        </div>
        <div style={{ textAlign: 'right', paddingBottom: 10 }}>
          <Overline>Última señal</Overline>
          <div style={{ marginTop: 4 }}>
            <MonoLine size={14} color={c.mango}>hace 18s</MonoLine>
          </div>
        </div>
      </div>

      {/* Map removed — not in v1 spec scope */}

      {/* Recipients */}
      <div style={{ padding: '24px 22px 16px' }}>
        <div style={{ borderTop: `1px solid ${c.hairline}`, paddingTop: 14 }}>
          <div style={{
            fontFamily: FONTS.display, fontStyle: 'italic', fontSize: 17,
            color: c.paperDim, letterSpacing: -0.2,
          }}>
            Ya tienen tu ubicación en tiempo real
          </div>
        </div>
      </div>
      <div>
        {CONTACTOS.map((co) => (
          <div key={co.id} style={{
            padding: '14px 22px',
            borderTop: `1px solid ${c.hairline}`,
            display: 'flex', alignItems: 'center', gap: 14,
          }}>
            <div style={{
              width: 36, height: 36, borderRadius: '50%',
              border: `1px solid ${c.hairlineStrong}`,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontFamily: FONTS.display, fontSize: 13, fontWeight: 400, color: c.paper,
              flexShrink: 0,
            }}>{co.initials}</div>
            <div style={{ flex: 1, minWidth: 0 }}>
              <div style={{ fontFamily: FONTS.ui, fontSize: 13.5, fontWeight: 600, color: c.paper }}>{co.name}</div>
              <MonoLine size={10.5} dim>{co.phone}</MonoLine>
            </div>
          </div>
        ))}
      </div>

      <div style={{ padding: '28px 22px 16px' }}>
        <button onClick={onStop} style={{
          width: '100%', height: 52, borderRadius: 999,
          background: c.bad, color: '#fff',
          border: 'none', cursor: 'pointer',
          fontFamily: FONTS.ui, fontSize: 12.5, fontWeight: 700,
          letterSpacing: 1.4, textTransform: 'uppercase',
          display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 10,
          boxShadow: `0 8px 24px ${c.bad}38`,
        }}>
          <Icons.close size={16} color="#fff"/>
          Dejar de compartir
        </button>
      </div>

      <style>{`@keyframes mango-pulse { 0%{transform:scale(1);opacity:1} 100%{transform:scale(3.5);opacity:0} }`}</style>
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// CONTACTOS DE EMERGENCIA
// ════════════════════════════════════════════════════════════════
function ScreenContactos({ onBack }) {
  const { c } = useTheme();
  return (
    <Screen onBack={onBack} title="Contactos">
      <div style={{ padding: '8px 22px 24px' }}>
        <Overline>Tus 03 personas</Overline>
        <div style={{
          marginTop: 12, fontFamily: FONTS.display, fontSize: 52,
          fontWeight: 400, color: c.paper, letterSpacing: -1.8, lineHeight: 0.9,
        }}>
          A quién avisamos<br/>
          <span style={{ fontStyle: 'italic', color: c.paperDim }}>si algo pasa.</span>
        </div>
        <div style={{ marginTop: 16, fontSize: 13, color: c.paperDim, lineHeight: 1.5 }}>
          Cuando tocás SOS, les llega un WhatsApp al instante con tu ubicación.
        </div>
      </div>

      <div style={{ padding: '0 22px' }}>
        <HairlineHeader label="Personas" count={CONTACTOS.length}/>
      </div>

      {CONTACTOS.map((co, i) => (
        <div key={co.id} style={{
          padding: '20px 22px',
          borderTop: `1px solid ${c.hairline}`,
          display: 'flex', alignItems: 'center', gap: 16,
        }}>
          <span style={{
            fontFamily: FONTS.mono, fontSize: 13, color: c.paperDim,
            letterSpacing: 2, flexShrink: 0,
          }}>{String(i + 1).padStart(2, '0')}</span>
          <div style={{
            width: 50, height: 50, borderRadius: '50%',
            border: `1px solid ${c.hairlineStrong}`,
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            fontFamily: FONTS.display, fontSize: 18, color: c.paper, flexShrink: 0,
          }}>{co.initials}</div>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ fontFamily: FONTS.ui, fontSize: 15, fontWeight: 600, color: c.paper }}>{co.name}</div>
            <div style={{ marginTop: 3 }}>
              <MonoLine size={11} dim>{co.phone}</MonoLine>
            </div>
          </div>
          <Icons.more size={18} color={c.paperDim}/>
        </div>
      ))}

      {/* Add slot */}
      {CONTACTOS.length < 3 && (
        <div style={{
          padding: '20px 22px',
          borderTop: `1px dashed ${c.hairlineStrong}`,
          display: 'flex', alignItems: 'center', gap: 16,
          color: c.paperDim,
        }}>
          <span style={{ fontFamily: FONTS.mono, fontSize: 13, letterSpacing: 2 }}>—</span>
          <div style={{
            width: 50, height: 50, borderRadius: '50%',
            border: `1px dashed ${c.hairlineStrong}`,
            display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0,
          }}>
            <Icons.plus size={20} color={c.mango}/>
          </div>
          <div style={{ flex: 1 }}>
            <div style={{ fontFamily: FONTS.ui, fontSize: 14, fontWeight: 600, color: c.paper }}>Agregar contacto</div>
            <MonoLine size={11} dim>Hasta 3 personas</MonoLine>
          </div>
        </div>
      )}

      <div style={{ height: 24 }}/>
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// CUENTA COMPARTIDA
// ════════════════════════════════════════════════════════════════
function ScreenCompartida({ onBack }) {
  const { c } = useTheme();
  return (
    <Screen onBack={onBack} title="Cuenta compartida">
      <div style={{ padding: '8px 22px 24px' }}>
        <Overline>Por vehículo</Overline>
        <div style={{
          marginTop: 12, fontFamily: FONTS.display, fontSize: 50,
          fontWeight: 400, color: c.paper, letterSpacing: -1.8, lineHeight: 0.9,
        }}>
          Si compartís,<br/>
          <span style={{ fontStyle: 'italic' }}>lo hacés en serio.</span>
        </div>
        <div style={{ marginTop: 14, fontSize: 13, color: c.paperDim, lineHeight: 1.5 }}>
          El otro conductor opera la app sobre el vehículo — siniestro, alertas, documentos.
        </div>
      </div>

      {COMPARTIDA.map((s, vIdx) => {
        const p = POLIZAS.find((x) => x.id === s.polizaId);
        if (!p) return null;
        return (
          <div key={s.polizaId} style={{
            margin: '0 18px 18px',
            borderTop: `2px solid ${c.paper}`,
          }}>
            {/* Vehicle header — bold visual identity */}
            <div style={{ padding: '18px 4px 8px' }}>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: 12 }}>
                <span style={{ fontFamily: FONTS.mono, fontSize: 14, color: c.paperDim, letterSpacing: 2 }}>
                  {String(vIdx + 1).padStart(2, '0')}
                </span>
                <span style={{ flex: 1, fontFamily: FONTS.ui, fontSize: 11, color: c.paperDim, letterSpacing: 2, textTransform: 'uppercase' }}>
                  Vehículo
                </span>
                <span style={{ fontFamily: FONTS.mono, fontSize: 10.5, color: c.paperDim, letterSpacing: 1.4 }}>
                  {s.conductores.length}/2
                </span>
              </div>
              <div style={{
                marginTop: 6, fontFamily: FONTS.mono, fontWeight: 500,
                fontSize: 28, letterSpacing: 4, color: c.paper, lineHeight: 1,
              }}>
                {spacedPatente(p.asset)}
              </div>
              <div style={{ marginTop: 6, fontFamily: FONTS.display, fontStyle: 'italic', fontSize: 17, color: c.paperDim, letterSpacing: -0.3 }}>
                {p.brand} {p.model} {p.year}
              </div>
            </div>

            {/* Conductores */}
            {s.conductores.length > 0 && (
              <div style={{ borderTop: `1px solid ${c.hairline}` }}>
                {s.conductores.map((co) => (
                  <div key={co.name} style={{
                    padding: '14px 4px',
                    display: 'flex', alignItems: 'center', gap: 16,
                  }}>
                    <div style={{
                      width: 44, height: 44, borderRadius: '50%',
                      border: `1px solid ${c.hairlineStrong}`,
                      display: 'flex', alignItems: 'center', justifyContent: 'center',
                      fontFamily: FONTS.display, fontSize: 16, color: c.paper, flexShrink: 0,
                    }}>{co.initials}</div>
                    <div style={{ flex: 1, minWidth: 0 }}>
                      <div style={{ fontFamily: FONTS.ui, fontSize: 15, fontWeight: 600, color: c.paper }}>{co.name}</div>
                      <div style={{ marginTop: 3 }}>
                        <MonoLine size={11} dim>desde {fmtDate(co.since)}</MonoLine>
                      </div>
                    </div>
                    <Icons.more size={18} color={c.paperDim}/>
                  </div>
                ))}
              </div>
            )}

            {/* Invite slot */}
            {s.conductores.length < 2 && (
              <div style={{
                padding: '14px 4px 18px',
                borderTop: s.conductores.length ? `1px dashed ${c.hairline}` : `1px solid ${c.hairline}`,
              }}>
                <OutlinePill size="md">
                  <Icons.plus size={14}/>
                  Invitar conductor habitual
                </OutlinePill>
              </div>
            )}
          </div>
        );
      })}

      <div style={{ height: 12 }}/>
    </Screen>
  );
}

Object.assign(window, {
  ScreenDocs, ScreenRecordatorios, ScreenRecordatorioNew,
  ScreenAyuda, ScreenTracking, ScreenContactos, ScreenCompartida,
  RecordatorioRow, ToggleSwitch,
});
