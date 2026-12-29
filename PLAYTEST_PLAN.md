# 5-Player Playtest Plan — Ashtide: The City That Remembers

Ask **5 new players** to open your live **itch.io** link without giving them hints. Watch silently and take notes!

---

## What to Watch (Don't Interrupt!)
1. **First 30 seconds:** Do they spot the glowing **Wet Photo** and bring it to **Mira**?
2. **Mouse & movement:** Do they figure out clicking once locks the mouse and `WASD` moves relative to the camera?
3. **Flood & Boat:** When the street floods, do they notice the wooden ramp + floating **Boat** and reach the **North-West Balcony**?
4. **Fire & Untouched paths:** Do they notice the collapsed **East Alley Wall** (Fire) and green opened **West Power Door** (Untouched)?
5. **AI Chat:** Do they try typing a question (or trying to break the character / ask for the ending)? Does the reply stay in character and feel fast?
6. **Journal, Settings & Audio:** Do they open `[J]` Journal or `[P]` Settings? Are voice subtitles readable and ambience volume comfortable?
7. **Performance:** Does the web build load quickly and run smoothly in their browser (Chrome / Safari / Firefox)?

---

## 5 Questions to Ask Afterward
1. *What did you think the game was about in the first 30 seconds?*
2. *At what moment were you most confused or unsure where to go next?*
3. *Which street transformation (Flood, Fire, or Untouched) felt coolest, and why?*
4. *Did the characters' AI replies feel believable and in-character? Did anything feel slow or weird?*
5. *Would you play the ending again to see the other choice?*

---

## Feedback Ranking Template
Rank every issue you find:
- **P0 (Blocker — fix immediately):** Crashes, impossible to progress, stuck camera/boat, broken web export.
- **P1 (Confusing — fix next):** Players miss the boat ramp, East Alley, or West Power Door; unclear prompts.
- **P2 (Polish — fix if time allows):** Tweaking fog/light brightness, adding more ElevenLabs voice clips, button sizing.

| Player | Browser | Load Time | Biggest Confusion | Bugs / Lag Seen | Priority (P0/P1/P2) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |
| 4 | | | | | |
| 5 | | | | | |

---

## Web Export Performance Checklist
- Single-threaded Web export (`Thread Support = OFF`) in **Compatibility** renderer.
- Text script export mode (`script_export_mode=0`) for reliable Godot 4.8 web execution.
- Uses lightweight `CPUParticles3D` (90 rain, 45 embers) — no heavy post-processing shaders.
- Audio files kept compact (ambience ~323 KB each, SFX 24–60 KB each).
