// mango-data.jsx — realistic Argentine demo data.

const PAS = {
  lucia: { id: 'lucia', name: 'Lucía Fernández', initials: 'LF', phone: '+5491156782341', tone: '#FF6B00' },
  martin:{ id: 'martin',name: 'Martín Álvarez',  initials: 'MA', phone: '+5491159823412', tone: '#0F1B35' },
  sofia: { id: 'sofia', name: 'Sofía Romero',    initials: 'SR', phone: '+5491167891245', tone: '#00C48C' },
};

const POLIZAS = [
  {
    id: 'p1',
    kind: 'auto',
    label: 'Toyota Corolla 2021',
    asset: 'AE 428 LM',
    color: '#0F1B35',
    company: 'La Caja Seguros',
    coverage: 'Cobertura todo riesgo C',
    sumAsegurada: 14_200_000,
    cuota: 78_450,
    cuotaDue: '2026-06-04',
    polizaNumber: '14-002 / 8472-3',
    inicio: '2025-12-15',
    vigencia: '2026-12-15',
    vtv: '2026-06-12',
    pas: PAS.lucia,
  },
  {
    id: 'p2',
    kind: 'home',
    label: 'Departamento Palermo',
    asset: 'Honduras 4582 · 4°B',
    color: '#7A5AE0',
    company: 'Federación Patronal',
    coverage: 'Hogar Integral Plus',
    sumAsegurada: 38_500_000,
    cuota: 42_100,
    cuotaDue: '2026-06-10',
    polizaNumber: 'FP-883 / 217-44',
    inicio: '2025-07-01',
    vigencia: '2026-07-01',
    pas: PAS.lucia,
  },
  {
    id: 'p3',
    kind: 'auto',
    label: 'Ford Ranger 2019',
    asset: 'PD 389 XR',
    color: '#1F8A5B',
    company: 'Sancor Seguros',
    coverage: 'Cobertura intermedia B',
    sumAsegurada: 19_800_000,
    cuota: 64_300,
    cuotaDue: '2026-06-22',
    polizaNumber: 'SC-44102 / B',
    inicio: '2025-03-08',
    vigencia: '2026-09-08',
    vtv: '2026-08-30',
    pas: PAS.lucia,
  },
];

const RECORDATORIOS = [
  { id: 'r1', cat: 'cliente', kind: 'licencia', title: 'Licencia de conducir', date: '2027-02-14', notify: 30, on: true },
  { id: 'r2', cat: 'vehiculo', polizaId: 'p1', kind: 'vtv', title: 'VTV — AE 428 LM', date: '2026-06-12', notify: 15, on: true },
  { id: 'r3', cat: 'vehiculo', polizaId: 'p1', kind: 'cuota', title: 'Cuota junio · Corolla', date: '2026-06-04', notify: 7, on: true, auto: true },
  { id: 'r4', cat: 'vehiculo', polizaId: 'p3', kind: 'vtv', title: 'VTV — PD 389 XR', date: '2026-08-30', notify: 30, on: true },
  { id: 'r5', cat: 'vehiculo', polizaId: 'p2', kind: 'vigencia', title: 'Vencimiento póliza Hogar', date: '2026-07-01', notify: 30, on: true, auto: true },
];

const CONTACTOS = [
  { id: 'c1', name: 'Carolina',          rel: 'Pareja',   phone: '+5491134892101', avatar: '#FF6B00' },
  { id: 'c2', name: 'Mamá (Patricia)',   rel: 'Familia',  phone: '+5491145678923', avatar: '#7A5AE0' },
  { id: 'c3', name: 'Diego',             rel: 'Amigo',    phone: '+5491167234589', avatar: '#00C48C' },
];

const COMPARTIDA = [
  { polizaId: 'p1', conductores: [{ name: 'Carolina Méndez', rel: 'Pareja',  phone: '+5491134892101', since: '2025-12-20', initials: 'CM', tone: '#FF6B00' }] },
  { polizaId: 'p2', conductores: [] },
  { polizaId: 'p3', conductores: [{ name: 'Mateo Iglesias', rel: 'Hermano', phone: '+5491168923471', since: '2025-04-10', initials: 'MI', tone: '#7A5AE0' }] },
];

// Active weather alert (CAP-like)
const ALERTA_ACTIVA = {
  id: 'urn:oid:2.49.0.1.32.0.2026.05.26.18.05.00',
  event: 'TORMENTAS FUERTES CON CAÍDA DE GRANIZO',
  severity: 'Severe',
  headline: 'Aviso Naranja — Tormentas con granizo',
  area: 'CABA · Norte y Oeste del GBA',
  expires: '2026-05-26T22:30:00-03:00',
  instruction: 'Tormenta con granizo aproximándose. Si podés, movete a cubierto o garage en los próximos 40 min.',
  emitted: '2026-05-26T17:48:00-03:00',
};

const USER = {
  name: 'Tomás Iglesias',
  initials: 'TI',
  email: 'tomas.iglesias@gmail.com',
  phone: '+5491167923812',
  licenciaVence: '2027-02-14',
  miembroDesde: 'Marzo 2025',
};

Object.assign(window, { PAS, POLIZAS, RECORDATORIOS, CONTACTOS, COMPARTIDA, ALERTA_ACTIVA, USER });
