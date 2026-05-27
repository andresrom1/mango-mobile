// mango-home.jsx — Home (stack de pólizas) · the hero of the deliverable.
// 3 variants: tipografico, editorial, dashboard.

// ─── Shared helpers ───────────────────────────────────────────

function kindGlyph(kind) {
  return kind === 'home' ? Icons.home : kind === 'bike' ? Icons.bike : Icons.car;
}

function nextEventForPoliza(p) {
  // Pick the soonest upcoming event for the card (cuota / VTV / vigencia).
  const evs = [
    { kind: 'cuota',     label: 'Cuota',     date: p.cuotaDue },
    p.vtv && { kind: 'vtv', label: 'VTV', date: p.vtv },
    { kind: 'vigencia',  label: 'Vencimiento póliza', date: p.vigencia },
  ].filter(Boolean);
  evs.sort((a, b) => new Date(a.date) - new Date(b.date));
  return evs[0];
}

// Stoplight color by days
function urgencyColor(theme, days) {
  if (days < 0) return theme.c.bad;
  if (days <= 7) return theme.c.mango;
  if (days <= 21) return theme.c.warn;
  return theme.c.ok;
}

// ════════════════════════════════════════════════════════════════
// VARIANT A — Tipográfico
// Big serif day-counts. Each card is its own "page", stacked vertically.
// Mood: editorial calm, confident.
// ════════════════════════════════════════════════════════════════
function HomeTipografico({ onOpenPoliza, onTriggerSiniestro, onOpenHelp }) {
  const theme = useTheme();
  const { c, d } = theme;
  const polizas = POLIZAS.map((p) => ({ ...p, _next: nextEventForPoliza(p) }))
    .sort((a, b) => new Date(a._next.date) - new Date(b._next.date));

  return (
    <div style={{ padding: '8px 18px 28px', display: 'flex', flexDirection: 'column', gap: 18 }}>
      {/* Greeting */}
      <div style={{ padding: '8px 4px 0' }}>
        <div style={{ fontSize: 12, fontWeight: 600, letterSpacing: 1.6, color: c.textDim, textTransform: 'uppercase' }}>
          Buen día, Tomás
        </div>
        <div style={{ fontFamily: FONTS.display, fontSize: 30, fontWeight: 700, color: c.text, lineHeight: 1.1, letterSpacing: -0.8, marginTop: 6 }}>
          Tu patrimonio,<br/>cubierto en {polizas.length} pólizas.
        </div>
      </div>

      {/* Emergency tile — moved to top per UX */}
      <EmergencyTile onSiniestro={onTriggerSiniestro} onHelp={onOpenHelp}/>

      {/* Cards stack */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
        {polizas.map((p) => {
          const days = daysUntil(p._next.date);
          const KindIc = kindGlyph(p.kind);
          const urgC = urgencyColor(theme, days);
          return (
            <div key={p.id} onClick={() => onOpenPoliza?.(p.id)} style={{
              background: c.surface, borderRadius: d.bigR, overflow: 'hidden',
              border: `1px solid ${c.divider}`, cursor: 'pointer',
              boxShadow: '0 1px 0 ' + c.divider,
            }}>
              {/* top row */}
              <div style={{ padding: `${d.pad}px ${d.pad}px 4px`, display: 'flex', alignItems: 'flex-start', gap: 12 }}>
                <div style={{ width: 44, height: 44, borderRadius: 14, background: c.mangoClaro, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <KindIc size={22} color={c.mango}/>
                </div>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.4, color: c.textDim, textTransform: 'uppercase' }}>
                    {p.kind === 'auto' ? 'Automotor' : p.kind === 'home' ? 'Hogar' : 'Moto'} · {p.company}
                  </div>
                  <div style={{ fontFamily: FONTS.ui, fontSize: 17, fontWeight: 600, color: c.text, marginTop: 3 }}>
                    {p.label}
                  </div>
                </div>
                <Icons.chev size={18} color={c.textDim}/>
              </div>

              {/* Identifier */}
              <div style={{ padding: `2px ${d.pad}px 4px`, display: 'flex', alignItems: 'center', gap: 8 }}>
                <span style={{ fontFamily: FONTS.mono, fontSize: 13.5, fontWeight: 600, color: c.textMid, letterSpacing: 1 }}>
                  {p.asset}
                </span>
                <span style={{ fontFamily: FONTS.ui, fontSize: 12, color: c.textDim }}>· {p.coverage.split(' ').slice(-2).join(' ')}</span>
              </div>
              {/* Vigencia */}
              <div style={{ padding: `0 ${d.pad}px 4px`, fontSize: 11.5, color: c.textDim, fontFamily: FONTS.ui }}>
                Vigente hasta <span style={{ color: c.textMid, fontWeight: 600 }}>{fmtDate(p.vigencia)}</span>
              </div>

              {/* Big day-count */}
              <div style={{ padding: `${d.pad}px ${d.pad}px`, display: 'flex', alignItems: 'flex-end', gap: 14, borderTop: `1px solid ${c.divider}`, marginTop: 8 }}>
                <div style={{ flex: 1 }}>
                  <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.4, color: c.textDim, textTransform: 'uppercase' }}>
                    Próximo · {p._next.label}
                  </div>
                  <div style={{ display: 'flex', alignItems: 'baseline', gap: 8, marginTop: 4 }}>
                    <span style={{
                      fontFamily: FONTS.display, fontSize: 56, fontWeight: 700,
                      lineHeight: 0.9, letterSpacing: -2,
                      color: urgC,
                    }}>{Math.max(days, 0)}</span>
                    <span style={{ fontFamily: FONTS.display, fontStyle: 'italic', fontSize: 18, color: c.textMid }}>
                      {days === 1 ? 'día' : 'días'}
                    </span>
                  </div>
                  <div style={{ fontSize: 12, color: c.textDim, marginTop: 4, fontFamily: FONTS.ui }}>
                    {fmtDate(p._next.date)}
                  </div>
                </div>
              </div>

              {/* PAS row */}
              <div style={{ padding: `0 ${d.pad}px ${d.pad}px` }}>
                <PASContactRow pas={p.pas}/>
              </div>
            </div>
          );
        })}
      </div>

      {/* Emergency tile */}
      <EmergencyTile onSiniestro={onTriggerSiniestro} onHelp={onOpenHelp}/>
    </div>
  );
}

// ════════════════════════════════════════════════════════════════
// VARIANT B — Editorial featured
// Magazine-like: the soonest-due policy is huge, with PAS as portrait.
// Others below as compact strips.
// ════════════════════════════════════════════════════════════════
function HomeEditorial({ onOpenPoliza, onTriggerSiniestro, onOpenHelp }) {
  const theme = useTheme();
  const { c, d } = theme;
  const polizas = POLIZAS.map((p) => ({ ...p, _next: nextEventForPoliza(p) }))
    .sort((a, b) => new Date(a._next.date) - new Date(b._next.date));
  const hero = polizas[0];
  const rest = polizas.slice(1);
  const heroDays = daysUntil(hero._next.date);
  const HeroKind = kindGlyph(hero.kind);

  return (
    <div style={{ padding: '4px 0 28px' }}>
      {/* Greeting overline */}
      <div style={{ padding: '6px 22px 18px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <div>
          <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.6, color: c.textDim, textTransform: 'uppercase' }}>
            Lunes 26 · Mayo
          </div>
          <div style={{ fontFamily: FONTS.display, fontSize: 22, fontWeight: 700, color: c.text, letterSpacing: -0.4, marginTop: 4 }}>
            Hola, Tomás.
          </div>
        </div>
        <Avatar initials="TI" color={c.navy} size={42}/>
      </div>

      {/* Emergency tile — top priority access */}
      <div style={{ padding: '0 18px 18px' }}>
        <EmergencyTile onSiniestro={onTriggerSiniestro} onHelp={onOpenHelp}/>
      </div>

      {/* HERO card */}
      <div onClick={() => onOpenPoliza?.(hero.id)} style={{
        margin: '0 18px', borderRadius: d.bigR, overflow: 'hidden',
        background: c.navy, color: '#fff', cursor: 'pointer',
        boxShadow: '0 20px 50px rgba(15,27,53,0.25)',
        position: 'relative',
      }}>
        {/* Decorative mango glyph */}
        <div style={{ position: 'absolute', right: -40, top: -30, opacity: 0.16 }}>
          <MangoMark size={200} color={c.mango}/>
        </div>
        <div style={{ padding: '22px 22px 18px', position: 'relative' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            <div style={{ width: 8, height: 8, borderRadius: '50%', background: c.mango, boxShadow: `0 0 12px ${c.mango}` }}/>
            <span style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.6, textTransform: 'uppercase', opacity: 0.7 }}>
              Próximo vencimiento
            </span>
          </div>
          <div style={{ display: 'flex', alignItems: 'baseline', gap: 10, marginTop: 14 }}>
            <span style={{ fontFamily: FONTS.display, fontSize: 92, fontWeight: 700, lineHeight: 0.85, letterSpacing: -3, color: c.mango }}>
              {heroDays}
            </span>
            <span style={{ fontFamily: FONTS.display, fontStyle: 'italic', fontSize: 22, opacity: 0.85 }}>
              {heroDays === 1 ? 'día' : 'días'}
            </span>
          </div>
          <div style={{ fontFamily: FONTS.ui, fontSize: 14, opacity: 0.8, marginTop: 8 }}>
            {hero._next.label} · {fmtDate(hero._next.date)}
          </div>
        </div>

        {/* Body */}
        <div style={{ padding: '14px 22px 18px', borderTop: '1px solid rgba(255,255,255,0.1)' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <HeroKind size={18} color={c.mango}/>
            <span style={{ fontFamily: FONTS.mono, fontSize: 14, fontWeight: 600, letterSpacing: 1 }}>
              {hero.asset}
            </span>
            <span style={{ opacity: 0.5, fontSize: 13 }}>· {hero.label}</span>
          </div>
          <div style={{ marginTop: 4, fontSize: 12.5, opacity: 0.65 }}>
            {hero.company} · {hero.coverage}
          </div>
        </div>

        {/* PAS */}
        <div style={{ padding: '0 14px 14px' }}>
          <PASContactRow pas={hero.pas} dark/>
        </div>
      </div>

      {/* "Otras coberturas" rule */}
      <div style={{ display: 'flex', alignItems: 'center', gap: 12, padding: '26px 22px 12px' }}>
        <span style={{ fontFamily: FONTS.display, fontStyle: 'italic', fontSize: 15, color: c.textMid }}>
          Otras coberturas
        </span>
        <div style={{ flex: 1, height: 1, background: c.divider }}/>
        <span style={{ fontSize: 11, color: c.textDim, fontFamily: FONTS.mono }}>{rest.length}</span>
      </div>

      {/* Strip cards */}
      <div style={{ padding: '0 18px', display: 'flex', flexDirection: 'column', gap: 10 }}>
        {rest.map((p) => {
          const days = daysUntil(p._next.date);
          const Kind = kindGlyph(p.kind);
          const urgC = urgencyColor(theme, days);
          return (
            <div key={p.id} onClick={() => onOpenPoliza?.(p.id)} style={{
              background: c.surface, borderRadius: 22, padding: '14px 16px',
              border: `1px solid ${c.divider}`, cursor: 'pointer',
              display: 'flex', alignItems: 'center', gap: 14,
            }}>
              <div style={{ width: 44, height: 44, borderRadius: 14, background: c.surfaceAlt, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <Kind size={20} color={c.text}/>
              </div>
              <div style={{ flex: 1, minWidth: 0 }}>
                <div style={{ fontFamily: FONTS.mono, fontSize: 12.5, fontWeight: 600, letterSpacing: 0.8, color: c.text }}>
                  {p.asset}
                </div>
                <div style={{ fontSize: 12, color: c.textDim, marginTop: 1 }}>
                  {p.label} · vence {fmtDate(p.vigencia)}
                </div>
              </div>
              <div style={{ textAlign: 'right' }}>
                <div style={{ fontFamily: FONTS.display, fontSize: 28, fontWeight: 700, lineHeight: 1, color: urgC, letterSpacing: -1 }}>
                  {days}
                </div>
                <div style={{ fontSize: 10.5, color: c.textDim, fontFamily: FONTS.mono, letterSpacing: 0.5, textTransform: 'uppercase' }}>
                  d · {p._next.label.toLowerCase()}
                </div>
              </div>
            </div>
          );
        })}
      </div>

      
    </div>
  );
}

// ════════════════════════════════════════════════════════════════
// VARIANT C — Dashboard (status-led)
// Compact rows w/ status band on the left. Summary header up top.
// Mood: control panel, all visible at once.
// ════════════════════════════════════════════════════════════════
function HomeDashboard({ onOpenPoliza, onTriggerSiniestro, onOpenHelp }) {
  const theme = useTheme();
  const { c, d } = theme;
  const polizas = POLIZAS.map((p) => ({ ...p, _next: nextEventForPoliza(p) }))
    .sort((a, b) => new Date(a._next.date) - new Date(b._next.date));
  const soonest = daysUntil(polizas[0]._next.date);

  return (
    <div style={{ padding: '6px 18px 28px', display: 'flex', flexDirection: 'column', gap: 16 }}>
      {/* Summary header */}
      <div style={{
        background: c.surface, borderRadius: d.bigR, padding: d.pad,
        border: `1px solid ${c.divider}`,
      }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
          <div>
            <div style={{ fontSize: 11, fontWeight: 600, letterSpacing: 1.4, color: c.textDim, textTransform: 'uppercase' }}>
              Tu cartera, hoy
            </div>
            <div style={{ fontFamily: FONTS.display, fontSize: 24, fontWeight: 700, color: c.text, marginTop: 6, letterSpacing: -0.4, lineHeight: 1.1 }}>
              Hola Tomás. <span style={{ color: c.mango }}>Todo en orden.</span>
            </div>
          </div>
          <Avatar initials="TI" color={c.navy} size={40}/>
        </div>
        {/* Stat strip */}
        <div style={{ display: 'flex', gap: 12, marginTop: 16, paddingTop: 14, borderTop: `1px solid ${c.divider}` }}>
          <Stat n={polizas.length}  label="Pólizas activas"/>
          <div style={{ width: 1, background: c.divider }}/>
          <Stat n={soonest} label="Días al próximo" accent={c.mango}/>
          <div style={{ width: 1, background: c.divider }}/>
          <Stat n="$184k" label="Cuota mensual" tiny/>
        </div>
      </div>

      <EmergencyTile onSiniestro={onTriggerSiniestro} onHelp={onOpenHelp}/>

      {/* Policy list */}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
        {polizas.map((p) => {
          const days = daysUntil(p._next.date);
          const Kind = kindGlyph(p.kind);
          const urgC = urgencyColor(theme, days);
          return (
            <div key={p.id} onClick={() => onOpenPoliza?.(p.id)} style={{
              background: c.surface, borderRadius: d.cardR, cursor: 'pointer',
              border: `1px solid ${c.divider}`,
              display: 'flex', overflow: 'hidden',
            }}>
              <div style={{ width: 5, background: urgC, flexShrink: 0 }}/>
              <div style={{ flex: 1, padding: '14px 16px' }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                  <Kind size={18} color={c.textMid}/>
                  <span style={{ fontFamily: FONTS.mono, fontSize: 13.5, fontWeight: 600, letterSpacing: 1, color: c.text }}>
                    {p.asset}
                  </span>
                  <Pill bg={c.surfaceAlt} color={c.textMid} style={{ marginLeft: 'auto' }}>{p.kind === 'auto' ? 'Auto' : 'Hogar'}</Pill>
                </div>
                <div style={{ fontSize: 13, color: c.textMid, marginTop: 4 }}>
                  {p.label} · {p.company}
                </div>
                <div style={{ fontSize: 11, color: c.textDim, marginTop: 2, fontFamily: FONTS.ui }}>
                  Vigente hasta {fmtDate(p.vigencia)}
                </div>
                <div style={{ display: 'flex', alignItems: 'center', gap: 14, marginTop: 12, paddingTop: 12, borderTop: `1px dashed ${c.divider}` }}>
                  <Avatar initials={p.pas.initials} color={p.pas.tone} size={30}/>
                  <div style={{ flex: 1, minWidth: 0 }}>
                    <div style={{ fontSize: 12, color: c.textDim }}>PAS · {p.pas.name.split(' ')[0]}</div>
                    <div style={{ fontSize: 13, fontWeight: 600, color: c.text }}>{p._next.label}</div>
                  </div>
                  <div style={{ textAlign: 'right' }}>
                    <div style={{ fontFamily: FONTS.display, fontSize: 22, fontWeight: 700, color: urgC, lineHeight: 1 }}>
                      {days}d
                    </div>
                    <div style={{ fontSize: 10.5, color: c.textDim, fontFamily: FONTS.mono, letterSpacing: 0.4 }}>
                      {fmtDate(p._next.date).slice(0, 5)}
                    </div>
                  </div>
                  <button style={iconBtn('#fff', c.ok)}><Icons.wapp size={16}/></button>
                </div>
              </div>
            </div>
          );
        })}
      </div>

      <EmergencyTile onSiniestro={onTriggerSiniestro} onHelp={onOpenHelp}/>
    </div>
  );
}

function Stat({ n, label, accent, tiny }) {
  const { c } = useTheme();
  return (
    <div style={{ flex: 1 }}>
      <div style={{
        fontFamily: FONTS.display, fontWeight: 700,
        fontSize: tiny ? 24 : 30, lineHeight: 0.95, letterSpacing: -1,
        color: accent ?? c.text,
      }}>{n}</div>
      <div style={{ fontSize: 11, color: c.textDim, marginTop: 4, letterSpacing: 0.3 }}>{label}</div>
    </div>
  );
}

// ─── Emergency tile (shared across variants) ─────────────────
function EmergencyTile({ onSiniestro, onHelp }) {
  const { c, d } = useTheme();
  return (
    <div style={{ display: 'flex', gap: 10 }}>
      <div onClick={onSiniestro} style={{
        flex: 1, background: c.mango, color: '#fff', borderRadius: d.cardR,
        padding: '14px 16px', cursor: 'pointer',
        boxShadow: '0 10px 24px rgba(255,107,0,0.3)',
      }}>
        <Icons.alert size={22} color="#fff"/>
        <div style={{ fontFamily: FONTS.display, fontSize: 18, fontWeight: 700, marginTop: 6, letterSpacing: -0.3 }}>
          Tuve un siniestro
        </div>
        <div style={{ fontSize: 11.5, opacity: 0.85, marginTop: 2 }}>Llamar al PAS ahora</div>
      </div>
      <div onClick={onHelp} style={{
        flex: 1, background: c.surface, color: c.text, borderRadius: d.cardR,
        padding: '14px 16px', cursor: 'pointer',
        border: `1px solid ${c.divider}`,
      }}>
        <Icons.sos size={22} color={c.bad}/>
        <div style={{ fontFamily: FONTS.display, fontSize: 18, fontWeight: 700, marginTop: 6, letterSpacing: -0.3 }}>
          Necesito ayuda
        </div>
        <div style={{ fontSize: 11.5, color: c.textDim, marginTop: 2 }}>Avisar a mis contactos</div>
      </div>
    </div>
  );
}

Object.assign(window, {
  HomeTipografico, HomeEditorial, HomeDashboard, EmergencyTile,
  nextEventForPoliza, urgencyColor, kindGlyph,
});
