# MANGO App — Roadmap de implementación

> Estado de avance por fase. **Es la fuente de verdad de "dónde estamos".**
> El contrato de comportamiento es [`docs/mango-app-specs-v3.md`](docs/mango-app-specs-v3.md). Este archivo trackea ejecución, no decisiones de producto.
>
> **Al terminar cada fase:** marcarla ✅, completar fecha y commits/PRs clave, y anotar cualquier desvío respecto a la spec.

**Leyenda:** ⬜ Sin empezar · 🚧 En progreso · ✅ Completa · ⏸️ Bloqueada · ❌ Descartada

---

## Estado actual (snapshot)

| Fase | Tema | Estado |
|------|------|--------|
| 0 | Scaffolding Flutter + Design System | ✅ |
| 1 | Auth (OAuth real, identidad = email; DNI descartado 2026-05-31) | ✅ |
| 2 | Mock endpoints workflow-assistant | ✅ |
| 3 | Home (stack de pólizas) | ✅ |
| 4 | Alertas Meteorológicas ⭐ | ✅ — E2E verificado en device · pendiente pulido de diseño (ver nota) |
| 5 | Documentación Digital | ✅ — local-only |
| 6 | Tuve un Siniestro | ✅ — E2E verificado en device (POST llegó al backend) |
| 7 | Necesito Ayuda | ✅ — E2E verificado en device · WhatsApp dispatch = deuda |
| 8 | Recordatorios | ❌ — descartada (redundante con recordatorios nativos del SO) |
| 9 | Vehículo Compartido | ✅ — E2E verificado en device (2026-06-01) |
| 10 | Des-mockeo / preparación API real | 🚧 — seam de Customer hecho · resto bloqueado por APIs reales |
| 11 | Compartir MANGO (feature 4.7) | ✅ — card al pie del Home + share sheet nativo, E2E en device (2026-06-02) |
| 12 | Entrega de documentación de póliza (descarga PDFs + push "documento nuevo") | 🚧 — descarga del PDF verificada en device contra `visred-sandbox` · falta la recepción del push `account-{id}` |
| 13 | Identidad de la app (nombre + ícono + splash nativo) | ✅ — verificado en device Android (2026-09-21) · iOS sin verificar (ver bloqueantes) |
| 14 | Publicación en Google Play | 🚧 — AAB firmado + smoke del release en device, sin crashes (2026-09-21) · assets y checklist listos · falta cuenta de Play Console, capturas y el deploy del backend |

### Backend mock disponible para consumo (al cierre de Fase 2)

Todos los endpoints viven en `workflow-assistant`, bajo `auth:mobile` (Sanctum sobre `MobileAccount`) salvo donde se indica. Formato de error estándar `{message, code, errors?}` aplicado por renderer global a `/api/mobile/v1/*`.

**Auth (Fase 1):**
- `POST /api/mobile/v1/auth/session` — intercambia Firebase ID Token por Sanctum token. Identidad = email OAuth; el tomador se resuelve por email (DNI descartado 2026-05-31).
- `POST /api/mobile/v1/auth/logout`.

**Pólizas (Fase 2):**
- `GET /api/mobile/v1/polizas` — bloque PAS único + `polizas_propias` (orden `sum_asegurada` desc) + `riesgos_compartidos`.
- `GET /api/mobile/v1/polizas/{id}` — detalle, con 403 si no es propia/compartida.

**Siniestro (Fase 2):**
- `POST /api/mobile/v1/siniestro` — resuelve PAS + responde con sus datos. Rate-limit `5,1`.

**Necesito Ayuda (Fase 2):**
- `GET/POST/PUT/DELETE /api/mobile/v1/contactos-emergencia[/{id}]` — máx 3.
- `POST /api/mobile/v1/emergencia/notificar { estado:1|2, lat, lon }` — Estado 2 crea tracking. Rate-limit `3,1`.
- `DELETE /api/mobile/v1/emergencia/tracking/{token}` — revoca (Estado 4).
- `GET /track/{token}` — **público** (no `mobile/v1`), JSON con last_lat/lon o `active:false`.

**Cuenta Compartida (Fase 2):**
- `GET /api/mobile/v1/shared-risks/{polizaId}` — solo titular.
- `POST /api/mobile/v1/shared-risks/invitar { poliza_id, shared_with_email }` — idempotente, máx 2 activos por risk.
- `DELETE /api/mobile/v1/shared-risks/{polizaId}/{conductorId}` — revoca.

**Referidos (Fase 2 — stub):**
- `GET /api/mobile/v1/referidos/link` — devuelve `{code, url, stub:true}` para que el perfil renderice sin 404.

### Modelos disponibles

| Modelo | Tabla | Notas |
|--------|-------|-------|
| `User` | `users` | Admin Breeze. Si `role=pas` → perfil en `metadata` JSONB (matricula/phone/avatar_url). |
| `Customer` | `customers` | Tomador / Lead. `pas_id` FK suave a `users`. |
| `MobileAccount` | `mobile_accounts` | Identidad Firebase + Sanctum guard `mobile`. `customer_id` 1:1 nullable. |
| `Risk` | `risks` | Bien asegurado, STI (`type` enum) + `metadata` JSONB. Hoy solo `vehicle`. |
| `Poliza` | `polizas` | `belongsTo` Risk con `estado` enum (vigente/emitida/vencida). |
| `SharedRisk` | `shared_risks` | Invitación por email. Estados derivados de timestamps. |
| `EmergencyContact` | `emergency_contacts` | Máx 3 por MobileAccount (constante en código). |
| `EmergencyTrackingToken` | `emergency_tracking_tokens` | TTL 4hs default. |

### Configuración local mínima

Para activar tu identidad real como PAS + cliente en seed:

```env
MANGO_DEV_PAS_EMAIL=andresrom@gmail.com
MANGO_DEV_PAS_NAME=Andrés Romero
MANGO_DEV_PAS_MATRICULA=97072
MANGO_DEV_PAS_PHONE=+5491100000000

MANGO_DEV_CUSTOMER_EMAIL=andresrom@gmail.com
MANGO_DEV_CUSTOMER_NAME=Andrés Romero
MANGO_DEV_CUSTOMER_DNI=30123727
MANGO_DEV_CUSTOMER_PHONE=+5491100000000
```

> ⚠️ `MobilePasSeeder` usa `firstOrCreate` por email. Si ya corriste seeder sin env, el PAS placeholder `pas@pasmobile.com` ya existe. Para reemplazarlo: `DELETE FROM users WHERE email='pas@pasmobile.com'` y re-seedear.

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

## Fase 1 — Auth (OAuth real)  ✅

Login Google/Apple, sesión persistida, token llegando al backend. **Alcance ampliado:** se adelantó la **vinculación de identidad** (claim DNI + email), que el spec ubicaba en la fase de backend real.

> **Enmienda 2026-05-31 — se descartó el DNI.** El claim por DNI se quitó: la identidad es **solo el email verificado por OAuth** (único dato certificado; `customers.email`/`dni` los auto-declara el cliente en checkout, sin verificación). Cambios aplicados sobre lo descrito abajo:
> - Borrados: `POST /auth/link`, `LinkDniScreen`, ruta `/vincular`, gate `linked` del router, rate-limiter `mobile-link`, badge "Cuenta vinculada" del perfil.
> - `MobileAccount::resolveCustomer()` → match por email puro (era el seam "mock"). `customer_id` queda **vestigial**.
> - `/auth/session` ya no devuelve `linked`; toda cuenta autenticada entra a la app. Sin `Customer` → Home con compartidos por email + estado vacío.
> - Tests: suite mobile backend 69 ✅, Flutter 101 ✅. Ver [[project-identity-linking-security]].
> - **Commits (2026-06-01):** workflow-assistant `506a3bd` · mango-mobile `72d8f95`. Verificado en device (Moto g42) antes de commitear.

### Backend (workflow-assistant) — ✅

- [x] Verificación de Firebase ID Token con **`kreait/firebase-php` (SDK core)** — ver desvío
- [x] Modelo `MobileAccount` desacoplado de `User` (admin Breeze) y de `Customer` (chat). Tabla `mobile_accounts` con FK 1:1 nullable a `customers`.
- [x] Guard Sanctum `mobile` sobre `MobileAccount`.
- [x] `POST /api/mobile/v1/auth/session` — verifica token, rechaza Apple-relay, upsert por `firebase_uid` con fallback por `email` (OAuth-verified), Sanctum token TTL 60 días
- [x] ~~`POST /api/mobile/v1/auth/link` — claim: matchea `email` + `dni` contra `Customer`, setea `customer_id`. Rate-limit 5/15min.~~ **Removido 2026-06-01 (ver enmienda).**
- [x] `POST /api/mobile/v1/auth/logout` — borra el token del dispositivo
- [x] `routes/mobile.php` con middleware `auth:mobile`, registrado en `bootstrap/app.php` (prefijo `api/mobile/v1`)
- [x] `CustomerSeeder` mínimo + 12 tests Pest (verde) + PHPStan 0 errores

### Flutter (app/) — ✅

- [x] Deps: firebase_core ^3.8, firebase_auth ^5.3, google_sign_in ^6.2 (`serverClientId` apuntando al Web OAuth client), sign_in_with_apple ^6.1, flutter_secure_storage ^9.2, dio ^5.7, crypto ^3.0
- [x] `AuthService` (Google + Apple, nonce SHA-256, captura nombre Apple en 1er login, rechazo local de email relay)
- [x] `AuthNotifier` Riverpod con estado sellado (`AuthUnknown`/`Unauthenticated`/`Authenticated{linked}`), bootstrap con snapshot offline + refresh best-effort
- [x] Pantallas: `SplashScreen`, `LoginScreen` (Google + Apple condicional iOS), ~~`LinkDniScreen`~~ (**borrada 2026-06-01**), `ProfileScreen` (reemplaza el placeholder de Fase 0)
- [x] `SecureTokenStore` (Sanctum token + snapshot de sesión) en Keychain/Keystore
- [x] `AuthApi` + Dio client con `AuthInterceptor`: Bearer en cada request + refresh-on-401 (fresh ID Token → re-`/auth/session` → retry 1 vez → si falla, logout)
- [x] Router go_router refactorizado a provider Riverpod con guards y `refreshListenable` por estado de auth
- [x] Firebase project `mango-broker` configurado vía `flutterfire configure` (SHA-1 debug registrado, OAuth Android client_type=1 + Web client_type=3 en `google-services.json`)
- [x] Flujo end-to-end verificado en device físico (Motorola Edge 50, Android 16): login Google → LinkDniScreen → DNI → ProfileScreen → restore sesión → logout. **Nota:** desde 2026-06-01 el flujo es login → Home directo (sin DNI); re-verificado en Moto g42.

### Decisiones / desvíos clave

- **Lib Firebase backend:** el wrapper `kreait/laravel-firebase` **no soporta Laravel 13** (capa en `illuminate ^11||^12`). Se usa el **SDK core `kreait/firebase-php`** cableado a mano en `AppServiceProvider` (binding `FirebaseTokenVerifier` → `KreaitTokenVerifier`). Bonus: trae FCM Messaging para Fase 4.
- **ext-sodium:** se habilitó (`extension=sodium`) en `C:\php-8.4.10\php.ini` — lo requiere `lcobucci/jwt`.
- **Vinculación de identidad (adelantada):** claim con **DNI + email verificado por OAuth**. Sin OTP WhatsApp y **sin input manual de email**. Apple con "Ocultar mi correo" se **rechaza** (necesita email real). Deuda: confirmación por mail a futuro (ver memoria del proyecto).
- **Refactor MobileAccount (durante Fase 1):** el plan original ponía Firebase fields directamente en `users`. Mid-fase se detectó que `User` ya servía al admin panel (Breeze) y al chat ops, y la conflación rompió con `unique email` constraint al loguear. Se rediseñó:
  - `users` — admin panel, Breeze pristine (revertido a estado pre-Fase-1)
  - `customers` — tomador real, chat workflow, sin auth
  - `mobile_accounts` (NUEVO) — identidad Firebase, FK 1:1 nullable a Customer, soporta el Pattern C (tercero compartido por email sin Customer propio)
- **Pattern B simplificado:** ~~si email+DNI no matchean un Customer~~ (desde 2026-06-01: si el email no matchea un Customer), la app entra igual y muestra "Todavía no tenés ninguna póliza activa." Customer solo nace por chat o checkout, no por mobile.
- **Naming:** el `Customer` (tabla `customers`, ya existente) cumple el rol de **tomador**. No se renombró a `Taker` para no romper el flujo de cotización existente.
- **Bug bloqueador AF_UNIX `connect` en Windows 11 (build 26200):** el daemon de Gradle moría al abrir cualquier `Selector` JDK. Diagnóstico mostró que `UnixDomainSockets.connect0` syscall fallaba con `WSAEINVAL` a nivel SO (bind OK, connect roto). **McAfee desinstalado innecesariamente** (no era esa la causa). Fix real: `netsh winsock reset` + reboot. Diagnóstico completo en `docs/fase-1-firebase-continuacion.md`. Lección registrada en memoria global (`diagnostic_principle_debug_flags.md`): correr con `--debug --stacktrace` ANTES de proponer cambios destructivos.
- **Google Sign-In Android requiere `serverClientId`:** `google_sign_in` v6 sin ese parámetro devuelve null silenciosamente tras elegir cuenta. Se hardcodeó el Web OAuth client ID en `auth_service.dart`.
- **Config requerida:** `FIREBASE_CREDENTIALS` (ruta al JSON del service account), `FIREBASE_PROJECT_ID` en `.env`.

### Pendientes diferidos a Fase 2 (no bloqueantes)

- **Snackbar de errores invisible en `LoginScreen`** (cosmético): el flujo feliz cierra OK; solo los errores de auth no se muestran bien por contraste con NOIR. Revisar background/foreground del SnackBar en Fase 2.
- **UX checkout en workflow-assistant:** comunicar al cliente que el email recolectado es la llave de acceso a la app y el canal de notificaciones. Va en docs de `workflow-assistant/`, no de la app.

**Fecha:** 2026-05-28 (enmienda 2026-06-01) · **Commits:** mango-mobile `9dea5e7` (Fase 1 inicial) + `e63590b` (Firebase + Google Sign-In fix) + `72d8f95` (identidad = email, DNI descartado) · workflow-assistant `969e38e` (Fase 1 inicial) + `bbfea2b` (refactor MobileAccount) + `506a3bd` (identidad = email, DNI descartado). **Desvíos:** ver arriba + enmienda.

---

## Fase 2 — Mock endpoints (workflow-assistant)  ✅

Endpoints `/api/mobile/v1/` devolviendo data seed. **Alcance extendido:** además del scope original, se cerraron las dos deudas que arrastraba Fase 1 (snackbar invisible en login + doc UX del email en checkout).

### Schema

- [x] `routes/mobile.php` registrado en `bootstrap/app.php` (heredado de Fase 1).
- [x] `UserRole::Pas` + `users.metadata` JSONB (perfil del PAS: matricula/phone/avatar_url). Decidido: STI + JSONB también en `users` por consistencia con `risks`.
- [x] `customers.pas_id` FK suave a `users` (nullable, nullOnDelete). Modelo "asesor dedicado": un PAS por cliente, asignado al crear el Lead.
- [x] `risks` (STI + JSONB): bien asegurado extensible a moto/hogar/AP/vida sin migraciones — atributos type-specific en `metadata` (para vehicle: patente/marca/modelo/version/year/combustible/uso/codigo_postal). `App\Models\Vehicle` (chat de cotización) queda intocado en su dominio.
- [x] `polizas` `hasMany` por `risks` con `estado` enum (`vigente`/`emitida`/`vencida`) — no asumir 1:1. `sum_asegurada` vive en póliza (puede cambiar por renovación).
- [x] `shared_risks` (Cuenta Compartida): match por email (Pattern C), token + expires_at + accepted_at + revoked_at. Estados derivados de timestamps, no enum.
- [x] `emergency_contacts` (máx 3 en código) y `emergency_tracking_tokens` (TTL 4hs default).

### Seeders

- [x] `MobilePasSeeder` configurable vía `MANGO_DEV_PAS_*` (email/name/matricula/phone/avatar_url).
- [x] `CustomerSeeder` extendido: asigna `pas_id` a todos los Customers.
- [x] `MobileRiskSeeder`: 3 vehículos (Tomás / Lucía / Dev MANGO) cada uno con póliza vigente; 1 `SharedRisk` aceptado de Tomás → email Dev MANGO (para ver Cuenta Compartida en la Home).
- [x] No se creó `MobileUserSeeder` — los MobileAccount nacen al loguearse desde la app.

### Endpoints (todos bajo `auth:mobile`, formato estándar `{message, code, errors?}`)

- [x] `GET /polizas` — bloque PAS + `polizas_propias` (orden por `sum_asegurada` desc) + `riesgos_compartidos` (match por email del autenticado, excluye revocados/expirados).
- [x] `GET /polizas/{id}` — detalle. 403 si no es propia ni compartida.
- [x] `POST /siniestro` — resuelve PAS (titular → fallback shared_risk de mayor `sum_asegurada`), 422 `NO_PAS_ASSIGNED` si no hay candidato. Rate-limit `throttle:5,1`.
- [x] `GET/POST/PUT/DELETE /contactos-emergencia` con máx 3.
- [x] `POST /emergencia/notificar` (Estado 1/2) + `DELETE /emergencia/tracking/{token}` (Estado 4). Rate-limit `throttle:3,1`.
- [x] `GET /track/{token}` público en `routes/web.php` (sin auth, el token es la autorización).
- [x] `GET /shared-risks/{polizaId}` + `POST /shared-risks/invitar` (idempotente por email, máx 2 activos) + `DELETE /shared-risks/{polizaId}/{conductorId}`.
- [x] `GET /referidos/link` (stub, feature 4.7 postergado).

### Error handler estándar

- [x] `App\Exceptions\Api\ApiException` clase base con `code` (SCREAMING_SNAKE_CASE), `httpStatus`, `errors` opcionales.
- [x] Renderers en `bootstrap/app.php` aplican el contrato solo a `/api/mobile/v1/*`: `ApiException`, `ValidationException` (`VALIDATION_FAILED`), `AuthenticationException` (`UNAUTHENTICATED`), fallback HTTP (`NOT_FOUND`/`METHOD_NOT_ALLOWED`/`TOO_MANY_REQUESTS`/`INTERNAL_ERROR`).
- [x] 59 tests Pest en `tests/Feature/Mobile/` cubriendo schema, error handler y los 7 endpoints + el endpoint público. PHPStan 0 errores.

### Deuda de Fase 1 cerrada

- [x] SnackBar de errores visible sobre tema NOIR (`bad` como bg + `ink` como texto, icono + clearSnackBars previo). Commit `c73d063` en mango-mobile.
- [x] Doc UX en `workflow-assistant/docs/mobile-onboarding-ux.md`: el email del checkout es la llave de la app + canal de invitaciones a Cuenta Compartida. Commit `5cb0625`.

### Decisiones / desvíos clave

- **Mock laxo en `/polizas`** (decisión del usuario en cuestionario inicial): cuando un MobileAccount no está linkeado vía DNI, matcheamos Customer por email automáticamente (`MobileAccount::resolveCustomerForMock()`). Cuando lleguen las APIs reales esto vuelve a linking estricto.
- **PAS modelado como User con role=pas + metadata JSONB**, no tabla dedicada. Consistente con la decisión de STI+JSONB para Risk. Andrés es su propio PAS y propio cliente (opción 1 elegida): tres rows distintos en `users`/`customers`/`mobile_accounts` con el mismo email — sin conflicto porque las tablas están desacopladas desde Fase 1.
- **Risk en lugar de InsuredVehicle**: nombre más extensible para los próximos tipos (moto/hogar/AP/vida) sin renombrar tabla.
- **Vehículo↔póliza 1:N** con `polizas.estado`. Constraint "una sola vigente por Risk" vive en código, no en DB (evita partial index PG-specific y simplifica testing en SQLite).
- **Códigos snake_case de Fase 1** (`invalid_firebase_token`, `apple_relay_email`) se dejan como están — la app ya los consume; uniformizar a SCREAMING_SNAKE_CASE es deuda.
- **Bug Write silencioso en migración `pas_id`**: la primera versión de la migración quedó vacía y fue committeada así (la columna nunca se creó). Detectado cuando el seeder rompió con `no existe la columna «pas_id»`. Corregido con reset del registro en `migrations` + re-apply. Registrado en memoria del proyecto (`feedback_verify_migrations_against_db.md`): después de `migrate`, verificar columnas contra `information_schema`, no confiar solo en "DONE".
- **`MobilePasSeeder` con `firstOrCreate` por email**: la primera corrida sin env creó el placeholder Lucía Fernández (`pas@pasmobile.com`); setear `MANGO_DEV_PAS_EMAIL` después no agrega el PAS real porque el seeder es idempotente por la primera row. Para activar tu identidad: borrar el placeholder antes de re-seedear, o setear el env antes de la primera corrida.

### Pendientes diferidos a Fase 3

- WhatsApp dispatch real en `POST /siniestro` y `POST /emergencia/notificar` — hoy solo se devuelve el PAS resuelto + el tracking_url. Cuando se integre la API de WhatsApp Business, agregar el dispatch en los TODO comentados.
- Endpoint `PATCH /emergencia/tracking/{token}/posicion` para que el dispositivo actualice lat/lon cada 2 min — no agregado en Fase 2 porque depende de la lógica de cliente de Fase 7.
- Uniformizar códigos de error de Fase 1 a SCREAMING_SNAKE_CASE.
- HTML real con mapa en `GET /track/{token}` (hoy devuelve JSON).
- Refactor "Customer → Lead" en su propia fase de housekeeping (~50 referencias en chat de cotización).

**Fecha:** 2026-05-28 · **Commits (workflow-assistant):** `b2e70e9` (snapshot WIP) · `5cb0625` (docs UX) · `05c506d` (UserRole+metadata) · `f7fa58c` (pas_id, vacío) · `1a95939` (risks+polizas) · `ed3e4b3` (shared_risks) · `09b1640` (emergency tables) · `99dd29c` (seeders + fix pas_id) · `f90828b` (error handler) · `4ced3f6` (GET /polizas) · `c4af4ad` (POST /siniestro) · `be39647` (contactos-emergencia) · `3533963` (emergencia + track público) · `9b68af9` (shared-risks) · `035079a` (referidos stub). **Commit mango-mobile:** `c73d063` (SnackBar NOIR). · **Desvíos:** ver arriba.

---

## Fase 3 — Home (stack de pólizas)  ✅

Home real consumiendo `/polizas` con cache offline. Solo Flutter — backend cerrado en Fase 2.

### Backend — ✅ (Fase 2)

- [x] `GET /polizas` y `GET /polizas/{id}` con seed listo. Ver inventario arriba.

### Flutter — ✅

- [x] `PolizasApi` sobre el `dioProvider` existente (interceptor Sanctum/refresh-on-401 heredado).
- [x] Modelos únicos en `features/home/domain/`: `Pas`, `Poliza`, `SharedRisk`/`SharedRiskPas`, `VehicleMetadata`, `HomeBundle`. Una clase final por entidad, `factory fromJson`/`toJson` directos — sin `*Dto` (regla global).
- [x] `HomeScreen` con `PasBlock` único + stack `PolicyCard` (primera expandida, borde mango) + sección separada `SharedRiskCard`.
- [x] CTAs PAS `tel:` y `wa.me/` con `url_launcher` (`waMePhone` strip de `+` y no-dígitos).
- [x] Cache offline: drift con `MangoDatabase` + tabla `HomeSnapshots` (un blob JSON por email). `polizasRepository` reconcilia red/cache; `homeController` sirve cache si existe + refresh silencioso.
- [x] Pull-to-refresh (`RefreshIndicator` themed) + pull on-foreground (`WidgetsBindingObserver` → `AppLifecycleState.resumed`).
- [x] Bottom nav 5 tabs intacto (Inicio real, resto sigue con `PhasePlaceholder`).
- [x] `MangoCard` atom genérico (deuda de Fase 0) — header/body slots, expanded controlado, `accentBorder` para la primera card.
- [x] Tests: `HomeBundleTest` (4 casos, parseo del fixture real, round-trip cache, filtro shared sin póliza, pas null) + smoke test de `HomeScreen` que renderiza el fixture sin crashear.
- [x] Logout limpia el cache local (`polizasRepository.clearCache()`).
- [x] `flutter analyze` sin issues, `flutter test` 13/13 verde.

### Decisiones / desvíos clave

- **`SharedRisk` separado de `Poliza`** — el JSON del controller diverge (sin `numero`/`coverage_detail`/`cuota`/`estado`/`metadata`, con `titular`/`pas` embebido). Son entidades de negocio distintas (cobertura propia vs participación en cobertura ajena), no DTO vs domain.
- **`sum_asegurada` y `cuota` llegan como string** desde Laravel (Postgres `decimal(15,2)`). Los modelos parsean con `num.parse` al entrar y stringifican al salir; transparente para el resto del código.
- **`vigencia` y `cuota_due` eliminados del response, modelo y card** — Visred solo cotiza/emite (no expone cartera para re-consultar el contrato) y esos campos no los provee ni el cliente: regla "cero datos inventados". `sum_asegurada`/`cuota`/`coverage_detail` (única fuente: la alternativa cotizada) se **congelan al emitir** en `PolicyReferenceService::materialize`; antes quedaban `null` asumiendo un endpoint de cartera on-demand que no existe (y `PolizasController` crasheaba por `vigencia->toDateString()` sin null-safe). La Home ordena por `sum_asegurada` desc.
- **`VehicleMetadata` tipado** dentro de `Poliza` en lugar de `Map<String,dynamic>` crudo — prepara terreno para Risk STI con `moto`/`hogar` sin romper el modelo.
- **Cache drift con blob JSON único por usuario** en lugar de tablas normalizadas — Fase 3 lee y reemplaza, no muta filas; cuando Fase 8 sume estado mutable propio (reminders) ese feature abre su propia tabla.
- **Compartidos sin póliza vigente (`id == null` en JSON) se filtran** en `HomeBundle.fromJson` — sin póliza no hay cobertura que mostrar y la card sería puro placeholder (cero datos inventados).
- **Mock laxo del PAS en seed**: el placeholder `pas@pasmobile.com` no se reemplaza por `MANGO_DEV_PAS_EMAIL` (deuda documentada en Fase 2). Workaround para dev: borrar el placeholder + reseed; además el `users.id=1` admin con el mismo email del dev bloquea la creación de un PAS dedicado, hay que promoverlo a `role=pas` a mano. Sumar al ROADMAP de housekeeping.
- **`EnvConfig.apiBaseUrl` default cambió a la IP LAN del dev** (`192.168.0.15:8001`) en lugar de `10.0.2.2:8000` (loopback de emulador Android). El test en device físico falló con `AuthErrorKind.network` en Google login porque `10.0.2.2` no existe en la red del celular. Para emulador o si rota la IP DHCP: `--dart-define=MANGO_API_BASE_URL=...`.
- **Default de `apiBaseUrl` migrado a `https://mangobroker.com.ar`** (backend real). El túnel ngrok (`uningested-danial-tumulose.ngrok-free.dev`) y la IP LAN pasaron a ser overrides de dev vía `--dart-define=MANGO_API_BASE_URL=...`; el header `ngrok-skip-browser-warning` se mantiene porque es inofensivo para backends no-ngrok.

**Fecha:** 2026-05-29 · **Commits:** `8d574e6` (Fase 3 Flutter completa) · **Desvíos:** ver arriba.

---

## Fase 4 — Alertas Meteorológicas ⭐  ✅

Único feature 100% real desde el día 1. **El GPS no sale del dispositivo** (constraint no-negociable). Backend + Flutter completos y **verificados end-to-end en device físico** (Motorola Edge 50, estando en Villa Carlos Paz: `carlos-paz` dispara notificación + card; `villa-maria` se descarta silenciosamente). Queda como pendiente un **pulido de diseño** de la card/pantalla de detalle (no bloqueante — ver "Pendiente de diseño").

### Backend (workflow-assistant) — ✅

- [x] Migración `acp_procesados` (id PK string, expires_at indexado, processed_at) para dedup server-side. Verificada contra `information_schema`. Modelo `AcpProcesado` (PK string, sin timestamps).
- [x] `CapFeedParser` puro (sin HTTP): `parseRssIndex` (filtra al dominio CAP del SMN) + `parseCapAlert` (descarta status≠Actual, msgType inválido, vencidos, polígono <3 vértices; tolera vértices basura). 12 tests con fixtures reales del SMN.
- [x] `SmnAcpFetcher` (capa HTTP aislada): timeouts agresivos (3s/8s) + 1 retry, logea y devuelve null sin abortar.
- [x] `FcmTopicPublisher`: fan-out data-only al topic `acp-ar` con `kreait/firebase-php` (`CloudMessage::withTopic`). Todos los values stringificados; polígono en JSON.
- [x] Comando `smn:test-push {ciudad} {--severity}` con polígonos hardcodeados de Carlos Paz / Villa María para testing manual. **Smoke test FCM verde** (credenciales del service account confirmadas).
- [x] Comando `smn:poll-acp` orquestador: fetch → parse → filtro severidad (Severe+Extreme) → dedup → publish → cleanup (>7 días). Cadencia estacional self-check (Oct-Mar 12 min / Abr-Sep 30 min). 5 tests Pest (publish, dedup, filtro, cleanup, skip de tick). PHPStan 0 errores.

### Flutter (app/) — ✅

- [x] Deps: `firebase_messaging`, `geolocator`, `flutter_local_notifications`, `permission_handler`, `shared_preferences` (versiones resueltas contra `firebase_core ^3.8`).
- [x] `WeatherMessaging.init`: suscripción al topic `acp-ar` + handlers de foreground y **background isolate** (top-level `vm:entry-point`, re-init de Firebase).
- [x] `pointInPolygon()` ray-casting on-device + **tests con polígonos reales del SMN** (Formosa) y de `smn:test-push` (Carlos Paz / Villa María), incluyendo cóncavo y bordes.
- [x] `AcpPayload` (entidad única, `fromFcmData` parsea el data message FCM plano) + `AcpDedupStore` en `shared_preferences` con TTL = `expires_at` + **tests de dedup**.
- [x] `AcpMessageProcessor`: pipeline completo (parse → vencido → severidad → dedup → GPS → point-in-polygon → notificar). El dedup se marca recién al notificar para permitir reintento. 8 tests cubren todos los caminos.
- [x] Lectura GPS one-shot con `geolocator` (timeout corto + fallback last-known); devuelve null sin permiso. `AcpLocalNotifier` con canal Android + notificación local.
- [x] **Permiso de ubicación en background** (`ACCESS_BACKGROUND_LOCATION`) + `WeatherPermissionController` (permission_handler) con flujo escalonado foreground→always. Se pide al activar una severidad; CTA a Ajustes si está bloqueado/parcial.
- [x] **Historial local de avisos** (`AcpHistoryStore` en `shared_preferences`, sin Riverpod para el isolate de background) + `AcpHistoryController` que relee cross-isolate y se refresca al instante en foreground (`acpProcessedNotifier`). `AcpPayload` gana `toJson`/`fromJson`.
- [x] **Reorganización de navegación:** config de severidades/permisos movida a **Perfil → Configuración → Alertas** (`AlertasConfigScreen`); la pestaña **Alertas** muestra el **historial de avisos** recibidos + CTA de permisos + estado vacío + botón "Limpiar".
- [x] **Notificación y card de producción** (sin datos de prueba): card con acento por severidad, evento, zona, **vigencia real** (`cap:expires`) e instrucción solo si existe. `area_desc` se muestra invertido (`DEPARTAMENTO, PROVINCIA`) vía `areaDescOrdered`; `instruction == "---"` se trata como vacío. Notificación con `BigTextStyle`, color por severidad y **tap → abre la pestaña Alertas**.
- [x] **Verificación end-to-end en device físico (Motorola Edge 50, Android 16)** — `carlos-paz` (device dentro) dispara notificación + card; `villa-maria` (fuera) se descarta. Firebase Android ya estaba configurado de verdad (proyecto `mango-broker`); no hizo falta re-`flutterfire configure`. Fix de build: `core library desugaring` habilitado para `flutter_local_notifications`.

### Decisiones / desvíos clave

- **Feed: `rss_acpCAP.xml` en lugar de `avisocorto_GeoRSS.xml`** (que indicaba la spec). El GeoRSS no expone los campos CAP estructurados (`cap:identifier`, `cap:severity`, `cap:expires`, `cap:msgType`) que se necesitan para dedup, filtro por severidad y descarte de vencidos. El RSS índice apunta a los XMLs CAP individuales que sí los tienen. Aprobado por el usuario.
- **Cadencia estacional 12/30 min** (Oct-Mar tormentas / Abr-Sep) en lugar de "cada 5 min" fijo de la spec. El scheduler corre cada 5 min y el comando hace self-check del tick (`minute % intervalo`), así cambiar la cadencia es una línea sin tocar el scheduler. Decisión del usuario tras discutir el riesgo de la ventana de ~1h de vigencia de los ACP.
- **Doble filtro de severidad**: el backend solo reenvía Severe+Extreme (decisión de producto, ahorra pushes); el cliente además filtra por las preferencias del usuario. Hoy coinciden en el default.
- **`firebase_messaging`/`flutter_local_notifications` ^21** (no ^15/^17 de la spec) por resolución de versiones contra `firebase_core ^3.8` + Dart SDK actual. La v21 de local_notifications cambió a API de parámetros nombrados (`initialize(settings:)`, `show(id:...)`).
- **Background isolate Android desde el día 1**; iOS push silencioso impredecible documentado en un banner en la pantalla Alertas (spec v2 §4.4 "Limitación conocida"). No se difiere la entrega a iOS, solo se advierte.
- **El GPS nunca sale del device**: `getDeviceLocation()` solo se usa localmente para el point-in-polygon; nada se envía al backend, que solo hace fan-out al topic.
- **Stores sin Riverpod** (`AcpDedupStore`, `WeatherPrefsStore`): el isolate de background de FCM arranca limpio y no tiene el `ProviderContainer`, así que ambos abren su propia instancia de `SharedPreferences`.

### Pendiente de diseño (no bloqueante — fase de diseño dedicada)

La card/pantalla actual es **funcionalmente correcta y consistente con los tokens**, pero **no matchea** el handoff de Claude Design (`docs/mango-mobile/project/src/mango-screens.jsx` → `ScreenAlerta`). Al revisar el diseño se detectaron dos problemas que lo hacen un trabajo de diseño, no de estilo:

1. **Estructura distinta:** el diseño es una **vista de detalle de UN aviso** (hero Playfair + countdown + mapa del polígono con tu posición + grilla de detalle); lo implementado es un **historial de cards**.
2. **El diseño asume datos que el SMN NO entrega:** `windowMinutes` (countdown "granizo en X min" — el ACP no trae onset/tiempo-al-impacto, solo `expires`) y un título corto y limpio ("Granizo" vs. el string largo real `"TORMENTAS FUERTES... - AVISO NARANJA"`). Implementarlo tal cual obligaría a **inventar datos** (prohibido — constraints 5 y 6 de CLAUDE.md).

**Consigna para la fase de diseño:** entregarle a Claude (Design) **exactamente los campos que provee el SMN** y pedirle que **recalcule el estilo a partir de esos datos reales**, no al revés. Campos reales disponibles (ver `CapFeedParser`):
`id, msg_type, event (incluye nivel "AVISO NARANJA"), severity, expires_at, area_desc ("PROVINCIA: DEPARTAMENTO(S)", sin localidad), polygon, instruction (suele venir "---" = vacío)`.
Decidir además: historial vs detalle (o ambos), y si se dibuja el polígono on-device — esto último depende de la decisión de arquitectura pendiente (abajo).

### Decisión de arquitectura pendiente (destraba el diseño)

- **Entrega de avisos: push silencioso + background location (actual) vs. topic por celda geográfica + push visible.** El background location tiene fricción (viaje a Ajustes obligado en Android 11+) y riesgo de revisión en Play Store; el enfoque de celda (spec §4.4 "mitigación futura") manda push **visible** confiable sin background location, a costo de precisión (celda en vez de polígono exacto) y un ablandamiento de privacidad (el device revela su celda gruesa, no el GPS). **Sin resolver.** Afecta directamente si la pantalla de detalle dibuja un polígono.

### Alertas por color del SMN — evaluado y descartado (2026-09-11)

El producto *Alertas* del SMN (niveles amarillo/naranja/rojo por zonas, lo que muestran las apps del clima) **no se incorpora**. No viaja por el feed de ACP: se distribuye por el WMO Alert Hub (`severeweather.wmo.int/v2/cap-alerts/ar-smn-es/`). Sobre una muestra de 101 alertas reales del hub, el `areaDesc` viene **vacío en 101 de 101** —la zona es sólo polígono—, así que nuestra card no podría nombrar el lugar mientras la notificación del sistema operativo del cliente sí lo nombra: mostraríamos lo mismo, peor. Y los dos productos describen la misma tormenta en momentos distintos (la alerta anticipa horas, el ACP llega cuando el radar la ve), o sea que habría que construir un pipeline nuevo para después deduplicar contra el que ya funciona. Además **100 de esas 101 son `Moderate`** (amarillas), una sola `Severe` y ninguna `Extreme`. El detalle completo —incluida la trampa del reloj UTC mal etiquetado que arrastra el hub y que `corregirRelojDelSmn()` **no** cubriría— está en la bitácora del 2026-09-10 del ROADMAP de `workflow-assistant`. Revisable si el SMN alguna vez publica ese feed con `areaDesc` poblado.

### Otra deuda

- **Observabilidad del queue/scheduler**: confirmar que el cron de Laravel y el scheduler estén corriendo en el entorno de deploy (hoy probado solo en local).
- El `msgType` `Cancel` hoy se trata igual que un `Alert` en el cliente (se notifica). UX futura podría diferenciarlo ("aviso cancelado").
- Ampliación de lo anterior (2026-09-11): arreglar el `Cancel` **bien** implica retirar de la bandeja la notificación ya mostrada, y para saber cuál hay que leer `cap:references`, que hoy ni `CapFeedParser` extrae ni el push transporta. Es un cambio de contrato entre los dos repos por un caso que todavía no se observó en producción; se hace cuando aparezca un `Cancel` real y se lo pueda mirar.
- `AcpSeverity.fromWire` manda cualquier severidad desconocida a `minor`, que viene apagado por default, así que ese aviso se descartaría sin log ni error. Alcanzable sólo si el SMN se sale del vocabulario CAP (`Minor|Moderate|Severe|Extreme|Unknown`); hoy el backend sólo publica `Severe`/`Extreme`, con lo cual `Unknown` no puede llegar. Anotado, no arreglado.
- El `event` del SMN viene EN MAYÚSCULAS y largo; se muestra tal cual (dato real). Normalizar a sentence-case es decisión de la fase de diseño.

**Fecha:** 2026-05-29 (código) · **Commits (workflow-assistant):** `75dcb6e` (migración + modelo) · `f178575` (CapFeedParser + SmnAcpFetcher + fixtures) · `58c62ae` (FcmTopicPublisher + smn:test-push) · `9aecf6a` (smn:poll-acp + scheduling). **Commits (mango-mobile):** `a37179d` (deps + dominio ACP + point-in-polygon) · `5ed7a3a` (pipeline on-device + stores) · `54a8807` (FCM/geolocator/notificación) · `502f99a` (pantalla Alertas). **Desvíos:** ver arriba.

---

## Fase 5 — Documentación Digital  ✅

Storage 100% local, sin backend. No requiere endpoint nuevo. **Alcance ampliado** respecto al plan original tras discusión de dominio con el PAS (ver desvíos).

### Flutter — ✅

- [x] Modelo de slots replanteado: **Personal** (Licencia) + **N bloques de vehículo** (sin límite), cada uno con 4 slots: Tarjeta verde o autorización · Tarjeta de circulación · Póliza · VTV/RTO. Cada slot lleva etiqueta legal (`OBLIGATORIA`/`RECOMENDADA`) y subtítulo curado.
- [x] Vehículos **100% client-managed** (propios o prestados) con "+ Agregar vehículo"; atajo que pre-carga las patentes aseguradas desde el cache de Home (`vehicleSuggestionsProvider`). Esto **elimina el problema del huérfano** (no se derivan del backend).
- [x] Captura con cámara/galería (`image_picker`) + file picker (`file_picker`) para PDF/imagen. Selector de origen en bottom sheet.
- [x] Almacenamiento en `<appDocs>/documents/` (`path_provider`) — directorio app-specific, no aparece en galería ni MediaStore.
- [x] Tabla drift `document_slots` + `document_vehicles` (schema v2 + migración), **scopeadas por email** para no filtrar documentos entre cuentas en un mismo device. Entidades = filas drift (sin DTO).
- [x] Visor full-screen: `photo_view` (imagen, pinch-zoom) y `pdfx` (PDF). Acciones de reemplazar/eliminar en el AppBar.
- [x] Bloque informativo "¿Qué tenés que llevar para circular?" (copy del PAS) + nota de almacenamiento local. Sin verificación de versiones, sin auditoría (spec v2 §4.1).
- [x] Pestaña `/documentos` reemplaza el `PhasePlaceholder` en el bottom nav.
- [x] iOS: `NSCameraUsageDescription` + `NSPhotoLibraryUsageDescription` en `Info.plist`.
- [x] Tests: `document_kind_test` (catálogo/etiquetas/orden) + smoke test de `DocumentsScreen`. `flutter analyze` limpio, `flutter test` 67/67 verde.

### Decisiones / desvíos clave

- **De "4 slots fijos" a "Personal + N vehículos".** El plan original asumía 1 auto. Con el PAS se separó **persona** (licencia, una sola) de **auto** (resto), y se permitió que el cliente cargue varios vehículos sin límite (vive en su dispositivo). Resuelve el caso real de 2+ autos sin pisar documentos.
- **Slot combinado "Tarjeta verde o autorización".** La cédula verde (titular) y la autorización a terceros resuelven el mismo problema (acreditar quién puede manejar el auto) → un solo slot `OBLIGATORIA`. Contexto: la cédula azul fue derogada (mayo 2024); el reemplazo es la autorización digital de Mi Argentina. La app guarda el screenshot/PDF de esa autorización.
- **Nomenclatura del PAS.** "Tarjeta verde" (término coloquial) como único nombre; "Tarjeta de circulación" se mantuvo para el comprobante del seguro (Art. 68) pese a la colisión con "tarjeta verde", por pedido explícito. Subtítulos lockeados con el PAS.
- **Sin slot de DNI** (fuera de scope: ya vive en Mi Argentina, no es doc del seguro).
- **Documentos NO se borran en logout** (son del usuario, persisten); solo el cache de `/polizas` se limpia. El scoping por email evita fuga entre cuentas.
- **Deps**: `image_picker 1.2.2`, `file_picker 11.0.2` (API estática `FilePicker.pickFiles`, ya no `.platform`), `photo_view 0.15.0`, `pdfx 2.9.2` (elegido sobre Syncfusion por licencia). `pdfx` re-exporta `photo_view`.
- **`HairlineHeader` ganó `countLabel`** (string libre "2/4") sin romper el `count` int existente.

### Iteración de UX ya aplicada (commit `d3c4f7e`)

Primera ronda de feedback del usuario en device, ya resuelta:

1. **Contraste de la leyenda.** "Los documentos se almacenan en este dispositivo…" estaba en `paperFaint` (casi el fondo, invisible). → `paperDim` + tamaño 12.
2. **Botón "+ Agregar vehículo" mal ubicado.** Colgaba del área Personal y se leía como parte de esa sección. → Ahora hay un encabezado de grupo **"Vehículos"** propio (con contador de autos) y el botón vive dentro de ese grupo, separado de Personal.
3. **Separación de bloques.** Personal y cada vehículo eran filas full-bleed continuas. → Cada bloque es ahora una **card NOIR** (`inkSoft` + borde hairline + esquinas redondeadas); cada vehículo es su propia card con header (ícono + alias/patente + contador `x/4` + menú), divisor, y sus 4 slots con divisores internos.

### Pendiente de diseño / UX (no bloqueante)

- **Verificación visual en device físico.** Se cerró con `flutter analyze` limpio + `flutter test` 67/67, y el usuario **confirmó en device que el flujo de subida funciona** (cámara/galería/archivo), pero **falta la pasada visual completa** en el Motorola: render exacto de las cards, visor PDF (`pdfx`) e imagen (`photo_view`) full-screen, reemplazar/eliminar, y el caso de 2+ vehículos.
- **"Detalles menores" señalados por el usuario** (sin enumerar aún — pedir la lista al retomar). Candidatos de pulido detectados al escribir la pantalla (`documents_screen.dart`), a confirmar:
  - **Etiqueta `RECOMENDADA`** del `_StatusTag` usa `paperFaint` — mismo riesgo de bajo contraste que la leyenda recién corregida; quizás subir a `paperDim` o repensar el tratamiento de la etiqueta legal (¿pill en vez de texto suelto?).
  - **Affordance del slot vacío vs. cargado:** hoy es un `+` mango (vacío) vs. chevron (cargado). Evaluar si comunica bien "tocá para cargar".
  - **Jerarquía tipográfica dentro de la card** (título Playfair 19 + sub mono + estado) — revisar densidad/espaciados contra el handoff.
  - **Bloque "¿Qué tenés que llevar para circular?"**: hoy es un toggle colapsable artesanal; ver si el diseño quiere algo más prominente (es el contenido de valor del feature).
  - **Estado vacío de "Vehículos"** (sin autos): hoy es una línea de texto simple; podría merecer un empty-state más cuidado con CTA.

**Fecha:** 2026-05-30 · **Commits:** `4710bf3` (deps) · `d3999a8` (schema drift v2 + HairlineHeader.countLabel) · `77804d2` (dominio/repo/controllers) · `4fbbf50` (pantalla/visor/selector + router + Info.plist) · `2335dd9` (tests) · `2dbde42` (roadmap) · `d3c4f7e` (UX: cards Personal/Vehículos + contraste). **Desvíos:** ver arriba.

---

## Fase 6 — Tuve un Siniestro  ✅

Botón global del bottom nav, no contextual a póliza. Solo Flutter — backend cerrado en Fase 2. Pendiente la verificación visual en device (no bloqueante).

### Backend — ✅ (Fase 2)

- [x] `POST /siniestro` con resolución PAS (titular → fallback shared_risk de mayor `sum_asegurada`) + rate-limit `5,1`. Respuesta `{pas: {name, phone}, notified_at}`.
- [ ] Pendiente: dispatch real de WhatsApp al PAS (hoy es TODO comentado).

### Flutter — ✅

- [x] `ClaimReport` (entidad única con `fromJson`/`toJson`, sin DTO) + `ClaimApi` sobre el `dioProvider` existente.
- [x] `ClaimLockStore` en `shared_preferences` scopeado por email (mismo patrón que `documents`), con expiración automática a las 48hs — al leer y detectar `now - notifiedAt >= 48h`, borra el lock y devuelve null.
- [x] `ClaimController` Riverpod con estado sellado (`ClaimInitial`/`ClaimSubmitting`/`ClaimNotified`/`ClaimNoPas`). Resuelve el PAS desde `homeController.bundle.pas` (sin llamada extra a `/polizas`). `refresh()` re-evalúa el lock al resume de la app.
- [x] `ConfirmSwipe` widget custom (sin deps nuevas): threshold 0.85, snap-back animado si soltás antes, fill color por arrastre, spinner durante submitting, retorno a 0 si el padre sale de submitting (error de API).
- [x] `ClaimScreen` con dos estados visuales:
  - **Estado A:** hero editorial ("Respirá. Estamos para ayudarte."), fila urgente del 911 con copy específico ("¿Hay alguien herido? Llamá al 911 ahora"), lista numerada de los 5 pasos del spec v2 §4.2 (texto literal del spec), `ConfirmSwipe` "Deslizá para avisarle a {nombre}" + CTA outline "Llamar a {nombre}".
  - **Estado B:** hero "Tranquilo. {Nombre} ya sabe.", fila 911 sigue visible (decisión del usuario), lista de pasos sigue visible, slider desaparece, CTA filled "Llamar a {nombre}" desde el lock cacheado.
  - **Fallback sin PAS:** hero "Respirá.", fila 911, pasos, copy de marca "Todavía no tenés un Productor asignado. Si es urgente y hay heridos, llamá al 911." — sin slider.
- [x] CTAs `tel:911` y `tel:` al PAS via `url_launcher` (ya en el proyecto). Llamada nunca automática — siempre CTA explícita (spec v2 §4.2).
- [x] Router: `/siniestro` apunta a `ClaimScreen` (eliminado el `PhasePlaceholder`).
- [x] 11 tests verdes: 7 lock store (round-trip, vigencia 47:59hs, expiración 48hs exactas, scope por email, clear, email vacío no-op) + 1 ConfirmSwipe standalone + 3 smoke ClaimScreen (Estado A con swipe + CTA, B sin swipe, sin PAS). Suite total 78/78. `flutter analyze` limpio.

### Decisiones / desvíos clave

- **Fila 911 siempre visible** (Estado A y B) — el usuario lo eligió: un siniestro grave puede escalar en cualquier momento. El spec dejaba ambigua la pertinencia ("visible si se considera pertinente por diseño").
- **Copy de la fila 911 reescrito** ("¿Hay alguien herido? Llamá al 911 ahora") en lugar del header "Primero · si es grave" del prototipo. Decisión del usuario por sentido de urgencia.
- **Slider implementado como `ConfirmSwipe` propio**, no `flutter_slidable` (que es para filas de lista, no para confirmar acciones). Sin deps nuevas: `url_launcher`/`dio`/`shared_preferences` ya estaban.
- **Lock 48hs cachea `pas_name`/`pas_phone`** además de `notified_at`, para que Estado B siga renderizando aunque la app abra sin red y el cache de Home no esté disponible.
- **`ClaimReport.fromJson` tolerante a PAS incompleto (fix 2026-07-09).** El parseo hacía `pas['phone'] as String` no-nullable: cuando el backend responde `200` con el PAS resuelto pero **sin teléfono cargado** (`phone: null`, dato real que el registro del PAS puede no tener — igual que `Pas.phone` en Home), el cast lanzaba `TypeError` y caía en el `catch (_)` genérico del controller → *"Algo se cortó. Probá de nuevo."* al hacer swipe. Ahora `pasPhone` es `String?` (coherente con `Pas`), el parseo tolera `pas` ausente / `name` null / `phone` null, y el lock store preserva el `null` (sin `?? ''`) para que Estado B **oculte** el botón de llamada en vez de intentar un `tel:` vacío. El aviso ya no falla por datos faltantes del PAS; completarlos sigue siendo del lado backend. Test de regresión en `test/features/claim/domain/claim_report_test.dart`.
- **"Documentar el siniestro"** del prototipo queda explícitamente fuera de scope (spec §7 lo marca como Fase 2 del feature).
- **"Avisá a tus contactos"** del prototipo (que linkea a Necesito Ayuda) **no se agregó** en esta fase — Fase 7 todavía está como `PhasePlaceholder`. Se va a sumar cuando Fase 7 quede lista, para no exponer un CTA que vaya a un placeholder.
- **Refactor mid-task: switch expression → if-chain.** Inicialmente la zona de acción usaba `switch (state) { ClaimInitial(:final pas) => Padding(...) }` como expression dentro del `children` del ListView. En tests se observó que el case `ClaimInitial` no materializaba sus widgets (el case ClaimNotified/ClaimNoPas sí). Se refactorizó a un helper `_actionsFor(...)` con `if (s is ...) return [...]`, que también dejó el código más legible. **Causa raíz real (descubierta después):** los widgets nunca eran "no construidos" — vivían al final del ListView lazy y caían fuera del viewport del test (`skipOffstage:false` no traversa Slivers lazy). Para encontrarlos hay que `scrollUntilVisible` primero. El refactor a if-chain igual quedó porque es más claro.

### Iteración de UX ya aplicada (post-feedback en device)

Primera ronda de feedback del usuario probando en Motorola Edge 50 (POST al backend verificado), ya resuelta:

1. **Banda 911 sin urgencia visual.** Primera versión era una fila con borde rojo + tipografía paper — se leía como "una fila más", no como alarma. → Reemplazada por una **banda con fondo rojo sólido**, hero text blanco display 26px, ícono SOS con **anillo blanco pulsando** (1.4s reverse), pill "911 →" en blanco sobre el rojo. Commit `eedba82`.
2. **Swipe y botón "Llamar a Andy" pegados se confundían.** → Reorganizado: el **swipe va arriba**, justo después de la banda 911 (es la decisión clave del flujo); los **5 pasos** en el medio; el **botón "Llamar a Andy" al final** (escape hatch si querés hablar en vivo). Outline en Estado A, **filled en Estado B** donde es la única acción disponible. Commit `eedba82`.
3. **Color "salmón" en la banda 911.** El token `bad` (#F26B6B) está pensado para errores soft (snackbars de validación) y no comunica suficiente urgencia para una emergencia real. → Banda 911 hardcodea **`_Call911Row.emergencyRed` (#D92020)** — rojo más saturado, dedicado al feature. `bad` queda intacto para el resto de la app. Commit `4ad531b`.

### Pendiente (no bloqueante)

- **Reset lock de 48hs durante dev.** Para volver a Estado A después de probar el POST, hoy hay que borrar datos de la app desde Ajustes de Android (re-login completo). Pendiente decidir si agregar un **botón de "reset lock" oculto solo en `kDebugMode`** (release builds no lo verían). Útil para iterar UX del swipe; no bloquea.
- **Detalles a iterar (candidatos detectados, no confirmados en device aún):**
  - Hero del Estado B usa el primer nombre del PAS en itálicas mango; revisar contraste contra el `paper`.
  - El fill de fondo del swipe es `mango.withValues(alpha: 0.18)`; ver si quema o queda muy sutil con el swipe arriba (más prominente).
  - Threshold 0.85 del swipe — ajustar si se siente duro de completar (no bajarlo mucho por riesgo de gesto accidental).
- **Cuando se complete Fase 7**, evaluar si sumar una fila tipo "Avisá a tus contactos" en `ClaimScreen` (entre la banda 911 y el swipe) que dispare el flow de Necesito Ayuda. Hoy queda afuera para no exponer un CTA que vaya a un `PhasePlaceholder`.

**Fecha:** 2026-05-30 · **Commits:** `45e4420` (modelo + API + lock store) · `fe60e1a` (controller + state) · `17dbc44` (screen + ConfirmSwipe inicial) · `0ab353d` (router) · `eef7295` (tests) · `8e9b099` (roadmap) · `eedba82` (UX iter: banda 911 + swipe arriba) · `4ad531b` (rojo emergencia). **Desvíos:** ver arriba.

---

## Fase 7 — Necesito Ayuda  ✅

> **Navegación:** el botón "Necesito Ayuda" va al **centro elevado del bottom nav** (rojo de emergencia, máxima accesibilidad con el pulgar). El 5º slot del bottom nav **ya quedó libre** al sacar Perfil (ver "Rediseño de navegación" abajo). **Implementado.**

### Backend (workflow-assistant) — ✅

- [x] CRUD `/contactos-emergencia` con máx 3 (Fase 2).
- [x] `POST /emergencia/notificar` (Estado 1 / 2) con dedup vía rate-limit `3,1` (Fase 2).
- [x] `DELETE /emergencia/tracking/{token}` (Estado 4) (Fase 2).
- [x] **`PATCH /emergencia/tracking/{token}/posicion`** — el device actualiza `last_lat/lon` cada ~2 min. **SIN `auth:mobile`** (lo llama el isolate del foreground service, sin Sanctum); autorizado por `update_secret` (decisión de seguridad C). `hash_equals` + 404 neutro / 410 si revocado-vencido. Throttle `30,1`.
- [x] **Decisión de seguridad C**: columna nueva `update_secret` (64 chars) separada del `token` de lectura. El `token` va en la URL pública que se comparte; el `update_secret` nunca sale del device (única llave de escritura). `notificar` Estado 2 lo devuelve; `$hidden` en el modelo para no serializarlo nunca.
- [x] **HTML con mapa en `GET /track/{token}`** vía content-negotiation (JSON si `Accept: application/json` — mantiene la app y los tests; HTML Leaflet/OSM al abrir en browser). Polling cada 20s; estado "ya no disponible".
- [x] 17 tests Pest (PATCH ok/404-neutro/410/validación/sin-Sanctum + no expone secreto), suite Mobile 66/66, Pint pass, PHPStan 0.
- [ ] **Deuda:** dispatch real de WhatsApp a los contactos (TODO comentado en `notify`). Depende de la WhatsApp Business API, todavía no integrada en el monorepo (misma deuda que `/siniestro`). Agendada para fase posterior.

### Flutter (app/) — ✅

- [x] Deps nuevas (maintenance verificado en pub.dev): `share_plus 12.0.2` (Flutter Favorite; 12.x por constraint de Flutter SDK), `flutter_foreground_task 9.2.2` (verified, `onRepeatEvent` + `foregroundServiceType: location`).
- [x] Dominio sin DTO: `EmergencyContact` (E.164 que espeja la regex del backend, sin libphonenumber) + `EmergencyTracking`.
- [x] `EmergencyApi` (contactos CRUD + notificar 1/2 + revocar) sobre el `dioProvider` heredado.
- [x] `EmergencyController` (Riverpod): contactos + tracking activo; acciones devuelven error en voz de marca o null. `ActiveTrackingStore` (shared_prefs scopeado por email) para restaurar el tracking activo al reabrir.
- [x] Pantalla "Necesito Ayuda" con los 4 estados (banda 911 siempre visible).
- [x] Estado 1: GPS one-shot (reusa `getDeviceLocation` de weather) + `POST { estado:1 }`.
- [x] Estado 2: `POST { estado:2 }` → tracking + `tracking_url` + Share nativo (`share_plus`) + arranca el foreground service.
- [x] Estado 3 (911): `tel:911` + bottom sheet con checkbox "No avisar a mis contactos" **destildado por defecto** (por defecto avisa → Estado 1).
- [x] Estado 4: `DELETE /emergencia/tracking/{token}` + corta el foreground service (frena el servicio aunque falle el DELETE).
- [x] Permisos escalonados: "while in use" al abrir contactos → "always" al activar Estado 2 + `requestNotificationPermission`.
- [x] Android: foreground service `location` con notificación persistente ("MANGO está compartiendo tu ubicación"). Isolate top-level (`@pragma vm:entry-point`) que postea cada 2 min con `update_secret`; en 410 corta el servicio.
- [x] iOS: `UIBackgroundModes = location` + `NSLocation*UsageDescription` en `Info.plist`.
- [x] CRUD UI de contactos (pantalla propia, máx 3, validación + normalización E.164), accesible desde la pantalla y desde **Perfil → Contactos de emergencia**.
- [x] Navegación: botón central de emergencia en `MangoBottomNav` (rojo) cableado a `/ayuda` sobre el navigator raíz + `EmergencyBar.onAyuda`/`onSiniestro` del Home cableadas. Banda 911 extraída a `Emergency911Band` compartido (reusado por Siniestro y Ayuda; `claim_screen` refactorizado).
- [x] Tests: `EmergencyContact` (E.164), `EmergencyTracking` (json/expiry), `ActiveTrackingStore` (round-trip/expiry/scope/clear). Suite total **95/95**, `flutter analyze` limpio.

### Decisiones / desvíos clave

- **Decisión de seguridad C (llave de escritura separada).** Discutido con el usuario: (A) PATCH público autorizado solo por el token de la URL se descartó (un link filtrado permitiría postear posiciones falsas); (B) PATCH bajo Sanctum se descartó (el isolate no tiene el token y puede expirar a mitad del tracking). Se eligió (C): `token` de lectura (compartido) ≠ `update_secret` de escritura (solo en el device).
- **911 dispara Estado 1, no Estado 2.** El spec §4.3 sugiere que el 911 active por defecto el Estado 2 (tracking). El kickoff de esta fase pidió Estado 1 (ubicación estática) — más simple y sin foreground service en el camino del 911. Implementado según el kickoff; revisar si se quiere tracking en el 911.
- **HTML del `/track` por content-negotiation** en lugar de cambiar el endpoint a HTML duro: mantiene el JSON para la app/polling y los tests de Fase 2 sin tocarlos.
- **`share_plus` 12.0.2** (no 13.x) por el constraint `Flutter >=3.38.1` de la 13; 12.x sigue siendo Flutter Favorite y mantenida. API nueva `SharePlus.instance.share(ShareParams(...))`.

### Verificación

- [x] **End-to-end en device físico (Motorola Edge 50)** — confirmado por el usuario: los 4 estados funcionan, el tracking en background postea, el Share del link y el HTML del `/track` con mapa andan bien.

### Pendiente (no bloqueante)

- **WhatsApp dispatch real** (deuda, ver Backend arriba). Detalle completo en [`workflow-assistant/docs/deuda-whatsapp-dispatch.md`](../workflow-assistant/docs/deuda-whatsapp-dispatch.md).
- **Reset de tracking en dev**: igual que el lock de Siniestro, para iterar UX conviene un atajo en `kDebugMode`.
- **Fila "Avisá a tus contactos" en `ClaimScreen`** (deuda de Fase 6, ahora desbloqueada): sumar un CTA en Siniestro que abra `/ayuda`. Quedó afuera de Fase 7 para no expandir scope; es un cambio chico.
- **Mejorar la cadencia/UX del mapa del tracking — ✅ v1 implementada (pendiente verificación en device).** El device muestrea cada 10s y sube un batch de 4 (~cada 40s) con `sampled_at`; el backend lo guarda en `emergency_track_positions` y lo **reproduce con offset de 70s** (`effective_at` anclado al `now()` del server para evitar clock-skew) → mapa suave cada ~10s con atraso ~constante de ~1:10. El marcador del `/track` se **desliza** (interpola) entre updates y poll-ea cada 10s. Commits: workflow-assistant `405126b` (replay) · `053dc40` (mapa) · mango-mobile `8aafe03` (muestreo en batch).
- **Mejoras futuras del tracking (no implementadas) — optimizar UX del mapa sin sobrecargar el backend.** La v1 sube un batch cada ~40s **siempre**, incluso parado (~90 requests/h fijos). Objetivo: **máximo cómputo en el móvil, mínimos requests**. Estrategias, de menor a mayor sofisticación:
  1. **Gating por movimiento (idea del usuario).** Leer cada 10s; enviar solo si se movió ≥ umbral (p. ej. 50 m) desde la última posición **enviada**; si no, esperar. **Heartbeat** obligatorio cada ~2 min aunque esté quieto (señal de "sigo vivo" + refresca `last_updated_at`). Parado → ~1 request/2min en vez de 90/h.
  2. **`distanceFilter` nativo de geolocator.** En vez del timer de 10s, usar `Geolocator.getPositionStream(LocationSettings(distanceFilter: 50))`: **el SO emite solo cuando el device se movió ≥ 50 m**, con su propia optimización de batería. La app solo empaqueta y envía lo que llega. Pushea el gating a la capa nativa. + un timer liviano para el heartbeat.
  3. **Umbral adaptativo por velocidad.** Calcular velocidad en el device entre fixes; a alta velocidad (ruta) subir el umbral (p. ej. 200 m) — el mapa a zoom normal no necesita resolución de 50 m a 100 km/h — y a baja velocidad (caminando) bajarlo. Evita inundar el backend en autopista.
  4. **Dedup + filtro de jitter en el cliente.** Descartar fixes con baja `accuracy` o que sean ruido GPS estando quieto (el dot "tiembla" parado). Solo viajan posiciones significativas.
  5. **Dead-reckoning en el visor (avanzado).** Si el device manda también rumbo+velocidad, la página del mapa **extrapola** el movimiento entre updates → se necesitan aún menos envíos para verse fluido.
  - **Dirección recomendada:** #2 (`distanceFilter` nativo) + #1 (heartbeat) + #3 (umbral por velocidad), apoyado en el replay/interpolación ya hechos. El backend queda "tonto" (guarda lo que llega y reproduce); toda la inteligencia de cuándo enviar vive en el móvil.

**Fecha:** 2026-05-31 · **Commits (workflow-assistant):** `20b9562` (PATCH posición + update_secret + HTML mapa). **Commits (mango-mobile):** `5ed481e` (Flutter: 4 estados + foreground service + nav) · `65f5f9e` (roadmap). **Desvíos:** ver arriba. **Verificado E2E en device.**

---

## Fase 8 — Recordatorios  ❌ Descartada

**Decisión de producto (2026-05-31): no se implementa.** Durante el planning de la
fase se concluyó que un recordatorio por fecha (vencimiento de licencia, VTV, etc.)
es **redundante con la app nativa de Recordatorios/Calendario del teléfono**, que
ya resuelve el caso de uso mejor (widgets, sync entre dispositivos, integración
con el SO) y contra la que no tiene sentido competir con una versión inferior
embebida. MANGO aporta valor donde es **dueño del dato** (pólizas, PAS, clima),
no replicando una utilidad genérica del SO.

Se evaluaron dos modelos antes de descartar: (1) recordatorios tipados
licencia/VTV acoplados al vehículo con badge por card de póliza, y (2) un
recordatorio **genérico** (título + detalle + fecha + anticipación, sin acople a
vehículo). Fue al aterrizar el modelo genérico que se hizo evidente que era
exactamente lo que la app nativa ya hace, y se decidió dejarlo afuera del spec.

**No se escribió código.** No se sumó la dep `timezone` ni la tabla drift
`reminders`; el schema drift sigue en **v2**.

**Nota de limpieza pendiente (no de esta fase):** la campanita del header de Home
(`home_screen.dart`, `CircleIcon` con `badge: true` hardcodeado y `onTap: () {}`
vacío) quedó como placeholder muerto de cuando se preveía colgar ahí los
recordatorios. Evaluar quitarla o reutilizarla para el historial de Alertas.

**Fecha:** 2026-05-31 (descartada en planning) · **Commits:** — · **Desvíos:** feature completo fuera de scope.

---

## Fase 9 — Vehículo Compartido (`shared_risk`)  ✅

**Nombre en UI: "Vehículo Compartido"** (la cuenta es individual; lo que se
comparte es el auto). Código sigue `shared_risk`. **Modelo "email, sin
aceptación"** (decisión de producto, discutida en detalle al arrancar la fase):
la llave es el email verificado por OAuth, así que invitar por email ya habilita
el acceso del invitado. **Se descartó** el endpoint `accept` + deep links +
pantalla de aceptación (redundantes: si podés loguearte con ese email, *sos* esa
persona). Eso además destrabó el bloqueo del dominio placeholder (sin deep links
no hacen falta App Links / Universal Links verificados).

### Flujo final

- **Titular:** fila "Compartir vehículo" al pie de la card de póliza (Home,
  expandida) → pantalla "Personas con acceso" → invitar (nombre + email) →
  lista de conductores + Share de texto plano + revocar.
- **Invitado:** el vehículo le aparece solo en Home (sección "Cuenta
  compartida", cubierta por `GET /polizas`); acción "Quitar vehículo" en la card
  → auto-revocación.

### Backend (workflow-assistant) — ✅

- [x] `GET /shared-risks/{polizaId}` + `POST /shared-risks/invitar` (idempotente, máx 2) + `DELETE /shared-risks/{polizaId}/{conductorId}` (Fase 2).
- [x] **Migración `name` en `shared_risks`** (nullable) — el invite recibía `name` y lo tiraba; ahora se persiste y se devuelve en el payload para que "Personas con acceso" muestre a quién invitó. Verificada contra `information_schema`.
- [x] **`SharedRisk::accessible()`** (no revocado + no vencido, **sin exigir `accepted_at`**) reemplaza a `active()` en la visibilidad del invitado (`PolizasController::riesgosCompartidos` + gate 403 de `isSharedWith`). **Era el hueco crítico del modelo sin aceptación:** `/polizas` filtraba con `active()` (exige `accepted_at`), que ninguna invitación real setea → el invitado no veía nada. `accepted_at` queda **vestigial**.
- [x] **`DELETE /shared-risks/mias/{riskId}`** — auto-revocación del invitado ("Quitar vehículo"), autorizado por match del email autenticado (no es titular, no maneja `polizaId`).
- [x] Seeder: invitación del lado titular (el Corolla del dev compartido con "Sofía") para ver "Personas con acceso" en dev sin invitar a mano.
- [x] 70/70 Mobile (incl. nuevos: `name` persistido, pendiente-visible sin aceptar, auto-revoca, 404 por email ajeno), Pint pass, PHPStan 0.

### Flutter (app/) — ✅

- [x] Dominio `Conductor` (vista del titular sobre la fila; `displayName` cae al email si no hay nombre) — sin DTO.
- [x] `SharedRisksApi` (listar/invitar/revocar titular + `quitarVehiculo` invitado) + `ConductorsController` (family por polizaId, acciones devuelven error en voz de marca, valida email + tope 2).
- [x] `ManageConductorsScreen` ("Personas con acceso"): hero del vehículo + copy honesto, lista de conductores (nombre/email + Share + revocar con confirm), form de invitar (nombre + email) con la aclaración de documentos **en el momento de cargar los datos**.
- [x] Fila "Compartir vehículo" al pie de `PolicyCard` + ruta `/vehiculo-compartido/:polizaId` (label/patente por `extra`).
- [x] Acción "Quitar vehículo" en `SharedRiskCard` + confirm ("se deja de mostrar; el titular puede volver a compartirlo") → `quitarVehiculo` + refresh de Home.
- [x] **Punto A ya cubierto:** `vehicleSuggestions` (Documentación) ya incluye las patentes de `riesgosCompartidos` — el invitado no tipea la patente al cargar la doc del auto compartido. Sin cambios.
- [x] Share de texto plano (sin link mágico): *"Te di acceso a mi {auto} en MANGO. Bajá la app y entrá con tu mail."*
- [x] Tests: `Conductor` (fromJson/displayName) + smoke de la pantalla (lista + copy + CTA + tope). Suite total **101/101**, `flutter analyze` limpio.

### Decisiones / desvíos clave

- **Spec §4.6 "ve la documentación completa" quedó viejo frente a Fase 5.** Los documentos son locales por device (constraint #3): el invitado **NO** recibe los del titular, **carga los suyos**. La UI lo aclara honestamente (constraints 5/6) en vez de prometer algo que la app no entrega. Lo que el invitado sí obtiene: cobertura del vehículo + PAS del titular.
- **Spec reconciliado a v2.1** (2026-05-31): se actualizaron §4.6 (modelo sin aceptación, email+nombre, no comparte docs, "Quitar vehículo", "Compartidos conmigo"), §4.2 (prelación de PAS de 3 niveles), §3 (badge de recordatorios descartado) y la tabla de contratos (endpoint `mias/{riskId}`). El spec vuelve a ser autoritativo. Se renombró el label de la Home "Cuenta compartida" → "Compartidos conmigo" (estaba pendiente de Fase 9).
- **Invitar por email, no por teléfono** (el spec decía "nombre + teléfono"): todo el modelo de identidad es por email OAuth (Pattern C) y el backend ya matcheaba por email. El teléfono no sirve como llave.
- **Re-invitación tras "Quitar":** si el invitado se sale y el titular lo vuelve a invitar, reaparece (es por email). Comportamiento simple y aceptado: el titular manda sobre compartir, el invitado sobre su vista.
- **FCM "refrescá pólizas" diferido** — el refresh on-foreground/pull ya alcanza para MVP (la spec lo marca como aceleración). Aparece/desaparece al próximo sync.

### Pendiente (no bloqueante)

- ✅ **Verificación E2E en device — HECHA (2026-06-01).** Los dos lados confirmados por el usuario en device: titular invita/comparte/revoca; invitado ve/quita.
- ✅ **Resolución de PAS en Siniestro — RESUELTO (commit aparte).** Prelación implementada en `SiniestroController::resolvePas`: **1) tu PAS · 2) PAS del titular del vehículo compartido (mayor `sum_asegurada`, ahora con criterio `accessible()` — funciona sin `accepted_at`) · 3) default `config('mango.default_pas_email')` ← `MANGO_DEFAULT_PAS_EMAIL`**. El `422 NO_PAS_ASSIGNED` solo dispara si tampoco hay default. Nuevo `config/mango.php` + env documentada en `.env.example`. 6 tests Siniestro verdes (incl. tier 2 pendiente sin aceptar + caída al default), PHPStan 0.

**Fecha:** 2026-05-31 · **Commits:** mango-mobile `3a3b9ca` (Flutter) · workflow-assistant `d3c4620` (backend Fase 9 + Siniestro + des-mockeo) · spec/roadmap `dcde120`. **Desvíos:** ver arriba.

---

## Fase 10 — Des-mockeo / preparación para API real  🚧

Dejar la arquitectura lista para enchufar la data real sin reescribir lógica.
La idea es que cada "mock" tenga **un solo seam** que se apaga por config/flag,
no condicionales mock dispersos por los controllers. Algunas partes se pueden
hacer ya (no dependen de ninguna API externa); otras están **bloqueadas** hasta
tener la WhatsApp Business API y la API de datos de pas-web/aseguradoras.

### Hecho ✅

- [x] **Seam único de resolución de Customer.** `MobileAccount::resolveCustomerForMock()` → `resolveCustomer()` (nombre neutro). El fallback por email (mock laxo) quedó detrás de `config('mango.mock_customer_matching')`. Los 4 call sites (Polizas ×2, Siniestro, SharedRisks) llaman siempre al seam. **Flip a real = `MANGO_MOCK_CUSTOMER_MATCHING=false`, cero código.** Test de modo estricto (flag off → no matchea por email) verde. 73/73 Mobile, PHPStan 0.
- [x] **PAS default configurable** (`config('mango.default_pas_email')`) — ya hecho en la tarea de Siniestro; el `config/mango.php` es el lugar central del des-mockeo.

### Bloqueado por APIs reales ⏸️

- [ ] **Dispatch de WhatsApp** (`POST /siniestro`, `POST /emergencia/notificar` Estado 1 y 2). Hoy se devuelve el PAS / `{ok}` sin mandar nada (TODOs en código). Depende de la **WhatsApp Business API**, no integrada en el monorepo. **Deuda documentada en detalle (3 puntos de dispatch, destinatarios, contenido, plan de implementación):** [`workflow-assistant/docs/deuda-whatsapp-dispatch.md`](../workflow-assistant/docs/deuda-whatsapp-dispatch.md). Cuando esté: dispatch detrás de un servicio inyectable + Job async (no `if (mock)` en el controller).
- [ ] **Fuente de datos real** (PAS, Customer, Risk, Póliza salen del seeder). Reemplazar por la API de pas-web / aseguradoras. El seam `resolveCustomer()` ya aísla el lado identidad; falta el lado catálogo (pólizas/riesgos) — definir su seam cuando exista el contrato.

### Housekeeping menor 🔧

- [x] **Referidos** (`ReferidosController` + ruta `GET /referidos/link`) — **ELIMINADO (2026-06-02, commit `d8412f8`).** El stub era del modelo viejo de referidos con link único; la 4.7 ("Compartir MANGO", spec v3.0) es client-only y no usa backend. Borrados controller + ruta + test.
- [ ] **Códigos de error snake_case de Fase 1** (`invalid_firebase_token`, `apple_relay_email`) → uniformar a SCREAMING_SNAKE_CASE (la app ya los consume; coordinar el cambio con Flutter).
- [ ] **Refactor "Customer → Lead"** (~50 referencias en el chat de cotización) — su propia mini-fase, ya anotado desde Fase 2.

**Fecha:** 2026-05-31 (seam de Customer + PAS default) · **Commits:** workflow-assistant `d3c4620` (incluido en el commit de backend de Fase 9). · **Desvíos:** —

---

## Fase 11 — Compartir MANGO (feature 4.7)  ✅

Crecimiento de boca en boca, **sin programa de afiliación**. Reemplaza la antigua
"Gamificación y Referidos" (descartada definitivamente). Spec autoritativa:
[`docs/mango-app-specs-v3.md`](docs/mango-app-specs-v3.md) §4.7.

**Principio:** la app no fabrica el momento de recomendación (no dispara mensajes
post-siniestro/alerta/nada) — solo está lista y sin fricción cuando el cliente
quiere correr la voz. El momento real es offline.

### Backend — N/A

- Feature **100% client-side**. No hay endpoint. Al implementar: **borrar** el
  `ReferidosController` + la ruta `GET /referidos/link` (stub del modelo viejo,
  ver Fase 10 → Housekeeping).

### Flutter (app/) — ✅

- [x] **Card al pie del feed de Home** — último ítem, después de pólizas propias y
  "Compartidos conmigo". No banner fijo, no popup, no interrumpe; se llega
  scrolleando. Copy canónico de la card (§4.7): título **"Pasá el dato"** + cuerpo
  + CTA **"Compartir"** (ícono share). `ShareMangoCard` reusa el atom `MangoCard` +
  `MangoButton` (tap en la card o en el botón disparan el mismo share). También hay
  un botón **"Compartir"** en Perfil (mismo share, vía `ShareMangoCard.share()`).
- [x] **Acción:** abre el **share sheet nativo** (`share_plus`, ya en el proyecto
  desde Fase 7) con el **mensaje por defecto fijo** (sin campo de edición en la
  app). Texto canónico de §4.7 en `ShareMangoCard.shareMessage`.
- [x] **Link con UTM genérico** (`?utm_source=app_share`) — `EnvConfig.appShareUrl`,
  sobreescribible con `--dart-define=MANGO_SHARE_URL=...`. **Dominio placeholder**
  (`mangobroker.com.ar`) hasta decidir el definitivo (ver [[project-bundle-id]]).
  Medición **agregada** por canal; no identifica al que comparte ni al destinatario.
- [x] Tests: `share_mango_card_test` (copy canónico + CTA + el mensaje lleva el
  link con UTM, en primera persona) + assert en el smoke de Home (la card cierra
  el feed). Suite total **103/103**, `flutter analyze` limpio.
- [x] **Fix de copy del `shareMessage` (2026-06-09).** El copy del widget había
  cambiado a "Tengo mi auto asegurado en MANGO… si **hay** tormenta…" pero el test
  seguía esperando el copy viejo ("Tengo el seguro del auto en MANGO", "granizo") →
  test rojo. Canónica = la copy viva del widget; se corrigió el typo gramatical
  ("si **se hay** tormenta" → "si hay tormenta") y se alinearon los asserts del test
  (`Tengo mi auto asegurado en MANGO`, `tormenta`). `share_mango_card_test` verde 2/2.
  Abierto: producto puede preferir "granizo" sobre "tormenta" (más concreto para auto)
  — cambio de una palabra en widget + test si se decide.

### Pendiente

- [x] **Verificación E2E en device — HECHA (2026-06-02).** Confirmado por el usuario:
  rediseño del Home + share sheet nativo (mensaje + link) funcionando. Commit `03f875d`.
- [x] **Backend housekeeping (workflow-assistant) — HECHO (2026-06-02).** Borrados
  `ReferidosController`, su ruta `GET /referidos/link` y su test (stub del modelo
  viejo; la 4.7 es client-only y la app ya no lo consumía). Suite Mobile 67/67,
  Pint pass, PHPStan 0. Commit workflow-assistant `d8412f8`.

### Notas de producto (del spec, no perder de vista)

- **Arrancar abajo a propósito:** es más fácil subir la card que bajarla. Si la
  medición muestra descubrimiento nulo, se promueve a banner superior (riesgo
  asumido por producto). No arrancar arriba.
- **Reality check:** feature **multiplicador** del boca en boca, no su motor. Si
  no llegamos rápido a las 1.000 pólizas, revisar producto y canales — **no**
  reintroducir gamificación.
- **Sin recompensas** (§4.7): pagar al cliente por referir probablemente roce
  normativa SSN sobre comisiones a no-matriculados. Verificar con la matrícula del
  PAS antes de cualquier futura excepción.

**Fecha:** 2026-06-02 · **Commits:** mango-mobile `03f875d` (rediseño Home + card Compartir) · workflow-assistant `d8412f8` (borrado del stub de referidos). · **Desvíos:** se sumó un rediseño del Home (logo, sin EmergencyBar superior, cards colapsadas, botón WhatsApp circular del PAS, splash full-width) junto con la card 4.7 — ver "Rediseño de navegación".

---

## Fase 12 — Entrega de documentación de póliza  🚧

Contraparte Flutter del feature backend "mantenimiento de documentación de póliza"
(workflow-assistant v3, F1–F5). Contrato canónico:
`workflow-assistant/docs/v3/03-entrega-documentacion-app.md`. **No** confundir con la
Fase 5 (slots offline locales): acá los PDFs viven en el backend (R2) y se sirven con
URL firmada.

### Backend — ✅ (workflow-assistant, ya estaba)

- `GET /polizas` → cada `polizas_propias[]` trae `tiene_documentos` (bool, aditivo).
- `GET /polizas/{id}/documentos` → `{ documentos: [{ kind, url (R2 firmada ~15 min), captured_at }] }`. Vacío si vencida.
- `POST /auth/session` → `user.id` (para el topic FCM por cuenta).
- Push FCM **data-only** al topic `account-{user.id}`: `{ type: policy_document, poliza_id, kind }`.

### App (Flutter) — ✅ código + tests

- [x] `PolicyDocument` (una clase, sin DTO) + `PolicyDocumentKind` (enum con label ES) — `features/home/domain/policy_document.dart`.
- [x] `Poliza.tieneDocumentos` (parse aditivo, default false para cache vieja).
- [x] `PolizasApi.fetchDocumentos(id)` + `PolizasRepository.getDocumentos(id)` (siempre a red — la URL firmada no se cachea).
- [x] UI: acción "Descargar documentación" en `PolicyCard` (solo si `tieneDocumentos`) → bottom sheet `policy_documents_sheet.dart` (loading/error/vacío, lista por kind) → visor `policy_document_viewer_screen.dart` (baja el PDF firmado, pdfx, share/guardar).
- [x] FCM: suscripción a `account-{user.id}` en login + restore de cache; desuscripción en logout (`auth_controller`). `AuthUser.id` parseado + persistido en snapshot.
- [x] Handler **único** de background en `main.dart` ruteado por `type` (FCM admite un solo `onBackgroundMessage`): `acp` → clima, `policy_document` → docs. Foreground + notificación local + tick que refresca el Home (`policy_document_messaging.dart`).
- [x] Tests: parse de `PolicyDocument`/kind, `Poliza.tieneDocumentos`, `fetchDocumentos` (adapter Dio mockeado), widget de `PolicyCard` (acción condicional). `flutter analyze` limpio, `flutter test` verde (115).

### Pendiente

El pendiente original —"E2E en device contra el backend v3"— tenía dos mitades. Una está cerrada:

- [x] **Descarga del PDF firmado en device — HECHA**, contra `visred-sandbox`. Abrir la póliza,
      "Descargar documentación", bajar el PDF de R2 por URL firmada y verlo en el visor: funciona.
- [ ] **Recepción del push `account-{id}`** (foreground, background y arranque en frío). Es la
      mitad frágil: el arranque en frío pasa por el isolate de background de `main.dart`, que es
      donde se rompen estas cosas. Sin esto la fase no se cierra.

> No bloquea la publicación: la ficha de Play promete la descarga, que sí está verificada, y un
> revisor no tiene forma de disparar un push de documentación nueva.

### Decisiones

- **Visor propio** (no se reusó `DocumentViewerScreen` de los slots, acoplado a `DocSlotView` + reemplazar/eliminar): se reusan los widgets pdfx, el visor de póliza es de solo lectura.
- **Nota de seguridad heredada del contrato:** el topic `account-{id}` es adivinable; el push es data-only (no lleva el PDF, que sigue detrás de la API autenticada). Endurecer con token opaco por cuenta si alguna vez el push llevara contenido sensible.

**Fecha:** 2026-06-22 · **Commits:** _(pendiente — no commiteado hasta OK en device)_ · **Desvíos:** ninguno respecto al contrato.

---

## Fase 13 — Identidad de la app: nombre, ícono y splash nativo  ✅

Primer paso de preparación para publicar. Hasta acá el launcher decía `mango_mobile` con el
ícono de Flutter y el arranque en frío mostraba una pantalla blanca.

### Marca — sincronización con `workflow-assistant`

El isotipo había evolucionado en la web y Flutter quedó atrás. La geometría era idéntica
(`mangoIsotype.json` tiene las mismas paths que `assets/brand/`), la divergencia eran tres
atributos, ahora alineados en los 4 SVG de `app/assets/brand/`:

- [x] Hoja y ramita de `#FFA040` a verde hoja — `#4FCA82` en dark, `#2E9C5A` en light
      (`--mg-leaf` de `workflow-assistant/resources/css/mango.css`).
- [x] Ramita de `stroke-width` 2 a 2.5.
- [x] Punto del wordmark al mango `#FF6B00` (venía en el color del texto).

Impacto visible: header del Home, login y splash Dart. `mango-mark-light.svg` era byte a byte
igual al dark; ahora difieren de verdad, que es lo que `MangoLogo` ya asumía.

### Ícono

- [x] Cuatro SVG fuente en `app/icon/` (fuera de `assets/`, que se empaqueta entero en el APK)
      + generador `app/tool/icons/build-icons.mjs` (Node + sharp) → **43 bitmaps**. Ver
      `app/tool/icons/README.md`.
- [x] Android: launcher legacy (5 densidades), adaptive con `background`/`foreground`/`monochrome`
      (`mipmap-anydpi-v26/ic_launcher.xml` + `values/colors.xml` nuevo con `ink` y `mango`).
- [x] iOS: los 15 PNG del appiconset, sobreescritos en su lugar — el `Contents.json` no se tocó
      porque sus `filename` ya coincidían. El de 1024 sale sin canal alpha (requisito del App Store).

### Ícono de notificación — regresión que este cambio hubiera introducido

Android aplana el small icon a silueta por alpha. Con el ícono viejo (dibujo sobre transparente)
zafaba; con un launcher de fondo ink sólido pasaba a verse un **cuadrado blanco** en cada alerta
meteo y en cada aviso de documento.

- [x] `drawable-*/ic_stat_mango.png` — contorno del isotipo en blanco sobre transparente.
- [x] `notificaciones_locales.dart` apunta ahí (es el dueño único del `initialize()`, así que
      cubre a los dos notifiers de una). Cada notifier ya pasaba su propio `color`, con el que
      el sistema tinta la silueta.
- [x] Meta-data de FCM (`default_notification_icon` + `default_notification_color`) por si el
      backend alguna vez manda un payload `notification` en vez de data-only.
- [x] El foreground service de "Necesito Ayuda" también heredaba el launcher:
      `LocationTracker.start()` ahora pasa `NotificationIcon(metaDataName: …)`.

### Splash nativo

`AppThemeMode` arranca siempre en `ThemeMode.dark`, así que el splash Dart es siempre ink → el
launch nativo va ink incondicional, sin variantes `-night` y sin flash de transición.

- [x] Android: `launch_background.xml` (y `-v21`) con `@color/ink` + el isotipo centrado.
      `LaunchTheme` pasó a `Theme.Black.NoTitleBar` también en `values/`.
- [x] **`NormalTheme` también pasó a `@color/ink`** (desvío respecto del plan): Flutter cambia de
      `LaunchTheme` a `NormalTheme` en `onCreate`, antes del primer frame, así que dejarlo en
      `?android:colorBackground` traía el flash blanco de vuelta por esa rendija.
- [x] iOS: `LaunchScreen.storyboard` con fondo ink y `LaunchImage` real (eran placeholders de
      1×1 px de 68 bytes).

### Nombre

- [x] `android:label` → `MANGO`; `CFBundleDisplayName` y `CFBundleName` → `MANGO`.
- [x] `description` del `pubspec.yaml` (era `"A new Flutter project."`).
- [x] `emergency_screen.dart` decía "Mango": única ocurrencia en minúscula-título de la UI.
- **`name: mango_mobile` del pubspec no se tocó** — es el identificador del paquete Dart (obliga
  snake_case, no es visible al usuario, lo importan 30 archivos).

### Verificación

- [x] **Android, en device (2026-09-21).** Launcher, splash, ícono de notificación y themed icon,
      vistos en el teléfono. Antes de eso, con Gradle sin levantar en esta máquina
      (`Unable to establish loopback connection`), los recursos se habían validado con
      **AAPT2 compile + link** directo: linkeaba limpio y `dump badging` devolvía
      `application-label:'MANGO'` con `icon='res/mipmap-anydpi-v26/ic_launcher.xml'`. Eso probaba
      que los recursos eran válidos, no que se vieran bien — el device es lo que cerró la fase.
- [ ] **iOS, sin verificar.** No bloquea el cierre de la fase: iOS todavía no se puede correr
      contra Firebase (falta el `GoogleService-Info.plist`, ver abajo). Cuando se desbloquee hay
      que mirar ícono, splash y la status bar del launch screen.

### Decisiones

- **Variante del ícono:** isotipo sobre ink `#0A0908`, con el **trazo ×1.6** solo en la rendición
  ícono. Es ajuste óptico, no rediseño: con el trazo original el contorno desaparece en
  `Icon-App-20x20@1x`. Se descartaron el trazo fiel (ilegible chico) y el fondo mango pleno
  (rompe el dark-first y pierde la hoja verde recién adoptada).
- **Generador propio en vez de `flutter_launcher_icons`:** no genera el small icon de
  notificación (que hacía falta igual) ni el splash, y el appiconset de iOS ya tenía los nombres
  correctos. Cero dependencias nuevas en `pubspec.yaml`.
- **Bundle ID sin tocar** (`ar.com.mangobroker.mango_mobile`). Sigue siendo provisional hasta
  definir el dominio, pero cambiarlo invalida `google-services.json` y los clients OAuth. **Si se
  va a cambiar tiene que ser antes del primer release** — después el `applicationId` es inmutable.

### Fuera de alcance, pero bloqueante para publicar en iOS

- No hay `GoogleService-Info.plist` en el repo: el bundle id de iOS no tiene app registrada en el
  proyecto Firebase `mango-broker`.
- La status bar del launch screen de iOS usa el estilo `default`, que en un device con el sistema
  en modo claro pinta texto oscuro sobre el ink. Se arregla con `UIUserInterfaceStyle = Dark` en
  el `Info.plist`, que además fija los controles nativos en dark — decisión aparte.
- Variantes dark/tinted del ícono de iOS 18: el `Contents.json` del template de Flutter no las
  declara.

**Fecha:** 2026-09-20 (commiteado 2026-09-21) · **Commits:** `5d671ed` (marca: isotipo al día con
la web) · `00516bf` (ícono + generador) · `9fea4e1` (small icon de notificación) · `733cf69`
(splash nativo) · `f1c8c4c` (nombre MANGO). · **Desvíos:** `NormalTheme` a `@color/ink` — ver
arriba. · **Verificado en device Android (2026-09-21).** iOS queda sin verificar, bloqueado por
el `GoogleService-Info.plist` que falta.

---

## Fase 14 — Publicación en Google Play  🚧

Segundo paso de preparación para publicar, después de la identidad de la Fase 13. El lado técnico
ya estaba: lo que faltaba eran requisitos de política de Google Play.

### Estado del artefacto

- [x] **`app-release.aab` firmado** — 49,8 MB, `versionCode=5`, `versionName=1.0.0`, `minSdk=24`,
      `targetSdk=36` (cumple el requisito vigente desde el 31-ago-2026). Firma verificada con
      `jarsigner`: `CN=Mango Broker`, la del keystore de release, RSA 2048, válido hasta 2051.

### Decisiones tomadas

- **Cuenta de Play Console: personal** (no existía). Arrastra el requisito de prueba cerrada con
  **12 testers activos 14 días corridos** antes de poder pedir acceso a producción.
- **Ubicación en background: se mantiene y se declara.** Es lo que hace andar las alertas meteo con
  la app cerrada; el argumento para la revisión es que la decisión se toma on-device y el GPS no
  viaja. Se descartaron sacarla de la v1 y migrar a topics por celda (§4.4) — esto último queda
  como plan B si Google la rechaza.

### Borrado de cuenta — hecho, sin verificar en device

Lo exige la User Data policy de Play para toda app que permita crear cuenta: camino in-app **y**
URL web pública.

- [x] Backend: `DELETE /api/mobile/v1/auth/account`. Borra tokens Sanctum de **todos** los
      dispositivos (son polimórficos, no caen por cascade), y con ellos caen contactos de
      emergencia, tokens de tracking y posiciones, e invitaciones emitidas. Revoca a mano las
      `shared_risks` donde la cuenta figura como `shared_with_email`: cuelgan del titular que
      invitó, ningún cascade las toca, y sin eso volver a loguearse con el mismo correo haría
      reaparecer un vehículo ajeno. **No** borra el `Customer`: es el registro del contrato, con
      obligación de conservación. 7 tests Pest nuevos; suite Mobile 97/97, PHPStan 0, Pint pass.
- [x] Flutter: `AuthApi.deleteAccount()` + `AuthController.deleteAccount()`. A diferencia del
      logout, el error del backend **se propaga** y no se toca nada local: dejar la app vacía con la
      cuenta viva sería lo peor de los dos mundos. Limpia además lo que el logout conserva a
      propósito — los documentos locales (`DocumentsRepository.wipeForCurrentAccount()`, binarios +
      filas drift), el lock de siniestro, el tracking activo y el historial de avisos.
- [x] Pantalla dedicada `/perfil/eliminar-cuenta` en vez de un diálogo, con el mismo `ConfirmSwipe`
      del siniestro como segundo paso. El motivo es de producto: **borrar la cuenta no da de baja el
      seguro**, y confundir las dos cosas le sale caro al cliente. La pantalla lo dice en un bloque
      propio y hay un test que lo custodia.
- [x] Web: `GET /baja-cuenta` en `workflow-assistant`, enlazada desde el pie del sitio.

### Política de privacidad — reescrita

- [x] `resources/views/privacy.blade.php` pasó de 35 líneas de HTML crudo en inglés sobre el bot de
      WhatsApp, a una página en español dentro del layout público, que cubre la app. El corazón es
      la sección de ubicación, que separa los **dos usos** porque funcionan distinto: alertas meteo
      (decisión on-device, el GPS no sale del teléfono) y Necesito Ayuda (ahí sí se comparte, con
      TTL de 4 hs y revocable).
- [x] `privacy` pasó a `publicable => true` en `config/sitio_publico.php` y entró `baja-cuenta`.
      4 tests nuevos; el test de inventario del sitio ya existente valida las dos entradas.

### Pendiente

- [x] **Verificación en device — HECHA (2026-09-21).** Flujo completo contra el backend local por
      ngrok. La primera pasada falló con "Algo salió mal": la run configuration de Android Studio no
      lleva `--dart-define=MANGO_API_BASE_URL`, así que la app pegaba al default (producción), donde
      la ruta todavía no está desplegada y devuelve 404. **El backend nunca estuvo roto** — se
      confirmó con un `DELETE` por ngrok con token real: `204`, y cuenta, contactos y tokens en
      cero. De ahí salió el logging de status en `AuthApi.deleteAccount()`, para que un 404 por
      backend viejo no vuelva a verse igual que un 500.
- [ ] **Desplegar el backend a producción, y siempre ANTES que la app.** Hoy `mangobroker.com.ar`
      no tiene la ruta. El orden importa y no perdona: si sale una versión de la app con el botón de
      baja antes de que el endpoint esté desplegado, todo el que actualice ve el mismo 404 que
      apareció en la primera prueba en device.
- [x] **Smoke test del build release en device — HECHO (2026-09-21).** Ver abajo.
- [ ] **SHA-1 de la clave de firma de Play → Firebase.** Play re-firma el AAB con su propia clave;
      si esa huella no está en el proyecto `mango-broker`, **el login con Google falla para todo el
      que instale desde la Store** y no se ve hasta producción. La huella no existe hasta la primera
      subida: se copia de Integridad de la app y se agrega en Firebase, después rebuild y resubida.
- [x] **Assets y checklist de la ficha — HECHO (2026-09-21).** El generador de íconos
      (`app/tool/icons/build-icons.mjs`) ganó un target de Play: `store/play/icono-512.png` (32
      bits) y `store/play/grafico-destacado-1024x500.png` (24 bits), con asserts de tamaño y canal
      alpha al final del script — son tres reglas distintas y contradictorias entre iOS y Play,
      fáciles de romper sin darse cuenta. `store/` va fuera de `assets/` porque todo lo que está en
      `assets/` viaja dentro del APK. Los textos de la ficha y **las respuestas de todos los
      formularios de Play Console, derivadas del código**, están en
      [`docs/play-store-checklist.md`](docs/play-store-checklist.md).
- [ ] **Capturas de pantalla** — mínimo 2, mejor 4–6, sacadas del device físico.
- [ ] Cuenta demo sembrada en producción para el revisor: la app es OAuth-only y con una cuenta
      cualquiera se ve el estado vacío, o sea no hay nada que revisar.
- [ ] Cuenta de Play Console + declaraciones (Seguridad de los datos, funciones financieras —
      MANGO declara **Seguros**, obligatoria para toda app—, permisos sensibles con video) + prueba
      cerrada.

### Smoke test del build de release — 2026-09-21

Todos los E2E de las fases anteriores habían sido en debug. Este es el primer recorrido sobre un
binario con R8 y tree-shaking, en el Motorola Edge 50, con `logcat` capturando en paralelo para
ver los errores que la UI se traga.

Artefacto: APK de release `--split-per-abi` (arm64), firmado con la clave de upload
(`dbb72f6b…`, la registrada en `google-services.json`), no debuggable, apuntando al backend local
por ngrok para poder cubrir también la baja de cuenta. El `versionCode` sale `2005` porque
`--split-per-abi` le antepone el índice de ABI; el AAB que se publica sigue en `5`.

**Resultado: sin crashes.** Cero `FATAL` y cero excepciones de Dart en 3938 líneas. El ruido que
aparece es del sistema (`MQD` y `KeymasterUtils` de Motorola, con 286 ocurrencias previas) o de
WhatsApp, no de la app.

| Flujo | Qué probaba en release | Evidencia |
|---|---|---|
| Arranque en frío | splash nativo, init de Firebase | sin errores |
| Login con Google | la firma de release contra el SHA-1 de Firebase | `/auth/session status=200`, `user.id=6` |
| Inicio, descarga de PDF, documentos | drift, `pdfx`, `image_picker` | sin errores |
| Siniestro | POST y `tel:` | sin errores |
| **Necesito Ayuda Estado 2** | `startLocationTrackerCallback` — isolate del foreground service | `FlutterGeolocator: There is still another flutter engine connected` = el motor propio del servicio enganchado |
| **Eliminar cuenta** | drift + shared_prefs + filesystem juntos | verificado del lado servidor: 0 tokens huérfanos, 0 `shared_risks` activos, la cuenta ya no está |
| Alertas en foreground | pipeline ACP completo | `🌦️ ACP procesado: AcpResult.notified` |
| **Alertas con el proceso muerto** | `fcmBackgroundHandler` — el `vm:entry-point` más frágil | proceso cold-starteado por el push, **PID nuevo**, `AcpResult.notified`, sin excepciones |

Los dos renglones en negrita son los que justificaban el ejercicio: son los `vm:entry-point` que
el tree-shaking podría haberse comido, y los dos sobrevivieron. El de background se probó matando
el proceso con `am kill` (no `force-stop`, que setea `FLAG_STOPPED` y haría que FCM ni entregue) y
disparando `smn:test-push carlos-paz` con el device adentro del polígono.

**La notificación se ve bien** — confirmado a ojo en el device: el ícono chico es la silueta del
mango, no el cuadrado blanco. O sea `ic_stat_mango` también sobrevivió al shrinking de recursos,
que era la otra forma de reintroducir la regresión que la Fase 13 había arreglado.

#### Deuda encontrada (menor, no bloquea)

`AuthController.deleteAccount()` deja una **carrera**: 1,3 s después del `DELETE` salió un
`GET /polizas` que volvió `401`. Es una actualización del Home corriendo mientras se limpia lo
local, porque `state = AuthUnauthenticated()` se setea recién al final. El desenlace es correcto
—el 401 se traga y el usuario termina deslogueado, y **no** hubo `/auth/session` después, así que
la cuenta no se recrea— pero es una request al pedo contra una cuenta que ya no existe.

El arreglo no es mover el `state` y ya: `documentsRepositoryProvider` saca el email del
`authController`, así que adelantarlo dejaría `wipeForCurrentAccount()` sin email y en no-op.
Habría que construir el `DocumentsRepository` con el email ya capturado —como se hace con los
otros stores— y recién ahí adelantar el cambio de estado.

### Notas de entorno (no son del producto)

- **Gradle en esta máquina.** El `Unable to establish loopback connection` no era Winsock genérico:
  `Selector.open()` de la JVM abre un socket AF_UNIX en el temp del usuario y `connect` falla con
  `WSAEINVAL` **solo** dentro de `C:\Users\Andrés\AppData\Local\Temp` (un directorio con acento bajo
  `C:\Temp` anda, así que no es el acento). Se compila con
  `JDK_JAVA_OPTIONS=-Djdk.net.unixdomain.tmpdir=C:\Temp`, sin reboot.
- **`composer test` completo se queda sin memoria** con el `memory_limit` de 128 MB del php.ini.
  Con `php -d memory_limit=1G vendor/bin/pest` pasa: **1162/1162**.

**Fecha:** 2026-09-21 · **Commits:** `workflow-assistant` `0215aa7` + `3a094d3` · `mango-mobile` en la rama homónima ·
**Ramas:** `feat/borrado-de-cuenta` en los dos repos, `feat/paginas-legales-app` para A2.

---

## Rediseño de navegación (en curso, transversal a las fases)

Discusión de UX sobre el bottom nav posterior a la Fase 5. Estado:

- [x] **Perfil sale del bottom nav** (2026-05-30). Ahora se abre como **pantalla full (push)** desde el avatar de Firebase en el header de Inicio. La barra quedó en **4 tabs**: Inicio · Documentos · Siniestro · Alertas. Se expuso en Perfil el **toggle de tema dark/light** que antes solo vivía en la Style Gallery. Fix relacionado: `ProfileScreen` y `AlertasConfigScreen` ahora llevan su propio `MangoScaffold` — al salir del `StatefulShellRoute` perdían el ancestro `Material`, lo que rompía el `Switch` de la config de Alertas (`No Material widget found`). `flutter analyze` limpio, suite 78/78 verde. **Commits:** _(sin commitear aún)_.
- [x] **Necesito Ayuda al centro del bottom nav** (2026-05-31, Fase 7) — botón central rojo de emergencia en `MangoBottomNav`, cableado a `/ayuda`. La barra queda Inicio·Documentos · **[SOS]** · Siniestro·Alertas.
- [x] **Rediseño del Home** (2026-06-02) — se probó una "v2" detrás de un toggle y se adoptó como definitiva (toggle eliminado). Cambios: logo del header más grande (48.4), **se quitó la `EmergencyBar` superior** (Siniestro/Ayuda quedan en el bottom nav: tab Siniestro + botón central SOS), **cards de póliza colapsadas por defecto**, botón "Compartir" angosto. En **Tu Productor** el CTA de WhatsApp pasó de barra naranja a **círculo mango** (igual tamaño que el SOS) con el logo real de WhatsApp (`font_awesome_flutter`); "Llamar" queda como acción primaria. Splash con el logo a todo el ancho (−20px por lado, `MangoLogo` ganó parámetro `width`).
- [x] **Compartir MANGO (ex "Gamificación")** — resuelto en spec v3.0 (2026-06-01). La gamificación se **descartó definitivamente**; la 4.7 es una **card al final del feed de Inicio** (no ocupa slot de barra) que abre el share sheet nativo. Implementación en Fase 11. Descartado: mover Alertas a Inicio para liberarle el slot.

---

## Setup de red — nota operativa

Configuración de red de la app. El backend por defecto es el dominio real
`https://mangobroker.com.ar`; para dev local se puede sobreescribir con
`--dart-define=MANGO_API_BASE_URL=...`.

- **App (Flutter):** `EnvConfig.apiBaseUrl` default → `https://mangobroker.com.ar`.
  El prefijo de API es `/api/mobile/v1`, así la URL completa queda
  `https://mangobroker.com.ar/api/mobile/v1`. Headers centralizados en
  `EnvConfig.defaultHeaders`; el header `ngrok-skip-browser-warning: true` se
  mantiene porque es inofensivo para backends que no sean ngrok.
- **Dev local (ngrok):** `--dart-define=MANGO_API_BASE_URL=https://uningested-danial-tumulose.ngrok-free.dev`. Se prefiere ngrok sobre IP LAN porque la IP del servidor de dev puede cambiar, mientras que la URL de ngrok es fija. Si el túnel está caído, las llamadas fallarán con 404 de ngrok.
- **Dev local / LAN (alternativa):** `--dart-define=MANGO_API_BASE_URL=http://192.168.0.15:8001` (o la IP que tenga el servidor de dev). Para emulador Android: `http://10.0.2.2:8001`; iOS Simulator: `http://127.0.0.1:8001`.
- **Backend:** cuando se use un dominio distinto a `mangobroker.com.ar`, actualizar
  `.env` → `APP_URL` (+ `php artisan config:clear`) para que `tracking_url` e
  `invite_url` se generen con el dominio correcto.

---

## Fuera de scope (fase futura)

- **Gamificación y referidos con recompensas/tracking — descartado definitivamente** (spec v3.0 §6). Reemplazado por "Compartir MANGO" (feature 4.7 activo, Fase 11).
- Formulario nativo de documentación de siniestro (reemplazo del Google Form)
- **Recordatorios (feature 4.5 completo) — descartado**: redundante con los recordatorios nativos del SO (ver Fase 8). Incluye tanto los configurables (Fase 1) como los automáticos vía API de aseguradoras (Fase 2).
- Revisión de renovación ya emitida (depende de APIs)
- Mapa con ubicación en tiempo real post-Estado 2 (4.3)
