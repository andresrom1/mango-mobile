// mango-screens-2.jsx — Ayuda (4 estados + tracking), Contactos, Alertas, Cuenta compartida, Perfil

// ════════════════════════════════════════════════════════════════
// Configurar contactos de emergencia
// ════════════════════════════════════════════════════════════════
function ScreenContactos({ onBack }) {
  const { c, d } = useTheme();
  return (
    <Screen onBack={onBack} title="Contactos de emergencia">
      <div style={{ padding: '4px 18px 24px' }}>
        <SectionHead overline="Tus 3 personas" title="A quién avisamos si algo pasa."/>
        <p style={{ fontSize: 13, color: c.textMid, marginTop: -8, marginBottom: 22, lineHeight: 1.5 }}>
          Cuando tocás <b>Necesito ayuda</b>, les llega un WhatsApp al instante. Hasta 3.
        </p>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          {CONTACTOS.map((co, i) => (
            <Card key={co.id} padding={14}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
                <div style={{ position: 'relative' }}>
                  <Avatar initials={co.name.slice(0, 1) + (co.name.split(' ')[1]?.[0] || '')} color={co.avatar} size={48}/>
                  <div style={{ position: 'absolute', bottom: -3, right: -3, width: 20, height: 20, borderRadius: '50%', background: c.surface, border: `2px solid ${c.surface}`, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <span style={{ fontSize: 9, fontWeight: 700, color: c.textMid, fontFamily: FONTS.mono }}>{i + 1}</span>
                  </div>
                </div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontFamily: FONTS.ui, fontSize: 15.5, fontWeight: 600, color: c.text }}>{co.name}</div>
                  <div style={{ fontSize: 12.5, color: c.textDim, marginTop: 2 }}>
                    {co.rel} · {co.phone}
                  </div>
                </div>
                <button style={iconBtn(c.textMid, c.surfaceAlt)}><Icons.edit size={16}/></button>
                <button style={iconBtn(c.bad, c.surfaceAlt)}><Icons.trash size={16}/></button>
              </div>
            </Card>
          ))}

          {/* Empty slot */}
          {CONTACTOS.length < 3 && (
            <div style={{
              borderRadius: d.cardR, padding: 18,
              border: `2px dashed ${c.divider}`,
              display: 'flex', alignItems: 'center', gap: 14, cursor: 'pointer',
              color: c.textDim,
            }}>
              <div style={{ width: 48, height: 48, borderRadius: '50%', background: c.surfaceAlt, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <Icons.plus size={22} color={c.mango}/>
              </div>
              <div>
                <div style={{ fontSize: 14, fontWeight: 600, color: c.text }}>Agregar contacto</div>
                <div style={{ fontSize: 12, marginTop: 2 }}>Te quedan 1 disponibles</div>
              </div>
            </div>
          )}
        </div>

        <div style={{ marginTop: 24, padding: 16, borderRadius: 18, background: c.surfaceAlt, display: 'flex', gap: 12 }}>
          <Icons.shield size={20} color={c.mango}/>
          <div style={{ fontSize: 12.5, color: c.textMid, lineHeight: 1.5 }}>
            Tus contactos son <b style={{ color: c.text }}>tuyos</b>. Si compartís un vehículo, el otro conductor configura los suyos por separado.
          </div>
        </div>
      </div>
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// Necesito ayuda — estado inicial con los 4 botones
// ════════════════════════════════════════════════════════════════
function ScreenAyuda({ onBack, onTracking }) {
  const { c, d } = useTheme();
  return (
    <Screen onBack={onBack} title="Necesito ayuda" topBg={c.text}>
      <div style={{ background: c.text, color: c.bg, padding: '8px 22px 36px', marginTop: -4 }}>
        <div style={{ fontFamily: FONTS.display, fontSize: 30, fontWeight: 700, letterSpacing: -0.6, lineHeight: 1.05 }}>
          Decinos qué pasa.<br/>
          <span style={{ color: c.mango }}>Avisamos a tu gente.</span>
        </div>
        <div style={{ fontSize: 13.5, opacity: 0.7, marginTop: 10 }}>
          Tus 3 contactos están listos: Carolina, Mamá y Diego.
        </div>
      </div>

      <div style={{ padding: 18, display: 'flex', flexDirection: 'column', gap: 12, marginTop: -20 }}>
        <BigOption
          color={c.ok} icon={<Icons.check size={26} color="#fff"/>}
          title="Estoy bien, pero algo pasó"
          sub="Les mandamos tu ubicación. Sin tracking."
        />
        <BigOption
          color={c.mango} icon={<Icons.pin size={26} color="#fff"/>}
          title="Necesito que vengan"
          sub="Tracking en tiempo real por 4 horas."
          onClick={onTracking}
        />
        <BigOption
          color={c.bad} icon={<Icons.sos size={26} color="#fff"/>}
          title="Llamar al 911"
          sub="Y avisar a tus contactos en paralelo."
          extra={<DiscretionCheck/>}
        />
      </div>
    </Screen>
  );
}

function BigOption({ color, icon, title, sub, onClick, extra }) {
  const { c, d } = useTheme();
  return (
    <div onClick={onClick} style={{
      background: c.surface, borderRadius: d.bigR, padding: 20, cursor: 'pointer',
      border: `1px solid ${c.divider}`,
      boxShadow: '0 12px 30px rgba(15,27,53,0.06)',
    }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
        <div style={{
          width: 56, height: 56, borderRadius: 18, background: color,
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          boxShadow: `0 8px 20px ${color}44`,
        }}>{icon}</div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontFamily: FONTS.display, fontSize: 19, fontWeight: 700, color: c.text, letterSpacing: -0.2 }}>{title}</div>
          <div style={{ fontSize: 13, color: c.textMid, marginTop: 4, lineHeight: 1.4 }}>{sub}</div>
        </div>
        <Icons.chev size={22} color={c.textDim}/>
      </div>
      {extra}
    </div>
  );
}

function DiscretionCheck() {
  const { c } = useTheme();
  return (
    <div style={{ marginTop: 14, paddingTop: 14, borderTop: `1px dashed ${c.divider}`, display: 'flex', alignItems: 'center', gap: 10 }}>
      <div style={{ width: 22, height: 22, borderRadius: 6, border: `2px solid ${c.divider}`, background: c.surface, flexShrink: 0 }}/>
      <div style={{ fontSize: 12.5, color: c.textMid, lineHeight: 1.4 }}>
        Llamar sin avisar a mis contactos
      </div>
    </div>
  );
}

// ════════════════════════════════════════════════════════════════
// Tracking activo — Estado 2/4
// ════════════════════════════════════════════════════════════════
function ScreenTracking({ onBack, onStop }) {
  const { c, d } = useTheme();
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minHeight: '100%', background: c.text, color: c.bg }}>
      <ScreenTop onBack={onBack} title="" action={
        <button style={{
          height: 32, padding: '0 12px', borderRadius: 16,
          background: c.bad, color: '#fff', border: 'none', fontSize: 11, fontWeight: 700,
          letterSpacing: 1.2, textTransform: 'uppercase',
        }}>● en vivo</button>
      }/>
      <div style={{ padding: '0 22px 24px' }}>
        <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.6, color: c.mango, textTransform: 'uppercase' }}>Estás compartiendo tu ubicación</div>
        <div style={{ fontFamily: FONTS.display, fontSize: 30, fontWeight: 700, marginTop: 8, letterSpacing: -0.5, lineHeight: 1.05 }}>
          Carolina, Mamá y Diego<br/>te ven en tiempo real.
        </div>

        {/* Map placeholder */}
        <div style={{
          marginTop: 22, borderRadius: d.bigR, overflow: 'hidden', position: 'relative',
          height: 280, background: '#0F1B35',
          backgroundImage: `
            radial-gradient(circle at 30% 40%, rgba(255,107,0,0.2), transparent 35%),
            radial-gradient(circle at 70% 65%, rgba(0,196,140,0.15), transparent 40%)
          `,
        }}>
          {/* Grid lines (street feel) */}
          <svg style={{ position: 'absolute', inset: 0, width: '100%', height: '100%' }}>
            <defs>
              <pattern id="streets" width="40" height="40" patternUnits="userSpaceOnUse">
                <path d="M0 0L40 0M0 0L0 40" stroke="rgba(255,255,255,0.06)" strokeWidth="1"/>
              </pattern>
            </defs>
            <rect width="100%" height="100%" fill="url(#streets)"/>
            <path d="M-10 80 Q 200 60, 400 140" stroke="rgba(255,255,255,0.15)" strokeWidth="2.5" fill="none"/>
            <path d="M-10 180 Q 150 200, 400 160" stroke="rgba(255,255,255,0.10)" strokeWidth="2" fill="none"/>
            <path d="M120 -10 Q 100 100, 220 240" stroke="rgba(255,255,255,0.10)" strokeWidth="2" fill="none"/>
          </svg>
          {/* Pulse pin */}
          <div style={{ position: 'absolute', left: '46%', top: '46%' }}>
            <div style={{
              position: 'absolute', left: -38, top: -38, width: 76, height: 76, borderRadius: '50%',
              background: c.mango, opacity: 0.22, animation: 'mango-pulse 2s ease-out infinite',
            }}/>
            <div style={{ width: 28, height: 28, borderRadius: '50%', background: c.mango, border: '3px solid #fff', boxShadow: '0 4px 12px rgba(0,0,0,0.5)' }}/>
          </div>
          {/* Time chips */}
          <div style={{
            position: 'absolute', bottom: 14, left: 14, right: 14,
            display: 'flex', justifyContent: 'space-between', gap: 8,
          }}>
            <div style={{ background: 'rgba(0,0,0,0.45)', backdropFilter: 'blur(8px)', padding: '8px 12px', borderRadius: 12, fontSize: 11.5 }}>
              <span style={{ opacity: 0.6 }}>Última señal</span>
              <span style={{ marginLeft: 6, fontWeight: 700, color: c.mango }}>hace 18s</span>
            </div>
            <div style={{ background: 'rgba(0,0,0,0.45)', backdropFilter: 'blur(8px)', padding: '8px 12px', borderRadius: 12, fontSize: 11.5 }}>
              <span style={{ opacity: 0.6 }}>Vence en</span>
              <span style={{ marginLeft: 6, fontWeight: 700 }}>3h 41m</span>
            </div>
          </div>
        </div>

        {/* Recipients */}
        <div style={{ marginTop: 22 }}>
          <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.4, opacity: 0.6, textTransform: 'uppercase', marginBottom: 12 }}>Recibiendo el link</div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
            {CONTACTOS.map((co, i) => (
              <div key={co.id} style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                <Avatar initials={co.name.slice(0,1) + (co.name.split(' ')[1]?.[0] || '')} color={co.avatar} size={36}/>
                <div style={{ flex: 1 }}>
                  <div style={{ fontSize: 14, fontWeight: 600 }}>{co.name}</div>
                  <div style={{ fontSize: 11.5, opacity: 0.55, fontFamily: FONTS.mono }}>{co.phone}</div>
                </div>
                <Pill bg="rgba(0,196,140,0.18)" color={c.ok}>✓ visto</Pill>
              </div>
            ))}
          </div>
        </div>

        <div style={{ marginTop: 22 }}>
          <MButton variant="primary" size="lg" onClick={onStop} icon={<Icons.close size={18}/>} style={{ background: c.bad, boxShadow: 'none' }}>
            Dejar de compartir ubicación
          </MButton>
        </div>
      </div>
      <style>{`@keyframes mango-pulse{0%{transform:scale(0.6);opacity:.6}100%{transform:scale(2.2);opacity:0}}`}</style>
    </div>
  );
}

// ════════════════════════════════════════════════════════════════
// Alertas meteorológicas — aviso activo + push preview
// ════════════════════════════════════════════════════════════════
function ScreenAlertaActiva({ onBack }) {
  const { c, d } = useTheme();
  const a = ALERTA_ACTIVA;
  const minsLeft = Math.round((new Date(a.expires) - new Date('2026-05-26T19:00:00-03:00')) / 60000);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minHeight: '100%', background: c.bg }}>
      <ScreenTop onBack={onBack} title="Alerta activa"/>

      <div style={{ padding: '4px 18px 28px' }}>
        {/* Pulse hero */}
        <div style={{
          background: `linear-gradient(150deg, ${c.mango} 0%, #E84A1C 100%)`,
          borderRadius: d.bigR, padding: 24, color: '#fff', position: 'relative', overflow: 'hidden',
          boxShadow: '0 24px 60px rgba(232,74,28,0.35)',
        }}>
          {/* Decorative storm icon */}
          <div style={{ position: 'absolute', right: -20, top: -10, opacity: 0.16 }}>
            <Icons.storm size={220} color="#fff"/>
          </div>
          <div style={{ display: 'flex', gap: 10, alignItems: 'center', position: 'relative' }}>
            <div style={{ width: 10, height: 10, borderRadius: '50%', background: '#fff', boxShadow: '0 0 12px #fff', animation: 'mango-pulse2 1.4s ease-out infinite' }}/>
            <Pill bg="rgba(0,0,0,0.25)" color="#fff">{a.severity === 'Severe' ? 'AVISO NARANJA' : a.severity}</Pill>
          </div>
          <div style={{ fontFamily: FONTS.display, fontSize: 28, fontWeight: 700, marginTop: 14, letterSpacing: -0.5, lineHeight: 1.1, position: 'relative' }}>
            Tormenta con granizo<br/>aproximándose.
          </div>
          <div style={{ fontSize: 14, marginTop: 12, opacity: 0.95, lineHeight: 1.5, position: 'relative' }}>
            Si podés, movete a cubierto en los próximos <b>40 min</b>.
          </div>
        </div>

        {/* Geo */}
        <div style={{ marginTop: 16, display: 'flex', gap: 10 }}>
          <Card padding={14} style={{ flex: 1 }}>
            <Icons.pin size={18} color={c.mango}/>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.2, color: c.textDim, textTransform: 'uppercase', marginTop: 8 }}>Tu ubicación</div>
            <div style={{ fontFamily: FONTS.ui, fontSize: 13.5, fontWeight: 600, color: c.text, marginTop: 2 }}>Palermo · CABA</div>
            <div style={{ fontSize: 11.5, color: c.ok, marginTop: 4, fontWeight: 600 }}>● dentro del área</div>
          </Card>
          <Card padding={14} style={{ flex: 1 }}>
            <Icons.calendar size={18} color={c.mango}/>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.2, color: c.textDim, textTransform: 'uppercase', marginTop: 8 }}>Vence en</div>
            <div style={{ fontFamily: FONTS.display, fontSize: 22, fontWeight: 700, color: c.text, marginTop: 2, letterSpacing: -0.5 }}>4h 22m</div>
          </Card>
        </div>

        {/* Polygon map preview */}
        <Card padding={0} style={{ marginTop: 14, overflow: 'hidden' }}>
          <div style={{
            height: 180, position: 'relative',
            background: `linear-gradient(180deg, ${c.surfaceAlt}, ${c.surface})`,
          }}>
            <svg viewBox="0 0 400 180" style={{ position: 'absolute', inset: 0, width: '100%', height: '100%' }}>
              <defs>
                <pattern id="hatch" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">
                  <line x1="0" y="0" x2="0" y2="6" stroke={c.mango} strokeWidth="1.2" opacity="0.4"/>
                </pattern>
              </defs>
              {/* polygon shape */}
              <path d="M40 50 L 120 30 L 220 40 L 340 70 L 320 130 L 200 150 L 80 130 L 30 90 Z"
                fill="url(#hatch)" stroke={c.mango} strokeWidth="2"/>
              {/* user dot */}
              <circle cx="180" cy="95" r="12" fill={c.mango} opacity="0.25"/>
              <circle cx="180" cy="95" r="6" fill={c.mango} stroke="#fff" strokeWidth="2"/>
            </svg>
            <div style={{ position: 'absolute', top: 12, left: 14, fontSize: 11, fontWeight: 600, color: c.textMid, textTransform: 'uppercase', letterSpacing: 1.2 }}>
              Área del aviso
            </div>
          </div>
          <div style={{ padding: '12px 14px', display: 'flex', justifyContent: 'space-between', alignItems: 'center', borderTop: `1px solid ${c.divider}` }}>
            <div style={{ fontSize: 11.5, color: c.textDim }}>
              CABA · José C. Paz · San Miguel · Pilar
            </div>
            <Icons.share size={16} color={c.textMid}/>
          </div>
        </Card>

        {/* Attribution */}
        <div style={{
          marginTop: 18, padding: '12px 14px', borderRadius: 14,
          fontSize: 11, color: c.textDim, lineHeight: 1.5, background: c.surfaceAlt,
        }}>
          Datos: <b style={{ color: c.textMid }}>Servicio Meteorológico Nacional</b> — emitido a las 17:48 · CC BY 4.0
        </div>
      </div>

      <style>{`@keyframes mango-pulse2{0%{transform:scale(1);opacity:1}100%{transform:scale(3);opacity:0}}`}</style>
    </div>
  );
}

// Notification preview overlay — for showing the "push entering" moment.
function PushPreview({ visible }) {
  const { c } = useTheme();
  return (
    <div style={{
      position: 'absolute', top: 8, left: 12, right: 12, zIndex: 50,
      transform: visible ? 'translateY(0)' : 'translateY(-160%)',
      opacity: visible ? 1 : 0, transition: 'all .35s cubic-bezier(.2,.7,.3,1)',
    }}>
      <div style={{
        background: 'rgba(15,27,53,0.92)', backdropFilter: 'blur(16px)',
        color: '#fff', borderRadius: 22, padding: '12px 14px', display: 'flex', gap: 12,
        boxShadow: '0 12px 36px rgba(0,0,0,0.4)',
      }}>
        <div style={{ width: 36, height: 36, borderRadius: 10, background: c.mango, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Icons.storm size={20} color="#fff"/>
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ display: 'flex', gap: 6, alignItems: 'center', fontSize: 10.5, opacity: 0.65, textTransform: 'uppercase', letterSpacing: 0.6 }}>
            <span style={{ fontWeight: 700 }}>MANGO</span><span>· ahora</span>
          </div>
          <div style={{ fontSize: 13.5, fontWeight: 600, marginTop: 2 }}>Aviso Naranja por granizo</div>
          <div style={{ fontSize: 12, opacity: 0.8, marginTop: 1, lineHeight: 1.35 }}>
            Tormenta aproximándose. Movete a cubierto.
          </div>
        </div>
      </div>
    </div>
  );
}

// ════════════════════════════════════════════════════════════════
// Cuenta compartida — list + invite
// ════════════════════════════════════════════════════════════════
function ScreenCompartida({ onBack }) {
  const { c, d } = useTheme();
  return (
    <Screen onBack={onBack} title="Cuenta compartida">
      <div style={{ padding: '4px 18px 28px' }}>
        <SectionHead overline="Por vehículo, no por cuenta" title="Quién maneja qué."/>
        <p style={{ fontSize: 13, color: c.textMid, marginTop: -8, marginBottom: 22, lineHeight: 1.5 }}>
          Si compartís, el otro conductor opera la app sobre ese vehículo — incluido el botón de siniestro.
        </p>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 14 }}>
          {COMPARTIDA.map((s) => {
            const p = POLIZAS.find((x) => x.id === s.polizaId);
            const Kind = kindGlyph(p.kind);
            return (
              <Card key={p.id} padding={0}>
                <div style={{ padding: '16px 16px 12px', display: 'flex', gap: 12, alignItems: 'center', borderBottom: `1px solid ${c.divider}` }}>
                  <div style={{ width: 44, height: 44, borderRadius: 12, background: c.surfaceAlt, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <Kind size={20} color={c.text}/>
                  </div>
                  <div style={{ flex: 1, minWidth: 0 }}>
                    <div style={{ fontFamily: FONTS.mono, fontSize: 13.5, fontWeight: 600, letterSpacing: 1, color: c.text }}>{p.asset}</div>
                    <div style={{ fontSize: 12.5, color: c.textDim }}>{p.label}</div>
                  </div>
                  <Pill bg={s.conductores.length ? c.mangoClaro : c.surfaceAlt} color={s.conductores.length ? c.mango : c.textDim}>
                    {s.conductores.length ? `${s.conductores.length}/2` : 'Privado'}
                  </Pill>
                </div>

                <div style={{ padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                  {s.conductores.map((co) => (
                    <div key={co.name} style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '8px 6px' }}>
                      <Avatar initials={co.initials} color={co.tone} size={36}/>
                      <div style={{ flex: 1, minWidth: 0 }}>
                        <div style={{ fontFamily: FONTS.ui, fontSize: 14, fontWeight: 600, color: c.text }}>{co.name}</div>
                        <div style={{ fontSize: 11.5, color: c.textDim }}>{co.rel} · desde {fmtDate(co.since)}</div>
                      </div>
                      <button style={iconBtn(c.bad, c.surfaceAlt)}><Icons.trash size={14}/></button>
                    </div>
                  ))}

                  {s.conductores.length < 2 && (
                    <button style={{
                      padding: '12px 14px', borderRadius: 14, background: c.surfaceAlt, color: c.text,
                      border: `1px dashed ${c.divider}`, cursor: 'pointer', display: 'flex', alignItems: 'center', gap: 10,
                      fontSize: 13, fontWeight: 600, fontFamily: FONTS.ui,
                    }}>
                      <div style={{ width: 28, height: 28, borderRadius: '50%', background: c.surface, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <Icons.plus size={16} color={c.mango}/>
                      </div>
                      Invitar conductor habitual
                    </button>
                  )}
                </div>
              </Card>
            );
          })}
        </div>

        <div style={{
          marginTop: 22, padding: 16, borderRadius: 16,
          background: c.surfaceAlt, fontSize: 12.5, color: c.textMid, lineHeight: 1.5,
        }}>
          <strong style={{ color: c.text }}>No hay acceso limitado.</strong> Si compartís el vehículo, lo compartís en serio. Documentos, siniestro, alertas. Todo.
        </div>
      </div>
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// Perfil / ajustes
// ════════════════════════════════════════════════════════════════
function ScreenPerfil({ onBack, onLogout, onContactos, onCompartida, onTheme }) {
  const { c, d, dark } = useTheme();

  return (
    <Screen onBack={onBack} title="Perfil">
      <div style={{ padding: '4px 18px 28px' }}>
        {/* Identity block */}
        <div style={{
          background: c.navy, color: '#fff', borderRadius: d.bigR, padding: 22, position: 'relative', overflow: 'hidden',
        }}>
          <div style={{ position: 'absolute', right: -20, bottom: -30, opacity: 0.14 }}>
            <MangoMark size={180} color={c.mango}/>
          </div>
          <div style={{ display: 'flex', gap: 16, alignItems: 'center' }}>
            <Avatar initials={USER.initials} color={c.mango} size={72} ring="rgba(255,255,255,0.18)"/>
            <div>
              <div style={{ fontFamily: FONTS.display, fontSize: 22, fontWeight: 700, letterSpacing: -0.3 }}>{USER.name}</div>
              <div style={{ fontSize: 12.5, opacity: 0.7, marginTop: 4 }}>Miembro desde {USER.miembroDesde}</div>
            </div>
          </div>
          <div style={{ display: 'flex', gap: 14, marginTop: 22, paddingTop: 16, borderTop: '1px solid rgba(255,255,255,0.12)' }}>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 10.5, opacity: 0.6, letterSpacing: 1.2, textTransform: 'uppercase' }}>Email</div>
              <div style={{ fontSize: 12.5, marginTop: 4, opacity: 0.95 }}>{USER.email}</div>
            </div>
            <div style={{ flex: 1 }}>
              <div style={{ fontSize: 10.5, opacity: 0.6, letterSpacing: 1.2, textTransform: 'uppercase' }}>Teléfono</div>
              <div style={{ fontSize: 12.5, marginTop: 4, opacity: 0.95, fontFamily: FONTS.mono }}>{USER.phone.replace(/^\+/, '+')}</div>
            </div>
          </div>
        </div>

        {/* Menu */}
        <div style={{ marginTop: 22, display: 'flex', flexDirection: 'column', gap: 8 }}>
          <MenuRow icon={<Icons.shield size={20} color={c.mango}/>} label="Mis pólizas" sub={`${POLIZAS.length} activas`}/>
          <MenuRow icon={<Icons.users size={20} color={c.mango}/>} label="Cuenta compartida" sub="2 vehículos compartidos" onClick={onCompartida}/>
          <MenuRow icon={<Icons.sos size={20} color={c.mango}/>}   label="Contactos de emergencia" sub="3 configurados" onClick={onContactos}/>
          <MenuRow icon={<Icons.bell size={20} color={c.mango}/>} label="Notificaciones" sub="Recordatorios y alertas meteo"/>
        </div>

        <div style={{ fontSize: 11, fontWeight: 700, letterSpacing: 1.4, color: c.textDim, textTransform: 'uppercase', marginTop: 22, marginBottom: 10 }}>App</div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          <MenuRow icon={<div style={{ width: 22, height: 22, borderRadius: 6, background: dark ? '#fff' : c.text }}/>} label="Tema" sub={dark ? 'Oscuro' : 'Claro'} action={
            <div onClick={(e) => { e.stopPropagation(); onTheme?.(); }}>
              <Toggle on={dark}/>
            </div>
          }/>
          <MenuRow icon={<Icons.share size={20} color={c.mango}/>} label="Invitá a un amigo" sub="Ganan los dos"/>
          <MenuRow icon={<Icons.doc size={20} color={c.mango}/>} label="Términos y privacidad"/>
        </div>

        <div style={{ marginTop: 24 }}>
          <MButton variant="ghost" onClick={onLogout} style={{ color: c.bad, border: `1px solid ${c.divider}` }}>
            Cerrar sesión
          </MButton>
        </div>

        <div style={{ textAlign: 'center', marginTop: 18, fontSize: 11, color: c.textDim, fontFamily: FONTS.mono }}>
          MANGO App v1.0 · build 24
        </div>
      </div>
    </Screen>
  );
}

function MenuRow({ icon, label, sub, action, onClick }) {
  const { c } = useTheme();
  return (
    <div onClick={onClick} style={{
      background: c.surface, borderRadius: 18, padding: '14px 16px',
      border: `1px solid ${c.divider}`,
      display: 'flex', alignItems: 'center', gap: 14, cursor: onClick ? 'pointer' : 'default',
    }}>
      <div style={{ width: 40, height: 40, borderRadius: 12, background: c.mangoClaro, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        {icon}
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <div style={{ fontFamily: FONTS.ui, fontSize: 14.5, fontWeight: 600, color: c.text }}>{label}</div>
        {sub && <div style={{ fontSize: 12, color: c.textDim, marginTop: 1 }}>{sub}</div>}
      </div>
      {action ?? <Icons.chev size={18} color={c.textDim}/>}
    </div>
  );
}

Object.assign(window, {
  ScreenContactos, ScreenAyuda, ScreenTracking, ScreenAlertaActiva,
  ScreenCompartida, ScreenPerfil, PushPreview, MenuRow,
});
