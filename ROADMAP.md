# MANGO App — Roadmap de implementación

> Estado de avance por fase. **Es la fuente de verdad de "dónde estamos".**
> El contrato de comportamiento es [`docs/mango-app-specs-v2.md`](docs/mango-app-specs-v2.md). Este archivo trackea ejecución, no decisiones de producto.
>
> **Al terminar cada fase:** marcarla ✅, completar fecha y commits/PRs clave, y anotar cualquier desvío respecto a la spec.

**Leyenda:** ⬜ Sin empezar · 🚧 En progreso · ✅ Completa · ⏸️ Bloqueada

---

## Fase 0 — Scaffolding Flutter + Design System  ⬜

Proyecto corriendo con tema visual, router y Riverpod. Sin pantallas reales.

- [ ] `flutter create` con estructura feature-first (ver CLAUDE.md)
- [ ] Dependencias con versiones (riverpod, go_router, drift, firebase_core/auth/messaging, dio, geolocator, flutter_local_notifications, permission_handler, url_launcher, flutter_secure_storage, flutter_svg)
- [ ] `MangoTheme` NOIR dark-first desde `mango-tokens.jsx`
- [ ] Widgets base: `MangoButton`, `HairlineHeader`, `OutlinePill`, `MangoCard`
- [ ] Router go_router + guards de auth
- [ ] Firebase project configurado (google-services.json / GoogleService-Info.plist)
- [ ] Logos SVG copiados a `assets/`

**Fecha:** — · **Commits:** — · **Desvíos:** —

---

## Fase 1 — Auth (OAuth real)  ⬜

Login Google/Apple, sesión persistida, token llegando al backend.

- [ ] Flutter: `AuthService` (Google + Apple), `AuthNotifier`, splash, login screen
- [ ] Token exchange `POST /auth/session` → Sanctum token en `flutter_secure_storage`
- [ ] Dio interceptor: agrega token + refresh-on-401
- [ ] Apple: captura nombre/email en primer login y persiste
- [ ] Backend: `kreait/laravel-firebase`, migración `firebase_uid`, Sanctum, `/auth/session` + `/auth/logout`

**Fecha:** — · **Commits:** — · **Desvíos:** —

---

## Fase 2 — Mock endpoints (workflow-assistant)  ⬜

Endpoints `/api/mobile/v1/` devolviendo data seed.

- [ ] `routes/mobile.php` registrado en `bootstrap/app.php`
- [ ] Controladores `App\Http\Controllers\Mobile\*`
- [ ] Modelo: vehículo `hasMany` pólizas con estado (`vigente`/`emitida`/`vencida`) — no asumir 1:1
- [ ] Seeders: `PasSeeder`, `PolizaSeeder`, `SharedRiskSeeder` (sin MobileUserSeeder)
- [ ] Endpoints: polizas, siniestro, contactos-emergencia (CRUD), emergencia/notificar, tracking, shared-risks, referidos
- [ ] Formato de error estándar (`message`/`code`/`errors`)

**Fecha:** — · **Commits:** — · **Desvíos:** —

---

## Fase 3 — Home (stack de pólizas)  ⬜

- [ ] `GET /polizas` → bloque PAS + `polizas_propias` + `riesgos_compartidos`
- [ ] `PolicyCard` colapsable, primera expandida, orden por `sum_asegurada` desc
- [ ] Bloque PAS único + botones `tel:` / `wa.me/`
- [ ] Bottom nav 5 tabs: Inicio · Documentos · Siniestro · Alertas · Perfil
- [ ] Cache offline en drift + refresh pull-on-foreground

**Fecha:** — · **Commits:** — · **Desvíos:** —

---

## Fase 4 — Alertas Meteorológicas ⭐  ⬜

Único feature 100% real desde el día 1. Diseño visual: ver Claude Design.

- [ ] Flutter: suscripción topic FCM `acp-ar`, handler push silencioso
- [ ] `pointInPolygon()` ray casting + **tests**
- [ ] Parser del payload CAP + **tests**
- [ ] Cache de IDs procesados (TTL = `expires_at`) + **tests dedupe**
- [ ] Lectura GPS + decisión de notificación local
- [ ] Pantalla de config (severidades) + footer CC BY 4.0
- [ ] Backend: scheduler 5min, poll feed CAP SMN, fan-out FCM, tabla `acp_procesados`

**Fecha:** — · **Commits:** — · **Desvíos:** —

---

## Fase 5 — Documentación Digital  ⬜

Storage 100% local, sin backend.

- [ ] 4 slots: Póliza · Tarjeta circulación · Autorización · Licencia
- [ ] Cámara + file picker (PDF/imagen)
- [ ] Almacenamiento en filesystem + visor pantalla completa

**Fecha:** — · **Commits:** — · **Desvíos:** —

---

## Fase 6 — Tuve un Siniestro  ⬜

Botón global, no contextual a póliza.

- [ ] Estado A: instrucciones + CTA `tel:` PAS + slider "Deslizá para avisar"
- [ ] Estado B: header "ya le avisamos" + lock 48hs en `shared_preferences`
- [ ] `POST /siniestro` (resolución PAS: global + fallback al titular del vehículo de mayor valor)

**Fecha:** — · **Commits:** — · **Desvíos:** —

---

## Fase 7 — Necesito Ayuda  ⬜

- [ ] Contactos de emergencia CRUD (backend), hasta 3
- [ ] Estados 1–4 (estoy bien / vengan / 911 / dejar de compartir)
- [ ] `tracking_url` mostrada para compartir manualmente (Share nativo)
- [ ] Permiso ubicación: escalado "while in use" → "always" + foreground service Android
- [ ] Dedup/rate-limit en `/emergencia/notificar`

**Fecha:** — · **Commits:** — · **Desvíos:** —

---

## Fase 8 — Recordatorios  ⬜

Fase 1 configurables, 100% local.

- [ ] Licencia (cliente) + VTV (por vehículo) — fechas cargadas por el cliente
- [ ] Toggle + date picker + anticipación (30/15/7/el día)
- [ ] `flutter_local_notifications` alarmas **inexactas**, TZ `America/Argentina/Buenos_Aires` @ 09:00
- [ ] Badge en cards de Home

**Fecha:** — · **Commits:** — · **Desvíos:** —

---

## Fase 9 — Cuenta Compartida (`shared_risk`)  ⬜

- [ ] Conductores adicionales por vehículo (máx. 2): ver/invitar/revocar
- [ ] Invitación vía link (token en deep link) + Share nativo
- [ ] Conductor adicional ve el vehículo compartido en su Home (PAS del titular)
- [ ] Refresh tras revocación (capa FCM)

**Fecha:** — · **Commits:** — · **Desvíos:** —

---

## Fuera de scope (fase futura)

- Gamificación y Referidos (spec 4.7) — postergado
- Formulario nativo de documentación de siniestro (reemplazo del Google Form)
- Recordatorios automáticos vía API de aseguradoras (Fase 2 de 4.5)
- Revisión de renovación ya emitida (depende de APIs)
- Mapa con ubicación en tiempo real post-Estado 2 (4.3)
