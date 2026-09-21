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
| Artefacto | `app/build/app/outputs/bundle/release/app-release.aab` |
| Versión | `versionName 1.0.0` · `versionCode 5` |
| SDK | `minSdk 24` (Android 7.0) · `targetSdk 36` (Android 16) |
| Firma de subida | `secrets/mango-release.jks`, alias `mango`, RSA 2048, vence en 2051 |
| SHA-1 de subida | `DB:B7:2F:6B:2D:6A:33:54:4B:B2:52:43:04:F6:87:F4:79:84:5F:ED` |

Regenerar el AAB (ver la nota de Gradle de la Fase 14 en el ROADMAP):

```bash
cd app && flutter build appbundle --release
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
Tus pólizas, tu productor y ayuda cuando más la necesitás. Sin chatbots.
```

**Descripción completa** (máx. 4000) — borrador, ajustalo a gusto:

```
MANGO es la app de tu seguro de auto. No es un chatbot ni un centro de ayuda
automático: del otro lado hay un productor asesor de seguros matriculado, una
persona real que te conoce y que atiende cuando pasa algo.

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
Con un botón avisás a tus contactos de confianza y, si querés, compartís tu
ubicación en tiempo real con ellos por un enlace que caduca a las 4 horas y que
podés cortar cuando quieras.

ALERTAS DE TORMENTA
Recibís los avisos a corto plazo del Servicio Meteorológico Nacional, pero solo
los que te afectan de verdad. La app compara tu ubicación con la zona del aviso
DENTRO DE TU TELÉFONO: tu ubicación no se envía a ningún servidor. Para que el
aviso te llegue con la app cerrada —que es justo cuando sirve— la app pide
permiso de ubicación en segundo plano. Podés no dárselo y usar todo lo demás.

TU DOCUMENTACIÓN, EN TU TELÉFONO
Licencia, tarjeta verde, comprobante del seguro y VTV, guardados en tu
dispositivo. No se suben a ningún lado: son tuyos y se quedan con vos.

QUIÉN MÁS MANEJA TU AUTO
Podés darle acceso a la póliza a quien maneja tu auto, y quitárselo cuando
quieras.

Datos meteorológicos: Servicio Meteorológico Nacional — Licencia CC BY 4.0.
```

> **Ojo con un párrafo.** La descripción promete descargar la documentación de la póliza, que es
> la Fase 12 y sigue marcada 🚧: el código está y los tests pasan, pero **nunca se probó en device**
> contra el backend v3. Si un revisor lo toca y no anda, es un rechazo. O se cierra esa verificación
> antes de enviar (está en el smoke test del §6), o se saca el párrafo de la descripción.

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
| **Ubicación precisa** | Sí | **Sí** | No | Funciones de la app | Solo "Necesito Ayuda": `POST /emergencia/notificar` y `PATCH …/posicion`. Se comparte con los contactos por un enlace con token |
| **IDs de dispositivo** | Sí | No | Sí | Funciones de la app | Firebase Cloud Messaging genera un ID de instalación para entregar los push. Nosotros no lo leemos ni lo guardamos, pero lo genera un SDK nuestro: se declara |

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

Es el motivo de rechazo número uno. El argumento a sostener, que además es verdad:

> Las alertas meteorológicas del SMN llegan cuando el radar ve la tormenta, casi siempre con la
> app cerrada. La app necesita leer la ubicación en ese momento para decidir **en el dispositivo**
> si el usuario está dentro de la zona del aviso. La ubicación no se envía a ningún servidor: la
> comparación es local y el backend solo publica el aviso a un topic. El permiso es opcional y el
> resto de la app funciona sin él.

**Video de demostración** (≤30 s, subir a YouTube **no listado**):

1. Iniciar sesión.
2. Ir a la pestaña **Alertas**.
3. Activar una severidad → se muestra el flujo escalonado de permisos: primero primer plano,
   después *"Permitir siempre"*.
4. Cerrar la app y mostrar que el aviso llega igual.
5. Decir en pantalla o en la descripción que la decisión se toma en el teléfono y el GPS no viaja.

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

## 6. Orden de operaciones

El orden no es decorativo: dos de estos pasos rompen producción si se hacen tarde.

1. **Crear la cuenta de desarrollador** (USD 25) y pasar la verificación de identidad. Arrancá por
   acá: los tiempos de verificación no los controlamos y pueden ser días.
2. **Desplegar el backend a producción.** Hoy `DELETE /api/mobile/v1/auth/account` devuelve 404 en
   `mangobroker.com.ar`. El backend va **siempre antes** que la app.
3. Sembrar la cuenta demo del revisor en producción (§2).
4. Crear la app en Play Console y subir el AAB a **prueba interna**.
5. **Agregar en Firebase el SHA-1 de la clave de firma de Play.** Play re-firma el AAB con su
   propia clave, no con la nuestra. Si esa huella no está en el proyecto `mango-broker`, **el
   login con Google falla para todo el que instale desde la Store**, y no se ve hasta producción.
   La huella recién existe después de la primera subida: Play Console → Prueba y lanzamiento →
   Integridad de la app → certificado de la clave de firma → copiar SHA-1 y SHA-256 → pegarlos en
   Firebase → bajar el `google-services.json` nuevo → reemplazar
   `app/android/app/google-services.json` → rebuild → resubir.
6. **Smoke test del build de release en device.** Todos los E2E de las fases anteriores fueron en
   debug; R8 y el tree-shaking de íconos rompen cosas que en debug andan. Recorrer: login, Inicio,
   descarga de PDF, siniestro, ayuda, alertas (`php artisan smn:test-push carlos-paz`), documentos
   y borrado de cuenta.
7. Completar ficha, Contenido de la app, Seguridad de los datos y las dos declaraciones de
   permisos (§1–§4).
8. Grabar y subir el video de ubicación en segundo plano.
9. Prueba cerrada con los 12 testers, 14 días (§5).
10. Pedir acceso a producción → revisión → publicar.
