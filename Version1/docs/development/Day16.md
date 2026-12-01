# TWELVEND — Day 16 Development Report

## Day 16: Floor Materials — Black Slate and White Marble

**Project:** TWELVEND — The Thirteenth Room  
**Engine:** Unity 3D — Universal Render Pipeline (URP)  
**Platform:** Windows PC  
**Status:** Day 16 session completed  
**Development Progress:** 16 / 300 Days

---

## 1. Today's Learning Objectives

- Prepare realistic black slate flooring.
- Understand Base Maps, Normal Maps, Roughness Maps and Smoothness Maps.
- Learn how Unity URP uses the Metallic Map alpha channel.
- Use Python and Pillow to convert and pack texture maps.
- Prepare aged white marble flooring.
- Organize floor materials for the mansion.

## 2. Black Slate Material

Created:

`M_Black_Slate_Floor`

Location:

`Assets/TWELVEND/Materials/`

Shader:

`Universal Render Pipeline/Lit`

### Textures used

- Black Slate Color Map
- Black Slate Normal Map
- Black Slate Roughness Map
- Generated Black Slate Smoothness Map
- Generated Black Slate Metallic-Smoothness Map

### Material settings

| Property | Value |
|---|---:|
| Shader | URP Lit |
| Surface Type | Opaque |
| Base Map Tiling X | 8 |
| Base Map Tiling Y | 8 |
| Normal Scale | 4 |
| Smoothness Source | Metallic Alpha |
| Smoothness Multiplier | 1.0 |

The original roughness texture was inverted using Python to create a smoothness texture.

The smoothness information was then stored in the alpha channel of a new texture.

### Applied to these 11 floors

1. Family_Hall_Floor
2. PrayerRoom_Floor
3. StoreRoom_Floor
4. Galary_Floor
5. Entrance_Room_Floor
6. Kitchen_Floor
7. Library_Floor
8. DiningRoom_Floor
9. StudyRoom_Floor
10. EntranceRoom_West_Floor
11. EntranceRoom_East_Floor

**Status:** Black slate material successfully applied to all 11 room and entrance floors.

## 3. Python Texture Conversion

Python version: 3.14.7

Installed library:

`Pillow`

Created script:

`invert_roughness.py`

The script performs two operations:

1. Inverts the original roughness texture to produce smoothness values.
2. Packs the smoothness information into the alpha channel of a non-metallic RGB texture.

Generated black slate texture:

`black-slate-floor_2k_metallic_smoothness.png`

Generated marble texture:

`Marble001_2K-JPG_Metallic_Smoothness.png`

This helped us understand how Unity URP reads smoothness information from the Metallic Map alpha channel.

## 4. White Marble Walkway Material

Created:

`M_White_Marble_Walkway`

Location:

`Assets/TWELVEND/Materials/`

Shader:

`Universal Render Pipeline/Lit`

### Textures prepared

- Marble Base Color
- Marble Normal Map
- Marble Roughness Map
- Marble Displacement Map
- Generated Marble Smoothness Map
- Generated Marble Metallic-Smoothness Map

### Texture import settings

Roughness and displacement textures:
- Texture Type: Default
- sRGB: Disabled
- Texture Shape: 2D
- Wrap Mode: Repeat

Normal texture:
- Texture Type: Normal Map
- Texture Shape: 2D
- Wrap Mode: Repeat
- Filter Mode: Trilinear

Packed metallic-smoothness texture:
- Texture Type: Default
- sRGB: Disabled
- Alpha Source: Input Texture Alpha
- Alpha Is Transparency: Disabled
- Texture Shape: 2D
- Wrap Mode: Repeat

### Current marble material settings

| Property | Value |
|---|---:|
| Metallic | 0 |
| Smoothness | 0.5 |
| Normal Scale | 30 |
| Base Map Tiling | 10 × 4 |
| Normal Map Tiling | 10 × 4 |
| Smoothness Source | Metallic Alpha |
| Smoothness Multiplier | 1.0 |

The marble Normal Scale was increased to 30 experimentally to produce a more aged appearance.

This value has not yet been visually approved on the actual floor. It must be inspected and adjusted if the surface looks unnaturally bumpy.

**Important:** The displacement texture has been prepared but has not been connected to a displacement shader or geometry system.

## 5. Architectural Material Direction

The mansion uses two different floor materials:

### Room floors
- Dark black slate.
- Weathered natural stone appearance.
- Visible stone surface details.
- Slightly rough finish.

### Walkways
- Aged white marble.
- Subtle grey veins.
- Natural surface imperfections.
- Fine cracks and weathering to be developed.
- Slightly aged finish rather than an overly polished appearance.

The goal is to make the mansion look like a 250-year-old traditional Kerala tharavadu.

## 6. Current Progress

| Task | Status |
|---|---|
| Unity floor reconstruction | Completed Day 15 |
| Black slate material creation | Completed |
| Black slate texture preparation | Completed |
| Black slate smoothness conversion | Completed |
| Black slate material application | Completed — 11 floors |
| White marble material creation | Completed |
| Marble Base Map assignment | Completed |
| Marble Normal Map assignment | Completed |
| Marble Roughness preparation | Completed |
| Marble Displacement preparation | Completed |
| Marble smoothness conversion | Completed |
| Marble Metallic-Smoothness assignment | Completed |
| Marble visual refinement | Pending |
| Marble application to four walkways | Pending |
| Interior wall construction | Pending |

## 7. Next Development Day — Day 17

Planned activities:

1. Inspect the marble material at its current Normal Scale of 30.
2. Adjust the marble appearance to achieve realistic aged stone.
3. Develop subtle cracks, dirt and natural imperfections where appropriate.
4. Apply `M_White_Marble_Walkway` to:
   - Walkway_North
   - Walkway_South
   - Walkway_East
   - Walkway_West
5. Inspect the complete mansion floor layout.
6. Verify that black slate and white marble are assigned to the correct objects.
7. Begin interior wall construction after completing the floor materials.

## 8. Important Development Rules

- Preserve the original mansion dimensions and floor positions.
- Do not cover the Nadumuttam courtyard opening.
- Do not change the established architectural layout without approval.
- Keep black slate and white marble as separate materials.
- The main entrance double teak door must remain sturdy and functional.
- Maintain the traditional Kerala tharavadu architectural identity.

---

**Day 16 Session Completed.**

**Days Completed: 16 / 300**

*TWELVEND — The mystery of the Thirteenth Room continues.*