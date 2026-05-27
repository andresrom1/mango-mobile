// mango-home.jsx — v2 NOIR · departures-board home

function nextEventForPoliza(p) {
  const evs = [
    { kind: 'cuota', label: 'Cuota junio', detail: `$ ${p.cuota.toLocaleString('es-AR')}`, date: p.cuotaDue },
    { kind: 'vtv',   label: 'VTV',         detail: 'Verificación técnica',                date: p.vtv },
    { kind: 'pol',   label: 'Vigencia',   detail: 'Renovación automática',                 date: p.vigencia },
  ].filter((e) => e.date);
  evs.sort((a, b) => new Date(a.date) - new Date(b.date));
  return evs[0];
}

function allEventsForPoliza(p) {
  const evs = [
    p.cuotaDue && { kind: 'cuota', label: 'Cuota',     date: p.cuotaDue },
    p.vtv      && { kind: 'vtv',   label: 'VTV',       date: p.vtv },
    { kind: 'pol', label: 'Vigencia', date: p.vigencia },
  ].filter(Boolean);
  evs.sort((a, b) => new Date(a.date) - new Date(b.date));
  return evs;
}

// ════════════════════════════════════════════════════════════════
// HOME v2 — NOIR
// ════════════════════════════════════════════════════════════════
function HomeNoir({ onOpenPoliza, onOpenPAS, onOpenDocs, onOpenRec, onOpenCompartida, onOpenContactos, layout = 'departures' }) {
  const { c, type } = useTheme();

  // Most urgent across all pólizas
  const allWithNext = POLIZAS.map((p) => ({ ...p, _next: nextEventForPoliza(p) }))
    .sort((a, b) => new Date(a._next.date) - new Date(b._next.date));
  const hero = allWithNext[0];
  const heroDays = daysUntil(hero._next.date);

  return (
    <div style={{ padding: '0 0 32px', display: 'flex', flexDirection: 'column' }}>
      {/* ─── AGENDA · today's date ─────────────────────────── */}
      <div style={{ padding: '4px 22px 14px' }}>
        <HairlineHeader overline="26.05.2026" label="Lunes" action={
          <MonoLine size={10} dim>SEM 22</MonoLine>
        }/>
      </div>

      {/* ─── HERO · próximo vencimiento ─────────────────────── */}
      <div style={{ padding: '6px 22px 14px', position: 'relative' }}>
        <Overline>Próximo vencimiento</Overline>

        <div style={{
          marginTop: 14, display: 'flex', alignItems: 'flex-end',
          gap: 6,
        }}>
          {/* Giant Mango number */}
          <div style={{
            fontFamily: FONTS.display, fontSize: 200, lineHeight: 0.82,
            letterSpacing: -8, color: c.mango, fontWeight: 400,
            marginLeft: -8,
          }}>{heroDays}</div>

          {/* "días" inline, italic, sitting right next to the number */}
          <div style={{
            fontFamily: FONTS.display, fontStyle: 'italic',
            fontSize: 32, color: c.paperDim,
            paddingBottom: 26, letterSpacing: -0.4,
          }}>{heroDays === 1 ? 'día' : 'días'}</div>
        </div>

        {/* Thick mango underline */}
        <div style={{ height: 2, background: c.mango, width: 78, marginTop: 4 }}/>

        {/* meta */}
        <div style={{ marginTop: 14, display: 'grid', gridTemplateColumns: 'auto 1fr', columnGap: 14, rowGap: 8, alignItems: 'baseline' }}>
          <span style={{ fontFamily: FONTS.mono, fontSize: 10, color: c.paperDim, letterSpacing: 1.4 }}>EVENTO</span>
          <span style={{ fontFamily: FONTS.ui, fontSize: 14, color: c.paper, fontWeight: 600 }}>
            {hero._next.label} · {hero._next.detail}
          </span>
          <span style={{ fontFamily: FONTS.mono, fontSize: 10, color: c.paperDim, letterSpacing: 1.4 }}>FECHA</span>
          <MonoLine size={13}>{fmtDate(hero._next.date)}</MonoLine>
          <span style={{ fontFamily: FONTS.mono, fontSize: 10, color: c.paperDim, letterSpacing: 1.4 }}>VEHÍCULO</span>
          <div style={{ display: 'flex', alignItems: 'baseline', gap: 8 }}>
            <MonoLine size={13} color={c.paper}>{spacedPatente(hero.asset)}</MonoLine>
            <span style={{ fontSize: 11, color: c.paperDim }}>· {hero.brand} {hero.model}</span>
          </div>
        </div>

        {/* CTA row */}
        <div style={{ marginTop: 18, display: 'flex', gap: 8 }}>
          <OutlinePill onClick={() => onOpenPoliza?.(hero.id)}>
            Ver póliza →
          </OutlinePill>
        </div>
      </div>

      {/* ─── TUS PÓLIZAS ──────────────────────────────────────── */}
      <div style={{ padding: '14px 22px 0' }}>
        <HairlineHeader label="Tus pólizas" count={POLIZAS.length}/>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column' }}>
        {POLIZAS.map((p, i) => (
          <PolizaBlock key={p.id} p={p} idx={i + 1} onClick={() => onOpenPoliza?.(p.id)}/>
        ))}
      </div>

      {/* ─── TU PRODUCTOR ───────────────────────────────────── */}
      <div style={{ padding: '24px 22px 0' }}>
        <HairlineHeader label="Tu productor"/>
      </div>
      <PASBlock onOpen={onOpenPAS}/>

      {/* ─── OTROS · index editorial ─────────────────────────── */}
      <div style={{ padding: '32px 22px 0' }}>
        <HairlineHeader label="Otros"/>
      </div>
      <HomeIndexRow num="01" label="Documentos"               onClick={onOpenDocs}/>
      <HomeIndexRow num="02" label="Recordatorios"            onClick={onOpenRec}/>
      <HomeIndexRow num="03" label="Cuenta compartida"        onClick={onOpenCompartida}/>
      <HomeIndexRow num="04" label="Contactos de emergencia"  onClick={onOpenContactos}/>

      {/* ─── BLEED FOOTER ────────────────────────────────────── */}
      <div style={{ padding: '40px 22px 12px', display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
        <span style={{ fontFamily: FONTS.display, fontStyle: 'italic', fontSize: 16, color: c.paperDim }}>
          un cliente · una persona
        </span>
        <MonoLine size={10} dim>M·24·05·26</MonoLine>
      </div>
    </div>
  );
}

// ─── PolizaBlock — one policy as an editorial block ────────────
function PolizaBlock({ p, idx, onClick }) {
  const { c, type } = useTheme();
  const events = allEventsForPoliza(p);
  return (
    <div onClick={onClick} style={{
      padding: '20px 22px 22px', cursor: 'pointer', position: 'relative',
      borderBottom: `1px solid ${c.hairline}`,
    }}>
      {/* index number, top-left, mono */}
      <div style={{ display: 'flex', alignItems: 'baseline', gap: 12 }}>
        <span style={{ fontFamily: FONTS.mono, fontSize: 18, color: c.paperDim, letterSpacing: 2 }}>
          {String(idx).padStart(2, '0')}
        </span>
        <span style={{ flex: 1, fontFamily: FONTS.ui, fontSize: 11, color: c.paperDim, letterSpacing: 2, textTransform: 'uppercase' }}>
          {p.brand} {p.model} {p.year}
        </span>
        <Icons.chev size={14} color={c.paperDim}/>
      </div>

      {/* PATENTE — the BIG identifier */}
      <div style={{
        marginTop: 8, fontFamily: FONTS.mono, fontWeight: 500,
        fontSize: 36, letterSpacing: 4, color: c.paper, lineHeight: 1,
      }}>
        {spacedPatente(p.asset)}
      </div>

      {/* Meta strip */}
      <div style={{ marginTop: 14, display: 'flex', gap: 22, flexWrap: 'wrap' }}>
        <div>
          <Overline>Vigente hasta</Overline>
          <div style={{ marginTop: 4 }}>
            <MonoLine size={13}>{fmtDate(p.vigencia)}</MonoLine>
          </div>
        </div>
        <div>
          <Overline>Compañía</Overline>
          <div style={{ marginTop: 4, fontFamily: FONTS.ui, fontSize: 13, color: c.paper, fontWeight: 500 }}>
            {p.company.replace(' Seguros', '')}
          </div>
        </div>
        <div>
          <Overline>Cobertura</Overline>
          <div style={{ marginTop: 4, fontFamily: FONTS.ui, fontSize: 13, color: c.paper, fontWeight: 500 }}>
            {p.coverage}
          </div>
        </div>
      </div>

      {/* Próximos eventos */}
      <div style={{ marginTop: 16, display: 'flex', gap: 8, flexWrap: 'wrap' }}>
        {events.slice(0, 3).map((e) => {
          const d = daysUntil(e.date);
          const isUrgent = d <= 21;
          return (
            <div key={e.kind} style={{
              display: 'flex', alignItems: 'center', gap: 6,
              padding: '6px 12px', borderRadius: 999,
              border: `1px solid ${c.hairline}`,
              fontFamily: FONTS.ui, fontSize: 11,
            }}>
              <span style={{
                fontFamily: FONTS.display, fontSize: 17, lineHeight: 1, fontWeight: 500,
                color: isUrgent ? c.mango : c.paper, letterSpacing: -0.5,
              }}>{d}</span>
              <span style={{ color: c.paperDim, letterSpacing: 1, textTransform: 'uppercase', fontSize: 10 }}>d</span>
              <span style={{ color: c.paperDim, letterSpacing: 0.4 }}>{e.label}</span>
            </div>
          );
        })}
      </div>
    </div>
  );
}

// ─── PASBlock — productor as a single editorial figure ───────────
function PASBlock({ onOpen }) {
  const { c, type } = useTheme();
  return (
    <div onClick={onOpen} style={{
      padding: '22px 22px 4px',
      cursor: onOpen ? 'pointer' : 'default',
    }}>
      <div style={{ display: 'flex', alignItems: 'flex-end', gap: 18 }}>
        {/* Avatar — outlined circle with initials in serif */}
        <div style={{
          width: 80, height: 80, borderRadius: '50%',
          border: `1px solid ${c.hairlineStrong}`,
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          flexShrink: 0,
        }}>
          <span style={{ fontFamily: FONTS.display, fontSize: 32, fontWeight: 400, color: c.paper, letterSpacing: -1 }}>
            {PAS.initials}
          </span>
        </div>
        <div style={{ flex: 1, paddingBottom: 4 }}>
          <Overline>Productor asesor</Overline>
          <div style={{
            fontFamily: FONTS.display, fontSize: 28, fontWeight: 400,
            color: c.paper, marginTop: 4, letterSpacing: -0.5, lineHeight: 1,
          }}>{PAS.name}</div>
          <div style={{ marginTop: 6 }}>
            <MonoLine size={11} dim>Mat. {PAS.matricula} · {PAS.yearsWithMango} años</MonoLine>
          </div>
        </div>
      </div>

      {/* Contact row */}
      <div style={{ marginTop: 18, display: 'flex', gap: 8 }}>
        <OutlinePill size="lg" style={{ flex: 1 }}>
          <Icons.phone size={14}/>
          Llamar
        </OutlinePill>
        <OutlinePill size="lg" filled style={{ flex: 1, background: c.paper, color: c.ink, border: 'none' }}>
          <Icons.wapp size={14} color={c.ink}/>
          WhatsApp
        </OutlinePill>
      </div>
    </div>
  );
}

Object.assign(window, {
  HomeNoir, PolizaBlock, PASBlock,
  nextEventForPoliza, allEventsForPoliza,
});

// ─── HomeIndexRow — editorial link row at home bottom ─────────
function HomeIndexRow({ num, label, onClick }) {
  const { c } = useTheme();
  return (
    <div onClick={onClick} style={{
      padding: '16px 22px',
      borderTop: `1px solid ${c.hairline}`,
      display: 'flex', alignItems: 'center', gap: 18,
      cursor: 'pointer',
    }}>
      <span style={{ fontFamily: FONTS.mono, fontSize: 11, color: c.paperDim, letterSpacing: 1.8 }}>{num}</span>
      <span style={{ flex: 1, fontFamily: FONTS.display, fontSize: 22, fontWeight: 400, color: c.paper, letterSpacing: -0.4 }}>{label}</span>
      <Icons.chev size={16} color={c.paperDim}/>
    </div>
  );
}
Object.assign(window, { HomeIndexRow });
