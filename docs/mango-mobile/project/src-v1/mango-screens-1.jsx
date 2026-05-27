// mango-screens-1.jsx — Documentación, Detalle de póliza, Siniestro flow, Recordatorios

// ════════════════════════════════════════════════════════════════
// Documentación digital — 4 slots (póliza, circulación, verde, licencia)
// ════════════════════════════════════════════════════════════════
function ScreenDocumentacion({ onBack }) {
  const { c, d } = useTheme();
  const slots = [
    { id: 'poliza',  title: 'Póliza',            sub: 'Auto · AE 428 LM',  filled: true,  date: '15 dic 2025', size: '1.2 MB', color: c.mango },
    { id: 'circul',  title: 'Tarjeta de circulación', sub: 'Art. 68 · Ley 24.449', filled: true,  date: '10 oct 2024', size: '420 KB', color: c.navy },
    { id: 'verde',   title: 'Cédula verde',      sub: 'Auto · AE 428 LM',  filled: true,  date: '08 mar 2024', size: '380 KB', color: c.ok },
    { id: 'lic',     title: 'Licencia de conducir', sub: 'Vence 14 feb 2027', filled: false, color: c.warn },
  ];
  return (
    <Screen onBack={onBack} title="Documentación">
      <div style={{ padding: '4px 18px 24px' }}>
        <SectionHead overline="Tus papeles · offline" title="Todo lo que necesitás en un control."/>
        <p style={{ fontSize: 13.5, color: c.textMid, lineHeight: 1.5, marginTop: -8, marginBottom: 18 }}>
          Guardalos una vez. La app los abre sin conexión, al instante.
        </p>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          {slots.map((s) => (
            <Card key={s.id} padding={0}>
              <div style={{ padding: 16, display: 'flex', gap: 14, alignItems: 'center' }}>
                <div style={{
                  width: 56, height: 70, borderRadius: 10, background: s.filled ? s.color : c.surfaceAlt,
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  position: 'relative', flexShrink: 0,
                  boxShadow: s.filled ? '0 6px 14px rgba(15,27,53,0.12)' : 'none',
                }}>
                  {s.filled ? (
                    <>
                      <Icons.doc size={26} color="#fff"/>
                      <div style={{ position: 'absolute', bottom: -6, right: -6, width: 22, height: 22, borderRadius: '50%', background: c.ok, display: 'flex', alignItems: 'center', justifyContent: 'center', boxShadow: '0 0 0 3px ' + c.surface }}>
                        <Icons.check size={13} color="#fff" strokeWidth={2.5}/>
                      </div>
                    </>
                  ) : (
                    <Icons.plus size={26} color={c.textDim}/>
                  )}
                </div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.2, color: c.textDim, textTransform: 'uppercase' }}>
                    {s.sub}
                  </div>
                  <div style={{ fontFamily: FONTS.ui, fontSize: 16, fontWeight: 600, color: c.text, marginTop: 2 }}>
                    {s.title}
                  </div>
                  {s.filled ? (
                    <div style={{ fontSize: 12, color: c.textDim, marginTop: 4, fontFamily: FONTS.mono }}>
                      Cargado · {s.date} · {s.size}
                    </div>
                  ) : (
                    <div style={{ fontSize: 12, color: c.warn, marginTop: 4, fontWeight: 600 }}>
                      Falta cargar
                    </div>
                  )}
                </div>
                <button style={{
                  width: 36, height: 36, borderRadius: 12, border: `1px solid ${c.divider}`,
                  background: 'transparent', color: c.text, cursor: 'pointer',
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                }}>
                  {s.filled ? <Icons.chev size={18}/> : <Icons.camera size={18} color={c.mango}/>}
                </button>
              </div>
            </Card>
          ))}
        </div>

        {/* Footnote */}
        <div style={{
          marginTop: 22, padding: 14, borderRadius: 16,
          background: c.surfaceAlt, fontSize: 12, color: c.textMid, lineHeight: 1.5,
        }}>
          <strong style={{ color: c.text }}>Sin nube.</strong> Tus documentos viven en este celular. Si lo cambiás, los volvés a cargar.
        </div>
      </div>
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// Detalle de póliza
// ════════════════════════════════════════════════════════════════
function ScreenDetallePoliza({ onBack, polizaId = 'p1', onSiniestro, onShare }) {
  const theme = useTheme();
  const { c, d } = theme;
  const p = POLIZAS.find((x) => x.id === polizaId) || POLIZAS[0];
  const next = nextEventForPoliza(p);
  const days = daysUntil(next.date);
  const Kind = kindGlyph(p.kind);

  return (
    <Screen onBack={onBack} title={p.label}>
      <div style={{ padding: '4px 18px 28px', display: 'flex', flexDirection: 'column', gap: 16 }}>
        {/* Hero */}
        <div style={{
          background: c.navy, color: '#fff', borderRadius: d.bigR, padding: 22, position: 'relative', overflow: 'hidden',
        }}>
          <div style={{ position: 'absolute', right: -30, bottom: -30, opacity: 0.12 }}>
            <Kind size={180} color={c.mango}/>
          </div>
          <Pill bg="rgba(255,255,255,0.12)" color="#fff" style={{ alignSelf: 'flex-start' }}>
            {p.kind === 'auto' ? 'Automotor' : 'Hogar'} · {p.company}
          </Pill>
          <div style={{ fontFamily: FONTS.display, fontSize: 28, fontWeight: 700, marginTop: 12, letterSpacing: -0.4, lineHeight: 1.05 }}>
            {p.label}
          </div>
          <div style={{ fontFamily: FONTS.mono, fontSize: 18, letterSpacing: 1.4, marginTop: 8, color: c.mango, fontWeight: 600 }}>
            {p.asset}
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 14, marginTop: 18, paddingTop: 16, borderTop: '1px solid rgba(255,255,255,0.12)' }}>
            <DataPt label="Cobertura" value={p.coverage} dark/>
            <DataPt label="Suma asegurada" value={`$${(p.sumAsegurada/1e6).toFixed(1)} M`} dark/>
            <DataPt label="Vigencia" value={`${fmtDate(p.inicio)} →`} sub={fmtDate(p.vigencia)} dark/>
            <DataPt label="N° póliza" value={p.polizaNumber} mono dark/>
          </div>
        </div>

        {/* Next event */}
        <Card padding={d.pad}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
            <div>
              <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.4, color: c.textDim, textTransform: 'uppercase' }}>Próximo aviso</div>
              <div style={{ fontFamily: FONTS.display, fontSize: 20, fontWeight: 700, color: c.text, marginTop: 4 }}>
                {next.label}
              </div>
              <div style={{ fontSize: 13, color: c.textMid, marginTop: 4 }}>
                {fmtDate(next.date)} · {relativeDays(days)}
              </div>
            </div>
            <div style={{ textAlign: 'right' }}>
              <div style={{ fontFamily: FONTS.display, fontSize: 48, fontWeight: 700, lineHeight: 0.9, letterSpacing: -1.5, color: urgencyColor(theme, days) }}>
                {Math.max(days, 0)}
              </div>
              <div style={{ fontSize: 11, color: c.textDim, fontFamily: FONTS.mono, letterSpacing: 0.5 }}>DÍAS</div>
            </div>
          </div>
          <div style={{ height: 6, borderRadius: 3, background: c.surfaceAlt, marginTop: 14, overflow: 'hidden' }}>
            <div style={{ width: `${Math.min(100, Math.max(8, 100 - days * 1.2))}%`, height: '100%', background: urgencyColor(theme, days) }}/>
          </div>
        </Card>

        {/* PAS card */}
        <Card padding={d.pad}>
          <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.4, color: c.textDim, textTransform: 'uppercase', marginBottom: 12 }}>
            Tu productor para esta póliza
          </div>
          <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
            <Avatar initials={p.pas.initials} color={p.pas.tone} size={56}/>
            <div style={{ flex: 1 }}>
              <div style={{ fontFamily: FONTS.display, fontSize: 19, fontWeight: 700, color: c.text, letterSpacing: -0.2 }}>
                {p.pas.name}
              </div>
              <div style={{ fontSize: 12, color: c.textDim, marginTop: 2 }}>PAS matrícula 88.241</div>
            </div>
          </div>
          <div style={{ display: 'flex', gap: 10, marginTop: 14 }}>
            <MButton variant="navy" icon={<Icons.phone size={18}/>} size="sm">Llamar</MButton>
            <MButton variant="success" icon={<Icons.wapp size={18}/>} size="sm">WhatsApp</MButton>
          </div>
        </Card>

        {/* Action grid */}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
          <ActionTile icon={<Icons.alert size={20} color="#fff"/>} label="Siniestro" bg={c.mango} fg="#fff" onClick={onSiniestro}/>
          <ActionTile icon={<Icons.doc size={20} color={c.text}/>}  label="Ver documentos"/>
          <ActionTile icon={<Icons.share size={20} color={c.text}/>} label="Compartir vehículo" onClick={onShare}/>
          <ActionTile icon={<Icons.calendar size={20} color={c.text}/>} label="Pagos"/>
        </div>
      </div>
    </Screen>
  );
}

function DataPt({ label, value, sub, mono, dark }) {
  const { c } = useTheme();
  const dimC = dark ? 'rgba(255,255,255,0.55)' : c.textDim;
  const fgC = dark ? '#fff' : c.text;
  return (
    <div>
      <div style={{ fontSize: 10.5, fontWeight: 600, letterSpacing: 1.2, color: dimC, textTransform: 'uppercase' }}>{label}</div>
      <div style={{ fontFamily: mono ? FONTS.mono : FONTS.ui, fontSize: mono ? 13 : 14, fontWeight: 600, color: fgC, marginTop: 3 }}>{value}</div>
      {sub && <div style={{ fontSize: 12, color: dimC, marginTop: 2 }}>{sub}</div>}
    </div>
  );
}

function ActionTile({ icon, label, bg, fg, onClick }) {
  const { c } = useTheme();
  return (
    <div onClick={onClick} style={{
      background: bg ?? c.surface, color: fg ?? c.text,
      border: bg ? 'none' : `1px solid ${c.divider}`,
      borderRadius: 18, padding: 16, cursor: 'pointer',
      display: 'flex', flexDirection: 'column', gap: 10,
    }}>
      {icon}
      <div style={{ fontSize: 13.5, fontWeight: 600 }}>{label}</div>
    </div>
  );
}

// ════════════════════════════════════════════════════════════════
// Tuve un siniestro — instructions screen (post-call)
// ════════════════════════════════════════════════════════════════
function ScreenSiniestroInstructions({ onBack, onForm }) {
  const { c, d } = useTheme();
  const steps = [
    { n: 1, t: 'No muevas los vehículos', s: 'En lo posible, dejá todo donde está hasta que llegue la policía.' },
    { n: 2, t: 'Sacá fotos', s: 'Daños, escena, frenadas y marcas en el pavimento. Cuanto más, mejor.' },
    { n: 3, t: 'Pedí datos al tercero', s: 'DNI, cédula verde, datos del seguro, patente y teléfono.' },
    { n: 4, t: 'No firmes nada en el lugar', s: 'Cualquier acuerdo lo resuelve tu productor.' },
    { n: 5, t: 'Tenés 72hs para la denuncia', s: 'La hacés junto a Lucía. Sin apuro.' },
  ];
  return (
    <Screen onBack={onBack} title="Siniestro en curso" topBg={c.mango}>
      {/* Hero strip */}
      <div style={{
        background: c.mango, color: '#fff',
        padding: '4px 22px 28px', marginTop: -4,
      }}>
        <Pill bg="rgba(255,255,255,0.2)" color="#fff">📞 Llamada en curso</Pill>
        <div style={{ fontFamily: FONTS.display, fontSize: 28, fontWeight: 700, marginTop: 12, letterSpacing: -0.4, lineHeight: 1.1 }}>
          Lucía ya sabe.<br/>Respirá. Nosotros te guiamos.
        </div>
        <div style={{ fontSize: 13.5, opacity: 0.9, marginTop: 8 }}>
          Le avisamos por WhatsApp que la estás llamando. Mientras tanto, hacé esto:
        </div>
      </div>

      {/* Steps */}
      <div style={{ padding: '20px 18px 24px', display: 'flex', flexDirection: 'column', gap: 12 }}>
        {steps.map((s) => (
          <div key={s.n} style={{
            background: c.surface, borderRadius: d.cardR, padding: 16,
            display: 'flex', gap: 14, border: `1px solid ${c.divider}`,
          }}>
            <div style={{
              width: 40, height: 40, borderRadius: 12,
              background: c.mangoClaro, color: c.mango,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontFamily: FONTS.display, fontWeight: 700, fontSize: 19, flexShrink: 0,
            }}>{s.n}</div>
            <div>
              <div style={{ fontFamily: FONTS.ui, fontSize: 15.5, fontWeight: 600, color: c.text }}>{s.t}</div>
              <div style={{ fontSize: 13, color: c.textMid, lineHeight: 1.45, marginTop: 4 }}>{s.s}</div>
            </div>
          </div>
        ))}

        <div style={{ marginTop: 8 }}>
          <MButton variant="primary" icon={<Icons.edit size={18}/>} onClick={onForm} size="lg">
            Ya estoy calmado · Documentar
          </MButton>
        </div>
      </div>
    </Screen>
  );
}

// ════════════════════════════════════════════════════════════════
// Siniestro - documentación form (fase 1 mockup)
// ════════════════════════════════════════════════════════════════
function ScreenSiniestroForm({ onBack }) {
  const { c, d } = useTheme();
  return (
    <Screen onBack={onBack} title="Documentar siniestro">
      <div style={{ padding: '4px 18px 24px' }}>
        <SectionHead overline="Sin apuro" title="Contanos qué pasó."/>
        <p style={{ fontSize: 13, color: c.textMid, marginTop: -8, marginBottom: 18, lineHeight: 1.5 }}>
          Lucía recibe todo en tiempo real para empezar el reclamo.
        </p>

        {/* Progress */}
        <div style={{ display: 'flex', gap: 6, marginBottom: 22 }}>
          {[1,2,3,4].map((i) => (
            <div key={i} style={{ flex: 1, height: 4, borderRadius: 2, background: i <= 2 ? c.mango : c.divider }}/>
          ))}
        </div>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          <Field label="¿Cuándo fue?" value="Hoy · 14:35"/>
          <Field label="¿Dónde fue?" value="Av. Cabildo y Juramento, CABA" icon={<Icons.pin size={18} color={c.mango}/>}/>
          <Field label="¿Qué pasó? (en una oración)" value="Choque trasero, semáforo en Cabildo." multi/>

          {/* Photos */}
          <div>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.2, color: c.textDim, textTransform: 'uppercase', marginBottom: 10 }}>
              Fotos · 3 cargadas
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr 1fr', gap: 8 }}>
              {[0,1,2].map((i) => (
                <div key={i} style={{
                  aspectRatio: '1', borderRadius: 12,
                  background: `repeating-linear-gradient(135deg, ${c.surfaceAlt} 0 6px, transparent 6px 12px), ${c.surface}`,
                  border: `1px solid ${c.divider}`,
                  display: 'flex', alignItems: 'center', justifyContent: 'center',
                  color: c.textDim, fontSize: 9, fontFamily: FONTS.mono,
                }}>FOTO {i+1}</div>
              ))}
              <div style={{
                aspectRatio: '1', borderRadius: 12,
                background: c.mangoClaro, color: c.mango, border: `2px dashed ${c.mango}`,
                display: 'flex', alignItems: 'center', justifyContent: 'center', cursor: 'pointer',
              }}><Icons.camera size={22}/></div>
            </div>
          </div>

          {/* Tercero */}
          <Card padding={d.pad}>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.2, color: c.textDim, textTransform: 'uppercase', marginBottom: 12 }}>Datos del tercero</div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              <Field label="Nombre" value="Diego Suárez" inline/>
              <Field label="Patente" value="LR 932 DT" inline mono/>
              <Field label="Teléfono" value="+54 9 11 4583 2211" inline/>
              <Field label="Aseguradora" value="Mercantil Andina" inline/>
            </div>
          </Card>

          <div style={{ height: 12 }}/>
          <MButton variant="primary" size="lg">Enviar a Lucía</MButton>
        </div>
      </div>
    </Screen>
  );
}

function Field({ label, value, mono, multi, icon, inline }) {
  const { c } = useTheme();
  return (
    <div>
      <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1, color: c.textDim, textTransform: 'uppercase', marginBottom: inline ? 4 : 8 }}>{label}</div>
      <div style={{
        background: inline ? 'transparent' : c.surface,
        border: inline ? 'none' : `1px solid ${c.divider}`,
        borderBottom: inline ? `1px solid ${c.divider}` : `1px solid ${c.divider}`,
        borderRadius: inline ? 0 : 14,
        padding: inline ? '4px 0 8px' : '12px 14px',
        display: 'flex', alignItems: 'center', gap: 10,
        minHeight: multi ? 64 : undefined,
      }}>
        {icon}
        <span style={{ fontFamily: mono ? FONTS.mono : FONTS.ui, fontSize: 14.5, fontWeight: 500, color: c.text, lineHeight: 1.5 }}>
          {value}
        </span>
      </div>
    </div>
  );
}

// ════════════════════════════════════════════════════════════════
// Recordatorios — list + new
// ════════════════════════════════════════════════════════════════
function ScreenRecordatorios({ onBack, onNew }) {
  const { c, d } = useTheme();
  const sorted = [...RECORDATORIOS].sort((a, b) => new Date(a.date) - new Date(b.date));
  const cli = sorted.filter((r) => r.cat === 'cliente');
  const veh = sorted.filter((r) => r.cat === 'vehiculo');

  const renderRow = (r) => {
    const days = daysUntil(r.date);
    const u = days < 0 ? c.bad : days <= 15 ? c.mango : days <= 30 ? c.warn : c.ok;
    const Ic = r.kind === 'licencia' ? Icons.user
      : r.kind === 'vtv' ? Icons.shield
      : r.kind === 'cuota' ? Icons.zap
      : Icons.calendar;
    return (
      <div key={r.id} style={{
        background: c.surface, borderRadius: 18, padding: 14,
        border: `1px solid ${c.divider}`,
        display: 'flex', alignItems: 'center', gap: 12,
      }}>
        <div style={{ width: 42, height: 42, borderRadius: 12, background: c.surfaceAlt, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <Ic size={20} color={u}/>
        </div>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontFamily: FONTS.ui, fontSize: 14.5, fontWeight: 600, color: c.text }}>
            {r.title}
            {r.auto && <span style={{ fontSize: 10, fontWeight: 600, color: c.ok, marginLeft: 8, padding: '1px 6px', borderRadius: 6, background: 'rgba(0,196,140,0.12)' }}>AUTO</span>}
          </div>
          <div style={{ fontSize: 12, color: c.textDim, marginTop: 2 }}>
            {fmtDate(r.date)} · avisar {r.notify}d antes
          </div>
        </div>
        <div style={{ textAlign: 'right' }}>
          <div style={{ fontFamily: FONTS.display, fontSize: 22, fontWeight: 700, color: u, lineHeight: 1, letterSpacing: -0.8 }}>{Math.abs(days)}</div>
          <div style={{ fontSize: 9.5, color: c.textDim, fontFamily: FONTS.mono, letterSpacing: 0.4, textTransform: 'uppercase' }}>{days < 0 ? 'venció' : 'días'}</div>
        </div>
        <Toggle on={r.on}/>
      </div>
    );
  };

  return (
    <Screen onBack={onBack} title="Recordatorios" action={
      <button onClick={onNew} style={iconBtn(c.mango, c.mangoClaro)}><Icons.plus size={20}/></button>
    }>
      <div style={{ padding: '4px 18px 24px' }}>
        <SectionHead overline="Sin nube, sin trámites" title="Vos cargás. Mango te avisa."/>
        <p style={{ fontSize: 13, color: c.textMid, marginTop: -8, marginBottom: 22, lineHeight: 1.5 }}>
          Cero datos inventados. Vos sabés qué vence y cuándo.
        </p>

        <div style={{ fontSize: 11, fontWeight: 700, letterSpacing: 1.6, color: c.textDim, textTransform: 'uppercase', marginBottom: 10 }}>Tuyos · persona</div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 10, marginBottom: 22 }}>
          {cli.map(renderRow)}
        </div>

        <div style={{ fontSize: 11, fontWeight: 700, letterSpacing: 1.6, color: c.textDim, textTransform: 'uppercase', marginBottom: 10 }}>Tus vehículos</div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
          {veh.map(renderRow)}
        </div>
      </div>
    </Screen>
  );
}

function ScreenRecordatorioNew({ onBack, onSave }) {
  const { c, d } = useTheme();
  return (
    <Screen onBack={onBack} title="Nuevo recordatorio">
      <div style={{ padding: '4px 18px 24px' }}>
        <SectionHead overline="Configurable" title="¿Qué te tengo que recordar?"/>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 16, marginTop: 8 }}>
          {/* Categoría */}
          <div>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.2, color: c.textDim, textTransform: 'uppercase', marginBottom: 10 }}>Categoría</div>
            <div style={{ display: 'flex', gap: 8 }}>
              {[['Persona', Icons.user, false], ['Vehículo', Icons.car, true]].map(([label, I, active]) => (
                <div key={label} style={{
                  flex: 1, padding: '12px 14px', borderRadius: 16,
                  background: active ? c.text : c.surface,
                  color: active ? c.bg : c.text,
                  border: `1px solid ${active ? c.text : c.divider}`,
                  display: 'flex', alignItems: 'center', gap: 10,
                  fontWeight: 600, fontSize: 14, cursor: 'pointer',
                }}>
                  <I size={18}/> {label}
                </div>
              ))}
            </div>
          </div>

          {/* Tipo */}
          <div>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.2, color: c.textDim, textTransform: 'uppercase', marginBottom: 10 }}>Tipo</div>
            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
              {['VTV / RTO', 'Cédula azul', 'Patente', 'Otro'].map((t, i) => (
                <Pill key={t} bg={i === 0 ? c.mango : c.surface} color={i === 0 ? '#fff' : c.text} style={{
                  padding: '8px 14px', fontSize: 13, textTransform: 'none', letterSpacing: 0,
                  border: i === 0 ? 'none' : `1px solid ${c.divider}`,
                }}>{t}</Pill>
              ))}
            </div>
          </div>

          {/* Vehículo */}
          <div>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.2, color: c.textDim, textTransform: 'uppercase', marginBottom: 10 }}>¿De qué vehículo?</div>
            <div style={{
              background: c.surface, border: `1px solid ${c.divider}`, borderRadius: 16,
              padding: 14, display: 'flex', alignItems: 'center', gap: 12,
            }}>
              <Icons.car size={20} color={c.mango}/>
              <div style={{ flex: 1 }}>
                <div style={{ fontFamily: FONTS.mono, fontSize: 13.5, fontWeight: 600, letterSpacing: 1, color: c.text }}>AE 428 LM</div>
                <div style={{ fontSize: 12, color: c.textDim }}>Toyota Corolla 2021</div>
              </div>
              <Icons.chevDn size={18} color={c.textDim}/>
            </div>
          </div>

          {/* Fecha */}
          <div>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.2, color: c.textDim, textTransform: 'uppercase', marginBottom: 10 }}>Vence el</div>
            <Card padding={20} style={{ textAlign: 'center', background: c.mangoClaro, border: `1px solid ${c.mango}` }}>
              <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.4, color: c.mango, textTransform: 'uppercase' }}>Junio 2026</div>
              <div style={{ fontFamily: FONTS.display, fontSize: 56, fontWeight: 700, color: c.mango, lineHeight: 1, marginTop: 4, letterSpacing: -2 }}>12</div>
              <div style={{ fontSize: 13, color: c.text, marginTop: 4, fontWeight: 500 }}>viernes</div>
            </Card>
          </div>

          {/* Avisar */}
          <div>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.2, color: c.textDim, textTransform: 'uppercase', marginBottom: 10 }}>Avisame antes</div>
            <div style={{ display: 'flex', gap: 8 }}>
              {['30 días', '15 días', '7 días', 'El día'].map((opt, i) => (
                <div key={opt} style={{
                  flex: 1, padding: '10px 0', borderRadius: 12,
                  background: i === 1 ? c.text : c.surface,
                  color: i === 1 ? c.bg : c.textMid,
                  border: `1px solid ${i === 1 ? c.text : c.divider}`,
                  textAlign: 'center', fontSize: 12, fontWeight: 600, cursor: 'pointer',
                }}>{opt}</div>
              ))}
            </div>
          </div>

          <div style={{ height: 4 }}/>
          <MButton variant="primary" size="lg" onClick={onSave}>Guardar recordatorio</MButton>
        </div>
      </div>
    </Screen>
  );
}

function Toggle({ on }) {
  const { c } = useTheme();
  return (
    <div style={{
      width: 38, height: 22, borderRadius: 14,
      background: on ? c.mango : c.surfaceAlt, position: 'relative',
      transition: 'background .2s', flexShrink: 0,
    }}>
      <div style={{
        position: 'absolute', top: 2, left: on ? 18 : 2,
        width: 18, height: 18, borderRadius: '50%', background: '#fff',
        transition: 'left .2s', boxShadow: '0 1px 3px rgba(0,0,0,0.18)',
      }}/>
    </div>
  );
}

// ─── Screen frame helper ────────────────────────────────────────
function Screen({ children, onBack, title, action, topBg }) {
  const { c } = useTheme();
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minHeight: '100%', background: c.bg }}>
      <div style={{ background: topBg ?? c.bg }}>
        <ScreenTop onBack={onBack} title={title} action={action}/>
      </div>
      <div style={{ flex: 1 }}>{children}</div>
    </div>
  );
}

Object.assign(window, {
  Screen, ScreenDocumentacion, ScreenDetallePoliza,
  ScreenSiniestroInstructions, ScreenSiniestroForm,
  ScreenRecordatorios, ScreenRecordatorioNew,
  Toggle, Field, ActionTile, DataPt,
});
