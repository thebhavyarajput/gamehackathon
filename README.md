# Ashtide: The City That Remembers

A ~15-minute third-person 3D mystery adventure built with **Godot 4 (GDScript, Compatibility renderer, Web Export)** for the **Ultimate AI Game Hackathon** by Starfield Labs.

> **Pitch:** Three people remember the same night differently, and whoever you make them believe becomes real.

---

## Story & Core Loop
You wake on a ruined futuristic street with no memory of what happened. Three survivors cling to conflicting memories:
- **Mira (The Child)** remembers a **Flood** that swallowed the street.
- **Voss (The Guard)** remembers a **Fire** that tore through the east lab.
- **Dr. Kael (The Scientist)** insists **nothing happened** and the street is untouched.

**Loop:** Explore → find a memory object → show it to a character and talk → their memory changes, the **street physically transforms** (rising water crossable by boat, collapsing walls, or powered doors opening), and a new clue becomes reachable. Uncover all **5 memories** to reach the **Central Memory Pillar** and choose between **2 endings**.

---

## Controls
- **WASD** — Walk / Sail Boat
- **Mouse** — Look Around (`Esc` unlocks cursor in browser)
- **E** — Pick up clues, talk to characters, board/exit boat, activate ending emitter
- **J** — Open Memory Journal (`0/5` clues, current street state, character trust)
- **P** — Pause Menu & Settings (Master Volume, Mouse Sensitivity, Controls Help)

---

## Tech Stack & Architecture
- **Engine:** Godot 4.8 (standard), GDScript, **Compatibility** renderer, Single-Threaded Web Export (itch.io)
- **Art:** Original low-poly neo-noir buildings, articulated characters, CPU particles (rain/embers), and atmospheric lighting/fog tuned for smooth WebGL performance
- **AI Backend:** **Cloudflare Worker** (`cloudflare-worker/src/index.js`) holding `GEMINI_API_KEY` as an encrypted secret (never in Godot or GitHub)
- **AI Safety & Guardrails:**
  - Server-side character prompts — final truth is **not sent** to the LLM until unlocked
  - Strict structured JSON output (`{ dialogue, emotion }`) validated in both Worker and Godot
  - The AI can **never** change street state, trust, or endings directly
  - 200-char message cap, 2 KB body cap, 2s cooldown, 30 req/session client cap, 12 req/min & 40 req/hr per-IP server limit
  - Automatic seamless fallback to pre-written in-character dialogue if offline, slow (>6s), or rate-limited
- **Audio:** Pre-generated ElevenLabs voice lines (`assets/audio/voices/`) with subtitles + looping procedural ambient tracks (`assets/audio/ambience/`) and transformation SFX (`assets/audio/sfx/`)

---

## AI Tools, Models & Assets Log
| Tool / Asset | Role / Purpose | Licence / Source |
| :--- | :--- | :--- |
| **Antigravity IDE (Gemini)** | Architecture mentorship, Godot 4 scenes, GDScript code, Cloudflare Worker code, and procedural WAV audio scripts | Generated for this hackathon submission |
| **Google Gemini API (`gemini-3.5-flash-lite`)** | In-character NPC dialogue via Cloudflare Worker with structured `{ dialogue, emotion }` JSON | Google AI Studio API |
| **ElevenLabs** | Pre-generated character voice clip(s) (e.g., `mira_greeting.mp3`) | ElevenLabs Free tier |
| **Cloudflare Workers** | Serverless proxy keeping API keys secret, handling CORS and rate limiting | Cloudflare Free plan |
| **Low-poly 3D characters, street, props** | All meshes built directly inside Godot 4 (`player.tscn`, `npc.tscn`, `street.tscn`, `street_details.gd`) | 100% original in-project work |
| **Ambience & SFX WAV loops** | Procedurally synthesized via Python stdlib (`assets/audio/ambience/*.wav`, `assets/audio/sfx/*.wav`) | 100% original in-project work |

---

## Repository Structure
- `ashtide--the-city-that-remembers/` — Godot 4 project (`scenes/`, `scripts/`, `assets/`)
- `cloudflare-worker/` — Serverless AI proxy (`src/index.js`, `wrangler.toml`) — **no secrets committed**
- `PLAYTEST_PLAN.md` — 5-player testing guide and issue-ranking template
