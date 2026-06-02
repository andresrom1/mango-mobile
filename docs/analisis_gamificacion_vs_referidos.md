# Análisis: Gamificación vs. Referidos por Valor Agregado — MANGO

> ⛔ **SUPERSEDED (2026-06-01).** Análisis de exploración. La decisión final salió
> por el lado del valor agregado, sin gamificación ni recompensas: feature 4.7
> **"Compartir MANGO"** en `mango-app-specs-v3.md` §4.7. Registro histórico.

> Fecha: 2026-06-01
> Contexto: Estrategia de crecimiento para alcanzar las primeras 1.000 pólizas sin presupuesto publicitario tradicional.
> Fuentes: `estrategia_referidos_mango.md`, `ESTRATEGIA-GAMIFICACION.md`, `ROADMAP.md`

---

## 1. Naturaleza de cada documento

| Dimensión | Estrategia de Referidos (filosófica) | Estrategia de Gamificación (técnica) |
|-----------|--------------------------------------|--------------------------------------|
| **Nivel** | Estratégico / Narrativo | Táctico / De ingeniería |
| **Pregunta** | *¿Por qué* un usuario debería referir? | *Cómo* se construye el sistema de puntos |
| **Tono** | Psicológico, de marca, comunitario | Especificación de reglas, Redis, HMAC, vouchers |
| **Horizonte** | Largo plazo (comunidad, reciprocidad) | Sprint de 90 días (temporada, leaderboard) |

**Diagnóstico**: Los documentos hablan de la misma meta pero desde dos pisos distintos de un edificio que aún no tiene escaleras. El documento filosófico diseñó la *filosofía de producto*; el técnico diseñó la *infraestructura*. Falta la capa intermedia: las mecánicas que hagan tangible la comunidad.

---

## 2. Alineaciones fuertes (lo que funciona bien)

### a) Rechazo compartido a la transaccionalidad pura
El documento de referidos advierte: *"competir exclusivamente mediante incentivos económicos conduce a una dinámica difícil de sostener"*. La gamificación, aunque usa vouchers, los enmarca dentro de una *temporada* y un *ranking*, no como un simple "te pago por lead". Esto respeta el espíritu del documento filosófico.

### b) Meta comercial idéntica
Ambos apuntan a las **primeras 1.000 pólizas** sin depender de publicidad pagada. No hay dispersión de objetivos.

### c) Integración con el flujo de negocio real
La gamificación asigna el máximo de puntos (500) a la **emisión de póliza**, no al clic. Esto alinea la mecánica de juego con el objetivo real de la empresa, evitando que se llene de usuarios fantasmas. Es coherente con la idea del documento de referidos de que *"la emisión de pólizas y la generación de cotizaciones se convierten en acciones de alto valor dentro del juego"*.

### d) Arquitectura preparada para escala
La decisión técnica de usar Redis Sorted Sets, HMAC para anti-trampa y jobs asíncronos demuestra que se entiende que esta estrategia, si funciona, debe soportar tráfico real sin romper.

---

## 3. Fracturas y desconexiones críticas

Aquí es donde los documentos se contradicen o dejan huecos que, si no se resuelven, harán que la implementación se sienta incoherente.

### a) Comunidad vs. Competencia individual
El documento de referidos propone tres pilares: **Juego + Recompensas + Identidad comunitaria**. Sin embargo, la gamificación técnica solo implementa dos:

- **Juego**: Bucle de vidas, multiplier token, ranking nacional.
- **Recompensas**: Vouchers trimestrales.

**Falta**: Mecánicas explícitas de *identidad comunitaria*. El ranking es **individual y competitivo** (Sorted Set nacional). No hay rastros de:
- Equipos / squads
- Logros colectivos ("Tu provincia llegó a 100 pólizas")
- Roles identitarios dentro de la comunidad (ej. "Pionero", "Embajador")
- Feed social o reconocimiento público más allá del número en un leaderboard

**Riesgo**: El usuario termina compitiendo contra desconocidos por un voucher, no ayudando a *"fortalecer una plataforma que busca ofrecer una experiencia más cercana"*. La narrativa de comunidad queda como copy de marketing, no como mecánica de juego.

### b) El "Hook" propuesto no aparece en la gamificación
El documento de referidos sugiere un mensaje poderoso:

> *"Te gusta Mango? Necesitamos que tus amigos y familiares se aseguren con nosotros para poder seguir brindándote todos estos servicios."*

En la gamificación técnica, el mensaje se reduce a: compartí link → ganá vidas → subí en el ranking. Se pierde completamente la **dinámica de reciprocidad** ("necesitamos tu ayuda para seguir existiendo"). El usuario no está "ayudando a Mango a crecer"; está farmeando vidas para un puzzle.

**Recomendación**: El copy y la narrativa del hook deben permeabilizar la UI del juego. El multiplier token podría llamarse "Impulso Comunitario", no "Multiplier Token". La temporada podría llamarse "Temporada de Lanzamiento" con un copy que recuerde que cada póliza ayuda a consolidar la plataforma.

### c) El minijuego desconectado del dominio del seguro
La gamificación menciona un *"Puzzle de selección rápida"* como minijuego. El documento de referidos advierte explícitamente: *"reducir toda la estrategia a una mecánica competitiva también sería un error"*.

**El riesgo aquí es alto**: si el juego es un puzzle abstracto (tipo Candy Crush) que se "paga" con referidos, la experiencia se siente como una **cubierta lúdica sobre un esquema piramidal**, no como una integración orgánica. El documento filosófico pide que *"la adquisición de clientes se integre de forma natural dentro de una experiencia entretenida"*.

**Pregunta sin resolver**: ¿Cómo se relaciona el "puzzle de selección rápida" con el mundo de los seguros? ¿Es un quiz de conducción segura? ¿Un simulador de cotización veloz? Si no hay coherencia temática, el juego será percibido como pegamento artificial.

### d) Vouchers vs. Sentido de pertenencia
El documento de referidos dice:

> *"La reciprocidad es especialmente interesante porque no depende exclusivamente de premios. Una persona puede decidir colaborar [...] cuando considera que dicha empresa merece existir."*

La gamificación, por el contrario, **elimina toda fricción no monetaria**: los premios son vouchers de Mercado Libre o YPF. Es eficiente logísticamente, pero refuerza la lógica transaccional que el primer documento criticaba. No hay un "premio" simbólico o de estatus (ej. un badge exclusivo, un nombre en los créditos de la app, acceso anticipado a features).

---

## 4. Estado según el Roadmap: Postergado, y eso es una oportunidad

El `ROADMAP.md` marca la gamificación como **postergada** ("Fuera de scope — Gamificación y Referidos (spec 4.7) — postergado"). Esto es una señal de madurez: se priorizaron primero los features que son *dueños del dato* (pólizas, siniestros, alertas meteorológicas, vehículo compartido).

Sin embargo, el roadmap también revela una **tensión de UX** que afectará a la gamificación cuando llegue:
- La navegación actual ya está saturada (Inicio · Documentos · SOS · Siniestro · Alertas).
- La gamificación se propone como *"card al final del feed de Inicio, sin ocupar slot de barra"*. Esto es sensato, pero implica que el juego será **periférico**, no central. Si el juego es periférico, ¿cómo genera suficiente engagement para mover 1.000 pólizas?

---

## 5. Recomendación estratégica: Invertir la jerarquía

Si tuviera que elegir **uno solo** para las primeras 1.000 pólizas, la recomendación es ir por **referidos apelando al valor agregado de Mango**, con gamificación como **acelerador ligero**, no como estrategia central.

### ¿Por qué no la gamificación pura?

1. **Competirías contra Duolingo y TikTok por la atención del usuario. Vas a perder.**
2. **La navegación ya está saturada**. No hay espacio en el bottom nav para un juego central.
3. **El minijuego desconectado del dominio** genera fricción cognitiva: el usuario tiene que aprender a jugar algo que no tiene nada que ver con seguros para poder referir. Eso es costo, no valor.
4. **Costo técnico alto para MVP**: Redis, HMAC, anti-trampa, foreground services, temporadas, vouchers... es infraestructura compleja para un objetivo que podría lograrse con un mensaje bien escrito y un botón de compartir.

### ¿Por qué el valor agregado es la apuesta más sólida?

El documento `estrategia_referidos_mango.md` tiene una intuición correcta y profunda: **en seguros, nadie quiere ser vendedor, pero muchos quieren ser miembros de una comunidad que vale la pena preservar**.

Mango no es un juego. Es una plataforma que resuelve un dolor real:
- Alertas meteorológicas con GPS local (sin enviar tu ubicación al servidor)
- Documentos digitales del auto en el celular
- Vehículo compartido por email sin trámites
- Siniestro con PAS real asignado

Ese es el **valor agregado**. El referido no debería ser "invitá a alguien y ganá puntos"; debería ser **"esto te salvó el día, ¿no querés que tus amigos tengan lo mismo?"**.

La reciprocidad funciona especialmente bien para Mango porque:
- Es un proyecto en crecimiento, no una corporación impersonar. Puede pedir ayuda sin sonar ridículo.
- El usuario ya recibe atención personalizada (PAS asignado). Esa deuda social es real.
- El costo de cambio de aseguradora es bajo si la propuesta es "te sale lo mismo, pero te protegemos en serio".

---

## 6. Propuesta de híbrido pragmático

No descartar la gamificación, pero **invertir la jerarquía**:

| Rol | Estrategia | Implementación |
|-----|-----------|--------------|
| **Núcleo (70%)** | Referidos por valor agregado | Hook emocional + share nativo + tracking de conversión |
| **Acelerador (30%)** | Gamificación ligera | Badges visibles, progreso simple, reconocimiento social (no vouchers) |

### Cambios concretos respecto al spec actual

#### 1. Eliminá el minijuego
No construyas un "motor de juego" en Flutter. No necesitás vidas, multiplicadores ni temporadas. Eso es overhead para un MVP.

#### 2. El "ranking" se transforma en "Impacto"
En lugar de:
> "Juan está en el puesto 42 con 3.200 pts"

Mostrá:
> **"Tu red: 3 familiares protegidos · 1 cotización en camino · Ayudaste a Mango a crecer"**

Es progreso personal, no competencia contra desconocidos.

#### 3. Las recompensas son simbólicas, no monetarias
- Un badge "Pionero Mango" en el perfil, visible a otros usuarios.
- Un agradecimiento personal del PAS cuando un referido emite.
- Acceso anticipado a features beta.
- Posibilidad de proponer mejoras directamente al equipo.

Eso construye **identidad**; el voucher construye **expectativa de ingreso**.

#### 4. El share nativo lleva el hook de reciprocidad
Hoy el share de Vehículo Compartido dice:
> *"Te di acceso a mi auto en MANGO. Bajá la app y entrá con tu mail."*

El share de referido debería decir algo como:
> *"Uso Mango porque me avisó del granizo antes de que llegue, y tengo todos los documentos del auto en el celular. Si te interesa, te paso el link. Me ayuda a que sigan invirtiendo en esto."*

### ¿Qué sí mantener de la gamificación técnica?

- **Tracking de conversiones** (`tabla referrals`, eventos en `EventServiceProvider`). Necesitás saber quién refirió a quién y si cotizó/emitió.
- **Puntos internos** (opcional, invisibles al usuario). Podés usarlos para segmentar a tus "embajadores" y darles trato preferencial, sin mostrar un leaderboard público.
- **Redis para el ranking** solo si hay una mecánica social clara (ej. "Tu equipo de amigos vs. otros equipos"). Si no hay equipo, no hay necesidad de Sorted Set nacional.

---

## 7. Propuesta de "Programa de Embajadores" (reemplazo del spec 4.7)

Cuando se retome el feature, redefinir el scope así:

### Niveles no monetarios

| Nivel | Condición | Reconocimiento |
|-------|-----------|----------------|
| **Colaborador** | 1 referido que cotizó | Badge en perfil + agradecimiento del PAS |
| **Protector** | 1 referido que emitió | Badge dorado + prioridad en atención del PAS |
| **Pionero** | 3+ emisiones | Badge exclusivo + acceso beta a features nuevos + posibilidad de feedback directo al equipo |

### Momentos de activación (el CTA aparece en "felicidad")

1. **Después de una alerta meteorológica exitosa**: El usuario recibió una notificación de granizo y pudo mover el auto a tiempo. En ese momento de gratitud, aparece:
   > *"¿Le avisaste a alguien de tu familia?"*

2. **Después de completar la documentación digital**: El usuario cargó los 4 documentos del auto. En ese momento de orden, aparece:
   > *"Tu auto está completo. ¿Alguien más de tu familia necesita ordenar los suyos?"*

3. **Después de que un invitado acepta un Vehículo Compartido**: El flujo ya existe. Agregar un paso:
   > *"¿Sabías que tu familia también puede asegurarse con Mango y tener estos mismos beneficios?"*

---

## 8. Conclusión

Las dos estrategias no son opuestas, pero están desconectadas. El documento filosófico diseñó la *filosofía de producto*; el técnico diseñó la *infraestructura*. Lo que falta es la **capa intermedia**: las mecánicas de juego que hagan tangible la comunidad y la reciprocidad.

Si se implementa la gamificación tal como está especificada técnicamente sin revisar estos puntos, el resultado será un **sistema de puntos eficiente pero frío**: funcionará para captar leads, pero fracasará en construir la comunidad autónoma que el primer documento identificó como el verdadero activo competitivo de Mango.

**Construí el mecanismo de crecimiento a partir de la verdad de Mango** ("necesitamos que nos ayudes para seguir brindándote esto"), **no a partir de puntos y vouchers**.

---

*Documento generado a partir del análisis de los specs de MANGO — 2026-06-01*
