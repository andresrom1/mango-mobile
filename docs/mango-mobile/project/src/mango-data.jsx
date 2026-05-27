// mango-data.jsx — v2 · auto-only, global PAS

// One PAS for the whole client (per spec note: "El PAS es siempre el mismo para cada cliente.")
const PAS = {
  id: 'lucia', name: 'Lucía Fernández', initials: 'LF',
  matricula: '88.241', phone: '+5491156782341',
  yearsWithMango: 3,
};

const POLIZAS = [
  {
    id: 'p1',
    label: 'Toyota Corolla 2021',
    asset: 'AE 428 LM',
    brand: 'Toyota', model: 'Corolla', year: 2021,
    company: 'La Caja Seguros',
    coverage: 'Todo riesgo C',
    coverageDetail: 'Daños totales + parciales + robo',
    sumAsegurada: 14_200_000,
    cuota: 78_450,
    cuotaDue: '2026-06-04',
    polizaNumber: '14-002 / 8472-3',
    inicio: '2025-12-15',
    vigencia: '2026-12-15',
    vtv: '2026-06-12',
    color: 'Gris plata',
    motor: '1.8L · Híbrido',
  },
  {
    id: 'p3',
    label: 'Ford Ranger 2019',
    asset: 'PD 389 XR',
    brand: 'Ford', model: 'Ranger', year: 2019,
    company: 'Sancor Seguros',
    coverage: 'Intermedia B',
    coverageDetail: 'Daños parciales + robo total',
    sumAsegurada: 19_800_000,
    cuota: 64_300,
    cuotaDue: '2026-06-22',
    polizaNumber: 'SC-44102 / B',
    inicio: '2025-09-08',
    vigencia: '2026-09-08',
    vtv: '2026-08-30',
    color: 'Azul mediterráneo',
    motor: '3.2L · Diesel',
  },
];

const CONTACTOS = [
  { id: 'c1', name: 'Carolina Méndez', rel: 'Pareja',   phone: '+5491134892101', initials: 'CM' },
  { id: 'c2', name: 'Patricia Iglesias', rel: 'Mamá',   phone: '+5491145678923', initials: 'PI' },
  { id: 'c3', name: 'Diego Suárez',     rel: 'Amigo',    phone: '+5491167234589', initials: 'DS' },
];

const ALERTA_ACTIVA = {
  id: 'urn:oid:2.49.0.1.32.0.2026.05.26.18.05.00',
  event: 'TORMENTAS FUERTES · CAÍDA DE GRANIZO',
  severity: 'Severe',
  severityLabel: 'AVISO NARANJA',
  area: 'CABA · José C. Paz · San Miguel · Pilar',
  expires: '2026-05-26T22:30:00-03:00',
  emitted: '2026-05-26T17:48:00-03:00',
  instruction: 'Tormenta con granizo aproximándose. Movete a cubierto en los próximos 40 minutos.',
  windowMinutes: 40,
};

const USER = {
  name: 'Tomás Iglesias',
  firstName: 'Tomás',
  initials: 'TI',
  email: 'tomas.iglesias@gmail.com',
  phone: '+5491167923812',
  dni: '34.882.107',
  licencia: { num: '34.882.107', clase: 'B1', vence: '2027-02-14' },
  miembroDesde: 'Marzo 2025',
};

// ─── Recordatorios (Fase 1 — configurables) ───────────────────
const RECORDATORIOS = [
  { id: 'r1', cat: 'cliente', kind: 'licencia',  title: 'Licencia de conducir',           date: '2027-02-14', notify: 30, on: true },
  { id: 'r2', cat: 'veh',     polizaId: 'p1', kind: 'cuota',    title: 'Cuota junio · Corolla',           date: '2026-06-04', notify: 7,  on: true, auto: true },
  { id: 'r3', cat: 'veh',     polizaId: 'p1', kind: 'vtv',      title: 'VTV — AE 428 LM',             date: '2026-06-12', notify: 15, on: true },
  { id: 'r4', cat: 'veh',     polizaId: 'p3', kind: 'cuota',    title: 'Cuota junio · Ranger',            date: '2026-06-22', notify: 7,  on: true, auto: true },
  { id: 'r5', cat: 'veh',     polizaId: 'p3', kind: 'vtv',      title: 'VTV — PD 389 XR',             date: '2026-08-30', notify: 30, on: false },
  { id: 'r6', cat: 'veh',     polizaId: 'p3', kind: 'vigencia', title: 'Vencimiento póliza · Ranger',     date: '2026-09-08', notify: 30, on: true,  auto: true },
];

// ─── Cuenta compartida (por vehículo) ─────────────────────────
const COMPARTIDA = [
  { polizaId: 'p1', conductores: [
    { name: 'Carolina Méndez', rel: 'Pareja', phone: '+5491134892101', since: '2025-12-20', initials: 'CM' },
  ]},
  { polizaId: 'p3', conductores: [
    { name: 'Mateo Iglesias', rel: 'Hermano', phone: '+5491168923471', since: '2025-04-10', initials: 'MI' },
  ]},
];

Object.assign(window, { PAS, POLIZAS, CONTACTOS, ALERTA_ACTIVA, USER, RECORDATORIOS, COMPARTIDA });
