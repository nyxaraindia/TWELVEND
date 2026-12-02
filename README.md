# TWELVEND

<sub>Psychological horror mystery • Godot 4.7 • Narrative-driven exploration</sub>

TWELVEND is a psychological horror mystery game set in a house with twelve rooms, each carrying the weight of silence, memory, and dread. But behind the familiar arrangement of walls and doors, a thirteenth room appears—an impossible space that hides a truth no one is meant to remember.

This project blends atmospheric exploration, environmental storytelling, and a slow unraveling mystery into a tense, immersive experience designed to unsettle players through both the architecture of the house and the fragments of the past it contains.

## Overview

The player enters a decaying home that appears to follow rational rules at first glance, only to discover that the house is not behaving like a normal space. The deeper they explore, the more the boundaries between reality, memory, and guilt begin to break apart.

Each room is a piece of a larger narrative puzzle. Some hold traces of previous occupants. Others shift in ways that resist logic. The final truth is not simply hidden in the walls—it is embedded in the emotional fracture at the center of the house itself.

## Core Experience

- Explore a haunted, psychologically warped house
- Discover 12 rooms and the impossible 13th room
- Uncover hidden lore through environment, text, and narrative fragments
- Piece together a mystery rooted in trauma, memory, and loss
- Experience a tense atmosphere built around dread, uncertainty, and revelation

## Story Premise

The house has twelve rooms by design. Yet there is always one more.

The thirteenth room should not exist. It does not follow the same laws as the rest of the house, and it appears only to those who are ready—or doomed—to confront what the house has been hiding. As the player moves through the structure, they begin to uncover a story that suggests the rooms are not merely physical spaces, but emotional echoes of people who lived, suffered, and vanished within them.

The house is not simply haunted. It remembers.

## Narrative Direction

TWELVEND is built around the idea that horror is strongest when it is personal. Rather than relying on spectacle alone, the project emphasizes:

- Psychological tension over jump-scare pacing
- Environmental storytelling over exposition-heavy cutscenes
- Discovery-driven progression rooted in emotional truth
- A mystery that rewards attention, interpretation, and patient investigation

## Project Structure

```text
TWELVEND/
├── Version1/
│   ├── narrative/
│   │   ├── characters.md
│   │   ├── dialogue.md
│   │   ├── room_design.md
│   │   ├── story_bible.md
│   │   └── timeline.md
│   ├── project.godot
│   ├── icon.svg
│   ├── .gitignore
│   ├── .editorconfig
│   ├── .gitattributes
│   └── progress.md
├── TWELVEND_Story_Bible.pdf
├── README.md
├── LICENSE
└── 
```

## Story Bible

The official narrative foundation for the game is available in the project story bible:

- [TWELVEND_Story_Bible.pdf](./TWELVEND_Story_Bible.pdf)

This document expands the worldbuilding, character arcs, room logic, and thematic structure behind the experience.

## Technical Stack

TWELVEND is being developed in Godot Engine and is configured for a mobile-friendly presentation while maintaining a polished, atmospheric game workflow.

- Engine: Godot 4.7
- Rendering: Mobile-oriented rendering setup
- Physics: Jolt Physics
- Platform focus: Mobile-ready development environment

## Playable Slice — The House, Chapters 3–5

The repository now contains a playable first-person slice, not only a layout
blockout. It is launched from `game/main.tscn` (already set as the main scene).

- Arrive at a monsoon tharavadu with twelve rooms and one outright lie.
- Explore the four wings, the courtyard, the stairs and the upper archive.
- Collect twelve memories and the documents behind them.
- Solve the brass-key / iron-key chain and read the 1932 photograph.
- At midnight, a thirteenth door opens in the north wall.
- Meet the old man. Look at the photograph. Watch the house change.
- Escape through the kitchen's rear door and take the boat.

Everything in the slice is generated locally: the house is built from code in
`game/world/house_builder.gd`, the UI is built in code in `game/ui/hud.gd`, and
all textures, photographs and audio in `assets/generated/` were produced
procedurally. `scenes/house/mansion/mansion.tscn` remains untouched as the
architectural reference.

### Controls

| Input | Action |
| --- | --- |
| W A S D / left stick | Walk |
| Shift / left stick click | Run |
| Mouse / right stick | Look |
| E / gamepad A | Interact |
| F | Lantern on/off |
| J | Journal |
| Esc | Pause |

In documents, scroll or use `+` / `−` to inspect a photograph. Number keys or
the arrow keys select dialogue choices.

### Running and testing

```bash
# play
godot --path Version1

# headless end-to-end smoke test (exits non-zero on failure)
godot --headless --path Version1 res://tests/smoke.tscn
```

The smoke test plays the whole slice headlessly: title → twelve memories →
midnight → thirteenth room → old man → Chapter 5 → chair key → rear door →
boat ending. It also checks that floors hold, doorways fit the player capsule,
the stairs can be climbed, the opened upper door can be walked through, every
interactable can be reached with the 3 m ray from a real standing spot, and the
yard and jetty are bounded.

## Development Status

The early layout work (Days 1–16) is preserved in `Version1/docs/development/`.
The current build replaces the blockout-only experience with the first playable
vertical slice described above. Remaining work is content polish, audio mixing,
controller focus polish and a mobile export pass; the narrative and puzzle chain
are complete for Chapters 3–5.

## Daily Development Progress

The following log summarizes the work documented in the project's daily development reports:

### Day 1 — Project Setup and Preparation (16 November 2026)

- Created and verified the TWELVEND Godot project and its organized folder structure.
- Prepared folders for scenes, scripts, assets, narrative, and documentation, including the twelve rooms and separate thirteenth room.
- Recorded key project decisions and development setup.
- [Read the Day 1 development report](./Version1/docs/development/day01.md)

### Day 2 — Introduction to the Godot Editor (17 November 2026)

- Opened the project in Godot and identified the Scene, Inspector, FileSystem, and 3D Viewport panels.
- Practised navigating the editor and learned the purpose of its main controls.
- Completed the knowledge test with a score of 4/4 (100%).
- [Read the Day 2 development report](./Version1/docs/development/day02.md)

### Day 3 — Nodes, Scenes, and the First House Scene (17 November 2026)

- Learned about Nodes, Scenes, Scene Trees, and 3D positioning, rotation, and scale.
- Created the first 3D house scene with a floor, back wall, and left wall.
- Practised aligning the walls with the floor and completed the quiz with a score of 5/5 (100%).
- [Read the Day 3 development report](./Version1/docs/development/day03.md)

## Why TWELVEND?

TWELVEND aims to capture the feeling of being trapped in a place where every door leads somewhere slightly more wrong than before. It is a story about unfinished memory, impossible architecture, and the terrifying notion that the house itself may know more than the person trying to escape it.

## Getting Started

1. Clone the repository.
2. Open the `Version1` project in Godot 4.7.
3. Launch the project — `game/main.tscn` is the main scene.
4. Choose **Begin** and explore the tharavadu. The journal tracks memories,
   documents and objectives.

## Contribution

This project is currently centered on the narrative and gameplay foundation for a psychological horror experience. Contributions related to world-building, design iteration, environmental storytelling, gameplay systems, or project documentation are welcome.

## License

© 2026 NYXARA_IN. All rights reserved.

This project, including all source code, game design, narrative content, visual assets, audio, documentation, and related materials, is the proprietary property of NYXARA_IN.

No part of this project may be reproduced, distributed, modified, publicly displayed, or used in any form without the prior written permission of NYXARA_IN.

The repository is governed under the NYXARA_IN proprietary license and all rights are reserved to NYXARA_IN.

---

TWELVEND is more than a haunted house. It is a memory that refuses to stay buried.
