# MANGO App — Roadmap de deudas (post-MVP)

> **Qué es este documento.** El MVP funcional (Fases 0–9 del [`../ROADMAP.md`](../ROADMAP.md))
> está cerrado en código y, en su mayoría, verificado en device. La Fase 10
> (des-mockeo) quedó a medias. Durante la construcción se fueron anotando
> **deudas** al pie de cada fase: pendientes no bloqueantes, decisiones diferidas,
> housekeeping y trabajo de diseño. Este roadmap las **junta en un solo lugar**,
> las agrupa por frente de trabajo, marca su bloqueo y prioridad, y propone un
> orden de ataque.
>
> **No reemplaza** al [`../ROADMAP.md`](../ROADMAP.md) (que sigue trackeando ejecución por fase)
> ni al [`mango-app-specs-v3.md`](mango-app-specs-v3.md) (contrato de comportamiento, hoy en v3.0).
> Es un documento **previo a las specs de desarrollo** del próximo ciclo: cada
> bloque de acá debería convertirse en una spec antes de implementarse.
>
> **Fecha de corte:** 2026-06-01. Cierre del MVP: Fases 0–7, 9 ✅ · Fase 8 ❌ descartada · Fase 10 🚧.

**Leyenda de prioridad:** 🔴 Crítica (bloquea valor real del producto) · 🟠 Alta (cierra el MVP de verdad) · 🟡 Media (calidad / housekeeping) · ⚪ Baja (postergable).

**Leyenda de bloqueo:** ✅ Se puede hacer ya · ⏸️ Bloqueado por dependencia externa · 🎨 Necesita decisión de diseño/producto antes de codear.

---

## Resumen de frentes

| # | Frente | Prioridad | Bloqueo | Origen (fases) |
|---|--------|-----------|---------|----------------|
| A | Activación de canales reales (WhatsApp dispatch) | 🔴 | ⏸️ API WhatsApp Business | 2, 6, 7, 10 |
| B | Des-mockeo / fuente de datos real | 🔴 | ⏸️ API pas-web/aseguradoras | 2, 3, 10 |
| C | ~~Verificación E2E pendiente en device~~ ✅ **CERRADA (2026-06-01)** | — | — | 4, 5, 6, 9 |
| D | Fase de diseño (pulido visual) + arquitectura de entrega de alertas | 🟠 | 🎨 | 4, 5, 6 |
| E | Housekeeping de backend | 🟡 | ✅ (parte ⏸️) | 1, 2, 10 |
| F | Limpieza de UI/UX y cross-feature | 🟡 | ✅ (parte 🎨) | 6, 7, 8, nav |
| G | Herramientas de dev / operación / deploy | 🟡 | ✅ | 4, 6, 7, nav |
| H | Features postergadas (Gamificación, Referidos) | ⚪ | 🎨 | nav, 10, spec 4.7 |

---

## Frente A — Activación de canales reales (WhatsApp dispatch) 🔴 ⏸️

**Es la deuda funcional más grande del MVP.** Hoy el aviso al PAS y a los contactos
de emergencia **no se envía**: el backend resuelve el destinatario y devuelve sus
datos, pero no despacha ningún mensaje. La app cubre el hueco con CTAs `tel:`/`wa.me`
manuales, pero el "te avisamos por vos" prometido no ocurre todavía.

**Tres puntos de dispatch pendientes** (todos con TODO comentado en código):

- [ ] `POST /siniestro` — avisar al PAS resuelto (Fase 6).
- [ ] `POST /emergencia/notificar` Estado 1 — avisar a los contactos de emergencia (ubicación estática).
- [ ] `POST /emergencia/notificar` Estado 2 — avisar a los contactos con el `tracking_url`.

**Dependencia:** la **WhatsApp Business API** no está integrada en el monorepo.
Detalle completo (destinatarios, contenido de cada mensaje, plan de implementación)
ya documentado en [`../../workflow-assistant/docs/deuda-whatsapp-dispatch.md`](../../workflow-assistant/docs/deuda-whatsapp-dispatch.md).

**Restricción de diseño técnico (de Fase 10):** cuando se integre, el dispatch va
**detrás de un servicio inyectable + Job async**, no como `if (mock)` en el
controller. Existe skill interno de WhatsApp Cloud API + Laravel para apoyar la integración.

---

## Frente B — Des-mockeo / fuente de datos real 🔴 ⏸️

Continuación de la **Fase 10**. La identidad ya tiene su seam; falta el catálogo.

### Hecho (Fase 10)
- ✅ Seam único de resolución de Customer (`MobileAccount::resolveCustomer()`), mock laxo detrás de `config('mango.mock_customer_matching')`. Flip a real = `MANGO_MOCK_CUSTOMER_MATCHING=false`, cero código.
- ✅ PAS default configurable (`config('mango.default_pas_email')`).

### Pendiente
- [ ] **Fuente de datos real de catálogo** (PAS, Customer, Risk, Póliza salen hoy del seeder). Reemplazar por la API de pas-web / aseguradoras. El seam de identidad ya aísla ese lado; **falta definir el seam del lado catálogo** (pólizas/riesgos) — se define cuando exista el contrato de la API real.
- [ ] Confirmar que `config/mango.php` siga siendo el punto central del des-mockeo a medida que se sumen seams.

**Dependencia:** contrato de la API real de pas-web / aseguradoras (todavía no existe).

---

## Frente C — Verificación E2E pendiente en device ✅ CERRADA (2026-06-01)

Trabajo de QA que no requería ninguna API externa. **Cerrado: el usuario confirmó
el funcionamiento en device.** El MVP queda verificado end-to-end en todas sus fases.

- [x] **Fase 9 — Vehículo Compartido (los dos lados):** titular invita / comparte / revoca; invitado ve el vehículo / lo quita.
- [x] **Fase 5 — Documentación: pasada visual completa en device** (cards, visor PDF/imagen, reemplazar/eliminar, 2+ vehículos).
- [x] **Fase 6 — Siniestro: detalles confirmados en device** (swipe/hero). El detalle de **pulido visual** se mantiene como ítem de diseño en el Frente D.4.
- [x] **Fase 4 — Alertas:** E2E ya verificado desde el cierre de la fase (Carlos Paz dispara / Villa María descarta). Su deuda restante es de **diseño** (Frente D.2).

> **Nota:** lo que queda de estas fases es exclusivamente **pulido visual / decisión de diseño** (Frente D), no verificación funcional.

---

## Frente D — Fase de diseño + decisión de arquitectura de entrega de alertas 🟠 🎨

Pulido visual diferido en varias fases, más **una decisión de arquitectura que
destraba el diseño de Alertas**. Conviene una fase de diseño dedicada con Claude
(Design), respetando que **el diseño se recalcula a partir de los datos reales**, no
al revés (constraints 5 y 6 de CLAUDE.md: prohibido inventar campos).

### D.1 — Decisión de arquitectura de entrega de avisos (destraba todo lo demás de Alertas)
- [ ] **Push silencioso + background location (actual) vs. topic por celda geográfica + push visible.**
  - Actual: point-in-polygon exacto on-device, pero fricción de permiso `ACCESS_BACKGROUND_LOCATION` (viaje a Ajustes en Android 11+) y riesgo de revisión en Play Store.
  - Alternativa (spec §4.4 "mitigación futura"): push **visible** confiable sin background location, a costo de precisión (celda gruesa) y un ablandamiento de privacidad (el device revela su celda, no el GPS).
  - **Sin resolver.** Afecta directamente si la pantalla de detalle dibuja un polígono on-device.

### D.2 — Rediseño de Alertas (Fase 4) — bloqueado por D.1
- [ ] La card/pantalla actual es funcionalmente correcta pero **no matchea** el handoff (`mango-screens.jsx` → `ScreenAlerta`). El diseño es **detalle de UN aviso** (hero + countdown + mapa del polígono); lo implementado es un **historial de cards**.
- [ ] El handoff **asume datos que el SMN NO entrega** (`windowMinutes`/countdown, título corto). **Consigna:** entregarle a Claude Design **exactamente** los campos reales (`id, msg_type, event, severity, expires_at, area_desc, polygon, instruction`) y pedir que recalcule el estilo. Decidir además: historial vs detalle (o ambos).
- [ ] `event` viene EN MAYÚSCULAS y largo (dato real) — normalizar a sentence-case es decisión de esta fase.

### D.3 — Pulido de Documentación (Fase 5)
- [ ] Etiqueta `RECOMENDADA` (`_StatusTag`) usa `paperFaint` — bajo contraste; subir a `paperDim` o repensar (¿pill?).
- [ ] Affordance del slot vacío (`+` mango) vs. cargado (chevron) — ¿comunica "tocá para cargar"?
- [ ] Jerarquía tipográfica dentro de la card (Playfair 19 + mono + estado) — revisar densidad contra el handoff.
- [ ] Bloque "¿Qué tenés que llevar para circular?" — hoy es un toggle artesanal; es el contenido de valor, evaluar algo más prominente.
- [ ] Estado vacío de "Vehículos" — hoy una línea de texto; merece empty-state con CTA.
- [ ] Pedir al usuario la lista de "detalles menores" que señaló y no enumeró.

### D.4 — Pulido de Siniestro (Fase 6)
- [ ] Hero del Estado B usa el primer nombre del PAS en itálicas mango — revisar contraste contra `paper`.
- [ ] Fill de fondo del swipe `mango.withValues(alpha:0.18)` — ¿quema o queda muy sutil con el swipe arriba?
- [ ] Threshold 0.85 del swipe — ajustar si se siente duro (sin bajarlo mucho: gesto accidental).

---

## Frente E — Housekeeping de backend 🟡

- [ ] **Uniformar códigos de error de Fase 1** (`invalid_firebase_token`, `apple_relay_email`, snake_case) → SCREAMING_SNAKE_CASE, como el resto del contrato. La app ya los consume → **coordinar el cambio con Flutter** (cambio en dos lados). ✅ se puede hacer.
- [ ] **Refactor "Customer → Lead"** (~50 referencias en el chat de cotización). Su propia mini-fase, anotado desde Fase 2. ✅ se puede hacer.
- [ ] **`accepted_at` vestigial** en `shared_risks` (modelo sin aceptación, Fase 9) y **`customer_id` vestigial** en `mobile_accounts` (identidad = email, Fase 1). Decidir si se limpian del schema o se dejan documentados como muertos. ✅ se puede hacer.
- [ ] **Observabilidad del queue/scheduler (Fase 4):** confirmar que el cron de Laravel y el scheduler de `smn:poll-acp` estén corriendo en el entorno de deploy (hoy probado solo en local). Atado al deploy real (Frente G). ⏸️ parcial.

---

## Frente F — Limpieza de UI/UX y cross-feature 🟡

- [ ] **Fila "Avisá a tus contactos" en `ClaimScreen`** (deuda de Fase 6, **desbloqueada** por Fase 7): sumar un CTA en Siniestro (entre banda 911 y swipe) que abra `/ayuda`. Cambio chico, quedó afuera para no exponer un CTA a un placeholder. ✅
- [ ] **Campanita muerta en el header de Home** (`home_screen.dart`, `CircleIcon badge:true` hardcodeado, `onTap` vacío): placeholder de los recordatorios descartados (Fase 8). **Quitarla o reutilizarla** para el historial de Alertas. ✅
- [ ] **`msgType: Cancel` en Alertas** hoy se notifica igual que un `Alert` (Fase 4). UX futura podría diferenciarlo ("aviso cancelado"). 🎨
- [ ] **911 en Necesito Ayuda dispara Estado 1, no Estado 2** (Fase 7) — implementado según kickoff; el spec §4.3 sugería Estado 2 (tracking). Revisar si se quiere tracking en el 911. 🎨
- [ ] **FCM "refrescá pólizas" diferido** (Fase 9) — el refresh on-foreground/pull alcanza para MVP; sumar el push de invalidación es aceleración futura. ⚪

---

## Frente G — Herramientas de dev / operación / deploy 🟡 ✅

- [ ] **Atajos de reset en `kDebugMode`** (no en release):
  - Reset del lock de 48hs de Siniestro (hoy hay que borrar datos de la app para volver a Estado A).
  - Reset del tracking activo de Necesito Ayuda (mismo problema).
- [ ] **Commitear el rediseño de navegación** (Perfil fuera del bottom nav, 2026-05-30) — el código está pero figura "sin commitear aún" en el ROADMAP.
- [x] **Decidir destino de la config de red ngrok**: resuelto. `EnvConfig.apiBaseUrl` default ahora apunta a `https://mangobroker.com.ar` (backend real). ngrok y LAN quedan como overrides de dev vía `--dart-define=MANGO_API_BASE_URL=...`. Se mantiene el header `ngrok-skip-browser-warning` porque es inofensivo para backends no-ngrok.
- [ ] **Setup de deploy real** del backend (workflow-assistant): habilita cerrar la observabilidad del scheduler (Frente E) y es prerequisito para probar dispatch real (Frente A).
- [ ] **`MobilePasSeeder` / colisión de identidad en dev** (Fase 2/3): `firstOrCreate` por email deja el placeholder `pas@pasmobile.com`; además `users.id=1` (admin con el email del dev) bloquea crear un PAS dedicado. Documentar un comando de dev que limpie + reseede en un paso.

---

## Frente H — Features postergadas ⚪ 🎨

- [ ] **Gamificación** — en pausa hasta tener el/los juegos. Idea tentativa (no cerrada): card al final del feed de Inicio, sin ocupar slot de barra. Descartado: mover Alertas a Inicio para liberar slot. Necesita decisión de producto.
- [ ] **Referidos (spec 4.7)** — `ReferidosController` es stub (`{code, url, stub:true}`); la UI de Perfil ya lo renderiza sin 404. Sale cuando se retome 4.7.

### Confirmado fuera de scope (no son deuda — registrados para que no vuelvan a proponerse)
- **Recordatorios (feature 4.5 completo)** — descartado (Fase 8): redundante con los recordatorios nativos del SO.
- Formulario nativo de documentación de siniestro (reemplazo del Google Form).
- Revisión de renovación ya emitida (depende de APIs; renovaciones son automáticas).
- Mapa con ubicación en tiempo real post-Estado 2 más allá del HTML del `/track` ya entregado.
- Confirmación de identidad por mail (idea futura de Fase 1; hoy la llave es el email OAuth y alcanza).

---

## Orden de ataque sugerido

0. ~~**Frente C** (verificación E2E)~~ — ✅ **cerrado 2026-06-01**. El MVP queda verde end-to-end.
1. **Frente F** ítems ✅ (fila "Avisá a tus contactos", campanita muerta) — cambios chicos que limpian la UI antes de la pasada de diseño.
2. **Frente D.1** (decisión de arquitectura de alertas) — es una **decisión**, no código; destraba toda la fase de diseño. Conviene tomarla temprano.
3. **Frente D.2–D.4** (fase de diseño dedicada) — una vez tomada D.1.
4. **Frente E** (housekeeping de backend ✅) — en paralelo, cuando haya hueco.
5. **Frente G** (deploy real) — prerequisito de A y de la observabilidad de E.
6. **Frente A** y **Frente B** — quedan a la espera de sus APIs externas (WhatsApp Business / pas-web). Tener las specs listas para enchufar apenas existan.
7. **Frente H** — cuando producto lo priorice.

> **Próximo paso:** cada frente (o cada bloque dentro de un frente) que se decida atacar
> debería convertirse en una **spec de desarrollo** antes de codear, siguiendo el patrón de
> [`mango-app-specs-v3.md`](mango-app-specs-v3.md), y trackearse de vuelta en [`../ROADMAP.md`](../ROADMAP.md).
