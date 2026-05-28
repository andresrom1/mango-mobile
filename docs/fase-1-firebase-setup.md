# Fase 1 — Setup Firebase + verificación end-to-end

> Handoff para una ventana de chat nueva. Cierra la Fase 1 de Auth (OAuth real) ejecutando los pasos que dependen de consolas externas (Firebase) y verificando el flujo completo en un dispositivo real.

---

## Contexto rápido (para que el próximo Claude no arranque a ciegas)

- Repo: monorepo `C:\Development\pas-mobile\` con dos sub-proyectos relevantes acá:
  - `mango-mobile/app/` — app Flutter (Riverpod + go_router, NOIR dark-first)
  - `workflow-assistant/` — backend Laravel 13 (Sanctum + kreait/firebase-php)
- **Fase 1 ya está codificada y commiteada en ambos repos** (`9dea5e7` Flutter, `969e38e` backend). Falta solo la configuración de Firebase y la prueba real.
- Spec autoritativa: [`docs/mango-app-specs-v2.md`](mango-app-specs-v2.md). Estado por fase: [`ROADMAP.md`](../ROADMAP.md). **Al terminar todo, marcar Fase 1 ✅ en el roadmap.**
- Decisiones de identidad ya tomadas (no re-discutir):
  - **Vinculación = DNI + email verificado por OAuth** contra tabla `customers`. Sin OTP WhatsApp, sin input manual de email.
  - **Apple "Ocultar mi correo" se rechaza** (necesita email real). El backend devuelve `422` con `code: apple_relay_email`, la app la muestra como `AuthException(appleRelayEmail)`.
  - **`Customer` = tomador** (no se renombró a `Taker` para no romper el flujo de cotización existente).
- Riesgo aceptado: alguien con control del Google/Apple de la víctima podría claimar sus pólizas. Mitigación futura: confirmación por mail (no en Fase 1).

---

## Lo que ya funciona (no tocar)

### Backend (`workflow-assistant/`)
- Migración `users.firebase_uid` (unique, nullable), `avatar_url`, `customer_id` (FK→customers), `password` nullable
- `App\Services\Firebase\KreaitTokenVerifier` cableado en `AppServiceProvider`
- Endpoints en `routes/mobile.php` con prefijo `api/mobile/v1`:
  - `POST /auth/session` — intercambia Firebase ID Token por Sanctum token (TTL 60d)
  - `POST /auth/link` — claim DNI + email contra `customers` (auth:sanctum)
  - `POST /auth/logout` — revoca el token del dispositivo (auth:sanctum)
- 11 tests Pest verde en `tests/Feature/Mobile/AuthTest.php`
- `CustomerSeeder` con tomadores fijos: `tomas.mango@example.com`/DNI `30123456` y `lucia.mango@example.com`/DNI `27987654`

### Flutter (`mango-mobile/app/`)
- `AuthService` (Google + Apple con nonce SHA-256), `AuthController` Riverpod, `SecureTokenStore` (Keychain/Keystore)
- `Dio` con `AuthInterceptor`: Bearer + refresh-on-401 (fresh ID Token → re-`/auth/session` → retry 1× → si falla, logout)
- Pantallas: `SplashScreen`, `LoginScreen`, `LinkDniScreen`, `ProfileScreen`
- Router go_router con guards Riverpod y `refreshListenable`
- `firebase_options.dart` es **placeholder** que tira `UnimplementedError`. `main.dart` atrapa el fallo de `Firebase.initializeApp` para que la app igual arranque en dev. → **Esto se reemplaza al correr `flutterfire configure`.**
- `flutter analyze` limpio, 8 tests verde, 14 outputs de `build_runner` generados

---

## Lo que falta hacer (en orden)

### 1. Firebase Console — crear proyecto

1. Ir a https://console.firebase.google.com → **Add project** → nombre: `mango-broker` (o lo que prefieras; quedará grabado en `firebase_options.dart`).
2. Deshabilitar Google Analytics (no lo usamos en Fase 1).
3. En el proyecto recién creado:
   - **Build → Authentication → Get started → Sign-in method**
   - Habilitar **Google** (poner email de soporte propio)
   - Habilitar **Apple** (pide Service ID + Team ID + Key ID + private key del Apple Developer Console — si todavía no tenés cuenta paga de Apple, podés dejar Apple deshabilitado y probar solo con Google; la app ya lo maneja condicionalmente en iOS)

### 2. Registrar la app Android

1. **Project Overview → Add app → Android**
2. **Package name**: `ar.com.mangobroker.mango_mobile` (ojo: con el `_mobile`, así lo declaró `flutter create`)
3. **App nickname**: `MANGO Android`
4. **SHA-1 de debug** (necesario para Google Sign-In):
   ```powershell
   cd $env:USERPROFILE\.android
   keytool -list -v -keystore debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```
   Copiar el `SHA1` y pegarlo en la consola. (Después, para release, agregás el SHA-1 del keystore de producción.)
5. **No descargar el `google-services.json` manualmente** — `flutterfire configure` lo genera por vos en el paso 4.

### 3. (Opcional, solo si vas a probar iOS ahora) Registrar la app iOS

1. **Add app → iOS**
2. **Bundle ID**: `ar.com.mangobroker.mangoMobile` (camelCase porque iOS no acepta `_`) — verificar que coincida con `app/ios/Runner.xcodeproj/project.pbxproj`. Si no, ajustar el bundle id en Xcode antes.
3. Saltear el download del `GoogleService-Info.plist` — lo genera `flutterfire configure`.

### 4. Correr `flutterfire configure`

```powershell
# 1. Instalar el CLI si no lo tenés
dart pub global activate flutterfire_cli

# 2. Asegurarte que el directorio de pub-global esté en PATH:
#    %LOCALAPPDATA%\Pub\Cache\bin (Windows)

# 3. Loguearse en Firebase si no lo hiciste
firebase login

# 4. Desde la raíz del proyecto Flutter
cd C:\Development\pas-mobile\mango-mobile\app
flutterfire configure
```

En el prompt interactivo:
- Seleccionar el proyecto `mango-broker`
- Plataformas: **android** (y **ios** si registraste la app iOS)
- Confirmar overwrite de `lib/firebase_options.dart`

Esto:
- Reemplaza el placeholder de `lib/firebase_options.dart` con valores reales
- Copia `android/app/google-services.json`
- Copia `ios/Runner/GoogleService-Info.plist` (si seleccionaste iOS)
- Edita `android/build.gradle` y `android/app/build.gradle` para sumar el plugin de Google Services

Verificá que `git status` muestre estos cambios:
```
modified:   app/android/app/build.gradle
modified:   app/android/build.gradle
modified:   app/lib/firebase_options.dart
new file:   app/android/app/google-services.json
```

**No commitear `google-services.json` ni `GoogleService-Info.plist` si te incomoda** (son tecnicamente públicos según Firebase, pero hay un debate). Para Fase 1 va bien commitearlos; si los excluís, agregalos al `.gitignore` y documentalo.

### 5. Generar service account del backend

1. Firebase Console → **⚙️ Project Settings → Service accounts → Generate new private key**
2. Guardar el JSON **fuera del repo**, por ejemplo en `C:\Development\secrets\mango-firebase-sa.json`
3. En `workflow-assistant/.env`:
   ```
   FIREBASE_CREDENTIALS=C:\Development\secrets\mango-firebase-sa.json
   FIREBASE_PROJECT_ID=mango-broker
   ```
   (El `FIREBASE_PROJECT_ID` lo lee `kreait` para validar el `aud` del JWT.)

### 6. (Opcional) Seed para probar el claim con tu cuenta real

Si vas a loguearte con tu Google personal y querés que el `/auth/link` matchee, agregá al `.env` del backend:
```
MANGO_DEV_CUSTOMER_EMAIL=tu-cuenta@gmail.com
MANGO_DEV_CUSTOMER_DNI=12345678
```
Luego:
```powershell
cd C:\Development\pas-mobile\workflow-assistant
php artisan db:seed --class=CustomerSeeder
```
Eso crea (o actualiza) un `Customer` con ese email + DNI sin romper los dos tomadores fijos.

### 7. Levantar todo y probar end-to-end

**Backend:**
```powershell
cd C:\Development\pas-mobile\workflow-assistant
php artisan migrate          # si no corriste la migración después del pull
composer run dev             # PHP server + queue + logs + Vite
```

**Flutter (Android emulator):**
```powershell
cd C:\Development\pas-mobile\mango-mobile\app
flutter run -d emulator-5554 --dart-define=MANGO_API_BASE_URL=http://10.0.2.2:8000
```
- `10.0.2.2` es el alias del emulador Android para el `localhost` del host.
- Para device físico: usar la IP de tu máquina en la LAN (`ipconfig` → IPv4) y asegurarte que el puerto 8000 esté accesible.

**Flujo a verificar:**
1. Splash → Login (logo MANGO + dos botones)
2. "Continuar con Google" → picker nativo → vuelve a la app autenticado
3. Si el email **no matchea** ningún `Customer`: cae en `LinkDniScreen` con `linked: false`
4. Tipeás el DNI → si matchea email + DNI → `linked: true` → llega a `ProfileScreen`
5. Si no matchea → muestra error en brand voice ("No encontramos tu DNI...")
6. Cerrás la app y la reabrís → debe restaurar la sesión sin pedir login (snapshot offline)
7. En `ProfileScreen` → "Cerrar sesión" → vuelve al login

**Si algo falla**, mirar:
- Logs del backend: `storage/logs/laravel.log`
- Logs de la app: salida de `flutter run` (los `debugPrint` de `main.dart` te dicen si Firebase init falló)
- Network: el `Dio` no loguea por default; podés sumar `LogInterceptor` temporalmente en `lib/core/network/dio_client.dart` para ver requests

### 8. Cerrar la Fase 1

Cuando el flujo end-to-end ande, editar [`ROADMAP.md`](../ROADMAP.md):
- Cambiar `## Fase 1 — Auth (OAuth real)  🚧` → `✅`
- Quitar el item `[ ]` pendiente de "acción del usuario" (ya está hecho)
- Completar **Fecha** y **Commits** finales (sumar los nuevos commits de `flutterfire configure` y, si hubo, ajustes post-test)
- Anotar cualquier desvío adicional

Commitear:
```
docs(roadmap): cerrar Fase 1 ✅ — auth OAuth + linking funcionando end-to-end
```

---

## Cosas que pueden salir mal (y cómo desbloquear)

| Síntoma | Causa probable | Fix |
|---|---|---|
| `flutterfire configure` no encuentra el comando | No está en PATH | Sumar `%LOCALAPPDATA%\Pub\Cache\bin` al PATH |
| `Firebase.initializeApp` sigue tirando `UnimplementedError` | No corriste `flutterfire configure` o no commiteaste/recompilaste | Verificá `lib/firebase_options.dart` — no debe tener el `throw UnimplementedError` |
| Google Sign-In abre el picker y vuelve sin loguear | Falta el SHA-1 de debug en la consola de Firebase | Agregar SHA-1 y bajar de nuevo `google-services.json` (re-correr `flutterfire configure`) |
| Backend tira `Invalid Firebase token` con un token recién emitido | `FIREBASE_PROJECT_ID` no coincide con el del JWT (campo `aud`) | Verificar que el ID del project en Firebase Console = el `.env` |
| Backend tira "credentials not found" | Ruta de `FIREBASE_CREDENTIALS` mal escrita o el JSON no existe | Usar ruta absoluta con backslashes escapados en `.env`, o forward slashes |
| `php artisan` tira error de `ext-sodium` | No habilitado | Descomentar `extension=sodium` en `C:\php-8.4.10\php.ini` línea ~947 |
| Apple Sign-In falla con `appleRelayEmail` | Esperado para cuentas Apple con "Ocultar mi correo" | Re-loguear con Google, o desactivar "Ocultar mi correo" en la cuenta Apple, o usar otra cuenta |
| `flutter run` no encuentra el emulador | Emulator no booteado | `flutter devices` para ver el ID; o usar Android Studio device manager |
| El claim falla aunque el DNI sea correcto | El email del `Customer` no matchea (case-sensitive en la búsqueda? no, usa `LOWER()`) o no corrió el seeder | `php artisan tinker` → `Customer::where('email', 'tu@mail.com')->first()` para confirmar |

---

## Referencias clave (rutas dentro del repo)

| Archivo | Rol |
|---|---|
| `mango-mobile/ROADMAP.md` | Estado de fases (fuente de verdad de "dónde estamos") |
| `mango-mobile/docs/mango-app-specs-v2.md` | Contrato de comportamiento autoritativo |
| `mango-mobile/CLAUDE.md` | Guidelines del repo Flutter |
| `mango-mobile/app/lib/features/auth/` | Toda la lógica de auth Flutter |
| `mango-mobile/app/lib/core/network/dio_client.dart` | Interceptor con refresh-on-401 |
| `workflow-assistant/app/Http/Controllers/Mobile/AuthController.php` | Endpoints session/link/logout |
| `workflow-assistant/app/Services/Firebase/` | Verificador de Firebase ID tokens |
| `workflow-assistant/tests/Feature/Mobile/AuthTest.php` | 11 tests de referencia |

---

## Comandos de verificación rápida (correr cualquiera de estos en cualquier momento)

```powershell
# Backend tests
cd C:\Development\pas-mobile\workflow-assistant
composer test -- --filter=Mobile

# Backend lint + análisis
composer lint:fix
composer analyse

# Flutter tests + lint
cd C:\Development\pas-mobile\mango-mobile\app
flutter analyze
flutter test

# Re-generar archivos .g.dart si tocás providers Riverpod
dart run build_runner build --delete-conflicting-outputs
```
