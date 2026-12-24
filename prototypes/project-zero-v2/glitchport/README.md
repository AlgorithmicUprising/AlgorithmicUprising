# Project Zero V2 · Glitchport free skate

A full-footprint, standalone city build. Load `project.godot` in Godot 4.7.2
and press F6 with `city.tscn` open, or F5. This lives outside the production
`open-world/` tree, makes no changes to campaign saves, and does not publish Pages.

## Ride

- **WASD / arrows:** accelerate, brake and steer. **Shift:** boost.
- **Space:** tap or hold and release to ollie. **F:** kickflip. **G:** hold to catch a nearby rail.
- **Gamepad:** left stick, right/left trigger, A to ollie, X to flip, Y to catch a rail.
- **M:** district and route map. **O:** overview camera. **L:** cycle lighting. **R:** reset to the last grounded spot. **H:** rail assist.

Follow the district signs and the map in either direction. The loop is just under
3 km: the Yard and Rust Avenue → Glass Row → the Spokes → Old Line → the Mast →
Brownout Flats → Cold Row → the Spire → river return. Each district has a low,
technical and high line (24 total), with an Old Line surface bypass and a
Flats-to-Rust shortcut. The Yard has the Dawn Bowl; Old Line is below the
surface road; the Mast climbs to a transmitter and the Spire has a spiraling
service ramp. Geometry is authored by the district and route registry, then
generated deterministically. There are no level-transition resets.

## Rust Avenue playtest

Ride through the Yard’s south gate and turn east onto Rust Avenue. The middle
of the street goes straight to Glass Row. For the optional transfer, take the
bank on the outer lane, hold Space up the bank and release on the flat lip.
The roof descends back to street level at its east end. If you miss, steer
toward the center lane at the STREET EXIT sign. Return west through the same
public gate. The keyboard regression runs with:

```sh
godot --headless --fixed-fps 60 --path . --script res://tests/rust_avenue.gd
```

## Route IDs and recovery

Use `city_plan.gd` for preview coordinates. Brownout Flats retains the district
ID `stillwater_flats`; `district_index("brownout_flats")` resolves to that same
district. The route IDs append `/low`, `/technical`, or `/high` to the canonical
district ID. Each route names its junction at both ends, a clearance point on
the line, and its district recovery pad. A free-skate fall below the city
returns the rider to the pad nearest their last grounded district. Practice
uses its own in-memory checkpoint.

On Dawn Line, follow the map past the street side of the bowl ramp. The mapped
line clears the ramp lip in both directions. The bowl and road meshes retain
their original layout.

## Optional approved rider

The clean checkout works with a geometric test rider. To use the exact Placket
asset from [draft PR #80](https://github.com/AlgorithmicUprising/AlgorithmicUprising/pull/80),
obtain [its animated GLB](https://github.com/AlgorithmicUprising/AlgorithmicUprising/blob/a9ea8e1b897288e54022ea3b33942d00007f55bf/prototypes/project-zero-v2/fony/Godot-Preview/assets/Fony-Placket.glb)
and run `sh tools/stage-fony.sh /path/to/Fony-Placket.glb` before opening the project.
If Fony is checked out beside this project at `../fony`, the argument is optional.
The motion controller checks for that asset and seeks its authored kickflip
during the physics jump. This is not the production character/animation integration.
See the asset PR for its source and credits.

## Verification

```sh
godot --headless --editor --path . --import
godot --headless --path . --fixed-fps 60 --script res://tests/traverse.gd -- --no-player
godot --headless --path . --fixed-fps 60 --script res://tests/rider_move.gd -- --no-player
```

The traversal test checks pavement along both bypasses, every city link and all
24 local lines, then moves the real rider collision body around both directions
of the complete lap and all local lines. It is a path-following collision sweep,
not an unattended human-equivalent playtest. The rider test drives the movement
input and checks that an actual kickflip scores on landing.

For the web preview, export the Web preset to a folder outside the repo
(requires matching Godot export templates), serve it over HTTP, then open it.
No exported binaries or generated caches are tracked in this branch.

## Scope boundary

This implements the connected city geometry, district landmarks, return paths,
collision, free-skate presentation and baseline tricks. It is not a production
world art pass or the campaign: the route labels carry the design intent, but
bespoke district art, interiors, residents, campaign gates and the rest of the
move list are not complete here. Native gamepad input is wired; physical
controller playtesting, mobile performance, streaming and pack integration
remain unverified. There is no claim of Cyberpunk-level fidelity.
