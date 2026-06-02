# Estrategia de Gamificación y Referidos — MANGO

> ⛔ **SUPERSEDED (2026-06-01).** La gamificación (puntos, niveles, rankings,
> badges, minijuegos, vouchers) fue **descartada definitivamente**. La estrategia
> de crecimiento vigente es **"Compartir MANGO"** — ver `mango-app-specs-v3.md`
> §4.7. Este documento queda solo como registro histórico de lo que se evaluó.

## 1. Objetivo Comercial
Emitir 1.000 pólizas de auto mediante un motor de gamificación y referidos que actúe como acelerador del embudo comercial, integrándose con el sistema de cotización y emisión automatizada[cite: 2].

## 2. Jerarquía de Puntos (Reglas del Ranking)
El ranking es nacional y se actualiza en tiempo real mediante Redis (Sorted Sets) para garantizar escalabilidad[cite: 2].

| Acción | Tipo | Impacto |
| :--- | :--- | :--- |
| **Emisión de Póliza** | Crítica | +500 pts |
| **Cotización Finalizada** | Alta | +150 pts |
| **Clic en Link de Referido** | Media | +50 pts |
| **Nivel Perfecto (Skill)** | Baja | +20 pts |
| **Share en RRSS** | Baja | +10 pts |

*   **Regla de Oro:** Un referido solo cuenta para puntos de "Clic" y "Cotización" una vez. La emisión es el único disparador de puntos masivos[cite: 2].
*   **Multiplier Token:** Por cada emisión lograda, el usuario recibe un multiplicador para sus siguientes 5 partidas[cite: 2].

## 3. Arquitectura Técnica

### Mobile (Flutter)
*   **Motor:** Nativo (Flutter puro). Se descarta WebView/HTML5 para asegurar seguridad en la comunicación de puntajes[cite: 2].
*   **Gestión de Estado:** `Riverpod` (GameNotifier, LeaderboardProvider, ReferralProvider)[cite: 2].
*   **Seguridad:** El `POST /score` al backend requiere un payload firmado (HMAC) con un secreto ofuscado para evitar manipulación de puntajes[cite: 2].

### Backend (Laravel 13)
*   **Persistencia:** Redis para el `ZSET` del ranking (operaciones $O(\log N)$)[cite: 2].
*   **Orquestación:** 
    *   Uso de `EventServiceProvider` para escuchar `PolicyIssued`. 
    *   Jobs asíncronos para actualizar el ranking y disparar notificaciones FCM[cite: 2].
*   **Validación:** Uso de *Value Objects* para filtrar leads basura antes de despertar a los agentes de IA o consumir recursos de terceros[cite: 2].

## 4. Dinámica Viral (Gamificación)
*   **Bucle de Vidas:** El usuario gana vidas extra mediante referidos. 
    *   Invitado hace clic -> 1 vida[cite: 2].
    *   Invitado cotiza -> 10 vidas/boost[cite: 2].
*   **Premios:** El premio trimestral y los premios intermedios son **Vouchers de compra** (ej. Mercado Libre / YPF), eliminando la fricción de logística física, garantías y reclamos de hardware[cite: 2].
*   **Temporada:** 90 días con cierres automatizados mediante el Scheduler de Laravel (snapshot de podio, reinicio de Redis)[cite: 2].

## 5. Próximos Pasos (Frente de Desarrollo)
1.  **Backend:** Implementar tabla `referrals` y lógica de `EventServiceProvider` para el tracking de conversiones.
2.  **App:** Definir los assets del minijuego (Puzzle de selección rápida) y el estado del `GameNotifier` en Riverpod.
3.  **Seguridad:** Implementar el middleware de verificación de firmas (HMAC) en los endpoints de gamificación.

---
*Documento vivo — actualizado al 01 de junio de 2026.*