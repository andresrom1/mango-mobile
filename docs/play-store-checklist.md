# Checklist de publicación en Google Play

Guía operativa para cargar MANGO en Play Console. Las respuestas de los formularios **salen del
código**, no de lo que suena razonable: una declaración inexacta en Seguridad de los datos es
motivo de suspensión de cuenta, así que cada fila de este documento dice de dónde sale.

Estado de la fase: [`ROADMAP.md`](../ROADMAP.md) → Fase 14.

---

## 0. Datos del artefacto

| Campo | Valor |
|---|---|
| Nombre del paquete | `ar.com.mangobroker.mango_mobile` — **inmutable después del primer release** |
| APK instalable | [mango-mobile-1.0.0-4006.apk](../app/build/entrega-mango-4006/mango-mobile-1.0.0-4006.apk) |
| AAB para Play | [mango-mobile-1.0.0-4006.aab](../app/build/entrega-mango-4006/mango-mobile-1.0.0-4006.aab) |
| Versión candidata | `versionName 1.0.0` · `versionCode 4006`, superior a los APK locales `1005`, `2005` y `4005`. App Distribution muestra la lista de versiones vacía y Play Console muestra el alta de desarrollador para la cuenta de Mango. |
| SDK | `minSdk 24` (Android 7.0) · `targetSdk 36` (Android 16) |
| Firma de subida | `secrets/mango-release.jks`, alias `mango`, RSA 2048, vence en 2051 |
| SHA-1 de subida | `DB:B7:2F:6B:2D:6A:33:54:4B:B2:52:43:04:F6:87:F4:79:84:5F:ED` |

Para regenerar ambos artefactos desde `app/` con la configuración de firma del proyecto, ejecutar:

```bash
flutter build apk --release --no-pub
flutter build appbundle --release --no-pub
```

---

## 1. Ficha de Play Store

### Textos

**Nombre de la app** (máx. 30)

```
MANGO — Seguro de auto
```

**Descripción breve** (máx. 80)

```
Tus pólizas, alertas del SMN y asistencia para tu seguro de auto.
```

**Descripción completa** (máx. 4000) — borrador, ajustalo a gusto:

```
Mango es una aplicación de gestión, prevención y asistencia en materia de
riesgos asegurados. Consultá tus pólizas de auto, recibí alertas meteorológicas
del Servicio Meteorológico Nacional para proteger tus bienes y pedí ayuda a tus
contactos de confianza durante una emergencia.

TUS PÓLIZAS, SIEMPRE A MANO
Abrís la app y ves lo que tenés asegurado: vehículo, cobertura y suma asegurada.
Podés descargar la documentación de tu póliza cuando la necesites.

TU PRODUCTOR, A UN TOQUE
Llamarlo o escribirle por WhatsApp está a un botón de distancia, sin formularios
intermedios ni tickets.

TUVE UN SINIESTRO
Si chocaste, la app te muestra los pasos, te deja llamar al 911 si hay heridos y
le avisa a tu productor con un gesto. Nada de completar un formulario en el peor
momento del día.

NECESITO AYUDA
Podés enviar tu ubicación de ese momento a tus contactos de confianza o iniciar
un seguimiento SOS. El seguimiento envía posiciones mientras está activo,
incluso con la pantalla bloqueada. El enlace dura hasta 4 horas y el servidor
lo puede revocar antes cuando detenés el seguimiento con conexión.

ALERTAS DE TORMENTA
Un aviso de granizo sirve si llega antes, y las tormentas no esperan a que
abras la app. MANGO recibe los avisos a corto plazo del Servicio Meteorológico
Nacional y te notifica con la app cerrada, que es cuando hace falta.

Para eso necesita el permiso de ubicación en segundo plano: al entrar un aviso,
tu teléfono compara tu posición con la zona afectada y decide si te toca. Esa
comparación ocurre DENTRO DE TU TELÉFONO y tu ubicación no se envía a ningún
servidor, ni al nuestro. Sin ese permiso no hay forma de saber si el aviso te
corresponde, y la alerta no llega.

TU DOCUMENTACIÓN, EN TU TELÉFONO
Licencia, tarjeta verde, comprobante del seguro y VTV, guardados en tu
dispositivo. No se suben a ningún lado: son tuyos y se quedan con vos.

QUIÉN MÁS MANEJA TU AUTO
Podés darle acceso a la póliza a quien maneja tu auto, y quitárselo cuando
quieras.

Datos meteorológicos: Servicio Meteorológico Nacional — Licencia CC BY 4.0.
```

La descripción no promete nada sin verificar en device. El párrafo de la descarga de documentación
se apoya en la Fase 12, que está probada contra `visred-sandbox`; lo que sigue abierto de esa fase
es la recepción del push, que un revisor no tiene forma de disparar.

### Gráficos

Se generan con el script de íconos, no se editan a mano:

```bash
cd app/tool/icons && npm install && node build-icons.mjs
```

| Recurso | Archivo | Especificación |
|---|---|---|
| Ícono de la app | `app/store/play/icono-512.png` | 512×512, PNG **de 32 bits** ✅ |
| Gráfico destacado | `app/store/play/grafico-destacado-1024x500.png` | 1024×500, PNG **de 24 bits** ✅ |
| Capturas de teléfono | **pendiente** | mínimo 2, recomiendo 4–6 |

Las capturas sacalas del **device físico**, no del emulador. Las que cuentan la historia:
Inicio con una póliza, Tuve un Siniestro, Alertas y Documentación.

### Categorización

- **Categoría de la app:** Finanzas
- **Etiquetas:** seguros, seguro de auto
- **Datos de contacto:** el correo y el teléfono de `config/sitio_publico.php` en
  `workflow-assistant` (`prudensseguros@gmail.com` / `3512213017`)

---

## 2. Contenido de la app

### Política de privacidad

```
https://mangobroker.com.ar/privacy
```

### Acceso a la app — **crítico, sin esto la revisión no puede pasar**

La app entra **solo con Google o Apple**: no hay usuario y contraseña que darle al revisor. Con
una cuenta cualquiera ve el estado vacío (*"Todavía no tenés ninguna póliza activa"*), o sea no
hay nada que revisar y la rechazan por eso.

Antes de enviar a revisión hay que dejar sembrada una cuenta demo **en producción**:

1. Crear una cuenta de Google dedicada a la revisión.
2. En el backend de producción, crear un `Customer` con **ese** correo, más un `Risk` y una
   `Poliza` vigente. Es exactamente lo que hace `MobileRiskSeeder` en `workflow-assistant`.
3. En Play Console → Contenido de la app → Acceso a la app, elegir *"Se requieren credenciales"* y
   cargar el correo y la contraseña de esa cuenta de Google, con una instrucción del estilo:
   *"Iniciar sesión con Google usando esta cuenta. El botón de ubicación en segundo plano está en
   la pestaña Alertas."*

### Anuncios

**No**, la app no tiene anuncios. (Verificable: no hay ningún SDK de publicidad en `pubspec.yaml`.)

### Clasificación de contenido (IARC)

Cuestionario sin contenido objetable: nada de violencia, sexo, drogas, juegos de azar ni
contenido generado por usuarios. Categoría del cuestionario: **Utilidad / Productividad /
Comunicación**.

### Público objetivo y contenido

- **Grupos de edad: solo 18 y más.** Es un producto de seguros, se contrata siendo mayor de edad.
  Además deja la app fuera de la política de Familias, que traería requisitos que no aplican.
- ¿La app atrae a menores? **No.**

### Declaración de funciones financieras

**Obligatoria para toda app**, incluso las que no tienen funciones financieras — sin ella no se
puede publicar.

- Declarar: **Seguros** (grupo *Servicios de apoyo*).
- **No** pide subir licencia: la documentación probatoria solo se exige a las apps de préstamos
  personales. La matrícula SSN del productor (97072) igual está publicada en el pie del sitio.

### App de Gobierno

**No.**

### Aplicación de salud

**No.**

---

## 3. Seguridad de los datos

Las dos respuestas transversales:

- **¿Se cifran los datos en tránsito?** → **Sí.** Todo va por HTTPS.
- **¿Pueden los usuarios pedir que se borren sus datos?** → **Sí.** Camino in-app
  (Perfil → Eliminar mi cuenta) y URL web: `https://mangobroker.com.ar/baja-cuenta`.

### Qué se declara como recolectado

Play define *recolectado* como **enviado fuera del dispositivo**. Ese criterio es el que decide
cada fila de abajo, y es el que explica por qué la ubicación de las alertas y los documentos NO
se declaran.

| Tipo de dato | ¿Recolectado? | ¿Compartido? | Obligatorio | Propósito | De dónde sale |
|---|---|---|---|---|---|
| **Nombre** | Sí | No | Sí | Funciones de la app · Administración de la cuenta | Perfil de Google/Apple, guardado en `mobile_accounts.name` |
| **Dirección de correo** | Sí | No | Sí | Funciones de la app · Administración de la cuenta | Es la identidad de la app: con el correo se resuelve el tomador |
| **Número de teléfono** | Sí | No | No | Funciones de la app | Los **contactos de emergencia** que carga el usuario (`emergency_contacts`) |
| **ID de usuario** | Sí | Revisar tratamiento por Firebase | Sí | Administración de la cuenta | UID de Firebase Authentication, ID de la cuenta móvil y su asociación con las sesiones de la API. |
| **Datos de terceros** | Sí | Revisar según destinatario | No | Funciones de la app | Nombres y teléfonos de contactos de emergencia, y nombres y correos de conductores autorizados. Los avisos a contactos se entregan mediante WhatsApp. |
| **Ubicación precisa** | Sí | Revisar destinatarios y excepciones de Google | No | Funciones de la app | «Estoy bien» y el aviso de 911 con ubicación habilitada envían una posición puntual. SOS envía posiciones mientras dura el seguimiento y comparte un enlace con los contactos. Confirmar el tratamiento por los proveedores. |
| **IDs de dispositivo** | Sí | Revisar tratamiento por Firebase | Verificar en el candidato | Funciones de la app | Firebase Cloud Messaging entrega los avisos. El servidor registra el token FCM de la instalación autenticada para dirigir los avisos de documentos. |

### Verificación de los SDK

El manifiesto fusionado y las dependencias del candidato incluyen Firebase Authentication,
Cloud Messaging y Firebase Installations. Al completar el formulario, revisar también el
FID recolectado por Firebase Installations, la versión de aplicación usada por FCM y la
IP utilizada por Firebase Authentication para seguridad y prevención de abuso. Aplicar
las definiciones de Play al uso efectivo, incluidos los proveedores y los envíos de
ubicación iniciados por el usuario.
[Divulgación de datos de los SDK de Firebase](https://firebase.google.com/docs/android/play-data-disclosure).

### Qué NO se declara, y por qué

Estas tres respuestas son las que un revisor podría cuestionar. Conviene tener el argumento a mano:

- **Ubicación para las alertas meteorológicas — no se recolecta.** El push va a un topic
  (`acp-ar`) con la zona del aviso; el teléfono lee el GPS, corre el point-in-polygon y decide
  solo. La ubicación **nunca se transmite**. El código: `AcpMessageProcessor` y `pointInPolygon()`
  en `app/lib/features/weather/`. El backend solo hace fan-out a un topic: no sabe quién recibió
  qué. Esto vale también para el permiso de segundo plano.
- **Fotos, videos y archivos — no se recolectan.** Los documentos van a un directorio privado de
  la app (`<appDocs>/documents/`) y las filas a SQLite local. No hay subida: `DocumentsRepository`
  no tiene ninguna llamada de red.
- **Diagnósticos y registros de fallos — no se recolectan.** No hay Crashlytics, ni Analytics, ni
  Performance Monitoring en `pubspec.yaml`. Verificable con
  `grep -iE "firebase_analytics|firebase_crashlytics" pubspec.lock`, que no devuelve nada.

---

## 4. Permisos sensibles

Son **dos declaraciones distintas** en Play Console, no una.

### Ubicación en segundo plano (`ACCESS_BACKGROUND_LOCATION`)

Es el motivo de rechazo número uno.

La vara de Google no es "¿es útil?" sino **"¿es parte de la funcionalidad central?"**. Por eso el
orden del argumento importa tanto como su contenido: abre por qué el feature es imposible sin el
permiso, y recién al final menciona que es opcional. Decir primero que la app anda igual sin el
permiso es entregarle al revisor la conclusión que usa para denegarlo.

Texto para el campo de justificación:

> MANGO es la app de una correduría de seguros de automotor. El Servicio Meteorológico Nacional
> emite avisos a corto plazo de tormenta severa y granizo —el riesgo que más daña un vehículo
> asegurado— y los emite cuando el radar ya ve la tormenta: minutos antes, no horas.
>
> Nuestro servidor publica el aviso, con el polígono de la zona afectada, a todos los
> dispositivos. Cada teléfono lee su ubicación en ese momento, verifica si está dentro del
> polígono y solo entonces muestra la notificación.
>
> El permiso en segundo plano es indispensable porque el aviso llega con la app cerrada, que es
> cuando el usuario necesita enterarse. Sin él no hay manera de saber si el aviso le corresponde y
> la alerta no se puede entregar.
>
> La ubicación se usa exclusivamente para esa comparación, en el dispositivo, con una sola lectura
> por aviso. No se transmite a ningún servidor, no se almacena y no se comparte: nuestro backend
> publica a un topic y no sabe dónde está ningún usuario.

Si el campo tiene tope de caracteres, lo primero que se recorta es el último párrafo; los dos
primeros son el argumento de funcionalidad central y no se tocan.

**Video de demostración** (≤30 s, subir a YouTube **no listado**):

1. Iniciar sesión.
2. Ir a la pestaña **Alertas**.
3. Tocar «Activar alertas», mostrar el aviso de Mango y aceptar. Mostrar el permiso
   de Android en uso con precisión y la autorización posterior «Permitir todo el tiempo».
4. Pasar Mango a segundo plano y mostrar un aviso de prueba. Usar los dispositivos de
   prueba y el mecanismo existente del backend, con un polígono que incluya su ubicación.
5. Mostrar que el teléfono decide si corresponde presentar el aviso. Preparar un video
   independiente para la declaración del servicio de primer plano de SOS.

### Servicio en primer plano de ubicación (`FOREGROUND_SERVICE_LOCATION`)

Caso de uso a declarar: **compartir ubicación**. Es el seguimiento en tiempo real de "Necesito
Ayuda": lo inicia el usuario, dura hasta 4 horas, es revocable y muestra notificación persistente
mientras corre.

---

## 5. Prueba cerrada — 12 testers, 14 días

Aplica porque la cuenta de desarrollador es **personal** y se creó después del 13 de noviembre de
2023. Las cuentas de organización están exentas.

- Hay que tener **12 testers activos durante 14 días corridos** antes de poder pedir acceso a
  producción.
- **Juntá los 12 correos de Google antes de arrancar.** El reloj arranca cuando están los 12; si
  el grupo baja de ese número, el conteo se resiente.
- Los testers tienen que *aceptar la invitación e instalar*, no solo figurar en la lista.

---

## 6. Paso a paso en Play Console

Los nombres exactos de los menús se mueven cada tanto; lo que no se mueve es el orden. **Dos de
estos pasos rompen producción si se hacen tarde** y están marcados como tales.

### Paso 1 · Crear la cuenta de desarrollador

En [play.google.com/console/signup](https://play.google.com/console/signup), con la cuenta de
Google que va a ser **dueña de la app para siempre**. Pensá cuál usás: migrar la titularidad
después es un trámite, no un click.

Elegís **Personal**. Tené a mano:

- Un **documento de identidad oficial** y una **tarjeta de crédito**, los dos a tu nombre legal.
  Google los cruza para verificar identidad.
- El pago único de **USD 25**.
- Un **perfil de pagos de Google**: podés usar uno que ya tengas o crear uno nuevo en el momento.
- **Un Android a mano.** Las cuentas personales nuevas tienen que verificar que tenés acceso a un
  dispositivo, y eso se hace desde la **app móvil de Play Console**, no desde la web. Instalala en
  el Motorola antes de empezar.

El **nombre de desarrollador** es público y aparece en la ficha. Para esto va
`Mango Broker de Seguros`.

> La verificación puede tardar días y no depende de nosotros. Arrancá por acá y hacé el resto en
> paralelo.

**Última oportunidad de reconsiderar el tipo de cuenta.** Una cuenta de **organización** está
exenta del requisito de 12 testers × 14 días del Paso 10 — o sea te ahorra tres semanas de
calendario— pero exige un número **D-U-N-S**, que también tarda en salir. Si ya tenés D-U-N-S o lo
conseguís rápido, la cuenta de organización probablemente publique antes. Si no, seguí con personal.

### Paso 2 · Backend desplegado — ✅ hecho (verificado 2026-09-22)

Va antes de cualquier release de la app: si sale una versión con el botón de baja y el endpoint no
está arriba, todo el que actualice ve un error. Ya está:

| URL | Estado |
|---|---|
| `DELETE /api/mobile/v1/auth/account` | **401** — la ruta existe y pide sesión ✅ |
| `https://mangobroker.com.ar/privacy` | **200**, con la política que cubre la app ✅ |
| `https://mangobroker.com.ar/baja-cuenta` | **200** ✅ |

Para re-verificar en cualquier momento:

```bash
curl -s -o /dev/null -w "%{http_code}\n" -X DELETE -H "Accept: application/json" https://mangobroker.com.ar/api/mobile/v1/auth/account
```

Tiene que dar **401**, no 404.

**Queda una frase pendiente.** En producción sigue viva la redacción vieja del permiso de
ubicación en `/privacy` (*"Si no querés darlo, podés usar el resto de la app sin ningún
problema"*). La corregida está en la rama `fix/privacidad-permiso-ubicacion` de
`workflow-assistant`, sin mergear. Importa porque es exactamente el argumento que Google usa para
denegar `ACCESS_BACKGROUND_LOCATION` — ver §4. Verificá que esté antes de enviar a revisión:

```bash
curl -s https://mangobroker.com.ar/privacy | tr '\n' ' ' | grep -c "El permiso es tuyo"
```

Aprovechá el mismo deploy para verificar que el **scheduler y el queue** estén corriendo en
producción: sin eso no se publican los avisos del SMN. Es deuda anotada desde la Fase 4.

### Paso 3 · Sembrar la cuenta demo del revisor

Ver §2. Creás una cuenta de Google dedicada y en el backend de **producción** le dejás un
`Customer` con ese correo, un `Risk` y una `Poliza` vigente. Sin esto el revisor entra y ve la app
vacía.

### Paso 4 · Crear la app en Play Console

*Todas las apps → Crear app.* Lo que te va a pedir:

| Campo | Valor |
|---|---|
| Nombre de la app | `MANGO — Seguro de auto` |
| Idioma predeterminado | Español (Argentina) |
| App o juego | App |
| Gratis o de pago | **Gratis** — no se puede cambiar a pago después |

Más las declaraciones de que cumplís las políticas y las leyes de exportación de EE.UU.

### Paso 5 · Subir el primer AAB a prueba interna

*Prueba y lanzamiento → Pruebas → Prueba interna → Crear un lanzamiento.*

Acá es donde se activa **Play App Signing**: aceptalo. Google se queda con la clave de firma real
y `mango-release.jks` pasa a ser solo la clave de **subida**. Esto es lo que hace necesario el
paso siguiente.

Subís `app/build/app/outputs/bundle/release/app-release.aab`. Las notas de la versión pueden ser
tan simples como *"Primera versión."*.

### Paso 6 · SHA-1 de Play en Firebase — **rompe producción si se hace tarde**

Apenas termina la subida del Paso 5.

1. *Prueba y lanzamiento → Integridad de la app → Certificado de la clave de firma de la app.*
2. Copiá el **SHA-1** y el **SHA-256**.
3. Firebase Console → proyecto `mango-broker` → configuración del proyecto → la app Android →
   **Agregar huella digital**, las dos.
4. Descargá el `google-services.json` nuevo y reemplazá `app/android/app/google-services.json`.
5. `cd app && flutter build appbundle --release` y volvé a subir.

Si te salteás esto, **el login con Google falla para todo el que instale desde la Play Store** y
no te enterás hasta que alguien te lo reporte: en tu teléfono, con el APK firmado por vos, anda
perfecto. Es el error clásico.

### Paso 7 · Capturas de pantalla

Del **device físico**, con el build de release instalado. Mínimo 2, mejor 4–6. Las que cuentan la
historia: Inicio con una póliza, Tuve un Siniestro, Alertas y Documentación.

Desde la terminal, con el teléfono en la pantalla que quieras:

```bash
adb exec-out screencap -p > captura-1.png
```

### Paso 8 · Ficha de la tienda

*Crecimiento → Presencia en Play Store → Ficha de Play Store principal.* Pegás los textos y los
gráficos de §1.

### Paso 9 · Contenido de la app

*Política → Contenido de la app.* Es una lista de formularios y hay que completarlos todos. Las
respuestas están en §2, §3 y §4:

- Política de privacidad
- Acceso a la app → **credenciales de la cuenta demo del Paso 3**
- Anuncios → No
- Clasificación de contenido → cuestionario IARC
- Público objetivo → **solo 18+**
- Seguridad de los datos → la tabla de §3
- Declaración de funciones financieras → **Seguros**
- Permisos sensibles → **las dos declaraciones** de §4, con el video de background location

El video subilo a YouTube como **no listado** y pegá el link; no se sube el archivo.

### Paso 10 · Prueba cerrada: 12 testers, 14 días

*Prueba y lanzamiento → Pruebas → Prueba cerrada.*

Creás la pista, cargás la lista de correos y compartís el **link de aceptación** que te da Play.

- **Juntá los 12 correos de Google antes de arrancar.** El reloj empieza cuando están los 12; si
  el grupo baja de ese número, el conteo se resiente.
- No alcanza con que figuren en la lista: tienen que **aceptar la invitación e instalar**.
- Son 14 días **corridos**. Es calendario puro, no hay forma de apurarlo.

### Paso 11 · Pedir acceso a producción

Cumplidos los 14 días, aparece el botón en el panel. Google revisa la solicitud —es una revisión
aparte de la de la app— y puede pedir información sobre cómo probaste.

### Paso 12 · Lanzamiento a producción

*Prueba y lanzamiento → Producción → Crear un lanzamiento.* Subís el AAB (el mismo del Paso 6, ya
con el `google-services.json` corregido), completás las notas y enviás a revisión.

**Antes de apretar enviar**, que estén las tres cosas del Paso 2, 3 y 6: backend desplegado,
cuenta demo sembrada y SHA-1 de Play en Firebase.

## Verificación del candidato de adecuación

- Instalación limpia y actualización desde `+5`. Verificar ambos consentimientos por separado, rechazo,
  cierre, ubicación aproximada, permiso en uso, acceso permanente, revocación y reducción de precisión.
  Probar al menos un aviso SMN dentro del polígono y uno fuera con el mismo flujo de distribución.
- En SOS, validar la experiencia integrada con cambio de app, falta de conexión, detención local,
  revocación remota y vencimiento. En Android el seguimiento se inicia con Mango visible y permiso
  de ubicación precisa en uso.
- Probar baja de Laravel y de Firebase Authentication, cierre de sesiones en dos dispositivos, limpieza
  local y ausencia de documentos restaurados mediante copias de Android o transferencia entre teléfonos.
- Coordinar la migración de avisos privados con backend. Aplicar la migración de instalaciones y activar
  el emisor nuevo en los workers antes de distribuir el candidato. Las versiones anteriores mantienen
  acceso a los documentos mediante la consulta de pólizas. Los avisos privados se entregan a las
  instalaciones registradas por la versión candidata, mediante un push genérico que activa el refresco.
- Verificar en el entorno de revisión que la cuenta de servicio de Laravel puede verificar el estado de
  las sesiones y eliminar identidades en Firebase Authentication. La prueba en PostgreSQL usa un doble
  del SDK. El plazo de purga de posiciones del backend requiere una decisión de retención.
- `/privacy` y `/baja-cuenta` respondieron HTTP 200 el 7 de diciembre de 2026. Comprobar el contenido
  publicado tras el despliegue coordinado y validar las filas de Data Safety frente al tráfico y los SDK
  del release definitivo.
- Registrar en Play App Signing el certificado de distribución. Incorporar sus SHA-1 y SHA-256 en la
  aplicación Android de Firebase y verificar Google Sign-In con una instalación desde la pista interna.

### Evidencia local · 7 de diciembre de 2026

| Control | Resultado |
|---|---|
| Bases de código | Mango Mobile `daa967f` y workflow-assistant `f5f8171`, con los cambios de adecuación en sus respectivos árboles de trabajo |
| APK y AAB `1.0.0+4006` | Mismo paquete `ar.com.mangobroker.mango_mobile`, API mínima 24, API objetivo 36, certificado de subida y código Flutter compilado para arm64, arm de 32 bits y x86_64. Flutter 3.41.5 y Dart 3.11.3. |
| SHA-256 del APK | `b2ba918ad47d4e6ea5d9136e9da69716b3c23b22be411c54a304a04fedec6147` |
| SHA-256 del AAB | `588716a74a3318bb6613a11c934c953298e6b3b022745419e08d149152cd5da6` |
| Compatibilidad de empaquetado | Bundletool indica `PAGE_ALIGNMENT_16K` para el AAB. Los segmentos ELF de arm64 y x86_64 tienen alineación mínima de 16 KB. El APK de entrega pasó `zipalign -c -P 16 4`. |
| Arranque | Un APK de la compilación previa llegó a la pantalla de ingreso en Android 16 con páginas de 4 KB y 16 KB. La imagen oficial de 16 KB se verificó por checksum y `getconf PAGE_SIZE` devolvió `16384`. En ese entorno también se instaló correctamente un APK de prueba derivado del AAB definitivo. |
| Backup y transferencia | En Android 16 de 16 KB, el transporte habitual respondió `Backup is not allowed`. En el modo de transferencia D2D de Google, los metadatos del sistema se procesaron y el transporte rechazó el paquete Mango. La prueba usó un emulador y no produjo una copia de la app para restaurar. |
| SOS con ubicación en uso | El servicio de ubicación de Mango se inició con acceso preciso en uso en Android 16. Con la pantalla bloqueada, el receptor HTTP local recibió cinco lotes de cuatro posiciones simuladas y el servicio se detuvo al vencer la sesión. En Android, Emergencias solicita solo ubicación en uso. Las alertas SMN requieren permiso permanente. |
| Flutter | `flutter analyze --no-pub` limpio y 131 pruebas aprobadas, incluida la exclusión de avisos de sesiones anteriores. |
| Backend | 102 pruebas Mobile aprobadas con PostgreSQL local y dobles de Firebase. Pendiente verificar Firebase y FCM de extremo a extremo con cuentas ficticias |
| URLs públicas | Privacidad con las secciones esperadas y baja con el botón «Pedir la baja por correo», servido con la protección de correo del sitio |
| Historial de distribución | La vista de App Distribution de `ar.com.mangobroker.mango_mobile` muestra «Aún no se han creado versiones». La cuenta de Mango abre «Crear una cuenta de desarrollador» en Play Console, sin historial de publicaciones ni certificado accesible. El código 4006 supera los APK locales conocidos. |

### Contratos que usa Mango Mobile

- La baja en Perfil espera un `204` de `DELETE /api/mobile/v1/auth/account`
  para terminar la sesión y la limpieza local.
- La app registra el token FCM y un identificador opaco de sesión en
  `PUT /api/mobile/v1/auth/notification-installation`. Solo muestra avisos
  genéricos destinados a la sesión local activa. El contenido se consulta en Inicio.
- Las alertas SMN siguen usando `acp-ar`. La comparación con el polígono se
  realiza en el teléfono. SOS usa las rutas actuales de inicio, posiciones y
  revocación.

### Guiones para los videos de revisión

| Video | Tomas en el candidato con la cuenta demo |
|---|---|
| Ubicación en segundo plano · hasta 30 s | Abrir Alertas y tocar «Activar alertas». Mostrar el aviso de Mango, aceptar y mostrar la autorización precisa de Android y el ajuste «Permitir todo el tiempo». Pasar la app a segundo plano y mostrar la notificación de un ACP de prueba que incluya la ubicación del dispositivo. |
| Servicio de primer plano · SOS | Abrir Emergencias y mostrar su aviso de ubicación. Iniciar SOS de forma voluntaria y mostrar la notificación persistente. Bloquear la pantalla y mostrar en el dispositivo de prueba que el enlace recibe una actualización. Volver a Mango, tocar «Dejar de compartir» y mostrar que el enlace dejó de estar disponible después de la revocación confirmada. |

Usar únicamente cuentas, dispositivos y contactos de prueba. Las grabaciones se
toman sobre la versión candidata integrada al entorno de revisión.
