
## 2 December 2026 — Playable Slice: The House, Chapters 3–5

### Completed
- Built the whole tharavadu procedurally in `game/world/house_builder.gd`:
  shell, four wings, courtyard, veranda, stairs, upper archive, doors, all room
  furnishings, lighting, the separate thirteenth room, the east yard, jetty and
  boat.
- Added the first-person controller in `game/player/player.gd`: walk/run, mouse
  and gamepad look, head bob, footsteps, hurricane lantern, 3 m interaction ray,
  saved pose, input lock during UI.
- Built every overlay in code in `game/ui/hud.gd`: title, pause, journal,
  document reader with photo zoom, dialogue with typewriter and choices, chapter
  cards, fades, toasts, subtitles, memory counter, ending.
- Wrote `game/main.gd` and `game/main.tscn`: title/continue, chapter flow 3 → 4
  → 5, midnight, thirteenth-door transition, old-man dialogue, photograph
  reveal, Chapter 5 distortion and corridor loop, rear-door escape, boat ending,
  save/continue.
- Generated all textures, photographs and audio locally under
  `assets/generated/`; no external downloads.
- Replaced `project.godot` with the active configuration (main scene,
  autoloads, input map, layers, Jolt, Mobile renderer).
- Filled all five narrative documents with the implemented canon.
- Added `tests/smoke.tscn` + `tests/smoke_test.gd`: a headless run that plays the
  full slice and checks floors, doorways and stair traversal.

### Verified
- `godot --headless --import` completes.
- `godot --headless --path Version1 res://tests/smoke.tscn` passes the full
  story chain and world checks: 97 assertions covering floors, capsule-wide
  doorway clearance, stair climb, walking through the opened upper door,
  interactable reach from real standing spots, sealed thirteenth-room exit and
  yard/jetty bounds.
- `mansion.tscn` is untouched.

### Next
- Audio mix pass and controller focus polish.
- Mobile export pass.
- Additional optional documents and Chapter 5 scares.

## 18 November 2026 — Day 7 COMPLETED

### Completed
- Created fresh mansion scene.
- Created the initial 40 × 36 construction ground.
- Planned the central 16 × 12 Nadumuttam.
- Created four orange courtyard construction markers.
- Learned 3D dimensions, positions and boundaries.
- Learned centre and distance calculations.
- Identified and corrected the proposed south-wing floor geometry.

### Important decisions
- Mansion construction takes place inside mansion/.
- room01–room12 remain directly inside house/.
- Courtyard stays open to the sky.
- Floor sections must be divided around the courtyard.
- Construction will proceed one verified section at a time.

### Carried forward to Day 8
- Build the two south-wing floor sections.
- Check and correct any oversized south floor.
- Continue planning and constructing the ground floor.

### Next
Day 8 — Ground-Floor Construction Continues.

## Day 12 — 23 November 2026
- Revised the mansion's ground-floor architectural scale.
- Planned a larger 60 × 52 unit mansion concept.
- Increased the proposed Nadumuttam to 24 × 20 units.
- Created individual room-floor nodes.
- Created EntranceRoom_West_Floor and EntranceRoom_East_Floor.
- Studied mathematical coordinate geometry and independently
  arranged the floor layout.
- Preserved the courtyard opening and existing scene hierarchy.
- Saved the Godot scene.
- Next: Day 13 ground-floor layout verification.
