# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

---

## What this repo is

This is the **pre-development workspace** for the MANGO Flutter mobile app — a digital insurance broker for Argentina. There is **no Flutter project here yet**. The repo contains:

- `docs/` — product specs, API docs, and the Claude Design handoff bundle (HTML/JSX prototypes)
- `scripts/` — Python/PHP exploration scripts used to reverse-engineer the SMN weather API
- No buildable source yet

The Flutter app is yet to be created. **Planning is complete.** The authoritative behavior contract is [`docs/mango-app-specs-v3.md`](docs/mango-app-specs-v3.md) — read it in full before writing code. Implementation starts at **Fase 0** (Flutter scaffolding + design system); the phase plan is summarized in that spec. [`docs/CLAUDE_CODE_KICKOFF.md`](docs/CLAUDE_CODE_KICKOFF.md) holds the original framing but v3 supersedes it where they differ.

## Progress tracking — update after every phase

[`ROADMAP.md`](ROADMAP.md) tracks implementation status per phase and is the single source of truth for "where are we". **When you finish a phase, update `ROADMAP.md` before considering the work done:** flip the phase to ✅, check off its deliverables, fill in the date and key commits/PRs, and note any deviation from the spec. Mark a phase 🚧 when you start it. Keep it current — a future session reads this first to know what's left.

---

## Key documents — read these before writing code

| File | What it is |
|------|-----------|
| [`docs/mango-app-specs-v3.md`](docs/mango-app-specs-v3.md) | **Primary spec (v3.0) — authoritative behavior contract.** Confirmed stack, auth/identity-linking model, one-PAS-per-client, redesigned Siniestro flow, FCM sync model, API contracts (`/api/mobile/v1/`), feature 4.7 "Compartir MANGO", decisiones descartadas, roadmap. **If the design or v1.5 contradicts this, v3 wins.** Replaces the retired v2.0/v2.1. |
| [`docs/mango-app-specs-v1.md`](docs/mango-app-specs-v1.md) | Superseded spec (v1.5). Kept for historical traceability. Read v3 instead; consult v1.5 only for rationale behind discarded decisions. |
| [`docs/smn_api_docs.md`](docs/smn_api_docs.md) | SMN API reverse-engineering (v2.0). The only authoritative source for weather endpoints. Never invent SMN endpoints. |
| [`docs/mango-mobile/README.md`](docs/mango-mobile/README.md) | Instructions for reading the Claude Design handoff bundle. |
| [`docs/mango-mobile/project/Mango App.html`](docs/mango-mobile/project/Mango%20App.html) | Primary design prototype — read it completely before implementing screens. |

---

## Design system (prototype → Flutter)

The design prototypes live in `docs/mango-mobile/project/src/` as JSX files (React-based prototypes, not production code). Translate visual output to Flutter widgets pixel-perfectly — do not copy prototype structure.

### Design tokens ([`mango-tokens.jsx`](docs/mango-mobile/project/src/mango-tokens.jsx))

**Dark-first** system (v2 NOIR). Light mode is a palette inversion.

| Token | Value | Role |
|-------|-------|------|
| `ink` | `#0A0908` | Primary background (dark mode) |
| `inkSoft` | `#161412` | Raised surface |
| `paper` | `#F2EFE9` | Primary text / light bg |
| `mango` | `#FF6B00` | Brand accent |
| `mangoSoft` | `#FFA040` | Secondary accent |
| `ok` | `#3CD6A1` | Success / confirmation states only |
| `warn` | `#F0B82F` | Warning |
| `bad` | `#F26B6B` | Error / negative |

**Fonts:** `Playfair Display` (display/titles), `DM Sans` (UI), `JetBrains Mono` (labels, monospaced data like license plates).

### Component atoms ([`mango-ui.jsx`](docs/mango-mobile/project/src/mango-ui.jsx))

Defines: `PhoneStatusBar`, `PhoneNavBar`, `HairlineHeader`, `OutlinePill`, and more. When implementing in Flutter, create equivalents in `lib/shared/widgets/` with the same names (e.g. `MangoButton`, `HairlineHeader`). Use these everywhere before creating variants.

### Brand assets

Logos, brand book, and screen mockups live in `docs/mango-mobile/project/uploads/`. Copy the ones you need into the Flutter project's `assets/` during Fase 0.

| File | What it is |
|------|-----------|
| `mango-logo-dark.svg` | Logo for dark theme (primary — the app is dark-first) |
| `mango-logo-light.svg` | Logo for light theme |
| `mango-brandbook_1.docx` | Brand book — voice, usage rules, color/type guidance |
| `mango-perfil-dark.png` / `mango-perfil-light.png` | Profile screen mockups (visual reference) |

Use `flutter_svg` to render the SVG logos. Don't recreate the logo by hand — use the provided SVGs.

---

## Planned Flutter architecture

Use this structure when creating the Flutter project:

```
lib/
├── core/              # theme, constants, config, utils
├── features/
│   ├── auth/
│   ├── home/          # policy card stack, sorted by sum_asegurada desc (VIS-RED no provee vigencia)
│   ├── documents/     # local-only document slots (4 slots, no backend sync)
│   ├── claim/         # "Tuve un Siniestro" — calls PAS directly via tel:
│   ├── emergency/     # "Necesito Ayuda" — GPS sharing to emergency contacts
│   ├── weather/       # feature 4.4 — CAP feed polling + point-in-polygon
│   ├── reminders/     # configurable reminders, phase-1 only
│   ├── shared_account/
│   └── gamification/
├── shared/            # reusable widgets, common models
└── main.dart
```

**State management:** Riverpod (consistent with the parent monorepo's `pas_mobile` app).

**Local storage:** `drift` (SQLite) + filesystem for PDFs/images.

**Push:** `firebase_messaging` package. FCM proxies APNs for iOS — no third-party service.

---

## Feature 4.4 — Weather alerts (implement first, it's fully real from day 1)

This is the only feature that needs no backend mock. It consumes the SMN public CAP feed directly.

**Feed URL (the only one to use):**
```
https://ssl.smn.gob.ar/feeds/avisocorto_GeoRSS.xml
```

**Architecture:**
- Backend (Laravel, not built yet): polls the feed every 5 min, parses CAP XML, broadcasts a `data-only` push to FCM topic `acp-ar`. No client locations are stored on the backend.
- App: receives the silent push, reads current GPS, runs **ray-casting point-in-polygon** against the `polygon` array in the payload, fires a local notification only if the device is inside the polygon.

**The GPS never leaves the device.** This is a non-negotiable privacy constraint.

**Push payload shape:**
```json
{
  "type": "acp",
  "id": "urn:oid:...",
  "msg_type": "Alert|Update|Cancel",
  "event": "...",
  "severity": "Minor|Moderate|Severe|Extreme",
  "expires_at": "2026-02-03T18:43:00-03:00",
  "polygon": [[-34.64,-59.17], ...],
  "instruction": "..."
}
```

**Required attribution (CC BY 4.0):**
```
Datos meteorológicos: Servicio Meteorológico Nacional - Licencia CC BY 4.0
```

---

## Non-negotiable product constraints

These come from the spec and must never be violated:

1. **No AI intermediation.** No chatbots, no help avatars. The PAS (insurance producer) is the human channel. Siniestro button → `tel:` call, no forms before it.
2. **Zero invented data.** The app never infers dates, locations, or coverage details. If the client didn't enter it, it doesn't exist.
3. **No backend sync for documents.** Document slots are local-only. The client is solely responsible for keeping them current.
4. **GPS stays on device.** For feature 4.4, the point-in-polygon decision is made on-device. For feature 4.3 (emergency), the GPS is shared only to emergency contacts, never stored server-side beyond token invalidation.
5. **Prohibido inventar campos/datos que la API real no provee.** Ni en UI, ni en push, ni en modelos, ni en mocks. Antes de mostrar un campo, verificá que la fuente real (SMN, pas-web, etc.) efectivamente lo entrega. Ejemplo concreto del error a no repetir: el ACP del SMN entrega solo `PROVINCIA: DEPARTAMENTO(S)` en `areaDesc` (sin localidad) y `instruction` suele venir como `"---"` (vacío) — la UI debe reflejar exactamente eso, no rellenar con una localidad o una instrucción inexistente.
6. **Los mocks replican el shape real de la API, no datos fantasía.** Un mock existe para depurar estilo y la información que *realmente* vamos a mostrar. Debe usar los mismos campos, formatos y valores posibles que la fuente real (incluidos los campos vacíos como `instruction: "---"`). Prohibido un mock con campos o textos que producción nunca podría alimentar (p. ej. prefijos "PRUEBA", localidades inventadas).

---

## What NOT to build (Decisiones Descartadas)

Before proposing any feature, check `docs/mango-app-specs-v3.md` section 6. Confirmed exclusions:

- AI help center / avatar chatbot
- Insurance quoter in MVP
- Physical QR emergency code
- Lock-screen emergency button
- PAS interaction history
- Push for policy renewal (renewals are automatic)
- Generic car document repository (only the 4 mandated slots)
- Car service reminder
- "Compartir mi auto" / "Le presto mi auto" modes
- Structured request forms to PAS
- Gamification + referrals with rewards/tracking (points, levels, rankings, badges, minigames, vouchers). **Discarded for good** (not postponed) — feature 4.7 is "Compartir MANGO": native share sheet, no rewards, no per-user tracking. See spec §4.7.

---

## Scripts (SMN API exploration)

The `scripts/` directory contains Python/PHP scripts used to reverse-engineer the SMN API. They are reference material only — not part of the app. The findings are fully documented in [`docs/smn_api_docs.md`](docs/smn_api_docs.md).

| Script | Purpose |
|--------|---------|
| `smn_final.py` | Final consolidated SMN API explorer |
| `mango_weather_alerts.php` | PHP prototype of the Laravel polling job |
| `smn_explorer_fase*.py` | Iterative exploration phases (historical) |

---

## Code conventions (for when Flutter development begins)

- **Null-safety:** strict. No `late` unless absolutely necessary.
- **Error handling:** all errors surface to the user in brand voice (Argentine vos/te, no technical jargon). Never silent catch blocks.
- **Comments:** business logic in Argentine Spanish. Variable/function names in English.
- **Tests required for:** point-in-polygon algorithm, CAP XML parser, reminder date calculation logic.
- **Package hygiene:** verify pub.dev maintenance status before adding any dependency.
- **Prohibido el patrón DTO** (regla global del usuario, ver `~/.claude/memory/principle_no_dto.md`). Una sola clase tipada por entidad — `Poliza`, `Risk`, `Pas` — con `factory fromJson` y `toJson` directamente. No crear `PolizaDto` separado de `Poliza`. Lo mismo aplica al backend Laravel: arrays armados en el controller o modelo Eloquent directo, sin `App\DTO\*` ni `JsonResource`.
