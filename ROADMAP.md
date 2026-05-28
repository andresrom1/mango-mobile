# MANGO App — Roadmap de implementación

> Estado de avance por fase. **Es la fuente de verdad de "dónde estamos".**
> El contrato de comportamiento es [`docs/mango-app-specs-v2.md`](docs/mango-app-specs-v2.md). Este archivo trackea ejecución, no decisiones de producto.
>
> **Al terminar cada fase:** marcarla ✅, completar fecha y commits/PRs clave, y anotar cualquier desvío respecto a la spec.

**Leyenda:** ⬜ Sin empezar · 🚧 En progreso · ✅ Completa · ⏸️ Bloqueada

---

## Fase 0 — Scaffolding Flutter + Design System  ✅

Proyecto corriendo con tema visual, router y Riverpod. Sin pantallas reales.

- [x] `flutter create` con estructura feature-first (en `app/`, org `ar.com.mangobroker`)
- [x] Dependencias con versiones — **acotadas a lo que Fase 0 usa** (riverpod, go_router, flutter_svg + dev: build_runner, riverpod_generator/lint, custom_lint). El resto (drift, firebase_*, dio, geolocator, flutter_local_notifications, permission_handler, url_launcher, flutter_secure_storage) se suma en su fase.
- [x] `MangoTheme` NOIR dark-first desde `mango-tokens.jsx` (tokens, paleta como `ThemeExtension`, tipografía con fuentes bundled, dark + light)
- [x] Widgets base: `MangoButton`/`EmergencyBar`, `HairlineHeader`, `OutlinePill`, `BigNumber`, `FieldRow`, `CircleIcon`, `MonoLine`, `Overline`, `MangoBottomNav`, `MangoScaffold` — `MangoCard` se difiere a Fase 3 (Home)
- [x] Router go_router + shell de 5 tabs — **guards de auth diferidos a Fase 1**
- [ ] Firebase project configurado (google-services.json / GoogleService-Info.plist) — **movido a Fase 1 (Auth)**
- [x] Logos SVG copiados a `assets/` + `MangoLogo`/`MangoMark` con `flutter_svg` (theme-aware)

Extra no listado: Style Gallery (`features/dev`) para ver el design system, helpers de fecha portados + tests, smoke test.

**Fecha:** 2026-05-27 · **Commits:** `d89916c` (scaffolding + design system) + commit de brand assets/flutter_svg · **Desvíos:** dependencias acotadas a Fase 0 (no se cargó el stack completo por adelantado); guards de auth y config de Firebase movidos a Fase 1; `MangoCard` a Fase 3.

---

## Fase 1 — Auth (OAuth real)  🚧

Login Google/Apple, sesión persistida, token llegando al backend. **Alcance ampliado:** se adelanta la **vinculación de identidad** (claim DNI + email), que el spec ubicaba en la fase de backend real.

### Backend (workflow-assistant) — ✅ hecho

- [x] Verificación de Firebase ID Token con **`kreait/firebase-php` (SDK core)** — ver desvío
- [x] Migración: `users.firebase_uid` (unique, nullable), `avatar_url`, `customer_id` (FK→customers), `password` nullable
- [x] `User`: trait `HasApiTokens`, relación `customer()`, helper `isLinked()`
- [x] `POST /api/mobile/v1/auth/session` — verifica token, rechaza Apple-relay, `firstOrNew` por `firebase_uid` (sin pisar con null), Sanctum token TTL 60 días
- [x] `POST /api/mobile/v1/auth/link` — claim: matchea `email` (OAuth) + `dni` contra `Customer`, setea `customer_id`
- [x] `POST /api/mobile/v1/auth/logout` — borra el token del dispositivo
- [x] `routes/mobile.php` registrado en `bootstrap/app.php` (prefijo `api/mobile/v1`)
- [x] `CustomerSeeder` mínimo + 11 tests Pest (verde) + PHPStan 0 errores

### Flutter (app/) — ✅ código listo (queda solo `flutterfire configure`)

- [x] Deps: firebase_core ^3.8, firebase_auth ^5.3, google_sign_in ^6.2, sign_in_with_apple ^6.1, flutter_secure_storage ^9.2, dio ^5.7, crypto ^3.0
- [x] `AuthService` (Google + Apple, nonce SHA-256, captura nombre Apple en 1er login, rechazo local de email relay)
- [x] `AuthNotifier` Riverpod con estado sellado (`AuthUnknown`/`Unauthenticated`/`Authenticated{linked}`), bootstrap con snapshot offline + refresh best-effort
- [x] Pantallas: `SplashScreen`, `LoginScreen` (Google + Apple condicional iOS), `LinkDniScreen` (claim DNI sin input de email), `ProfileScreen` (reemplaza el placeholder de Fase 0)
- [x] `SecureTokenStore` (Sanctum token + snapshot de sesión) en Keychain/Keystore
- [x] `AuthApi` + Dio client con `AuthInterceptor`: Bearer en cada request + refresh-on-401 (fresh ID Token → re-`/auth/session` → retry 1 vez → si falla, logout)
- [x] Router go_router refactorizado a provider Riverpod con guards y `refreshListenable` por estado de auth
- [x] `firebase_options.dart` placeholder (que reemplaza `flutterfire configure`); `Firebase.initializeApp` con catch para que la app igual arranque en dev
- [x] `flutter analyze` limpio + 8 tests verde (incluido smoke de bootstrap → login)
- [ ] **Pendiente — acción del usuario:** crear proyecto en Firebase console, habilitar Google + Apple, registrar app Android (applicationId `ar.com.mangobroker.mango_mobile`), correr `flutterfire configure` desde `app/` (regenera `firebase_options.dart`) y poner el JSON del service account en el backend apuntando con `FIREBASE_CREDENTIALS`.

### Decisiones / desvíos clave

- **Lib Firebase backend:** el wrapper `kreait/laravel-firebase` **no soporta Laravel 13** (capa en `illuminate ^11||^12`). Se usa el **SDK core `kreait/firebase-php`** cableado a mano en `AppServiceProvider` (binding `FirebaseTokenVerifier` → `KreaitTokenVerifier`). Bonus: trae FCM Messaging para Fase 4.
- **ext-sodium:** se habilitó (`extension=sodium`) en `C:\php-8.4.10\php.ini` — lo requiere `lcobucci/jwt`.
- **Vinculación de identidad (adelantada):** claim con **DNI + email verificado por OAuth**. Sin OTP WhatsApp y **sin input manual de email**. Apple con "Ocultar mi correo" se **rechaza** (necesita email real). Deuda: confirmación por mail a futuro (ver memoria del proyecto).
- **Naming:** el `Customer` (tabla `customers`, ya existente) cumple el rol de **tomador**. No se renombró a `Taker` para no romper el flujo de cotización existente.
- **Config requerida:** `FIREBASE_CREDENTIALS` (ruta al JSON del service account), `FIREBASE_PROJECT_ID` en `.env`.
- **Seed para probar el claim:** `php artisan db:seed --class=CustomerSeeder`. Tomadores fijos: `tomas.mango@example.com`/DNI `30123456` y `lucia.mango@example.com`/DNI `27987654`. Para test con login real, setear `MANGO_DEV_CUSTOMER_EMAIL`/`MANGO_DEV_CUSTOMER_DNI` en `.env`.

**Fecha:** backend + Flutter 2026-05-27 · **Commits:** — (sin commitear aún) · **Desvíos:** ver arriba.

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
