# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

Our creature will be a phoenix that lives in a volcanic region. It's source of food will be embers that can be found lying on the ground.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) |
| --- | --- | --- |
| Release Pipeline | Process | When a version tag is pushed, Github Actions updates Github Pages/itch.io, with changes listed in CHANGELOG.md |
| Rival | Systems | Rival blue snake that tries to steal your embers where collision results in death and headon collisions are decided by who is longer |

## Words we use

Each word your project uses, what it means, and where it lives in code. A few are
already here from the starter; keep them accurate as you change things.

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell until run is over | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| ember | what the dragon eats. EMBER_COUNT on the board at a time & never under the dragon | `Session.ember`, `Session.has_ember`, `"ember"` in `PICKUPS` within `tools/build_art.py` |
| growth | cells the dragon still needs to add (after eating) | `Dragon.grow()`, `Dragon._pending_growth`, `Session.GROWTH` |
| score | number of embers eaten during a session | `Session.score` |
| seed | a random number to determine ember placements, same seed places same embers across sessions | `Session.rng`, `Session._init(grid_size, seed_value)` |
| pickup | a model that is neither dragon nor ground | `PICKUPS` in `tools/build_art.py` |
| started | the run begins: set by first arrow key, otherwise nothing moves | `Session.started`, `Session.turn()` |
| over | the run has ended: head hit a wall or a body part. Ticks change nothing once over | `Session.over` |
| crash | head hits solid tile (wall) or body cell | `Session.tick()` |
| restart | spacebar after a crash starts a new session on the board with a new seed | `_restart()` in `app/main.gd` |
| rival | builds the rival's pieces and color palette. the rival is an opponent AI which competes for food | `RIVAL`, `RIVAL_SWAP`, `def rival(build)` in `tools/build_art.py` |
| draw_one | helper function for draw_dragon which now focuses on drawing each dragon | `_draw_one()` in `app/main.gd` |
| controller | decides which way a dragon should face this tick | `core/controllers/controller.gd` |
| steer | AI steering system for the rival | `steer()` in `core/controllers/greedy_controller.gd` |
| room | BFS helps determine if there is room when rival decides to move into a certain area | `_room()` in `core/controllers/greedy_controller.gd` |
| distance | helper function that returns distance for steer | `_distance()` in `core/controllers/greedy_controller.gd` |
| alive | bool status on whether or not they're alive | `alive` in `core/dragon.gd` |
| grow | function that tells whether or not to increase length of dragon | `grow()` in `core/dragon.gd` |
| turn | function that dictates the first turn and starts the run | `turn()` in `core/session.gd` |
| opponent | controllers use this to look around for rival | `opponent()` in `core/session.gd` |
| crashes | determines whether or not they collide with a cell based off is_open() | `crashes()` in `core/session.gd` |

## Where things live

_Where do the rules live, where does drawing happen, and how does an event get from
one to the other in your project?_

## Adding a tile kind

_The steps a teammate would follow, naming your actual files._

1. In `core/board.gd`:
 add a row to `TILES` (e.g. `"lava": {"solid": true}`). Solidity determines if embers can spawn on it and if the phoenix crashes with it.
2. In `tools/build_art.py`:
 add materials to `make_materials()` with `pbr_materials(...)`, each under an unused single letter key. Emission values above 1 will have a strong glow in game. Next, make a builder (e.g. `def build_lava(bm)`) that calls `voxels(...)` with layers. Floor tiles use `below_ground=1` so its top face sits at z = 0. Lastly, register it in `TILES` with the name matching what you entered into `core/board.gd` just now.
3. Run `deno task art`, then `deno task kit` to check a preview of the pieces
4. In `core/board.gd` set some cells to `"lava"`, for example, there within `bordered()`
5. Add a test in `tests/board_test.gd` or `tests/session_test.gd`

## Patterns, and what they bought us

_Each pattern you used on purpose, where it is, and what it made easier (or harder).
Where a SOLID principle explains why it helped (for example, open/closed: a new tile
kind or powerup is added, not edited in), say which one._

## One idea we carried over

_Pick one idea you used earlier this quarter in TypeScript (for example a Command queue,
a core kept apart from the framework, data-driven content, or a boundary gate) and
describe its transfer at three levels:_

- **The problem:** game rules within engine callbacks are difficult to test and future changes often break things.
- _**The practice:** Rules live separate within `core/` with the engine being able to adapt to changes. This also makes creating and running tests easier so you can verify things without having to fully run and manually test the rules.
- _**The mechanism:** how Godot, GDScript, or Blender does it, and what changed from
  TypeScript (what got easier, what got harder, what we had to give up)._

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |
| emission strength survives glTF export: the exporter writes it with `KHR_materials_emissive_strength` | [Emissive](https://docs.blender.org/manual/en/5.2/addons/scene_gltf2.html#emissive) | run `deno task art` then `deno task kit` or looking directly at `art/dragon_kit.glb` |
