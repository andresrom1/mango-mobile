# Mango App — Especificaciones de Implementación
**Versión:** 3.0
**Estado:** Aprobada para desarrollo
**Última actualización:** 2026-06-01
**Basada en:** v1.5 + sesión de diseño técnico Mayo 2026 + reconciliación Fase 9 (v2.1)

> **Este documento reemplaza a `mango-app-specs-v2.md`** (retirado). Es el contrato de comportamiento autoritativo. Si el diseño o v1.5 lo contradicen, gana este.

> **Qué cambió en v3.0 (estrategia de crecimiento — 2026-06-01):**
> - **4.7 dejó de ser "Gamificación y Referidos" (postergada) y pasó a "Compartir MANGO" (implementable).** Se descarta **definitivamente** toda la gamificación (puntos, niveles, rankings, badges, minijuegos) y todo esquema de recompensas/tracking por referir. En su lugar, un único feature de bajo riesgo: una **card al pie del feed de Home** que abre el **share sheet nativo** con un mensaje por defecto **fijo** y un link con **UTM genérico** (`?utm_source=app_share`) para medición agregada. Sin backend (no hay endpoint `/referidos/link`). Ver §4.7.
> - Reconciliación de referencias internas a esa decisión: índice, tabla de API (se retira `/referidos/link`), Decisiones Descartadas (gamificación pasa de "postergada" a "descartada") y Features a Futuro (se quita la fila de gamificación).

> **Qué cambió en v2.1 (reconciliación con lo implementado — Fase 9):**
> - **4.6 renombrado en UI a "Vehículo Compartido"** (la cuenta es individual; lo que se comparte es el auto). El código sigue `shared_risk`.
> - **Modelo sin aceptación.** La llave es el email verificado por OAuth, así que invitar por email ya habilita el acceso. Se descartó el paso de "aceptar invitación" + el deep link. Se invita con **email + nombre** (no teléfono). El invitado se desacopla con **"Quitar vehículo"** (auto-revocación).
> - **El conductor adicional NO recibe los documentos del titular** (corrige el §4.6 viejo): los documentos son locales por dispositivo (4.1). El invitado carga los suyos. Sí ve la cobertura del vehículo y el PAS del titular.
> - **Siniestro (4.2): prelación de PAS de 3 niveles** — tu PAS → PAS del titular del vehículo compartido (mayor `sum_asegurada`) → **PAS por default de MANGO** (`MANGO_DEFAULT_PAS_EMAIL`). Antes el fallback cortaba en el tier 2.
> - Endpoint nuevo: `DELETE /shared-risks/mias/{riskId}` (auto-revocación del invitado). `invitar` acepta y devuelve `name`.
> - **Limpieza de drift de Fase 8:** el badge de recordatorios en la Home (§3) se marca descartado, consistente con el feature 4.5 (Recordatorios) ya descartado.
>
> **Qué cambió respecto a v1.5:**
> - Stack tecnológico confirmado (Flutter, Firebase Auth, workflow-assistant como backend mock).
> - Arquitectura de autenticación: OAuth real en el dispositivo (Google + Apple via Firebase).
> - Modelo de PAS: un único PAS por cliente ("asesor dedicado"), no por póliza.
> - Feature 4.2 (Siniestro): flujo rediseñado. Slider de confirmación, dos estados de pantalla, lock de 48hs. Dispatch de WhatsApp no automático.
> - Feature 4.3 (Necesito Ayuda): contactos de emergencia se almacenan en backend. `tracking_url` se devuelve al cliente para compartir manualmente.
> - Feature 4.6: `shared_risk` en código (en v2.1 el nombre de UI pasó a "Vehículo Compartido", ver nota de arriba). Un usuario puede ser titular y conductor adicional simultáneamente.
> - Home: cards ordenadas por `sum_asegurada` descendente. Primera card expandida.
> - Gamificación (4.7): postergada a fase futura de desarrollo. **(Reemplazado en v3.0: ver arriba — gamificación descartada, 4.7 pasa a "Compartir MANGO".)**
> - API: prefijo `/api/mobile/v1/` en workflow-assistant.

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
   - [4.6 Vehículo Compartido](#46-vehículo-compartido)
   - [4.7 Compartir MANGO](#47-compartir-mango-crecimiento-orgánico)
5. [API Mobile — Contratos](#5-api-mobile--contratos)
6. [Decisiones Descartadas](#6-decisiones-descartadas)
7. [Features a Futuro](#7-features-a-futuro)

---

## 1. Visión General

Mango App es la aplicación móvil del broker de seguros MANGO. Su propósito es la fidelización, retención y autogestión eficiente del cliente, sin reemplazar la atención humana del Productor Asesor de Seguros (PAS) en momentos críticos.

**Filosofía de producto:** tecnología donde la tecnología gana, humano donde el humano gana.

**Principio de contacto humano:** la app no debe estructurar ni mediatizar la relación con el PAS. Alentamos el contacto directo — llamada o WhatsApp — sin formularios intermedios para consultas o pedidos.

**Modelo de asesor dedicado:** cada cliente tiene un único PAS que conoce y gestiona la totalidad de su cartera. El PAS no está asignado a una póliza sino al cliente. Esto refuerza la relación personal y el conocimiento histórico del asesor sobre su cliente.

---

## 2. Arquitectura Tecnológica

### Stack mobile

| Componente | Tecnología |
|---|---|
| Framework | Flutter (última versión estable) |
| Estado | Riverpod + flutter_riverpod |
| Navegación | go_router |
| HTTP client | Dio (con interceptor de Sanctum token) |
| Storage local | drift (SQLite) + filesystem para PDFs/imágenes |
| Autenticación | Firebase Auth — Google Sign-In + Apple Sign-In |
| Push notifications | firebase_messaging (FCM proxea APNs para iOS) |
| Geolocalización | geolocator |
| Notificaciones locales | flutter_local_notifications |
| Permisos | permission_handler |
| Deep links / tel: / wa.me: | url_launcher |

### Estructura de carpetas

```
lib/
├── core/              # theme, constants, config, utils, router
├── features/
│   ├── auth/
│   ├── home/
│   ├── documents/
│   ├── claim/         # "Tuve un Siniestro"
│   ├── emergency/     # "Necesito Ayuda"
│   ├── weather/       # 4.4 — Alertas Meteorológicas
│   ├── reminders/
│   ├── shared_risk/   # "Vehículo Compartido" en UI
│   └── gamification/  # postergado — estructura reservada
├── shared/            # widgets reutilizables, models comunes
└── main.dart
```

### Stack backend (workflow-assistant)

| Componente | Tecnología |
|---|---|
| Framework | Laravel 13 |
| Auth web (panel admin) | Laravel Breeze (sesiones) |
| Auth API mobile | Laravel Sanctum 4.0 (tokens) |
| Verificación OAuth | kreait/laravel-firebase (Firebase Admin SDK) |
| Prefijo de rutas mobile | `/api/mobile/v1/` |
| Push fan-out | Firebase Cloud Messaging — topic `acp-ar` |
| WhatsApp dispatch | WhatsApp Business Cloud API |
| Scheduler | Laravel Scheduler (`everyFiveMinutes()` para feature 4.4) |

### Autenticación — flujo completo

```
Flutter app
│
├── signInWithGoogle() / signInWithApple()  [Firebase Auth SDK]
│        │
│        └── Firebase ID Token
│                 │
│                 ▼
│        POST /api/mobile/v1/auth/session
│                 │
│        workflow-assistant
│        ├── Verifica token con Firebase Admin SDK
│        ├── firstOrCreate User por firebase_uid
│        └── Devuelve Sanctum token + datos del usuario
│                 │
│                 ▼
│        Sanctum token guardado en SharedPreferences
│        Dio interceptor lo agrega en cada request
```

**El User de la app viene 100% de Firebase** (displayName, email, photoURL). workflow-assistant almacena solo `firebase_uid` para identificar al usuario.

**Separación de responsabilidades de Firebase:** Firebase resuelve dos cosas distintas — (a) identidad/login (Google/Apple) y (b) notificaciones push (FCM). **Todas las interacciones 1-a-1 con datos del negocio (pólizas, siniestro, emergencia, etc.) viajan por la API REST**, no por Firebase. Firebase entrega un ID Token que prueba la identidad; el backend lo verifica una sola vez y emite su propio Sanctum token. De ahí en más, toda la data fluye por la API.

### Identidad — OAuth ↔ cliente MANGO

> **Cambio de modelo (2026-05-31): se descartó el DNI.** La identidad es **únicamente el email verificado por OAuth**. No hay pantalla de DNI, ni `/auth/link`, ni concepto de "vinculado/no vinculado". Lo anterior (claim por DNI + OTP por WhatsApp) queda descartado — ver Decisiones Descartadas.

El único dato verificado de toda la cadena es el **email de OAuth**: un tercero (Google/Apple) certifica que el usuario controla esa casilla. Tanto `customers.email` como `customers.dni` los **auto-declara el cliente en el checkout**, sin intervención del PAS — el DNI no agregaba ninguna verificación.

Flujo:

1. El usuario se loguea con Google/Apple → Firebase entrega identidad + email verificado.
2. `POST /auth/session` verifica el ID Token, hace upsert de `MobileAccount` y devuelve el Sanctum token. **Toda cuenta autenticada entra a la app.**
3. El tomador propio se resuelve por email: `customers.email == email_oauth` (la columna es `unique` → 0 o 1 `Customer`). El login OAuth confirma retroactivamente el email declarado en el checkout.
4. La Home arma su contenido por email: pólizas propias (del `Customer` con ese email, si existe) + riesgos compartidos a ese email. Cualquiera de los dos puede estar vacío.
5. Una cuenta sin `Customer` (invitado / sin pólizas) **entra igual** y ve solo los riesgos compartidos a su email + estado vacío de pólizas propias.

**Residuales aceptados:** comprar con un email y loguear con otro → esas pólizas no aparecen (soporte manual, fuera de la app). Email compartido en familia → no se aborda (el email es personal). Idea futura: OAuth también en el checkout para verificar ese email, con cuidado de no meter fricción.

`mobile_accounts.customer_id` quedó **vestigial** (columna viva, sin uso); se limpia en una migración futura.

### Ciclo de vida del token y sesión

- **Firebase mantiene la sesión OAuth.** El SDK de Firebase guarda el refresh token y renueva el ID Token (que expira a la hora) de forma transparente. El usuario sigue "logueado" en Firebase hasta que cierra sesión o revoca el acceso.
- **El Sanctum token es la credencial de la API.** Se guarda en almacenamiento seguro (Keychain/Keystore vía `flutter_secure_storage`), no en SharedPreferences. Se le configura expiración en Sanctum (TTL, ej. 60 días).
- **Refresh-on-401:** un interceptor de Dio captura el `401`, pide a Firebase un ID Token fresco (`getIdToken(forceRefresh: true)`), re-llama a `/auth/session` para obtener un Sanctum token nuevo y reintenta el request original una vez. Si la re-autenticación falla (Firebase revocado o sesión cerrada en otro lado), la app cierra sesión y muestra el login.
- **Logout:** `POST /auth/logout` borra el token actual del lado del servidor (`currentAccessToken()->delete()`); luego la app hace signOut de Firebase y limpia el token local.

### Apple Sign-In — persistencia de nombre y email

Apple devuelve `name` y `email` **solo en la primera autorización**; en logins posteriores vienen null. Por eso:

- La app captura nombre + email en la **primera** respuesta de Sign in with Apple y los envía a `/auth/session`. El backend los persiste en el `firstOrCreate`. **Nunca** se sobrescriben con null en logins posteriores.
- Si el usuario elige "Ocultar mi correo", Apple entrega un email de relay (`@privaterelay.appleid.com`) que **no coincidirá** con el email registrado del tomador. Como la identidad es el email verificado, sin email real no se puede identificar al tomador → el relay se **rechaza** (app + backend en `/auth/session`); se le pide usar Google o re-autorizar Apple sin ocultar el correo.

### Separación de concerns — datos locales vs. backend

| Dato | Dónde vive |
|------|-----------|
| Pólizas, PAS | Backend (workflow-assistant) |
| Documentos (PDFs/imágenes) | Filesystem local del dispositivo |
| Contactos de emergencia | Backend (workflow-assistant) |
| Recordatorios (fechas) | drift local |
| Cache de alertas CAP procesadas | shared_preferences local |
| Siniestro lock (48hs) | shared_preferences local |
| Sanctum token de sesión | **flutter_secure_storage** (Keychain/Keystore) — es una credencial |

### Refresco de datos y revocación (sync)

Los cambios en el backend (revocación de cuenta compartida, póliza nueva, datos actualizados) son **eventos esporádicos**, no periódicos. No se usa polling por temporizador. Modelo de 3 capas:

| Capa | Herramienta | Para qué |
|------|-------------|----------|
| **Base** | Pull `GET /polizas` al volver a foreground + pull-to-refresh | Fuente de verdad. Cubre revocación, póliza nueva, datos actualizados al próximo open. Sin conexión persistente. |
| **Aceleración** | FCM data push ("refrescá") cuando cambia algo material | Que una app abierta o recién backgrounded se actualice antes del próximo open. Best-effort. |
| **Tiempo real** | Reverb (WebSockets) | Reservado para features live con app abierta: tracking del 4.3 y chat futuro. **No** para sync de datos. |

**Por qué FCM y no Reverb para revocación:** Reverb solo funciona con la app abierta (el SO mata los WebSockets en background). El escenario real de una revocación es la app cerrada → Reverb no entregaría nada, FCM sí. Consistente con la división ya adoptada: FCM/APNs despiertan apps cerradas, Reverb es para lo live mientras el usuario mira la pantalla.

**Implementación inicial:** solo la capa base (pull on foreground). Si en producción la revocación necesita ser más rápida, se suma la capa FCM sin tocar el cliente más que el handler.

---

## 3. Pantalla Principal (Home)

**Objetivo:** que al abrir la app el cliente vea su panorama completo de coberturas en un solo vistazo.

**Especificación visual:** remitirse al bundle de Claude Design. Este documento define comportamiento y lógica de negocio, no layout.

**Modelo de visualización:** stack de cards colapsables, una por póliza. Sin carousel, sin scroll horizontal. Primera card expandida por defecto, resto colapsadas.

**Orden de las cards:** por `sum_asegurada` descendente — el bien más valioso aparece primero.

**Información por card:** según especificación de Claude Design.

**Bloque del PAS:** aparece una sola vez en la pantalla (no dentro de cada card), ya que el PAS es único por cliente. Incluye nombre, matrícula, botón de llamada (`tel:`) y botón de WhatsApp (`wa.me/`).

**Cards de riesgo compartido:** si el usuario es conductor adicional en el vehículo de otro cliente, esas cards aparecen en una sección separada identificada visualmente como "Compartidos conmigo". El PAS que se muestra en un riesgo compartido es el PAS del titular del vehículo.

**Badge de recordatorios:** ~~cada card muestra un indicador si tiene recordatorios vencidos o próximos a vencer~~ — **descartado** junto con el feature 4.5 (ver ROADMAP → Fase 8). No se implementa.

**Bottom navigation — 5 tabs:**
- Inicio
- Documentos
- Siniestro
- Alertas (feature 4.4)
- Perfil

---

## 4. Features

### 4.1 Documentación Digital

Sin cambios respecto a v1.5. Storage 100% local, sin sincronización con backend.

**Slots disponibles:**
- Póliza
- Tarjeta de circulación (Art. 68, Ley 24449)
- Autorización (cédula verde / azul)
- Licencia de conducir

**Modelo:** cada slot acepta PDF o imagen. El cliente lo carga, reemplaza o elimina. Sin verificación de versiones, sin auditoría. El cliente es el único responsable de mantener su documentación al día.

**Principio:** simplicidad sobre control. La app no valida, no sincroniza, no audita.

---

### 4.2 Tuve un Siniestro

**Objetivo:** darle al cliente un canal inmediato para avisar a su PAS ante un siniestro y orientarlo sobre qué hacer en los primeros minutos.

**Naturaleza:** feature global — no está en el contexto de una póliza específica. El botón es siempre accesible desde el bottom nav.

**Nota sobre el formulario de documentación:** la carga de fotos, datos del tercero y descripción del hecho es una fase de desarrollo posterior (ver sección 7 — Features a Futuro). No está en el scope de esta versión.

#### Resolución del PAS a notificar

El aviso va siempre al PAS del usuario (`users.pas_id`) — es global, no depende del vehículo. Se mantiene incluso si el usuario está manejando un auto compartido cuyo titular tiene otro PAS: "llamá a tu PAS" sigue siendo cierto, el objetivo es contención inmediata, y eventualmente el titular interviene ("queda todo en familia"). Que un cliente tenga un riesgo compartido cuyo titular use otro PAS del mismo broker es un edge case aceptado.

**Resolución del PAS — prelación de 3 niveles** (criterio: que la persona hable con alguien conocido cuanto antes; mejor un PAS que un 0800):

1. **Tu PAS** — el asesor dedicado del titular. Alguien que ya te conoce.
2. **PAS del titular del vehículo compartido** — si sos solo conductor adicional (`users.pas_id` null). Con varios compartidos de distintos titulares, se usa el del **vehículo de mayor valor** (`sum_asegurada` más alto) — determinístico y consistente con el orden de la Home. No te conoce, pero conoce el auto.
3. **PAS por default de MANGO** (`MANGO_DEFAULT_PAS_EMAIL`) — último recurso. Un PAS de MANGO asesora en el momento crítico y luego canaliza al PAS que corresponda.

Recién si no hay ninguno de los tres (ni default configurado) el endpoint devuelve `NO_PAS_ASSIGNED`.

#### Estado A — Pantalla inicial (sin acción ejecutada)

El cliente llega a esta pantalla. No ocurre nada en el backend hasta que el cliente lo decida.

**Contenido:**
- Las instrucciones de los primeros minutos (listado numerado):
  1. Si hay alguna persona herida, llamá al 911
  2. Dentro de lo posible, no muevas los vehículos
  3. Sacá fotos de los daños, la escena, frenadas y marcas en el pavimento
  4. Pedile DNI, autorización para circular y datos del seguro al tercero
  5. No firmes nada en el lugar. Tenés 72hs para hacer la denuncia con tu Productor

**CTAs disponibles:**
- **"Llamar al 911"** — `tel:911` — visible solo si se considera pertinente por diseño
- **"Llamar a [nombre del PAS]"** — `tel:` al teléfono del PAS del usuario. CTA explícita, no automática.
- **Slider de confirmación:** *"Deslizá para que le avisemos a [nombre del PAS]"*

**Comportamiento del slider:**
- Requiere gesto físico intencional — previene activaciones accidentales
- Al completar el gesto:
  1. `POST /api/mobile/v1/siniestro` → el backend dispatcha WhatsApp al PAS
  2. Se guarda `siniestro_reported_at` en `shared_preferences`
  3. La pantalla transiciona a Estado B

#### Estado B — Post-aviso

Se muestra cuando `siniestro_reported_at` existe y tiene menos de 48 horas.

**Contenido:**
- Header: *"Tranquilo, ya le avisamos a [nombre del PAS]"*
- Las instrucciones permanecen visibles (el cliente puede necesitar releerlas)
- CTA de llamada al PAS sigue disponible
- El slider no aparece — no es posible enviar un segundo aviso durante el lock

**Lock de 48 horas:**
- Vive en `shared_preferences` del dispositivo
- Al expirar, la pantalla vuelve a Estado A limpio automáticamente
- Justificación: las probabilidades de un segundo siniestro en el mismo período son muy bajas. El período cubre el día del evento y la gestión inicial con el PAS.

**Nota:** la llamada `tel:` nunca es automática. Siempre es una CTA explícita que el cliente activa. La función de llamada automática al entrar a la pantalla fue descartada en v1.5 y no se retoma.

---

### 4.3 Necesito Ayuda

**Objetivo:** permitirle al cliente avisar a sus contactos de confianza ante una emergencia personal y compartir su ubicación.

**Naturaleza:** personal. No tiene relación con la póliza ni con el siniestro patrimonial. Puede activarse por cualquier tipo de emergencia.

**Contactos de emergencia:**
- Hasta 3 contactos: nombre + número de WhatsApp
- Se almacenan en el backend (workflow-assistant) — necesario para que el backend pueda dispatchar los WhatsApp
- Son del usuario, no del vehículo
- Cada usuario de la app configura los suyos (incluidos conductores adicionales en cuentas compartidas)

**Endpoints de gestión de contactos:**
```
GET    /api/mobile/v1/contactos-emergencia
POST   /api/mobile/v1/contactos-emergencia
PUT    /api/mobile/v1/contactos-emergencia/{id}
DELETE /api/mobile/v1/contactos-emergencia/{id}
```

#### Estado 1 — Estoy bien

- `POST /api/mobile/v1/emergencia/notificar` con `{ "estado": 1, "lat": ..., "lon": ... }`
- Backend dispatcha WhatsApp a todos los contactos con ubicación estática (link Google Maps)
- Mensaje: *"[Nombre] nos pidió avisarte que está en una situación de emergencia pero está bien. Su ubicación: [link]."*
- No activa tracking en tiempo real

#### Estado 2 — Necesito que vengas

- `POST /api/mobile/v1/emergencia/notificar` con `{ "estado": 2, "lat": ..., "lon": ... }`
- Backend dispatcha WhatsApp a todos los contactos con link de tracking en tiempo real
- Backend devuelve `{ "token": "...", "tracking_url": "https://mango.broker/track/{token}", "expires_at": "..." }`
- **La app muestra el `tracking_url`** para que el cliente pueda compartirlo manualmente con cualquier persona adicional (más allá de los contactos agendados), via Share nativo del dispositivo
- Mensaje a contactos: *"[Nombre] nos pidió avisarte que está en una situación de emergencia y necesita que vayas. Seguí su ubicación en tiempo real: [tracking_url]."*

#### Estado 3 — Llamar a emergencias

- Ejecuta `tel:911`
- Por defecto, también activa Estado 2 (avisa a contactos con tracking)
- Checkbox de discreción antes de ejecutar: *"No avisar a mis contactos"*

#### Estado 4 — Dejar de compartir ubicación

- Visible solo cuando el tracking está activo
- `DELETE /api/mobile/v1/emergencia/tracking/{token}` → token invalidado inmediatamente
- Quienes abran el link ven: *"Esta ubicación ya no está disponible."*

**Especificaciones del tracking:**

| Parámetro | Valor |
|-----------|-------|
| URL | `mango.broker/track/{token}` |
| Frecuencia de actualización | Cada 2 minutos |
| Duración máxima | 4 horas (expiración automática) |
| Fin anticipado | Estado 4 — invalidación manual |

#### Permisos de ubicación y tracking en background

El tracking del Estado 2 actualiza la posición cada 2 min durante hasta 4 horas, incluso con la app en background o la pantalla apagada. Esto requiere ubicación en background (no solo "while in use"). Enfoque estándar de la industria (igual que la "ubicación en tiempo real" de WhatsApp / Google Maps):

- Se solicita "while in use" al configurar el feature, y se escala a permiso "always"/background al activar el Estado 2.
- **Android:** foreground service con notificación persistente mientras se comparte ("MANGO está compartiendo tu ubicación").
- **iOS:** background location modes declarados en el target. Justificación obligatoria en la ficha de App Store.
- Al finalizar (Estado 4 o expiración de 4h) se libera el permiso/servicio.

Distinto del feature 4.4, que solo necesita "while in use" porque consulta el GPS una sola vez al recibir un push. En 4.3 el GPS **sí** sale del dispositivo (es inherente al tracking); en 4.4 **no**. No "corregir" 4.3 para que no envíe ubicación — son contextos de privacidad distintos.

#### Dedup / rate-limit de avisos

`/emergencia/notificar` dispara WhatsApp reales a los contactos y, en Estado 3, llamada al 911. Sin protección, un retry de red puede doble-enviar. El backend aplica dedup/rate-limit por usuario sobre este endpoint (ventana corta) para evitar avisos duplicados a los contactos.

---

### 4.4 Alertas Meteorológicas

Sin cambios respecto a v1.5 (arquitectura CAP ya definida y aprobada).

**Fuente de datos:**
```
https://ssl.smn.gob.ar/feeds/avisocorto_GeoRSS.xml
```

**Principio de privacidad:** el GPS del cliente nunca sale del dispositivo. El point-in-polygon se ejecuta en el celular.

#### Separación de concerns

| Componente | Responsabilidad |
|---|---|
| workflow-assistant | Poll del feed cada 5 min. Detectar ACPs nuevos. Fan-out al topic `acp-ar` vía FCM. No conoce ubicaciones de clientes. |
| App móvil | Suscripción al topic. Push silencioso recibido. Point-in-polygon contra GPS actual. Notificación local si corresponde. |

#### Flujo de la app

```
Push silencioso recibido:
├── ¿id ya procesado? → descartar
├── ¿expires_at en el pasado? → descartar
├── Pedir GPS actual
│   └── Permisos denegados → descartar silenciosamente
├── point_in_polygon(gps_actual, polygon)  [ray casting]
├── ¿Dentro? → Notificación local visible
└── Guardar id en cache (TTL = expires_at)
```

#### Payload del push (data-only)

```json
{
  "type": "acp",
  "id": "urn:oid:...",
  "msg_type": "Alert|Update|Cancel",
  "event": "TORMENTAS FUERTES · CAÍDA DE GRANIZO — AVISO NARANJA",
  "severity": "Minor|Moderate|Severe|Extreme",
  "urgency": "Immediate",
  "expires_at": "2026-02-03T18:43:00-03:00",
  "area_desc": "BUENOS AIRES: JOSÉ C. PAZ — PILAR",
  "polygon": [[-34.64,-59.17], ...],
  "instruction": "Tormenta con granizo aproximándose. Movete a cubierto."
}
```

#### Atribución obligatoria (CC BY 4.0)

```
Datos meteorológicos: Servicio Meteorológico Nacional de Argentina.
Disponible bajo licencia Creative Commons BY 4.0.
```

Debe aparecer en el módulo de alertas y en la sección "Acerca de".

#### Limitación conocida — entrega de push silencioso en iOS

El feature usa **push silencioso (data-only)**: el backend no muestra nada, solo despierta el código de la app para que ella lea el GPS, haga el point-in-polygon y decida si muestra la notificación local. iOS racionaliza agresivamente este tipo de push (ejecutar código en background consume batería), por lo que puede entregarlos con retraso o no entregarlos si la app está cerrada — justo el escenario del feature.

**Causa raíz:** la decisión "¿estás dentro del polígono?" se toma en el dispositivo por privacidad (el GPS nunca sale del celular). Si la tomara el backend, podría usar push visible (100% confiable) — pero eso exigiría conocer la ubicación del cliente, violando el principio de privacidad.

**Diferencia con las notificaciones normales:** una notificación común (WhatsApp, etc.) viaja con el contenido ya escrito por el servidor; el SO la muestra sin correr código de la app — 100% confiable. El push silencioso, en cambio, corre lógica en el dispositivo, y por eso iOS lo limita.

**Mitigación futura si la entrega en iOS resulta insuficiente:** suscripción por provincia (topic `acp-ar-{provincia}`) + push **visible** region-wide para severidades altas, refinado on-device al abrir la app. Pierde precisión "exactamente en el polígono" pero gana confiabilidad. Decisión de producto a validar con datos reales de entrega.

**Tests obligatorios:** point-in-polygon con polígonos reales del SMN, parser CAP, deduplicación de IDs expirados.

---

### 4.5 Recordatorios

> ❌ **DESCARTADO (2026-05-31) — feature completo fuera de scope.** Decisión de
> producto tomada en el planning de la Fase 8: un recordatorio por fecha es
> **redundante con la app nativa de Recordatorios/Calendario del teléfono**, que
> ya lo resuelve mejor (widgets, sync, integración con el SO). MANGO aporta valor
> donde es dueño del dato (pólizas, PAS, clima), no replicando una utilidad
> genérica del SO. Aplica tanto a los configurables (Fase 1) como a los
> automáticos vía API de aseguradoras (Fase 2). El resto de esta sección queda
> como registro histórico de lo que se evaluó. Ver `ROADMAP.md` → Fase 8.

**Naturaleza:** valor agregado para el cliente. MANGO no se acuerda solo del seguro — también del auto y del conductor.

**Fase 1 — Configurables (implementar ahora):** el cliente ingresa las fechas, la app avisa.

| Recordatorio | Categoría | Config por el cliente |
|---|---|---|
| Vencimiento de licencia de conducir | Cliente | Fecha + anticipación |
| Vencimiento de VTV / RTO | Vehículo (por póliza) | Fecha + anticipación |

**Fase 2 — Automáticos (depende de APIs de aseguradoras, fuera del scope actual):**

| Recordatorio | Categoría |
|---|---|
| Vencimiento de vigencia de póliza | Vehículo |
| Vencimiento de cuota | Vehículo |
| Aviso de rechazos de pago | Vehículo |

**Configuración por recordatorio:**
- Toggle on/off
- Fecha de vencimiento (ingresada por el cliente)
- Anticipación: 30 días / 15 días / 7 días / el día

**Implementación:**
- Almacenamiento: drift local
- Notificaciones: `flutter_local_notifications` programadas localmente
- Badge en la card de póliza correspondiente (calculado localmente)

**Principio:** cero datos inventados, cero estimaciones. Si el cliente no cargó la fecha, no hay recordatorio.

**Consideraciones de implementación:**

- **Alarmas inexactas.** Un recordatorio no necesita dispararse al segundo exacto, así que se usan alarmas inexactas de `flutter_local_notifications`. Esto evita el permiso `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` de Android 13+ (que Google Play restringe a apps donde el timing exacto es core).
- **Límite de iOS (64 notificaciones pendientes).** iOS conserva solo las 64 más próximas y descarta el resto en silencio. En Fase 1 (licencia + VTV) estamos muy por debajo. Al sumar recordatorios automáticos (Fase 2), si se acerca el límite: programar solo las N más próximas y reprogramar a medida que disparan.
- **Timezone Argentina.** Las fechas son date-only. "El día" dispara a una hora local fija (ej. 09:00) usando `zonedSchedule` con el paquete `timezone` anclado a `America/Argentina/Buenos_Aires`, para que no dependa del timezone del dispositivo.

---

### 4.6 Vehículo Compartido

**Nombre en UI:** "Vehículo Compartido" (la cuenta es individual; lo que se comparte es el auto).
**Nombre en código/modelos/endpoints:** `shared_risk` / `riesgo_compartido`

**Descripción:** posibilidad de que otro usuario acceda al vehículo de un titular dentro de la app — para usar las funcionalidades de la app sobre ese vehículo.

**Modelo de usuario:**
Un usuario puede simultáneamente:
- Ser **titular** de sus propias pólizas
- Ser **conductor adicional** en vehículos de otros usuarios

Ambas vistas coexisten en la Home del usuario, en secciones separadas: **"Tus pólizas"** (donde sos titular) y **"Compartidos conmigo"** (vehículos que otros compartieron con vos).

**Permisos del conductor adicional:**
- Ver los **datos de la póliza** del vehículo compartido (cobertura, suma) y el **PAS del titular**.
- Usar "Tuve un Siniestro" (resuelve al PAS según la prelación de 4.2).
- Recibir alertas meteorológicas (feature 4.4).
- Configurar sus propios contactos de emergencia (no usa los del titular).

> **No comparte documentos.** El conductor adicional **NO** recibe los documentos que el titular cargó en su dispositivo — los documentos son **locales por dispositivo** (feature 4.1). Si quiere tener la documentación del auto a mano, **la carga en su propio dispositivo** (el atajo de Documentación ya le sugiere la patente del vehículo compartido). La UI lo aclara explícitamente al momento de invitar.

**PAS en riesgo compartido:** el conductor adicional ve el PAS del titular del vehículo, no su propio PAS.

**Flujo de invitación (modelo sin aceptación):**
La llave de acceso es el **email verificado por OAuth** (mismo modelo que el linking de identidad): si la persona puede loguearse con ese email, *es* esa persona. Por eso **no hay un paso de "aceptar"** ni deep link.
1. El titular, desde la card de su vehículo, toca "Compartir vehículo" e ingresa **nombre + email** del invitado.
2. `POST /api/mobile/v1/shared-risks/invitar` registra la invitación (idempotente por email).
3. Opcional: el titular comparte un mensaje de texto por el Share nativo avisándole a la persona que se baje la app y entre con ese email.
4. Cuando el invitado entra a la app con ese email, el vehículo **aparece solo** en su Home (sección "Compartidos conmigo"), sin acción extra.

**Desacople por el invitado ("Quitar vehículo"):** el conductor adicional puede sacarse a sí mismo un vehículo compartido (`DELETE /shared-risks/mias/{riskId}`). Solo afecta su propia vista; el titular puede volver a compartirlo.

**Revocación por el titular:** puede eliminar el acceso en cualquier momento (`DELETE /shared-risks/{polizaId}/{conductorId}`). El vehículo desaparece de la Home del conductor adicional al siguiente sync.

> **Descartado (ver Fase 9 del ROADMAP):** invitar por teléfono, el paso de aceptación con token, y los deep links. El teléfono no sirve como llave (la identidad es por email OAuth); la aceptación es redundante porque el email ya autentica.

**Límite:** 2 conductores adicionales por vehículo.

---

### 4.7 Compartir MANGO (crecimiento orgánico)

**Estado:** Implementable. Reemplaza la antigua "Gamificación y Referidos".

**Naturaleza:** crecimiento de boca en boca, sin programa de afiliación.

**Principio:** si el producto es bueno, se comparte solo. La app no fabrica el
momento de recomendación (no dispara mensajes post-siniestro, post-alerta ni
post-nada) — solo está lista y sin fricción cuando el cliente, por su cuenta,
quiere correr la voz. El momento real de recomendación es offline (un asado, un
chat de WhatsApp); el trabajo de la app es no estorbar cuando llega.

#### Qué NO se hace (descartado)
- Gamificación: puntos, niveles, rankings, badges, minijuegos.
- Recompensas de cualquier tipo (material o simbólica) por referir.
- Tracking de quién comparte, con quién, o cuántas veces.
- Campo de edición del mensaje dentro de la app.
- Mensajes automáticos disparados por un evento (siniestro, alerta, etc.).
- Hook con culpa ("ayudanos o no podemos sostener esto").

> Pagar al cliente por referir, además de volver transaccional la relación,
> probablemente roce normativa de la SSN sobre comisiones a no-matriculados.
> **A verificar con la matrícula del PAS antes de cualquier futura excepción.**
> El "sin recompensas" es, con alta probabilidad, también el camino limpio.

#### Qué SÍ se hace
**Una card al pie del feed del Home** (después de las cards de póliza y de
"Compartidos conmigo"). No es banner fijo arriba, no es popup, no interrumpe.
Se llega scrolleando.

- **Ubicación:** último ítem del feed de Home. Decisión deliberada: es más fácil
  subirla que bajarla. Si la medición agregada muestra descubrimiento nulo, se
  promueve a banner superior (riesgo asumido por producto). Arrancar abajo.
- **Acción:** abre el **share sheet nativo** del SO (`share_plus`, ya en el
  proyecto desde Fase 7). El usuario elige el canal (WhatsApp, Telegram, mail…).
- **Mensaje:** texto por defecto **fijo** (sin campo de edición en la app). Nota:
  el usuario igual puede retocarlo dentro de WhatsApp antes de enviar (suele
  anteponer un "che, esta es la app que te comenté") — comportamiento esperado y
  aceptado, no se intenta impedir.
- **Link:** URL pública de la app con **UTM genérico** (`?utm_source=app_share`).
  Permite ver en **agregado** cuántas instalaciones vienen del share. No
  identifica al que compartió ni al destinatario: es medición de canal, no
  vigilancia.

#### Copys canónicos (defaults)

**Card (al usuario — por qué tocar):**
> **Pasá el dato**
> MANGO es nuevo y crece de boca en boca. Si te está cuidando bien, contale a
> quien quieras.

CTA: **Compartir MANGO**

**Mensaje compartido (al amigo — sobre su experiencia, no sobre MANGO):**
> *"Tengo el seguro del auto en MANGO. Coticé en minutos y, cuando lo necesito,
> hablo con un productor de verdad, no con un 0800. Me avisa si se viene el
> granizo y tengo los papeles del auto siempre a mano. Te paso la app por si te
> sirve: [link]"*

Rationale: primera persona, dolor del que recibe, sin precio, sin nombrar
competidores (contraste de modelo, permitido por el brandbook), y apoyado en los
tres features de tranquilidad diaria (meteo, papeles, productor real) que son lo
que de verdad se cuenta solo.

#### Reality check (registrado a propósito)
Este feature es **multiplicador** del boca en boca, no su motor. En una categoría
de baja frecuencia, los botones de compartir convierten poco aun con buen
producto. Las primeras mil pólizas salen de la cartera del PAS, del contenido del
brandbook y del boca en boca offline. Si no llegamos rápido, revisar producto y
canales — **no** reintroducir gamificación.

#### Medición
- Solo métrica agregada vía UTM (instalaciones con `utm_source=app_share`).
- Sin eventos por usuario asociados al share.

---

## 5. API Mobile — Contratos

Todas las rutas usan el prefijo `/api/mobile/v1/`. El prefijo completo incluye el `/api/` que Laravel agrega automáticamente.

### Autenticación

| Método | Ruta | Auth | Descripción |
|--------|------|------|-------------|
| `POST` | `/auth/session` | — | Intercambia Firebase ID Token por Sanctum token |

### Pólizas

| Método | Ruta | Auth | Descripción |
|--------|------|------|-------------|
| `GET` | `/polizas` | Sanctum | Devuelve PAS del usuario + pólizas propias + riesgos compartidos |
| `GET` | `/polizas/{id}` | Sanctum | Detalle de una póliza |

### Siniestro

| Método | Ruta | Auth | Descripción |
|--------|------|------|-------------|
| `POST` | `/siniestro` | Sanctum | Dispatcha WhatsApp al PAS del usuario |

### Emergencia

| Método | Ruta | Auth | Descripción |
|--------|------|------|-------------|
| `GET` | `/contactos-emergencia` | Sanctum | Lista contactos del usuario |
| `POST` | `/contactos-emergencia` | Sanctum | Crea contacto |
| `PUT` | `/contactos-emergencia/{id}` | Sanctum | Actualiza contacto |
| `DELETE` | `/contactos-emergencia/{id}` | Sanctum | Elimina contacto |
| `POST` | `/emergencia/notificar` | Sanctum | Estado 1 o 2 — dispatcha WhatsApp a contactos |
| `DELETE` | `/emergencia/tracking/{token}` | Sanctum | Estado 4 — invalida token de tracking |

### Vehículo Compartido (`shared_risk`)

| Método | Ruta | Auth | Descripción |
|--------|------|------|-------------|
| `GET` | `/shared-risks/{polizaId}` | Sanctum | Conductores con acceso a una póliza (lado titular) |
| `POST` | `/shared-risks/invitar` | Sanctum | Invita por `shared_with_email` + `name`. Idempotente por email |
| `DELETE` | `/shared-risks/{polizaId}/{conductorId}` | Sanctum | El **titular** revoca el acceso de un conductor |
| `DELETE` | `/shared-risks/mias/{riskId}` | Sanctum | El **invitado** se desacopla a sí mismo ("Quitar vehículo") |

### Compartir MANGO (4.7)

**No usa backend.** El feature es 100% client-side: una card en el Home que abre el share sheet nativo con un mensaje fijo y un link público con UTM genérico (`?utm_source=app_share`). No hay endpoint `/referidos/link` ni ningún otro — se retiró junto con el modelo de referidos con tracking (ver §4.7). La medición es agregada vía el UTM, fuera de la API mobile.

### Contratos de respuesta principales

**`POST /auth/session`**
```json
// Request
{ "firebase_token": "eyJ..." }

// Response 200
{
  "sanctum_token": "1|abc123...",
  "user": {
    "name": "Tomás Iglesias",
    "email": "tomas@gmail.com",
    "avatar_url": "https://..."
  }
}
```

**`GET /polizas`**

> **Fuente de verdad (v3.1).** Visred solo **cotiza** y **emite**; no expone un endpoint de
> cartera para re-consultar el contrato. Por eso `sum_asegurada`, `cuota` y `coverage_detail` se
> **congelan al emitir** desde la alternativa cotizada (única fuente). `vigencia` y `cuota_due` se
> **eliminaron**: ni el cliente ni Visred los proveen → regla "cero datos inventados". El orden de
> la Home es por `sum_asegurada` desc (no por vencimiento).

```json
{
  "pas": {
    "id": "lucia",
    "name": "Lucía Fernández",
    "matricula": "88.241",
    "phone": "+5491156782341",
    "avatar_url": null
  },
  "polizas_propias": [
    {
      "id": "p1",
      "label": "Toyota Corolla 2021",
      "patente": "AE 428 LM",
      "company": "La Caja Seguros",
      "coverage": "Todo riesgo C",
      "coverage_detail": "Daños totales + parciales + robo",
      "sum_asegurada": 14200000,
      "cuota": 78450,
      "estado": "vigente"
    }
  ],
  "riesgos_compartidos": [
    {
      "id": "p_ext",
      "label": "Honda Civic 2022",
      "patente": "AG 112 PK",
      "titular": "Carolina Méndez",
      "pas": {
        "name": "Jorge Rivas",
        "phone": "+5491187654321"
      }
    }
  ]
}
```

**`POST /emergencia/notificar`**
```json
// Request
{ "estado": 2, "lat": -34.6037, "lon": -58.3816 }

// Response 200 (solo en estado 2)
{
  "token": "a1b2c3d4-uuid",
  "tracking_url": "https://mango.broker/track/a1b2c3d4-uuid",
  "expires_at": "2026-05-26T22:38:00-03:00"
}
```

### Notas de diseño de la API

- **VTV no es dato de la póliza.** Es un atributo del vehículo que gestiona el cliente localmente (ver 4.5). El backend no sabe nada de la VTV de los riesgos. No aparece en el payload de `/polizas`.
- **Idempotencia en endpoints con efectos externos.** `/emergencia/notificar` (y en menor medida `/siniestro`) disparan WhatsApp/llamadas reales. `/emergencia/notificar` lleva dedup/rate-limit del lado del backend para evitar doble-envío por retry de red. `/siniestro` se apoya principalmente en el lock de 48hs del cliente, con un rate-limit liviano de respaldo en el backend.
- **Vehículo ↔ póliza es 1:N temporal.** Un vehículo tiene una póliza **vigente** a la vez, pero puede tener además una **renovación ya emitida y aún no vigente** (disponible unos días antes para que el cliente y el PAS la revisen). El modelo de datos debe permitir que un vehículo tenga varias pólizas con un campo de estado (`vigente`, `emitida`, `vencida`) — **no asumir 1:1**. En la fase mock se siembra una póliza por vehículo; la multiplicidad real depende de APIs de aseguradoras (ver sección 7). `GET /polizas` devuelve la vigente como principal; la renovación emitida se expone para revisión cuando exista la API.

### Formato de error estándar

Todos los endpoints devuelven errores con una estructura consistente, alineada con las convenciones de Laravel y consumible de forma uniforme por Flutter:

```json
{
  "message": "No tenés acceso a esa póliza.",
  "code": "POLIZA_FORBIDDEN",
  "errors": {}
}
```

- `message`: texto en **lenguaje de marca** (vos/te, sin jerga técnica) — apto para mostrar directo al usuario.
- `code`: identificador legible por máquina, para que Flutter ramifique lógica sin parsear strings.
- `errors`: errores de validación por campo (estilo Laravel), opcional.
- El **HTTP status** transporta la categoría (400/401/403/404/422/429/500). El interceptor de Dio mapea status → manejo (ej. 401 → refresh-on-401; 429 → "esperá un momento").

---

## 6. Decisiones Descartadas

Conserva todas las entradas de v1.5, más las siguientes agregadas en v2.0:

| Feature | Motivo del descarte |
|---------|-------------------|
| Llamada automática al PAS al entrar en pantalla de Siniestro | Deprecado en v1.5. Confirmado descartado en v2.0. El contacto es siempre una CTA explícita. |
| Dispatch automático de WhatsApp al abrir pantalla de Siniestro | Spamea al PAS si el cliente abre la pantalla por error o para leer instrucciones. Reemplazado por slider de confirmación intencional. |
| Contactos de emergencia almacenados solo localmente | El backend necesita conocer los contactos para dispatchar los WhatsApp en el momento del evento. Viven en el backend. |
| Botón "Tuve un Siniestro" contextual a una póliza específica | Agrega fricción innecesaria. El PAS es único por cliente. El botón es global. |
| Gamificación y referidos con recompensas/tracking (puntos, niveles, rankings, badges, minijuegos, vouchers, tracking de quién invitó a quién) | (2026-06-01, v3.0) Descartado **definitivamente**, no postergado. Vuelve transaccional una relación que debe ser de confianza y pagar al cliente por referir probablemente roce normativa SSN sobre comisiones a no-matriculados. Reemplazado por "Compartir MANGO" (§4.7): share sheet nativo, sin recompensas, sin tracking individual. La spec histórica de gamificación queda en v1.5 §4.7 como registro. |
| Centro de Ayuda con avatares IA | Contradice la propuesta de valor: el PAS es el canal de consulta. |
| Cotizador de nuevos riesgos en MVP | Requiere rediseño conceptual. Fase posterior. |
| QR físico de emergencia en el auto | Riesgo de seguridad (entradera). |
| Pantalla de emergencia desde bloqueo | SO ya tiene SOS nativo. |
| Historial de gestiones con el PAS | Doble trabajo sin beneficio proporcional. |
| Push de renovación | Las renovaciones son automáticas. |
| Módulo de alertas del SMN vía `/alerts` | Endpoints caídos. No disponibles. |
| Repositorio genérico de documentos del auto | MANGO no agrega valor vs. Google Drive para documentos que no alimentan otros features. |
| Recordatorio de service del auto | Vehículos 2010+ tienen aviso nativo en tablero. |
| Confirmación de cliente post-alerta meteorológica | El valor era para el PAS, no para el cliente. |
| Recordatorio de ubicación de estacionamiento post-tormenta | Nadie se olvida dónde dejó el auto. |
| Modo "Estoy manejando" / "Viaje Largo" | Sin caso de uso que justifique la complejidad. |
| Modo "Le presto mi auto" | Sin caso de uso suficientemente claro. |
| Pantalla de pedidos estructurados al PAS | Contradice filosofía de contacto humano directo. |
| Vinculación de identidad por DNI (claim por DNI + OTP por WhatsApp) | (2026-05-31) El email de OAuth es el único dato verificado; `customers.email`/`dni` los auto-declara el cliente en checkout. El DNI no agregaba verificación. Identidad = solo email OAuth, match por email contra `customers` (unique). Sin pantalla de DNI ni `/auth/link`; toda cuenta autenticada entra. |
| Testimonios post-siniestro como social proof | Posible revisión a futuro. |
| Recordatorio de vencimiento de cuota de patente | Trámite con calendario público y notificaciones nativas jurisdiccionales. |
| Notificaciones Preventivas como módulo separado de Recordatorios | Unificado en feature 4.5. |

---

## 7. Features a Futuro

| Feature | Descripción | Motivo de postergación |
|---------|-------------|------------------------|
| Formulario nativo de siniestro | Carga de fotos, datos del tercero y descripción del hecho — pantalla integrada en la app. | Fase 2 del feature 4.2. Se implementa una vez validado el flujo básico. Reemplaza al Google Form de Fase 1. |
| Carga centralizada de pólizas desde panel de administración | El admin de MANGO carga la póliza o llega automáticamente vía API de aseguradora. | Costoso. La autogestión del cliente cubre el caso sin cuello de botella. Se revisa con volumen. |
| Sincronización de documentación con backend | Verificación de versiones, descarga bajo demanda, detección de pólizas vencidas desde el servidor. | Complejidad alta para el valor que aporta en esta fase. |
| Recordatorios automáticos vía API de aseguradoras | Vencimiento de póliza, cuotas, rechazos de pago — disparados desde datos del backend. | Depende de la disponibilidad de APIs por parte de cada aseguradora. |
| Mapa con ubicación en tiempo real post-Estado 2 | Pantalla con mapa live y lista de personas avisadas, post-activación del Estado 2 de Necesito Ayuda. | No analizado. Requiere definición de UX. |
| Revisión de renovación ya emitida | Mostrar la póliza de renovación (emitida, aún no vigente) unos días antes para que el cliente y el PAS la revisen, junto a la póliza vigente del mismo vehículo. | Depende de APIs de aseguradoras que entreguen la póliza emitida. El modelo de datos ya lo contempla (vehículo 1:N póliza con estado); la UI y el fetch se implementan cuando exista la API. |

---

*Documento vivo — se actualiza a medida que avanza la definición del producto.*
*v2.0 consolidó la sesión de diseño técnico de Mayo 2026; v2.1 reconcilió la Fase 9; v3.0 (2026-06-01) descartó la gamificación y definió "Compartir MANGO" (§4.7).*
