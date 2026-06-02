# Decisión de Producto: Estrategia de Crecimiento de MANGO

> ⛔ **SUPERSEDED (2026-06-01) por `mango-app-specs-v3.md` §4.7 ("Compartir MANGO").**
> Este doc fijó correctamente la dirección (sin gamificación, sin recompensas, sin
> tracking), pero la §4.7 final del spec **lo corrige en dos puntos** que valían la
> pena dejar registrados:
> - **Ubicación:** acá decía "botón en la pantalla de Perfil"; la §4.7 lo movió a
>   una **card al pie del feed de Home** (decisión deliberada: es más fácil subirla
>   que bajarla).
> - **Mensaje:** acá decía "completamente editable" dentro de la app; la §4.7 usa
>   un **mensaje por defecto fijo** (el usuario igual puede retocarlo dentro de
>   WhatsApp antes de enviar). Además la §4.7 suma un **link con UTM** para
>   medición agregada de canal (este doc decía "sin tracking" — el UTM no
>   identifica al que comparte, es medición de canal, no vigilancia).
>
> Para implementar, seguir la §4.7 del spec, no este doc. Queda como registro.

**Fecha:** 2026-06-01  
**Principio rector:** Honestidad radical.  
**Decisión:** No implementamos gamificación, no implementamos referidos con recompensas, no implementamos tracking de usuarios, no implementamos pedidos automáticos de ayuda.

---

## 1. Lo que NO hacemos

| Elemento | Por qué |
|----------|---------|
| Minijuegos, puntos, rankings | Son artificiales y no aportan valor real al cliente. |
| Vouchers, descuentos, premios | Vuelven transaccional una relación que debe ser de confianza. |
| Badges, niveles, logros | No incentivan nada genuino. |
| Tracking de quién invitó a quién | El cliente no es un canal de ventas. |
| Pantalla de "Programa de referidos" | No necesitamos institucionalizar el pedido. |
| Mensajes automáticos post-feature (alerta, documento, siniestro, etc.) | Parecen un cobro o un trueque. |
| Cualquier forma de recompensa material o simbólica | No le pagamos a nuestros clientes por recomendarnos. |

**Razón de fondo:** Si el producto es bueno, se comparte solo. Si no es bueno, ningún incentivo lo va a salvar.

---

## 2. Lo que SÍ hacemos (lo mínimo indispensable)

**Un botón de compartir en la pantalla de Perfil.**

- **Texto del botón:** "Compartir MANGO"
- **Acción:** Abre el share sheet nativo del sistema operativo.
- **Mensaje por defecto (editable por el usuario):**

> *"Uso MANGO para mis seguros. Me funciona. Si te interesa, buscá la app."*

- **Sin tracking:** No registramos quién compartió, ni con quién, ni cuántas veces.
- **Sin recompensas:** El usuario no recibe nada a cambio.
- **Sin copys forzados:** El mensaje es completamente editable.
- **Sin límites:** El usuario puede compartir todas las veces que quiera.

**Eso es todo.**

---

## 3. Por qué esta decisión es honesta

- **No engañamos:** No prometemos nada que no cumplimos.
- **No medimos al cliente:** No lo convertimos en un número.
- **No presionamos:** El pedido está en un lugar secundario, no salta automáticamente.
- **No pagamos por lealtad:** La lealtad se gana con producto, no con premios.
- **Confiamos:** Si el cliente quiere compartir, lo hará porque quiere, no porque le conviene.

---

## 4. Lo que esta decisión implica para MANGO

- **El crecimiento será orgánico y más lento.** Lo aceptamos.
- **Si no llegamos a las 1.000 pólizas rápido, el problema es el producto, no la estrategia de referidos.** Mejor saberlo.
- **La honestidad es nuestra ventaja competitiva.** En un mundo de apps que te spamean para que invites amigos, MANGO se destaca por no hacerlo.

---

## 5. Resolución final

**Se descarta toda la especificación de gamificación y referidos (Fase 4.7 del spec v2, y cualquier documento relacionado).**

**Se implementa únicamente un botón de compartir en el perfil, sin tracking, sin recompensas, con mensaje editable.**

Esta decisión es coherente con los valores de MANGO: transparencia, respeto por el cliente, y la convicción de que el producto debe ser tan bueno que se recomiende solo.

---

*Documento aprobado — 2026-06-01*