# Mango App — Features Candidatas v2
**Versión:** 0.1
**Estado:** Banco de ideas — ninguna comprometida
**Última actualización:** Junio 2026

---

## Propósito de este documento

Este documento **no es el spec de implementación**. Es el banco de ideas de la v2: features que tienen mérito conceptual pero que todavía no fueron validadas con clientes reales.

Existe separado de `mango-app-specs.md` por una razón concreta: evitar que una idea en debate conviva en el mismo archivo que algo que Claude Code tiene que construir. **La v1 manda lo que se construye. La v2 es la cantera.** Ninguna feature de este documento se implementa hasta que pasa el criterio de entrada de abajo.

---

## Criterio de entrada (el filtro que reemplaza a "porque se puede")

Una candidata graduates a v1 solo si cumple las tres:

1. **Valor para el cliente** — resuelve un dolor real, no es ingenio técnico disfrazado de feature. El test sigue siendo el mismo del spec: ¿el cliente lo consigue fácil en una herramienta genérica? Si sí, no entra.
2. **Solo MANGO puede hacerlo** — apalanca un activo que ningún competidor tiene (GPS local, documentación del auto, vencimientos, PAS humano real). Si cualquier aseguradora lo puede copiar mañana, no es prioridad.
3. **Prueba barata primero** — antes de escribir una línea de código, hay una forma de validar la hipótesis con esfuerzo mínimo (manual, Wizard-of-Oz, A/B sobre lo que ya existe). Si la única forma de saber si funciona es construirla entera, no está lista.

**Disciplina de muerte:** cada candidata declara por adelantado qué resultado la mata. Si la prueba barata da ese resultado, se archiva sin discusión. Esto es lo que diferencia "apostar barato a algo que no se puede saber hasta probarlo" de "enamorarse de una idea".

---

## Candidata C1 — Granizo → Siniestro proactivo

**Descripción:** la alerta meteorológica no termina en "poné el auto a cubierto". Tras el evento, si la zona del cliente fue alcanzada por la alerta, MANGO toma la iniciativa antes de que el cliente abra la app:

> *"Cayó una alerta fuerte de granizo en tu zona. ¿El auto está bien? Si tiene daño, tu productor ya está al tanto de que el temporal pasó por donde estás — escribile y arrancamos el siniestro ahora."*

La idea: convertir un dato meteorológico en el siniestro mejor gestionado del mercado, porque MANGO es el único que sabía que iba a pasar antes de que pasara.

**Hipótesis sobre el cliente:** después de un evento de granizo, el cliente está perdido sobre qué hacer y agradece que alguien le abra el canal de siniestro en vez de tener que descubrir el 0800. La proactividad se percibe como cuidado, no como invasión.

**Por qué solo MANGO puede hacerlo:** requiere GPS local + conocimiento del evento por zona + un humano (PAS) listo del otro lado. Ninguna aseguradora tradicional tiene los tres; un comité no lo aprobaría porque "invita a reclamar".

**⚠️ Tensión a resolver antes de avanzar — dato honesto:** la arquitectura actual (CAP/GeoRSS, point-in-polygon) sabe que **se emitió un aviso** sobre la zona, NO que **cayó granizo físicamente** sobre el cliente. Son cosas distintas. Disparar "tu auto puede tener daño" cuando el granizo no cayó genera ruido, falsas alarmas y, peor en seguros, una avalancha de contactos de siniestro innecesarios que saturan al PAS y erosionan confianza. **Esta candidata no avanza hasta resolver la confirmación post-evento** (opciones: reflectividad de radar del SMN, o lo más simple y barato — que el propio cliente reporte). Sin eso, es una promesa que el dato no respalda.

**Cómo se prueba barato:** cero código. Cuando un evento real de granizo pegue en una zona con clientes, el PAS manda el mensaje a mano por WhatsApp. Se mide: ¿respondieron? ¿el siniestro quedó mejor documentado y más rápido que uno reactivo? Wizard-of-Oz puro.

**Qué la mata:** tasa de falsos positivos alta (alerta sin daño real) que vuelva el mensaje en ruido; o que el cliente lo perciba como "me están empujando a reclamar"; o que el PAS no pueda absorber el pico de volumen.

---

## Candidata C2 — Share de reciprocidad contextual

**Descripción:** el pedido de compartir MANGO no es un botón pasivo en el perfil — eso ya es decisión de v1 y no se toca. Esta candidata es **solo el timing**: disparar el pedido en el pico de gratitud, justo cuando la alerta le salvó el auto.

> *"Te acabamos de avisar del granizo y moviste el auto a tiempo. Esto existe porque somos chicos y peleamos por crecer. Si te sirvió, pasá la app — nos ayudás a seguir."*

Cero voucher. Pura reciprocidad, en el momento exacto en que el valor se hizo tangible.

**Hipótesis sobre el cliente:** un pedido disparado en el pico emocional (el valor recién entregado) convierte muchísimo más que un botón pasivo escondido en el perfil.

**Por qué solo MANGO puede hacerlo:** el pico emocional lo genera un feature que solo MANGO tiene (la alerta que salvó el auto). Sin ese momento, el share es genérico como el de cualquiera.

**⚠️ Tensión a resolver antes de avanzar — choca con una decisión aprobada hoy:** el documento de referidos aprobado el 2026-06-01 descarta explícitamente "mensajes automáticos post-feature" porque "parecen un cobro o un trueque". Esta candidata es exactamente eso: un mensaje automático post-feature. La línea entre gratitud y transacción es finísima — "te salvé, ahora pagame con un referido" es justo lo que esa decisión quería evitar. **No es que esté mal; es que contradice algo que vos firmaste hace horas.** Hay que reabrirlo conscientemente, no por inercia. La diferencia con el voucher es real (esto apela a reciprocidad, no a premio), pero el riesgo de que se sienta como trueque sigue ahí y hay que medirlo.

**Cómo se prueba barato:** A/B sobre lo que ya existe. Botón en perfil (control, la decisión de v1) vs. mismo botón disparado contextualmente (variante). Se mide tasa de compartido y, más importante, quejas/desinstalaciones. No requiere infra nueva.

**Qué la mata:** que la tasa contextual no sea claramente superior a la pasiva; o cualquier señal de que se percibe como trueque (quejas, baja de rating, desinstalación post-mensaje).

---

## Candidata C3 — Tasa de respuesta pública del PAS

**Descripción:** publicar en vivo el tiempo real de respuesta del productor. Ninguna aseguradora lo muestra porque les daría vergüenza.

> *"Tiempo promedio de respuesta de tu productor: 14 minutos."*

Transparencia radical como arma de marketing: el cliente que duda entre MANGO y un 0800 elige ver el número.

**Hipótesis sobre el cliente:** mostrar el tiempo real de respuesta convierte al que desconfía y que, si no, defaultearía al 0800 de la compañía.

**Por qué solo MANGO puede hacerlo:** requiere un humano real medible del otro lado y la confianza de que el número es bueno. Una aseguradora con IVR no tiene número que mostrar que no sea humillante.

**⚠️ Tensión a resolver antes de avanzar — choca con el posicionamiento de v1:** el diagnóstico de v1 (aprobado hoy) define que MANGO promete **medios, no resultados** — "el PAS duerme", "tu productor tiene horarios humanos". Publicar un tiempo de respuesta empuja hacia prometer **resultados**, justo lo que ese documento dijo NO prometer. Además es una promesa que después te tienen agarrado: si el número es malo o inconsistente entre PAS, armaste a tu propia debilidad. Y depende de comportamiento del PAS que no controlás del todo. **Riesgo operativo y de posicionamiento alto.** También hay ambigüedad de definición: ¿qué cuenta como "respuesta"? ¿primer WhatsApp? ¿resolución? Es gameable y hay que clavarlo.

**Cómo se prueba barato:** medí el número internamente primero, durante meses, sin mostrárselo a nadie. Si el número real es vergonzoso, lo aprendiste en privado y no publicaste nada. Solo se muestra al cliente cuando el dato lo banca de forma consistente.

**Qué la mata:** que el tiempo real sea malo o muy disperso entre PAS; o que publicarlo cree una promesa que te terminen reclamando legal o reputacionalmente.

---

## Resumen de tensiones (lectura honesta)

| Candidata | Fuerza del moat | Riesgo principal | Choca con decisión aprobada hoy |
|-----------|-----------------|------------------|----------------------------------|
| C1 — Granizo proactivo | Alta | Dato: alerta ≠ granizo real | No (pero tiene gap de dato) |
| C2 — Share contextual | Media-alta | Percibirse como trueque | **Sí** — doc de referidos |
| C3 — Respuesta pública | Alta | Prometer resultados; promesa que te atrapa | **Sí** — posicionamiento v1 |

Las tres pasan el filtro de "ningún tradicional lo haría". Pero eso no las valida — lo dijimos: el rechazo del comité no es evidencia a favor. Lo que las hace candidatas serias es que las tres tienen una prueba barata posible y un criterio de muerte claro. Dos de las tres reabren decisiones de hoy: eso no las descalifica, pero hay que reabrirlas a conciencia.

---

*Documento vivo — banco de ideas v2. Nada acá se implementa hasta pasar el criterio de entrada.*
