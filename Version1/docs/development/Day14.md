# TWELVEND --- Day 14 Development Log

**Project:** TWELVEND --- The Thirteenth Room\
**Engine:** Godot 4\
**Date:** 29 November 2026\
**Day:** 14 / 300\
**Status:** Completed

------------------------------------------------------------------------

## 1. Day 14 Objective

Work on flooring assets and material preparation for the mansion, with
particular attention to:

-   Selecting a suitable marble-style floor for the four courtyard
    walkways.
-   Inspecting downloaded marble texture assets.
-   Keeping the walkway material separate from the existing black slate
    room flooring.
-   Resolving the black slate flooring/material issue.

## 2. Walkway Flooring Design

The chosen visual direction is based on the user's Kerala Nalukettu
reference image.

**Target appearance:**

-   Pale grey or off-white marble.
-   Square tile appearance.
-   Subtle grey marble veins.
-   Dark grout lines.
-   A traditional, slightly aged appearance suitable for the mansion.

The four walkway meshes intended to use a separate walkway material are:

-   `Walkway_North`
-   `Walkway_South`
-   `Walkway_East`
-   `Walkway_West`

The main room floors retain the black slate design. The Nadumuttam
remains an open courtyard and is not to be covered by a walkway floor
mesh.

## 3. Marble Asset Inspection

### Marble 001 --- White

-   Marble 001 was downloaded and extracted.

-   Extracted folder recorded as:

    `res://assets/textures/floor/Marble001-White/`

-   The texture set was inspected in Godot.

-   The Displacement map was discussed in relation to the Godot
    StandardMaterial3D **Height** section.

-   Height mapping is optional for these flat walkway floors; it is not
    required to create the basic marble appearance.

### Tiles 076

-   Tiles 076 was opened for comparison with Marble 001.
-   It was considered as another possible tiled marble/stone flooring
    asset.
-   The final choice between Marble 001 and Tiles 076 is not recorded in
    the available Day 14 notes.

## 4. Black Slate Flooring Issue

During material work, the room floors temporarily showed an incorrect
yellowish appearance and the black slate appearance was lost.

The existing black slate texture files were confirmed in:

`res://assets/textures/floor/black_slate/`

Files identified:

-   `black-slate-floor_2k_color.jpg`
-   `black-slate-floor_2k_displacement.jpg`
-   `black-slate-floor_2k_normalgl.jpg`
-   `black-slate-floor_2k_roughness.jpg`

Godot-generated `.import` files were also present. These are import
metadata files, not additional texture maps.

The expected `res://materials/stone/` folder was not present when first
checked. A `materials` folder and a `stone` subfolder were then created,
and a separate StandardMaterial3D resource named
`black_slate_floor.tres` was prepared during the restoration process.

**Final user-reported result:** The issue was fixed. The user confirmed
that it was fixed before requesting this Day 14 completion log.

The exact final texture-slot assignments and any final material
parameter values were not recorded, so they are intentionally not
specified here.

## 5. Material Separation Rule

The project must keep the two floor styles independent:

-   **Room floors:** black slate.
-   **Walkways:** separate pale marble-style material.
-   **Nadumuttam:** open courtyard with its own ground treatment.

Changing the walkway material must not overwrite the black slate
material used by the rooms.

Planned walkway material resource:

`res://materials/stone/walkway_marble_floor.tres`

This is the planned resource path; its final creation and assignment to
all four walkway meshes are not confirmed in the available Day 14 notes.

## 6. Day 14 Completion Summary

Work recorded for Day 14:

-   Reviewed the selected walkway flooring reference.
-   Inspected Marble 001 --- White.
-   Opened Tiles 076 for comparison.
-   Extracted Marble 001 into the floor texture assets.
-   Identified the four black slate texture maps.
-   Investigated the Godot Height option for the Displacement map.
-   Worked on separating room flooring and walkway flooring materials.
-   Fixed the black slate flooring issue, as confirmed by the user.

## 7. Items Not Confirmed in the Available Notes

The following details were not recorded and should not be treated as
completed facts:

-   Whether Tiles 076 was downloaded or only opened for inspection.
-   Which marble asset was selected as the final walkway texture.
-   Whether `walkway_marble_floor.tres` was fully created.
-   Whether the marble material was assigned to all four walkway meshes.
-   The final UV1 scale and material parameter values.
-   The exact final black slate texture-slot assignments.

These can be added to the project log if they are documented later.

## 8. Next Development Session

**Day 15 --- Continue Mansion Floor Verification and Material Work**

Suggested continuation:

1.  Verify the restored black slate appearance on all room floors.
2.  Confirm the final walkway marble asset.
3.  Finish and save the separate walkway material.
4.  Check all four walkway material assignments.
5.  Inspect the complete floor layout from Top View.
6.  Verify floor connections and the open Nadumuttam before planning
    actual wall positions.

------------------------------------------------------------------------

**Development progress:** 14 / 300 days completed\
**Day 14 status:** Completed

*This log records the actions and completion status confirmed in the
available project conversation. Unconfirmed material settings and asset
decisions have not been invented.*
