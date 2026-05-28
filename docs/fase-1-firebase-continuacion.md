# Fase 1 — Continuación (handoff post-bloqueo Gradle)

> Continuación de [`fase-1-firebase-setup.md`](fase-1-firebase-setup.md). El setup de Firebase ya está hecho. Quedamos bloqueados en el **Paso 7** (correr la app en device físico) por un bug de **AF_UNIX en Windows** que rompe el daemon de Gradle. Este doc tiene la causa raíz diagnosticada y los próximos intentos de fix ordenados de menos a más invasivos.

---

## Estado al cerrar el chat anterior

### ✅ Hecho

| Paso | Detalle |
|---|---|
| 1 — Firebase project | Proyecto `mango-broker` creado (sin sufijo). Google sign-in habilitado. |
| 2 — App Android registrada | Package `ar.com.mangobroker.mango_mobile`. SHA-1 debug: `3B:77:99:12:85:93:70:41:D6:52:9C:4A:4B:CA:AF:76:9D:FC:92:BD` |
| 3 — iOS | Saltado (sin cuenta Apple Developer) |
| 4 — `flutterfire configure` | Ejecutado. `lib/firebase_options.dart`, `android/app/google-services.json`, gradle plugins agregados. App ID Firebase: `1:760682999407:android:a1da0b0cc95fd4b60c679a` |
| 5 — Service account backend | JSON descargado a `C:\Development\pas-mobile\mango-mobile\secrets\mango-broker-firebase-adminsdk-fbsvc-09381555ff.json`. `secrets/` agregado a `.gitignore`. `.env` del backend actualizado con `FIREBASE_CREDENTIALS` y `FIREBASE_PROJECT_ID=mango-broker`. Validado con `php artisan tinker` que carga OK. |
| 6 — Dev customer seedeado | `Customer{id=4, email='andresrom@gmail.com', dni='30123727'}` en la DB del backend |
| Backend + ngrok corriendo | `php artisan serve --host=0.0.0.0 --port=8001` + ngrok `https://uningested-danial-tumulose.ngrok-free.dev` (verificado: responde JSON 422 correctamente al hit con `Accept: application/json`) |
| Device físico | Motorola Edge 50 (`ZY22KP3QBN`) detectado por `flutter devices`. Android 16, USB debug habilitado. |

### ❌ Pendiente

**Paso 7** — correr la app en el Motorola y verificar el flujo end-to-end (login Google → claim DNI → ProfileScreen → restaurar sesión → logout). Bloqueado por Gradle.

**Paso 8** — cerrar Fase 1 en `ROADMAP.md` (✅, fecha, commits).

---

## El bloqueo: AF_UNIX `Invalid argument` en Windows

### Síntoma
`flutter run -d ZY22KP3QBN ...` falla con:
```
FAILURE: Build failed with an exception.
* What went wrong:
java.io.IOException: Unable to establish loopback connection
```

### Diagnóstico real (capturado con `gradlew assembleDebug --debug --stacktrace`)

El launcher conecta al daemon OK. El daemon arranca OK y se registra en `[/127.0.0.1]:59216`. La conexión TCP loopback **sí funciona**. El daemon muere inmediatamente después al intentar abrir un `Selector`:

```
Caused by: java.net.SocketException: Invalid argument: connect
    at java.base/sun.nio.ch.UnixDomainSockets.connect0(Native Method)
    at java.base/sun.nio.ch.UnixDomainSockets.connect(...)
    at java.base/sun.nio.ch.SocketChannelImpl.connect(...)
    at java.base/sun.nio.ch.PipeImpl$Initializer$LoopbackConnector.run(...)
    at java.base/sun.nio.ch.WEPollSelectorImpl.<init>(...)
    at java.base/sun.nio.ch.WEPollSelectorProvider.openSelector(...)
    at java.base/java.nio.channels.Selector.open(...)
    at org.gradle.internal.remote.internal.inet.SocketConnection$SocketInputStream.<init>(SocketConnection.java:164)
```

Log completo: `C:\Development\.gradle\daemon\8.14\daemon-21376.out.log` (puede estar limpiado si reiniciaste; pero el patrón es reproducible — basta correr gradlew de nuevo con `--debug` y abrir el último `daemon-*.out.log`).

### Lo que esto significa

- JDK 17+ en Windows usa **`WEPollSelectorProvider`** para `Selector.open()`.
- Ese selector internamente crea un pipe usando **AF_UNIX (Unix Domain Sockets)** sobre Windows (soportado desde Windows 10 1803).
- El syscall nativo `UnixDomainSockets.connect0` está devolviendo "Invalid argument" → el stack AF_UNIX a nivel SO está roto en esta máquina.
- **No es Gradle, no es Java, no es Flutter.** Es Windows.

### Hipótesis ya descartadas (con evidencia)

| Hipótesis | Descartada porque |
|---|---|
| **McAfee bloqueaba JVM** | Real-time scanning estaba activo, pero después de desinstalarlo el error persiste idéntico. **Lección: nunca pedir desinstalar antes de descartar hipótesis baratas.** Memoria global registró esto en `~/.claude/memory/diagnostic_principle_debug_flags.md`. |
| **Memoria insuficiente** | Bajamos `-Xmx8G` → `-Xmx2G`. Sin cambio. |
| **`~/.gradle/daemon` corrupto** | Movimos `GRADLE_USER_HOME` a `C:\Development\.gradle` (path sin acento) y limpiamos. El daemon arranca OK ahora; el error pasa después. |
| **Path con acento `C:\Users\Andrés\`** | Tampoco. Con `GRADLE_USER_HOME=C:\Development\.gradle` el error persiste. |
| **LSP de WinSock residual de McAfee** | `netsh winsock show catalog` muestra 38 entradas, **todas apuntan a `mswsock.dll` de Microsoft**. Cero LSPs de terceros. WinSock catalog limpio. |
| **Antivirus bloqueando JVM-a-JVM** | El daemon arranca, la conexión TCP a 127.0.0.1:59216 se establece. El bloqueo no es a nivel red sino a nivel syscall `UnixDomainSockets.connect0`. |

---

## Plan de fix — siguiente intento (ordenado, menos a más invasivo)

### Opción A — Cambiar de JDK (no invasivo, primer intento)

El JBR (JetBrains Runtime) que viene con Android Studio puede tener un bug en su build de `WEPollSelectorProvider` para esta versión específica de Windows. Probar con un OpenJDK oficial:

```powershell
# 1. Descargar Temurin/Adoptium JDK 21 (LTS)
# https://adoptium.net/temurin/releases/?version=21&os=windows&arch=x64
# Instalar el .msi (queda en C:\Program Files\Eclipse Adoptium\jdk-21.x.x-hotspot\)

# 2. Apuntar Gradle al JDK nuevo
$env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-21.0.5+11-hotspot"  # ajustar versión
$env:Path = "$env:JAVA_HOME\bin;$env:Path"

# 3. Limpiar daemon caches (cualquier daemon con el JBR roto queda registrado)
Remove-Item -Recurse -Force C:\Development\.gradle\daemon

# 4. Reintentar
cd C:\Development\pas-mobile\mango-mobile\app
flutter run -d ZY22KP3QBN --dart-define=MANGO_API_BASE_URL=https://uningested-danial-tumulose.ngrok-free.dev
```

**Si funciona:** el JBR estaba roto. Setear `flutter config --jdk-dir "C:\Program Files\Eclipse Adoptium\jdk-21.x.x-hotspot"` para persistir.
**Si falla idéntico:** el problema es Windows, no el JDK → pasar a Opción B.

### Opción B — `netsh winsock reset` (semi-invasivo, requiere admin + reboot)

Resetea el catálogo WinSock y el estado del driver AFD a defaults de Microsoft. No borra programas ni datos.

```powershell
# Abrir PowerShell COMO ADMINISTRADOR
netsh winsock reset
netsh int ip reset
# Reiniciar Windows
```

Después del reboot:
```powershell
cd C:\Development\pas-mobile\mango-mobile\app
flutter run -d ZY22KP3QBN --dart-define=MANGO_API_BASE_URL=https://uningested-danial-tumulose.ngrok-free.dev
```

**Importante post-reboot:** el backend y ngrok hay que relanzarlos. Comandos:
```powershell
# Terminal 1 — backend
cd C:\Development\pas-mobile\workflow-assistant
php artisan serve --host=0.0.0.0 --port=8001

# Terminal 2 — ngrok
ngrok http 8001  # genera nueva URL pública (cambia cada vez con plan free)
```

Si la URL de ngrok cambia, actualizar el `--dart-define=MANGO_API_BASE_URL=...` con la nueva.

### Opción C — Forzar selector legacy via system property (último recurso)

Si A y B fallan, agregar al `org.gradle.jvmargs` de `app/android/gradle.properties`:
```
-Djava.nio.channels.spi.SelectorProvider=sun.nio.ch.PollSelectorProvider
```
(no garantizado que funcione en Windows; está pensado para Linux)

O alternativamente reinstalar Windows en último caso (no recomendado para esto).

---

## Cambios al repo durante el debug (sin commitear todavía)

### `mango-mobile/`
- `app/android/app/build.gradle.kts` — modificado por `flutterfire configure` (plugin google-services)
- `app/android/settings.gradle.kts` — modificado por `flutterfire configure`
- `app/lib/firebase_options.dart` — reemplazado por `flutterfire configure` con valores reales
- `app/android/app/google-services.json` — generado por `flutterfire configure` (untracked)
- `app/firebase.json` — generado por `flutterfire configure` (untracked)
- `app/android/gradle.properties` — **modificado durante debug**, actual:
  ```properties
  org.gradle.jvmargs=-Xmx2G -XX:MaxMetaspaceSize=512m -Djava.net.preferIPv4Stack=true
  android.useAndroidX=true
  ```
  Original era `-Xmx8G -XX:MaxMetaspaceSize=4G ...`. Después de resolver el bloqueo, evaluar si revertir o dejar (con 2G el build va a ser más lento pero seguro en máquinas con poca RAM libre).
- `docs/fase-1-firebase-setup.md` — handoff original (untracked)
- `docs/fase-1-firebase-continuacion.md` — este archivo
- `.gitignore` — agregado `secrets/`
- `secrets/mango-broker-firebase-adminsdk-fbsvc-09381555ff.json` — service account (gitignored)

### `workflow-assistant/`
- `.env` — agregadas las variables Firebase y dev customer:
  ```
  FIREBASE_CREDENTIALS=C:/Development/pas-mobile/mango-mobile/secrets/mango-broker-firebase-adminsdk-fbsvc-09381555ff.json
  FIREBASE_PROJECT_ID=mango-broker
  MANGO_DEV_CUSTOMER_EMAIL=andresrom@gmail.com
  MANGO_DEV_CUSTOMER_DNI=30123727
  ```
  (no se commitea — `.env` está gitignored)

### Sistema (fuera del repo, no relevante para commits pero importante saberlo)
- `flutterfire_cli` instalado vía `dart pub global activate`
- `firebase-tools` instalado vía `npm install -g`
- `%LOCALAPPDATA%\Pub\Cache\bin` agregado al PATH de usuario
- `GRADLE_USER_HOME` seteado a `C:\Development\.gradle` (usuario)
- **McAfee desinstalado** (Windows Defender activo y al día — protección OK)

---

## Datos clave para retomar (todo lo que el próximo Claude necesita pegado)

| Dato | Valor |
|---|---|
| Firebase Project ID | `mango-broker` |
| Firebase App ID Android | `1:760682999407:android:a1da0b0cc95fd4b60c679a` |
| Android package | `ar.com.mangobroker.mango_mobile` |
| SHA-1 debug | `3B:77:99:12:85:93:70:41:D6:52:9C:4A:4B:CA:AF:76:9D:FC:92:BD` |
| Service account JSON | `C:\Development\pas-mobile\mango-mobile\secrets\mango-broker-firebase-adminsdk-fbsvc-09381555ff.json` |
| Backend URL local | `http://192.168.0.15:8001` (LAN) o `http://localhost:8001` |
| ngrok tunnel (puede expirar) | `https://uningested-danial-tumulose.ngrok-free.dev` → 8001 |
| Device | Motorola Edge 50, ID adb `ZY22KP3QBN`, Android 16 |
| Cuenta Google de prueba | andresrom@gmail.com (matchea `Customer{id=4}` con DNI `30123727`) |
| Comando para correr la app | `flutter run -d ZY22KP3QBN --dart-define=MANGO_API_BASE_URL=https://uningested-danial-tumulose.ngrok-free.dev` |

---

## Directiva global activa (ver `~/.claude/memory/diagnostic_principle_debug_flags.md`)

Antes de proponer cualquier cambio destructivo al sistema, correr la herramienta con su flag de diagnóstico verbose primero (`--debug`, `--verbose`, `-vvv`, `--stacktrace`, etc.) y leer el stacktrace completo. Solo proponer fixes con evidencia concreta, no por reputación del programa o por hipótesis sin pruebas.

---

## Flujo de verificación end-to-end (cuando el build funcione)

1. Splash → Login (logo MANGO + botón Google)
2. "Continuar con Google" → picker nativo → elegir `andresrom@gmail.com`
3. Como el email matchea Customer #4 pero el `User` todavía no tiene `customer_id`, debería caer en `LinkDniScreen` con `linked: false`
4. Tipear DNI `30123727` → matchea → `linked: true` → llega a `ProfileScreen`
5. Cerrar la app → reabrir → debe restaurar sesión sin pedir login (snapshot offline)
6. ProfileScreen → "Cerrar sesión" → vuelve al login

Si algún paso falla, ver troubleshooting en la tabla del final de `fase-1-firebase-setup.md`.

---

## Cerrar Fase 1 (Paso 8 original)

Cuando el flujo ande, en `ROADMAP.md`:
- Cambiar `Fase 1 — Auth (OAuth real)  🚧` → `✅`
- Completar **Fecha** y **Commits** (sumar los nuevos commits de `flutterfire configure` + cambios en gradle.properties + lo que sea que haya destrabado el AF_UNIX)
- Anotar el desvío del JDK/winsock si aplica

Commitear:
```
docs(roadmap): cerrar Fase 1 ✅ — auth OAuth + linking funcionando end-to-end
```
