# Prompt inicial para Claude Code — MANGO App

> Pegale este prompt completo a Claude Code apenas arranque la sesión.
> Adjuntá también los dos archivos del proyecto: `mango-app-specs.md` (v1.5) y `smn_api_docs.md` (v2.0).
> El handoff de Claude Design ya viene con el bundle de componentes y design system — este prompt da el contexto de negocio y técnico.

---

## Contexto del proyecto

Estoy construyendo **MANGO**, un broker de seguros digital argentino. Quiero arrancar el desarrollo de la app móvil. Te paso tres documentos:

1. **Bundle de diseño** — viene del handoff de Claude Design, contiene componentes, tokens de diseño y estructura de pantallas.
2. **`mango-app-specs.md` v1.5** — especificación completa de la app: filosofía, arquitectura, features, decisiones descartadas con motivos.
3. **`smn_api_docs.md` v2.0** — documentación técnica de la API del Servicio Meteorológico Nacional que usaremos para el feature 4.4.

Antes de escribir una sola línea de código, leé los tres documentos completos. Especialmente `mango-app-specs.md`, que tiene la filosofía de producto y las restricciones de diseño que NO son negociables.

---

## Stack confirmado

- **Mobile:** Flutter (última versión estable)
- **Backend (NO se construye en esta fase):** Laravel + Inertia.js + Vue.js — solo mockeamos sus respuestas desde la app
- **Comunicación app ↔ backend:** API REST JSON
- **Push notifications:** FCM (Android) + APNs vía proxy de FCM (iOS) — gratis
- **Storage local:** SQLite (recomiendo `drift` o `sqflite`) + filesystem para PDFs/imágenes
- **Geolocalización:** `geolocator` package
- **Push package en Flutter:** `firebase_messaging`
- **GitHub repo:** arrancamos desde cero

---

## Scope de esta primera entrega

**Construir toda la app móvil — todas las pantallas del diseño.** Backend mockeado: en vez de hacer requests HTTP reales, devolver respuestas fake con `Future.delayed` para simular latencia. Cuando el backend exista, solo reemplazamos los mocks por llamadas reales.

Mockear:
- Autenticación (login/logout)
- Listado de pólizas del usuario en home
- Carga/lectura de documentos (puede ser todo local)
- Disparo de "Tuve un siniestro" (la llamada al PAS sí es real, los WhatsApps al backend son mock)
- Configuración de contactos de emergencia
- Recordatorios configurables
- Cuenta compartida (mock del flujo de invitación)
- Gamificación y referidos (mock de scores y links)

**Sí es real desde el día 1** (sin backend):
- Feature 4.4 (Alertas Meteorológicas) — consume directo el feed CAP público del SMN. **No necesita backend de MANGO para funcionar.** Esto está explicado en `smn_api_docs.md` sección "Hallazgo: feeds públicos CAP". Para el MVP de la app, podés pollearlo desde el mismo Flutter si querés validar la lógica end-to-end.

---

## Filosofía de producto — restricciones no negociables

Leé estas tres veces antes de empezar. Salen del spec pero las repito porque son críticas:

1. **Tecnología donde la tecnología gana, humano donde el humano gana.** La app NO debe intermediar la relación cliente ↔ PAS. Cuando hay siniestro, el cliente LLAMA al PAS directo (`tel:`). Nada de chats internos ni formularios previos.

2. **Cero datos inventados, cero estimaciones.** El cliente carga sus datos, la app le avisa. La app nunca infiere fechas, vencimientos, ubicaciones ni nada por su cuenta.

3. **Simplicidad sobre control.** El cliente es responsable de sus datos. La app no valida, no sincroniza, no audita. La sección "Decisiones Descartadas" del spec tiene la lista exacta de features que NO se implementan y por qué — respetala.

4. **Privacidad por diseño.** El GPS del cliente para el feature 4.4 NUNCA sale del dispositivo. El point-in-polygon de las alertas meteorológicas se hace en el celular, no en el backend.

---

## Brand kit (ya viene en el bundle de Claude Design, pero por las dudas)

- **Color principal:** Mango `#FF6B00`
- **Soporte:** Navy `#0F1B35`, Verde confirmación `#00C48C` (solo estados OK)
- **Neutros:** Blanco `#FFFFFF`, Gris claro `#F3F4F6`, Gris texto `#6B7280`
- **Tipografía:** Playfair Display (titulares de impacto), DM Sans (interfaz)
- **Tono de voz:** vos/te, oraciones cortas, sin jerga, sin formalismo corporativo

---

## Estructura sugerida del proyecto

Antes de generar código, proponeme una estructura de carpetas siguiendo buenas prácticas de Flutter (feature-first), y esperá mi OK. Algo del estilo:

```
lib/
├── core/              # config, constants, theme, utils
├── features/
│   ├── auth/
│   ├── home/
│   ├── documents/
│   ├── claim/         # "Tuve un siniestro"
│   ├── emergency/     # "Necesito ayuda"
│   ├── weather/       # feature 4.4 — alertas meteorológicas
│   ├── reminders/
│   ├── shared_account/
│   └── gamification/
├── shared/            # widgets reutilizables, models comunes
└── main.dart
```

---

## Cómo arrancar

1. Confirmá que leíste los tres documentos haciendo un resumen breve (2-3 oraciones) de cada uno.
2. Listá tus dudas sobre el scope antes de empezar. Si algo en el diseño parece contradecir el spec, **paralo y avisame** — no asumas.
3. Proponeme la estructura de carpetas.
4. Proponeme el orden de implementación de features.
5. Esperá mi OK antes de generar código.

---

## Reglas durante el desarrollo

- **No uses paquetes deprecated.** Verificá en pub.dev que las dependencias estén mantenidas.
- **Null-safety estricta.** Sin `late` salvo que sea absolutamente necesario.
- **Componentes del design system primero.** Si Claude Design generó un botón `MangoButton`, usalo en toda la app antes de crear variantes nuevas.
- **Manejo de errores explícito.** Nada de `try/catch` que se traguen errores en silencio. Errores se muestran al usuario en lenguaje del brand (no técnico).
- **Comentarios en español argentino donde tenga sentido explicar lógica de negocio.** Los nombres de variables/funciones en inglés (estándar).
- **Tests:** generá tests unitarios para la lógica de negocio crítica — point-in-polygon del feature 4.4, parseo de XML CAP del SMN, cálculo de próximos vencimientos en recordatorios.

---

## Cosas que NO tenés que hacer

- **No** propongas features que estén en "Decisiones Descartadas" del spec (página 5 del doc). Si te parece que algo falta, primero preguntá si no está en esa lista.
- **No** elijas servicios pagos por encima de FCM/APNs (tipo OneSignal, Braze). Ya está documentado en el spec por qué no.
- **No** uses WebSockets/Reverb para alertas — solo FCM/APNs. Reverb queda para otros features.
- **No** inventes endpoints del SMN — usá solo los documentados en `smn_api_docs.md`. Si necesitás un endpoint que no está, paralo y avisame.
- **No** ofrezcas guardar GPS del cliente en el backend. Eso es una violación de la filosofía de privacidad del feature 4.4.

---

## Primer entregable concreto

Después de que confirmemos estructura y orden, quiero arrancar por **el feature 4.4 end-to-end**:

1. Pantalla de configuración de alertas (toggle on/off, severidades a recibir)
2. Servicio de recepción de pushes via `firebase_messaging`
3. Parser del payload CAP que viene en el push
4. Implementación del algoritmo point-in-polygon (ray casting)
5. Lectura de GPS y decisión de mostrar/no mostrar notificación local
6. Cache local de IDs ya procesados (`shared_preferences` o `drift`)
7. Tests unitarios del point-in-polygon y del parser
8. Footer de atribución al SMN (CC BY 4.0)

Es el feature más diferenciador del producto y el que tiene la arquitectura más completa documentada. Si lo resolvemos primero, el resto cae por su peso.

---

## Última cosa

Si en algún momento sentís que el diseño del bundle de Claude Design contradice el spec, **el spec gana**. El diseño es la interfaz, el spec es el contrato de comportamiento.

Cuando termines de leer todo, escribime "Listo, leí todo. Tengo X dudas y propongo Y estructura" y arrancamos.
