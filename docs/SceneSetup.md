# Scene Setup

This project is a script-only O3DE microgame. The source repo keeps binary/editor-authored assets out of version control, so create the scene with primitive entities in O3DE Editor.

## Level

1. Open `OrbitalDodgeO3DE` in O3DE Project Manager.
2. Create a level named `OrbitalDodge`.
3. Add a camera looking toward the origin from roughly `(0, -14, 8)` with a downward tilt.
4. Add a directional light.

## Entities

Create these entities with Transform plus any visible Shape, Mesh, or White Box component:

| Entity | Position | Suggested visual |
| --- | --- | --- |
| `Player` | `(0, -7, 0.75)` | Blue cube or capsule |
| `HazardA` | `(-3, 10, 0.75)` | Red sphere or cube |
| `HazardB` | `(0, 16, 0.75)` | Red sphere or cube |
| `HazardC` | `(3, 22, 0.75)` | Red sphere or cube |
| `GameController` | `(0, 0, 0)` | Empty entity |

Optionally add a LyShine UI canvas with one Text element named `ScoreText`.

## Input

On `GameController`, add an Input component and create an `.inputbindings` asset with these event groups:

| Event name | Keyboard suggestion |
| --- | --- |
| `MoveLeft` | `A` and Left Arrow |
| `MoveRight` | `D` and Right Arrow |
| `Restart` | `R` |

## Script

1. Add a Lua Script component to `GameController`.
2. Assign `Assets/Scripts/OrbitalDodge/OrbitalDodgeGame.lua`.
3. Set script properties:
   - `Player`: `Player`
   - `HazardA`: `HazardA`
   - `HazardB`: `HazardB`
   - `HazardC`: `HazardC`
   - `ScoreText`: optional UI text entity
4. Press Play.

## Tuning

Useful script properties:

- `LaneWidth`: distance between the three lanes.
- `BaseSpeed`: starting hazard speed.
- `SpeedIncreasePerScore`: difficulty ramp.
- `StartingHealth`: hit count before game over.
- `CollisionY`: collision forgiveness.
