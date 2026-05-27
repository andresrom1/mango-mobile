# Mango App — Especificaciones de Implementación
**Versión:** 1.5  
**Estado:** En definición  
**Última actualización:** Mayo 2026

> **Nota v1.5:** Se agregó subsección de costos al feature 4.4 — v2. FCM y APNs son gratuitos sin límite; los únicos costos (Apple Developer $99/año, Google Play $25 único) son costos base de publicación, no atribuibles al feature.
>
> **Nota v1.4:** El feature 4.4 (Alertas Meteorológicas) fue rediseñado. La nueva arquitectura usa feeds CAP públicos del SMN + push fan-out vía FCM/APNs + point-in-polygon en el cliente. Ver sección 4.4 — v2. La versión anterior queda documentada como descartada con motivos. Ver también `smn_api_docs.md` v2.0 con los hallazgos técnicos sobre la API del SMN.

---

## Índice

1. [Visión General](#1-visión-general)
2. [Arquitectura Tecnológica](#2-arquitectura-tecnológica)
3. [Pantalla Principal (Home)](#3-pantalla-principal-home)
4. [Features](#4-features)
   - [4.1 Documentación Digital](#41-documentación-digital)
   - [4.2 Tuve un Siniestro](#42-tuve-un-siniestro)
   - [4.3 Necesito Ayuda](#43-necesito-ayuda)
   - [4.4 Alertas Meteorológicas](#44-alertas-meteorológicas)
   - [4.5 Recordatorios](#45-recordatorios)
   - [4.6 Cuenta Compartida](#46-cuenta-compartida)
   - [4.7 Gamificación y Referidos](#47-gamificación-y-referidos)
5. [Decisiones Descartadas](#5-decisiones-descartadas)
6. [Features a Futuro](#6-features-a-futuro)

---

## 1. Visión General

Mango App es la aplicación móvil del broker de seguros MANGO. Su propósito es la fidelización, retención y autogestión eficiente del cliente, sin reemplazar la atención humana del Productor Asesor de Seguros (PAS) en momentos críticos.

**Filosofía de producto:** tecnología donde la tecnología gana, humano donde el humano gana.

**Principio de inclusión de features:** un feature solo entra si MANGO agrega valor diferencial. Hay que prestar especial atencion si el cliente puede resolverlo en una herramienta genérica (Google Drive, Apple Notes, calendario nativo) para determinar si es feature o es ruido.

**Principio de contacto humano:** la app no debe estructurar ni mediatizar la relación con el PAS. Alentamos el contacto directo — llamada o WhatsApp — sin formularios intermedios para consultas o pedidos.

**Stack backend:** Laravel con Laravel AI SDK, Inertia.js y Vue.js para el panel de administración. API REST para comunicación con la app móvil.

**Stack mobile:** Flutter o tecnología híbrida (a confirmar). Cliente que consume JSON.

---

## 2. Arquitectura Tecnológica

- **Backend:** Laravel — expone endpoints REST protegidos.
- **Panel de administración:** Laravel + Inertia.js + Vue.js.
- **App móvil:** cliente independiente con almacenamiento local nativo (SQLite, Hive o similar).
- **Almacenamiento offline:** la app gestiona PDFs y datos en el sistema de archivos del dispositivo.
- **Notificaciones push:** disparadas desde el backend de Laravel.
- **WhatsApp:** integración vía API oficial de WhatsApp Business para mensajes automáticos.
- **Colas de trabajo:** Queue Jobs en Laravel para procesamiento asíncrono.

---

## 3. Pantalla Principal (Home)

**Objetivo:** que al abrir la app el cliente vea su panorama completo de coberturas y reciba — desde el primer segundo — el refuerzo del diferencial humano de MANGO.

**Modelo de visualización:** stack de cards colapsables, una por póliza activa. Todas visibles, sin carousel, sin scroll horizontal.

**Información por card:**
- Tipo de cobertura (auto, hogar, etc.)
- Identificador del bien asegurado (patente del vehículo, dirección del inmueble, etc.)
- Compania y cobertura
- Nombre y foto del PAS asignado a esa póliza
- Acceso directo a contactar al PAS (llamar / WhatsApp)

**Nota importante:** un cliente puede tener una o varias pólizas, y el PAS asignado puede ser distinto por póliza. La home debe reflejar esa diversidad sin confundir al cliente.

**Orden por defecto:** la card con el vencimiento más próximo se muestra arriba.

---

## 4. Features

### 4.1 Documentación Digital

**Descripción:** espacio local para portabilidad de documentos obligatorios sin depender de señal de internet. El cliente autogestiona sus documentos directamente desde la app.

**Documentos cubiertos (un slot por documento):**
- Póliza
- Tarjeta de circulación (Artículo 68 de la Ley Nº 24449)
- Autorizacion (cédula verde / azul)
- Licencia de conducir

**Modelo:** cada documento es un slot que el cliente carga, reemplaza o elimina desde la app. Sin sincronización con backend, sin carga desde panel de administración, sin verificación de versiones. El cliente es el único responsable de mantener su documentación al día.

**Flujo:**
1. El cliente toma una foto o carga un PDF desde su dispositivo en el slot correspondiente.
2. El archivo se almacena localmente en el dispositivo.
3. Los datos clave (patente, vigencia, tipo de cobertura) se ingresan manualmente por el cliente y se mapean en la base de datos local — son los que alimentan los recordatorios (feature 4.5) y la home (sección 3).
4. El cliente accede a su documentación sin conexión, de forma instantánea.
5. Cuando un documento se renueva, el cliente reemplaza el archivo desde la misma pantalla.

**Casos de uso:** controles camineros, verificación de cobertura en cualquier momento.

**Criterio de qué documentos sí y cuáles no:** solo los slots mencionados en "Documentos cubiertos". No es un repositorio genérico — ver Decisiones Descartadas.

**Principio de diseño:** simplicidad sobre control. La app no valida, no sincroniza, no audita. Confía en el cliente.

---

### 4.2 Tuve un Siniestro

**Objetivo:** darle al cliente un canal inmediato para contactar a su PAS en el momento en que ocurre un siniestro, orientarlo sobre qué hacer en los primeros minutos, y ordenar la documentación posterior para que el productor tenga toda la información necesaria para gestionar el reclamo ante la aseguradora.

**Naturaleza del feature:** patrimonial. El protagonista es la cobertura, la póliza y el proceso administrativo. No aborda el bienestar personal del cliente — para eso existe el feature 4.3.

**Flujo:**

1. El cliente toca el botón "Tuve un Siniestro".
2. Funcion deprecada: La app ejecuta una llamada telefónica directa al PAS (`tel:`).
3. En paralelo (asíncrono), el backend dispara dos mensajes vía API de WhatsApp:
   - Al PAS: `"🚨 ALERTA: El cliente [Nombre] ([Patente]) presionó el botón de Siniestro y te está llamando."`
   - Al cliente: `"Ya le avisamos a tu productor que presionaste el botón de Siniestros y necesitas comunicarte con él. En la app podés ver las instrucciones para que puedas ir solucionando el tema."`
4. La app muestra una pantalla de instrucciones claras y simples para los primeros minutos del siniestro.
5. Una vez calmado, el cliente completa el formulario de documentación.

**Instrucciones en el momento del siniestro:**
- Si hay alguna persona herida llamar al 911 (CTA de llamado a 911, posiblemente un icono)
- Necesitas avisar a tus contactos? (CTA de avisar a contactos. Icono. feat 4.3)
- Dentro de lo posible, no mover los vehículos involucrados
- Sacar fotos de los daños y la escena, frenadas y otras marcas en el pavimento
- Pedir DNI, cédula verde y datos del seguro al tercero (tarjeta de circulación o póliza)
- Anotar patente, nombre y teléfono del tercero
- No firmar nada en el lugar
- Tenés 72hs para hacer la denuncia junto con tu Productor

**Formulario de documentación — Fase 1:** implementado como Google Form. Captura fotos, datos del tercero y descripción del hecho. Los datos se canalizan al panel de administración de Laravel como ticket para gestión del PAS ante la aseguradora.

**Formulario de documentación — Fase 2:** reemplazo del Google Form por una pantalla nativa dentro de la app, integrada al ecosistema. La experiencia debe ser contenida — el cliente no sale de MANGO en el peor momento posible.

**Nota de diseño:** el formulario es una etapa posterior a la llamada, nunca simultánea. El cliente en shock primero habla con su productor, luego documenta con calma.

---

### 4.3 Necesito Ayuda

**Objetivo:** permitirle al cliente avisar a sus contactos de confianza que está en una situación de emergencia, indicar si está bien o necesita que vayan a donde está, y compartir su ubicación en tiempo real para que puedan llegar.

**Naturaleza del feature:** personal. El protagonista es la persona y su seguridad física. No tiene relación con la póliza, la cobertura ni el proceso de siniestro. Puede activarse por cualquier tipo de emergencia — no exclusivamente por un accidente de tránsito.

**Configuración previa:** el cliente configura sus contactos de emergencia una sola vez — nombre y número de WhatsApp. Puede agregar hasta tres contactos (familiar, pareja, amigo de confianza, etc.).

**Alcance de la configuración:** los contactos se configuran a nivel **usuario**, no a nivel vehículo. Cada usuario de la app — incluidos los conductores adicionales en cuentas compartidas (ver 4.6) — configura sus propios contactos.

**Estados de la pantalla:**

**Estado 1 — Estoy en una situación de emergencia y estoy bien**
- El backend dispara un WhatsApp a todos los contactos configurados con el mensaje y la ubicación estática (coordenadas GPS del momento).
- Mensaje: *"[Nombre] nos pidió avisarte que está en una situación de emergencia pero está bien. Su ubicación: [link Google Maps]."*
- No activa tracking en tiempo real.

**Estado 2 — Estoy en una situación de emergencia y necesito que vengas**
- El backend dispara un WhatsApp a todos los contactos con el mensaje y un link de tracking en tiempo real.
- Mensaje: *"[Nombre] nos pidió avisarte que está en una situación de emergencia y necesita que vayas. Seguí su ubicación en tiempo real: [mango.broker/track/{token}]."*
- El cliente recibe una push de confirmación: *"Le avisamos a tus contactos que necesitás que vayan. Si fue un error, escribiles para avisarles."*
- Activa el tracking en tiempo real (ver especificaciones abajo).

**Estado 3 — Llamar a emergencias**
- Ejecuta una llamada directa al 911 (`tel:911`).
- Por defecto, dispara también Estado 2 — los contactos del cliente reciben el aviso y el link de tracking en tiempo real. El costo de avisarles es casi cero; el costo de no haberlo hecho es muy alto.
- Opción de discreción: checkbox rápido antes de ejecutar la llamada — "No avisar a mis contactos". Para situaciones en que el cliente quiere llamar al 911 sin generar alarma.

**Estado 4 — Dejar de compartir mi ubicación**
- Visible únicamente cuando el tracking está activo.
- Al activarlo: el token se invalida inmediatamente, el link deja de funcionar, y se detiene el envío de coordenadas al backend.
- Quienes intenten abrir el link ven: *"Esta ubicación ya no está disponible."*

**Especificaciones del tracking en tiempo real:**

| Parámetro | Valor |
|-----------|-------|
| URL | `mango.broker/track/{token}` |
| Frecuencia de actualización | Cada 2 minutos |
| Duración máxima | 4 horas (expiración automática) |
| Fin anticipado | Estado 4 — invalidación manual del token |
| Privacidad | El link es accesible para cualquiera que lo tenga. Riesgo aceptado dado el contexto de emergencia. |

---

### 4.4 Alertas Meteorológicas

> **🔄 Esta sección fue rediseñada en mayo 2026.** La especificación actual está en "4.4 — v2 (vigente)". La especificación original se conserva debajo en "4.4 — v1 (descartada)" por trazabilidad de la decisión. **Implementar exclusivamente la v2.**

---

#### 4.4 — v2 (vigente) — Arquitectura definitiva basada en CAP

**Descripción:** notificación push en tiempo real cuando hay un Aviso a Corto Plazo (ACP) del SMN cuya zona geográfica incluye la ubicación actual del cliente. Diseñado especialmente para riesgo de granizo y tormentas severas — eventos que pueden producir daño asegurable al vehículo.

**Naturaleza del feature:** diferencial real de MANGO. El sistema operativo del celular ya provee pronóstico del día — eso no es diferencial. Lo que sí es diferencial es **un push instantáneo, geolocalizado al GPS actual del cliente, cuando un meteorólogo del SMN confirma un evento severo inminente**. Es accionable: "movete a cubierto ahora".

**Fuente de datos elegida:**
```
https://ssl.smn.gob.ar/feeds/avisocorto_GeoRSS.xml
```

Feed público en formato CAP (Common Alerting Protocol, estándar ISO/OASIS), licencia CC BY 4.0 (uso comercial con atribución), sin JWT, sin restricción de IP. Para detalles técnicos completos del feed y de su estructura ver `smn_api_docs.md` sección "Hallazgo: feeds públicos CAP".

##### Principio de diseño — separación de concerns

| Componente | Responsabilidad |
|---|---|
| **Backend Laravel** | Poll del feed del SMN. Detectar ACP nuevos. Broadcast del payload al topic global. No conoce ubicaciones de clientes. |
| **App móvil** | Suscribirse al topic. Recibir push silencioso. Hacer point-in-polygon contra GPS actual. Decidir si dispara notificación local visible. |
| **SMN (externo)** | Publica los avisos en el feed CAP. |

**El GPS del cliente nunca sale del dispositivo.** Toda la decisión de "te aviso o no" se toma en el celular. Esto es clave: cumple con principios de privacidad (alineado con feature 4.3) y elimina la necesidad de mantener un endpoint de "última ubicación conocida" del cliente.

##### Por qué fan-out vía FCM/APNs en lugar de Reverb

Reverb (WebSockets) requiere que la app esté abierta y con conexión activa. El SO mata las conexiones WebSocket cuando la app está en background — especialmente iOS, que es muy agresivo con la batería. El escenario real del feature es exactamente ese: el celular en el bolsillo, app cerrada. **Para despertar una app cerrada solo sirven los push nativos del SO** (APNs para iOS, FCM para Android). Reverb queda reservado para otros features donde la app esté abierta (chat en vivo, tracking del feature 4.3).

##### Flujo del backend (Laravel)

```
Cada 5 minutos (Laravel Scheduler):
│
├── GET https://ssl.smn.gob.ar/feeds/avisocorto_GeoRSS.xml
│
├── Parsear el RSS
│
├── Si description == "No se han emitido Avisos..." → fin (nada que hacer)
│
└── Para cada <item> del feed:
    ├── Extraer la URL del CAP XML individual
    ├── GET el CAP XML
    ├── Parsear como XML con namespace cap:
    ├── Leer cap:identifier
    │
    ├── ¿Ya procesado anteriormente? → siguiente item
    │
    ├── ¿cap:status != "Actual"? → siguiente (ignorar Test/Exercise/Draft)
    │
    ├── Construir payload JSON con los campos del CAP
    │
    ├── Enviar push al topic 'acp-ar' vía FCM/APNs (data-only)
    │
    └── Guardar cap:identifier en tabla `acp_procesados` (dedupe)
```

##### Estructura del payload push (data-only)

```json
{
  "type": "acp",
  "id": "urn:oid:2.49.0.1.32.0.2026.02.03.17.43.00",
  "msg_type": "Alert",
  "event": "TORMENTAS FUERTES CON LLUVIAS INTENSAS Y OCASIONAL CAIDA DE GRANIZO - AVISO NARANJA",
  "headline": "AVISO NARANJA POR TORMENTAS FUERTES CON LLUVIAS INTENSAS Y OCASIONAL CAIDA DE GRANIZO",
  "severity": "Severe",
  "urgency": "Immediate",
  "expires_at": "2026-02-03T18:43:00-03:00",
  "area_desc": "BUENOS AIRES: JOSE C. PAZ - LUJAN - MORENO - PILAR",
  "polygon": [[-34.64,-59.17],[-34.53,-59.30],[-34.45,-59.02],[-34.40,-58.87],[-34.54,-58.72],[-34.58,-58.89],[-34.56,-59.01],[-34.64,-59.17]],
  "instruction": "Tormenta con granizo aproximándose. Movete a cubierto si es posible."
}
```

**Notas sobre el payload:**

- Es **data-only** (no `notification` object). El SO no muestra nada al recibirlo — solo despierta la app para que ella decida.
- `polygon` es un array de pares `[lat, lon]` ya parseado del string del CAP. El backend hace ese parseo para no obligar al cliente a parsearlo.
- `expires_at` permite al cliente descartar avisos vencidos.
- `id` es el `cap:identifier`, usado por el cliente como clave de dedupe.

##### Flujo de la app móvil

```
Push silencioso recibido:
│
├── ¿id ya procesado localmente? (cache de últimos N IDs)
│   └── Sí → descartar
│
├── ¿expires_at en el pasado?
│   └── Sí → descartar (llegó tarde)
│
├── Pedir GPS actual del dispositivo (high accuracy). El GPS actual no necesariamente debe ser tan exacto. Puede ser un area aproximada
│   └── Si el cliente denegó permisos → descartar silenciosamente
│
├── point_in_polygon(gps_actual, polygon)
│
├── ¿Está dentro?
│   ├── Sí → disparar NOTIFICACIÓN LOCAL visible:
│   │        Título: event
│   │        Cuerpo: instruction (o área descripcion si está vacío)
│   │        Categoría: ACP_meteo
│   │
│   └── No → descartar silenciosamente
│
└── Guardar id en cache local (TTL = expires_at)
```

##### Tecnologías concretas

| Componente | Stack |
|---|---|
| Push provider | Firebase Cloud Messaging (FCM) — proxea APNs automáticamente para iOS |
| Topic | `acp-ar` (global, todos los dispositivos suscriptos al instalar la app) |
| Parser CAP en backend | PHP nativo con SimpleXML + namespaces |
| Parser RSS en backend | PHP nativo con SimpleXML |
| Dedupe en backend | Tabla `acp_procesados (identifier PK, sent_at, expires_at)` |
| HTTP client | Laravel HTTP facade con timeout 10s + retry 2x |
| Scheduler | Laravel Scheduler `everyFiveMinutes()` |
| Point-in-polygon en cliente | Algoritmo ray-casting — implementación trivial, ~15 líneas en cualquier lenguaje |
| Permiso GPS en cliente | Solo "while in use" — no es necesario "always" porque solo se consulta GPS al recibir un push |
| Atribución | Footer en la app y en la notificación local: "Datos: Servicio Meteorológico Nacional - CC BY 4.0" |

##### Manejo de `msg_type`

El CAP define tres tipos de mensaje. Comportamiento del cliente:

| `msg_type` | Acción |
|---|---|
| `Alert` | Nueva alerta — procesar normalmente. |
| `Update` | Actualización — procesar como nueva (puede traer polígono ampliado o severidad mayor). |
| `Cancel` | Cancelación — descartar el ID original del cache. No mostrar nada. |

##### Filtrado de severidad

El backend envía **todas** las severidades al topic. Es el cliente el que decide si las muestra. **Decisión actual:** mostrar todas (`Minor`, `Moderate`, `Severe`, `Extreme`) en v1. Si en producción se observa que `Minor` o `Moderate` genera ruido, agregar filtro del lado cliente sin cambiar el backend.

##### Frecuencia del polling

Cada 5 minutos. El SMN publica los ACP cuando un meteorólogo los emite — puede ser en cualquier momento, no hay schedule fijo. 5 minutos es el compromiso entre:
- Latencia aceptable entre emisión y aviso al cliente (5 min vs los 10-15 min de apps competidoras como del clima del SO).
- Carga sobre el servidor del SMN (12 requests/hora del feed, ~5KB cada uno).

##### Casos NO cubiertos en v1 (aceptados como pérdidas)

- **Cliente con app cerrada agresivamente por el SO** (algunos Android con apps de "limpiador"): no recibe el push. No se implementa fallback de polling al abrir la app en v1.
- **Cliente sin permisos de GPS**: la app no puede decidir si está en zona. Descarta silenciosamente. No se le pide permiso al recibir el push (sería intrusivo).
- **Cliente en modo avión**: el push se entrega cuando recupera conexión. Si `expires_at` ya pasó, descarta.
- **Cliente que viaja entre la emisión del aviso y el momento del granizo**: el push llega con el polígono al GPS actual. Si ya salió de la zona, no se le notifica. Es correcto.

##### Atribución legal

La licencia CC BY 4.0 obliga a:
1. Mostrar crédito al SMN visible en la app (footer del módulo o "Acerca de").
2. Indicar la licencia.
3. No alterar los datos del aviso (severidad, polígono, etc.) sin marcar la modificación.

Texto sugerido:
```
Datos meteorológicos: Servicio Meteorológico Nacional de Argentina.
Disponible bajo licencia Creative Commons BY 4.0.
```

##### Schema sugerido de la tabla `acp_procesados`

```sql
CREATE TABLE acp_procesados (
    identifier  VARCHAR(255) PRIMARY KEY,
    sent_at     DATETIME NOT NULL,
    expires_at  DATETIME NOT NULL,
    severity    VARCHAR(20),
    event       TEXT,
    processed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_expires (expires_at)
);
```

Job de limpieza diaria: `DELETE FROM acp_procesados WHERE expires_at < NOW() - INTERVAL 7 DAY`.

##### Endpoints adicionales del backend (mínimos)

Para el MVP, **no se exponen endpoints adicionales al móvil**. El móvil solo recibe pushes; no hace polling al backend de MANGO. Esto preserva la simplicidad y mantiene al backend desacoplado de la cantidad de clientes.

##### Costos del feature

Esta sección documenta los costos reales asociados al envío de pushes vía FCM/APNs, para evitar la confusión común de creer que las notificaciones push son un servicio pago. **No lo son.**

**FCM (Firebase Cloud Messaging) — Android y proxy a iOS**
- Costo: **$0 sin límite de mensajes ni de devices.**
- Plan: Spark (no-cost) de Firebase. No requiere ingresar tarjeta de crédito.
- Aplica para envío ilimitado a cualquier cantidad de devices, en cualquier topic.
- Proxea automáticamente a APNs cuando el device es iOS (se configura una sola vez con la clave de APNs cargada en Firebase Console).

**APNs (Apple Push Notification service) — iOS directo**
- Costo del servicio: **$0 sin límite de mensajes ni de devices.** Apple no cobra por push, ni por volumen, ni por suscriptor.
- Prerrequisito: membresía en Apple Developer Program — **USD 99/año**.
- Importante: esa membresía es **necesaria igualmente** para publicar la app en App Store. **No es un costo extra del feature** — es un costo base de tener app en iOS.

**Google Play Developer (para publicar la app Android)**
- USD 25 una sola vez.
- Igualmente necesario para publicar — no es costo del feature.

**Tabla resumen**

| Concepto | Costo | Atribuible al feature |
|---|---|---|
| Envío de pushes vía FCM (Android + iOS) | $0 | Sí — gratis |
| Envío de pushes vía APNs (iOS directo) | $0 | Sí — gratis |
| Apple Developer Program | USD 99/año | No — costo base de iOS |
| Google Play Developer | USD 25 único | No — costo base de Android |
| Tráfico al feed CAP del SMN | $0 | Sí — gratis (CC BY 4.0) |
| Compute en backend Laravel | despreciable | 12 requests/hora, ~5 KB c/u |

**Costo total atribuible al feature 4.4: USD 0/año.**

**Por qué no usamos servicios pagos como OneSignal, Braze, Airship o Pusher Beams**

Esos servicios cobran porque ofrecen una capa por encima de FCM/APNs: segmentación visual, A/B testing, dashboards de marketing, automatizaciones de campaña, journeys multicanal. **El feature 4.4 no necesita ninguna de esas capas.** Es un mensaje único, programático, a un topic global. Vamos directo a la "tubería" gratuita de Google/Apple.

**Cuándo se justificaría sumar un servicio pago por encima**

Si en el futuro el equipo de marketing necesita capacidades que no tiene FCM puro:
- Segmentación compleja del estilo "todos los clientes con vehículo Toyota Corolla 2020+ que tengan póliza activa hace más de 6 meses".
- A/B testing de copy en campañas masivas.
- Journeys multicanal coordinando push + email + SMS.
- Dashboards de tasas de apertura por segmento.

En ese momento se evalúa OneSignal u otro. Pero **el feature 4.4 nunca lo va a necesitar** — su lógica (broadcast a un topic, decisión en el cliente) es estructuralmente más simple que cualquier producto comercial.

---

#### 4.4 — v1 (descartada) — Pronóstico del día siguiente vía map_items

> **Estado:** descartada. Conservada por trazabilidad de la decisión.
> **Motivo del descarte:**
> 1. El SO del móvil ya ofrece pronóstico del día — esto duplica funcionalidad nativa, no diferencia.
> 2. El pronóstico textual no es accionable en tiempo real ante granizo inminente — el cliente lo recibe horas antes y se olvida.
> 3. El cliente que viaja a otra zona después de recibir el aviso queda sin protección.
> 4. La inferencia por radio desde una estación meteorológica tiene precisión baja (~30km).
> 5. La fuente alternativa (`/warning/alert/area` con JWT) requiere infraestructura argentina por la allowlist de IPs del SMN.

**Descripción original:** alertas push preventivas basadas en la ubicación del dispositivo ante amenazas climáticas, principalmente granizo.

**Fuente de datos original:** API del Servicio Meteorológico Nacional (SMN).

**Endpoint que se iba a utilizar:**
```
GET https://ws.smn.gob.ar/map_items/forecast/1
```
Devolvía el pronóstico del día siguiente para todas las estaciones del país en formato JSON. Incluía coordenadas GPS de cada estación, temperatura, y descripción del tiempo para mañana y tarde.

**Campos que se iban a usar:**
- `lat`, `lon` — coordenadas GPS de la estación
- `morning_id`, `afternoon_id` — código numérico del tipo de tiempo
- `morning_desc`, `afternoon_desc` — descripción textual del pronóstico

**Mapa de IDs que se iban a monitorear:**

| ID | Descripción | Acción |
|----|-------------|--------|
| 4  | Tormenta | Disparar alerta |
| 14 | Tormentas aisladas | Disparar alerta |
| 17 | Nubosidad variable. Probable nieve/granizo | Disparar alerta |

Adicionalmente, filtrado por presencia de las palabras `"granizo"` o `"tormenta fuerte"` en `morning_desc` o `afternoon_desc`.

**Arquitectura original del job:**

1. Un único job periódico en Laravel descargaba el dataset completo — una sola petición, sin importar la cantidad de clientes.
2. Filtraba las estaciones que cumplían los criterios de alerta.
3. Para cada cliente, calculaba si su ubicación GPS estaba dentro de un radio determinado de alguna estación alertada.
4. Disparaba notificación push solo a los clientes afectados.

**Frecuencia original:** cada 2 horas. El SMN actualizaba el pronóstico aproximadamente cada 6 horas.

**Ejemplo de notificación original:**
> *"⚠️ Atención — Se esperan tormentas fuertes en tu zona. Considerá poner el auto a cubierto."*

**Permisos originales:** geolocalización de área ampliada (*coarse location*).

**Nota sobre los endpoints `/alerts/type/*`:** verificados como caídos durante la exploración inicial — eran herencia de la API vieja del SMN.

---

### 4.5 Recordatorios

**Descripción:** módulo de avisos sobre vencimientos importantes — de la persona y del vehículo. La app no asume ni infiere fechas: el cliente carga sus datos y la app le avisa. 

**Naturaleza del feature:** valor agregado para el cliente. MANGO no se acuerda solo del seguro — se acuerda del auto y del conductor. Refuerza el rol de la app como compañero del día a día, no solo como herramienta de seguros.

**Organización del módulo:**

Los recordatorios se agrupan en dos categorías visibles para el cliente, según el criterio: si el cliente tiene dos autos, ¿el recordatorio se duplica? Si sí, es del vehículo. Si no, es del cliente.

**Recordatorios del cliente (persona):**
- Vencimiento de licencia de conducir

**Recordatorios del vehículo:**

Un vehículo tiene una y solo una póliza. La póliza es un atributo del vehículo, por lo tanto los avisos derivados de la póliza son recordatorios vehiculares y se agrupan junto con los demás.

- Vencimiento de VTV / RTO
- Vencimiento de vigencia de la póliza
- Vencimiento de cuota (efectivo / débito automático CBU / tarjeta de crédito)
- Aviso de rechazos de pago

**Diseño en la app:**
- Los recordatorios del vehículo aparecen asociados a cada card de póliza en la home (ver sección 3).
- Los recordatorios del cliente viven en una sección de perfil o configuración.

**Distinción técnica — Configurables vs Automáticos:**

| Tipo | Descripción | Fuente | Fase |
|------|-------------|--------|------|
| Configurables | El cliente carga la fecha. La app le avisa. | Cliente desde la app | Fase 1 — se implementan ahora |
| Automáticos | Datos que MANGO recibe vía API de aseguradoras o tiene en su sistema. Se disparan solos. | Backend (depende de APIs de proveedores) | Fase 2 — pendientes de disponibilidad de APIs |

**Clasificación de cada recordatorio:**

| Recordatorio | Categoría | Tipo | Fase |
|--------------|-----------|------|------|
| Vencimiento de licencia de conducir | Cliente | Configurable | 1 |
| Vencimiento de VTV / RTO | Vehículo | Configurable | 1 |
| Vencimiento de vigencia de póliza | Vehículo | Automático | 2 |
| Vencimiento de cuota | Vehículo | Automático | 2 |
| Aviso de rechazos de pago | Vehículo | Automático | 2 |

**Configuración por cada recordatorio configurable:**
- Switch on/off — el usuario decide qué recordatorios quiere recibir
- Fecha de vencimiento (ingresada por el cliente)
- Cuándo avisar antes (a elegir: 30 días, 15 días, 7 días, el día)

**Principio de diseño:** cero datos inventados, cero estimaciones automáticas. El cliente carga sus fechas, la app le avisa. Si el cliente no carga nada, no hay recordatorio.

**Implementación:** notificaciones push disparadas desde Laravel según las fechas almacenadas (configurables) o los eventos recibidos vía API (automáticos). La implementación de los automáticos es condicional al alcance de las APIs proporcionadas por los proveedores.

**Nota:** las renovaciones de póliza son automáticas, por lo que no se envían recordatorios de renovación — solo de vencimientos que requieren acción del cliente.

---

### 4.6 Cuenta Compartida

**Descripción:** posibilidad de compartir el acceso a un vehículo con otra persona — pareja, familiar, socio — para que ambos puedan operar la app sobre ese vehículo.

**Naturaleza del feature:** retención y adquisición orgánica. La pareja del cliente conoce MANGO sin haber pagado nada. Si tiene que usar el botón de siniestro, lo usa directo desde su propia app, sin tener que llamar al titular primero.

**Modelo de permisos:** compartir **por vehículo**, no por cuenta global. Si el titular tiene dos autos, puede decidir compartir solo uno (por ejemplo, el familiar) y mantener el otro privado (por ejemplo, el de uso comercial).

**Rol del conductor adicional — Conductor Habitual:**
- Ve la documentación completa del vehículo compartido
- Puede usar el botón "Tuve un Siniestro" (feature 4.2) sobre ese vehículo
- Recibe alertas meteorológicas (feature 4.4) si el vehículo está en su zona
- Recibe los recordatorios del vehículo compartido (feature 4.5)
- Configura sus propios contactos de emergencia para el feature 4.3 (no usa los del titular)

**No hay rol de "acceso limitado".** Si compartís el vehículo, lo compartís en serio. Esa decisión mantiene la app simple y evita confusión.

**Flujo de invitación:**
1. El titular elige a quién invitar (nombre + teléfono).
2. El titular elige qué vehículo comparte con esa persona.
3. La persona invitada recibe un link, instala la app, se loguea.
4. La app del invitado solo muestra los vehículos que le fueron compartidos.

**Revocación de acceso:** el titular puede eliminar al conductor adicional en cualquier momento. **Decisión técnica pendiente:** definir si la app del otro deja de mostrar el vehículo al instante (con conexión activa) o al siguiente sync. Importante para evitar inconsistencias.

**Límite de conductores adicionales por vehículo:** a definir. Sugerencia: 2.

---

### 4.7 Gamificación y Referidos

**Descripción:** sistema integrado de retención y adquisición orgánica de clientes. Programa de referidos como herramienta principal, con un minijuego como canal complementario.

**Filosofía:** el referido vive independiente del juego. El juego es un amplificador, no el único vehículo. Un cliente que no quiere jugar tiene que poder referir igual y recibir su recompensa.

**Programa de referidos:**

- Cada cliente tiene un link único de WhatsApp: `mango.broker/ref/{id}`
- El link de referido funciona como herramienta de adquisición por sí sola, sin necesidad de pasar por el juego.
- Cuando el referido completa una cotización en el sistema, el cliente original recibe una recompensa con valor real (a definir: descuento en próxima renovación, regalo físico, créditos en MANGO, etc.).
- **A definir:** estructura concreta del beneficio para el referidor y para el referido. Debe ser atractivo sin canibalizar la economía del broker.

**Minijuego:**

- Juego casual en HTML5/Canvas integrado en la app.
- Peso controlado (menos de 3MB).
- Torneos periódicos con premios reales otorgados por el broker.
- La validación de puntaje se realiza en el backend — el cliente no envía su puntaje directamente. Laravel valida los tiempos de sesión y encripta la comunicación para evitar manipulación de tablas de clasificación.
- Tabla de posiciones para que el jugador compita por el premio.

**Conexión entre referidos y juego:**

- Si el cliente se queda sin vidas en el torneo, puede compartir su link de referido para obtener intentos extra.
- Cuando un referido completa una cotización, el cliente original recibe vidas adicionales **además de** la recompensa principal del programa de referidos.

**Decisión de timing del juego:** se activa como feature destacado a los 7 días de la póliza emitida — suficiente para que el onboarding esté digerido, pero antes de que el cliente olvide que la app existe. El seguro de auto es un producto de bajísima interacción y el juego es uno de los pocos motivos para abrir la app sin un evento previo.

---

## 5. Decisiones Descartadas

| Feature | Motivo del descarte |
|---------|-------------------|
| Centro de Ayuda con avatares IA | Contradice la propuesta de valor: el PAS es el canal de consulta. Un avatar con información incorrecta en momento de siniestro es riesgo reputacional. |
| Cotizador de nuevos riesgos en MVP | Requiere rediseño conceptual. Se retoma en fase posterior con foco en derivación al PAS, no en formulario de lead frío. |
| QR físico de emergencia en el auto | Riesgo de seguridad: puede ser usado para hacer salir familiares del hogar (entradera). |
| Pantalla de emergencia desde bloqueo | Complejo de implementar con biometría, y los SO ya tienen SOS nativo para escenarios críticos. |
| Historial de gestiones con el PAS | Doble trabajo administrativo sin beneficio proporcional en esta fase. |
| Push de renovación | Las renovaciones son automáticas; el recordatorio no agrega valor. |
| Módulo de alertas del SMN (`/alerts`) | Endpoints caídos o removidos. No disponibles. |
| Repositorio genérico de documentos del auto (facturas de service, comprobantes) | Si el cliente puede tenerlo en Google Drive sin perder nada, MANGO no agrega valor. Solo van documentos que alimentan otros features. |
| Recordatorio de service del auto | Los vehículos 2010 en adelante ya tienen aviso nativo en el tablero. MANGO no debe duplicar lo que ya hace el auto. |
| Confirmación de cliente post-alerta meteorológica ("Estoy cubierto") | El valor era para el PAS, no para el cliente. El rey es el cliente. |
| Recordatorio de ubicación de estacionamiento post-tormenta | Nadie se olvida dónde dejó el auto. |
| Modo "Estoy manejando" / "Viaje Largo" | El cliente con problema llama al PAS y le dice qué le pasó. No necesita un modo previo. |
| Modo "Le presto mi auto" | Sin caso de uso suficientemente claro para justificar el esfuerzo. |
| Pantalla de pedidos estructurados al PAS | Contradice la filosofía de maximizar contacto humano. Que el cliente llame o escriba directo, sin formularios intermedios. |
| Testimonios post-siniestro como social proof | Rechazado por el momento. Posible revisión a futuro. |
| Modo "Tengo todo al día" (revisión de documentación y contactos) | Reemplazado por el módulo de Recordatorios (4.5), que es proactivo en vez de reactivo. |
| Recordatorio de vencimiento de cuota de patente | Trámite con calendario público y notificaciones nativas de cada jurisdicción. MANGO no debe duplicar lo que el sistema tributario ya gestiona. |
| Notificaciones Preventivas como módulo separado de Recordatorios | Para el cliente "recordatorio es recordatorio". Se unifican en un solo módulo (4.5) con dos agrupaciones — cliente y vehículo — más simple de entender y de mantener. |

---

## 6. Features a Futuro

Esta sección registra features con mérito conceptual pero que quedan fuera del alcance actual por costo de implementación, mantenimiento o por requerir validar primero el core del producto. No están descartadas — están en espera.

| Feature | Descripción | Motivo de postergación |
|---------|-------------|------------------------|
| Carga centralizada de pólizas desde panel de administración | Permitir que el admin de MANGO cargue la póliza al cliente (o que llegue automáticamente vía API de la aseguradora). | Costoso de implementar y de mantener. La autogestión del cliente cubre el caso sin cuello de botella humano. Se revisa cuando el volumen de clientes justifique el esfuerzo y existan APIs estables con las aseguradoras. |
| Sincronización entre app y backend de documentación | Verificación de versiones, descarga bajo demanda, detección de pólizas vencidas desde el lado del servidor. | Complejidad de mantenimiento alta para el valor que aporta. Mientras el modelo de slots de autogestión funcione bien, no se justifica. |
| Recordatorios automáticos vía API de aseguradoras | Vencimiento de vigencia de póliza, vencimiento de cuotas, avisos de rechazos de pago — disparados automáticamente desde datos en el backend. | Depende de la disponibilidad de APIs por parte de cada compañía aseguradora. Se incorpora a medida que las integraciones estén disponibles. |
| Formulario nativo de siniestro dentro de la app | Reemplazo del Google Form de Fase 1 por una pantalla integrada al ecosistema MANGO. | Fase 2 del feature 4.2. Se implementa una vez validado el flujo con el Google Form. |
|Mapa con la ubicacion en Compartiendo en tiempo real|En el feat 4.3, estado 2, luego de solicitar el aviso, un screen con la ubicacion en tiempo real y el listado de personas avisadas| No esta analizado|

---

*Documento vivo — se actualiza a medida que avanza la definición del producto.*
