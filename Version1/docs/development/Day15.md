# TWELVEND — Day 15

## Unity Migration & Mansion Floor Reconstruction

**Project:** TWELVEND — The Thirteenth Room  
**Day:** 15 / 300  
**Status:** Completed  
**Engine:** Unity 3D URP  
**Date:** 1 December 2026

---

## 1. Learning Objective

Begin rebuilding the TWELVEND mansion in Unity while preserving the architectural design and verified measurements from the original Godot project.

## 2. Unity Project Setup

Created a new Unity 3D URP project named `unity version`.

Created the following folder structure:

```text
Assets/
└── TWELVEND/
    ├── Scenes/
    ├── Materials/
    ├── Textures/
    ├── Models/
    ├── Scripts/
    ├── Audio/
    └── UI/
```

## 3. Main Scene Creation

Created a new Unity scene:

`Mansion`

Created the main mansion root GameObject:

```text
Mansion
```

Created a child GameObject:

```text
Mansion
└── Floors
```

Both objects use their default zero position and rotation, with scale `(1, 1, 1)`.

## 4. Original Godot Measurements

The uploaded original Godot scene file `mansion(1).tscn` was used as the architectural reference.

All floor objects were reconstructed in Unity using their original dimensions and positions.

Unity Cube Scale was used to reproduce the original Godot BoxMesh dimensions.

### Main Room Floors

| No. | Object Name | Position (X, Y, Z) | Scale (X, Y, Z) |
|---|---|---|---|
| 1 | Family_Hall_Floor | (0, 0.15, 26) | (40, 0.2, 16) |
| 2 | PrayerRoom_Floor | (-29, 0.15, -5) | (18, 0.2, 26) |
| 3 | StoreRoom_Floor | (29, 0.15, -5) | (18, 0.2, 26) |
| 4 | Galary_Floor | (0, 0.15, -26) | (34, 0.2, 16) |
| 5 | Entrance_Room_Floor | (0, 0.15, 44) | (40, 0.2, 20) |
| 6 | Kitchen_Floor | (26, 0.15, -26) | (18, 0.2, 16) |
| 7 | Library_Floor | (-26, 0.15, -26) | (18, 0.2, 16) |
| 8 | DiningRoom_Floor | (-29, 0.15, 20) | (18, 0.2, 24) |
| 9 | StudyRoom_Floor | (29, 0.15, 20) | (18, 0.2, 24) |
| 10 | EntranceRoom_West_Floor | (-29, 0.15, 40) | (18, 0.2, 16) |
| 11 | EntranceRoom_East_Floor | (29, 0.15, 40) | (18, 0.2, 16) |

### Nadumuttam Walkways

The four walkways surrounding the central courtyard were reconstructed.

| No. | Object Name | Position (X, Y, Z) | Scale (X, Y, Z) |
|---|---|---|---|
| 12 | Walkway_North | (0, 0.15, -14) | (40, 0.2, 8) |
| 13 | Walkway_South | (0, 0.15, 14) | (40, 0.2, 8) |
| 14 | Walkway_East | (16, 0.15, 0) | (8, 0.2, 20) |
| 15 | Walkway_West | (-16, 0.15, 0) | (8, 0.2, 20) |

## 5. Nadumuttam Preservation

The central Nadumuttam remains open.

- Opening width: 24 units.
- Opening length: 20 units.
- X boundaries: -12 to +12.
- Z boundaries: -10 to +10.

No floor object was created to cover the central courtyard.

## 6. Architectural Decisions Preserved

The following decisions remain part of the mansion design:

- Large traditional Kerala tharavadu.
- Open-to-sky central Nadumuttam.
- Four covered walkways around the courtyard.
- Walkway width of 8 units.
- Kitchen in the north-east.
- Study Room in the south-east.
- Separate room and walkway floor materials.
- Original floor dimensions and positions preserved.

## 7. Day 15 Completion Summary

| Task | Status |
|---|---|
| Create Unity 3D URP project | Completed |
| Organize project folders | Completed |
| Create Mansion scene | Completed |
| Create Mansion root | Completed |
| Create Floors parent | Completed |
| Reconstruct 11 room and entrance floors | Completed |
| Reconstruct 4 courtyard walkways | Completed |
| Preserve Nadumuttam opening | Completed |

**Total floor objects reconstructed: 15 / 15**

## 8. Pending Work

The following tasks are reserved for upcoming development days:

- Inspect and verify the complete floor layout.
- Import black slate and marble textures.
- Create the black slate floor material.
- Create the separate marble walkway material.
- Apply materials to the appropriate floors.
- Reconstruct interior walls and courtyard walls.
- Continue the mansion's architectural construction.

No wall construction or final floor material application was completed on Day 15.

## 9. Final Status

**Day 15: COMPLETED**

The TWELVEND project has officially begun its Unity reconstruction.

The original Godot scene remains the architectural reference, and its verified floor measurements have been carried into the new Unity project.

**Progress: 15 / 300 Days Completed**

---

*TWELVEND — The Thirteenth Room*  
*NYXARA INDIA*