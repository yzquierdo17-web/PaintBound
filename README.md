# Paintbound

A cel-shaded, anime-style top-down adventure for Android, built in **Godot 4.3**. It is inspired by
handheld Zelda games, with an original world (Canvasia), original characters and an original
wall-merge mechanic.

All art, music and sound are generated in code, so the project has no asset files.

## Story

The Gray Blight is draining the colour from Canvasia. Rook, an apprentice painter with the rare
*Painted Step*, can merge into walls as a living painting. Rook and Pip, a paint sprite, must
recover the **Sunstone** from the Hollow Keep and the **Moonstone** from the Tidewater Crypt to
repaint the world.

## Controls

| Action | Controller (Xbox layout: GameSir, Leadjoy...) | Touch | Keyboard |
|---|---|---|---|
| Move | Left stick / D-pad | Floating stick (left half of the screen) | WASD / arrows |
| Sword / talk / open chests | A (hold after a swing to charge a spin) | A | J / Space |
| Merge into a wall / step out | B or RB | B | K / Shift |
| Use item | X | X | L / E |
| Switch item | Y or LB | Y | Q / Tab |
| Pause menu | Start | II | Esc / P / Enter |

Settings can swap A and B. Touch controls hide while a controller is in use.

## Features

- **Wall-merge:** slide along walls as a painting, over pits and water and around corners. It uses
  paint, shown on the meter. Ghosts can still reach you inside a wall.
- **Charged spin attack:** hold A after a swing and release to hit everything around you.
- **Paint Bow:** shoot enemies and eye switches. Arrows drop from grass and enemies, and the shop
  sells them.
- **Ink Bombs:** blow open cracked walls. Bombs and the bag are sold at Brushwick's shop.
- **Grapple Brush:** pulls you to a grapple post across pits and water. Aim it at a wall and you
  zip over and merge straight into it.
- **Overworld:** Canvasia Fields and Brushwick Village. Cut grass for paint drops (the money).
  There's a river island, a hidden cave, a chasm ledge and a full day/night cycle with village lamps.
- **A bigger, livelier overworld (64x48 cells):**
  - **Whispering Pines**, a forest with deer, rabbits and a meadow. The healing **Paint Spring**
    refills your hearts and paint.
  - **Hollis Farm**, with a barn, a turning windmill, a fenced pasture of cows (talk to one for
    fresh milk) and chickens.
  - **Mirror Lake**, with a wooden pier, lily pads, ducks followed by their ducklings, fish
    jumping out of the water and frogs. A grapple-only island hides a heart.
  - **Village canals** with stone banks and bridges, cobblestone roads, lamp posts and signposts.
  - Cherry blossom trees that drop petals, pines, berry bushes you can cut for loot, rocks you can
    bomb, flower beds, and grass that sways in the wind.
  - Birds that take off when you get close, butterflies, fireflies at night, and Biscuit the
    village dog, who follows you around (press A to pet him).
  - **Side quest:** find farmer Hollis's 5 runaway chickens (the ones in red bandanas) and press
    A to catch them.
- **Two dungeons:**
  - The **Hollow Keep** has merge puzzles and the boss **Warden**.
  - The **Tidewater Crypt** has eye switches, grapple islands and water, a bombable secret, and
    the boss **Ink Wraith**, who hides inside the walls like you do.
- **Enemies:** slimes, sentries, imp archers, shield knights (attack them from behind, use a spin
  attack or a bomb), ghosts and bats.
- **NPCs with anime portraits:** Mira (your rival), Grandmaster Brushwick (shop), Gran Sable and
  Tibbs. What they say changes as the story progresses.
- **Shop and upgrades:** ink bombs, arrows, the Paint Flask (a bigger paint meter) and a Piece of Heart.
- **Hearts:** 8 Pieces of Heart make two extra hearts, and each boss drops a Heart Container.
- **Dungeon map and compass:** the pause screen shows explored rooms, and the HUD has a minimap.
- **Saving:** 3 save files with autosave. The title screen shows each file's location, hearts, time
  and stones.
- **Generated music:** a chiptune soundtrack for the title, field, both dungeons, the bosses and
  the ending.
- **Settings:** music and sound volume, vibration, touch button size, A/B swap, graphics quality
  (low turns off shadows and glow and renders at 75%) and an FPS counter.
- **Story scenes:** an intro, an ending with credits, and colour coming back to the world as you
  recover the stones.

## Walkthrough (spoilers)

1. **Village:** cut grass for paint drops, then head north to the Hollow Keep.
2. **Hollow Keep:**
   - Merge across the chasm.
   - Wrap around the stone spine to the key island and get the small key.
   - Unlock the west room. Its chest has the **Paint Bow**, and the room also has the Boss Key.
   - Beat the Warden by baiting it into the pillars.
3. Back in the village, buy **Ink Bombs** from Brushwick. The barrier near the river is gone.
4. **Tidewater Crypt:**
   - The west gallery has the **Grapple Brush**.
   - Shoot the eye on the hub's north wall to open the east bars.
   - Grapple to the key island.
   - Unlock the north hall and get the Boss Key.
   - Fight the Ink Wraith: shoot it when it comes out of the wall, then use your sword.
5. **Heart pieces:**
   - The bombable cave north of the bridge.
   - The river island (grapple there).
   - Brushwick's shop.
   - The bombable secret in the crypt hub.
   - The Mirror Lake island (grapple from the pier).
   - The chasm ledge (merge along the cliff).
   - Hollis's chicken quest.
   - The rock ring in the pines (bomb a rock).

## Build the APK

Push to `main` on GitHub. `.github/workflows/android.yml` runs the gameplay tests, exports a debug
APK and uploads it as the **Paintbound-apk** artifact.

## Tests

`godot --headless --script res://tests/run_tests.gd` plays through every system. It has 59 checks:
- merging, sliding over pits and wrapping round corners
- the shop, bombs and secrets
- the grapple brush (to posts and into walls)
- the bow and eye switches
- the knight's shield, ghosts and the spin attack
- keys, doors and chests
- saving and warps
- that every key spot in the overworld can be reached on foot
- the farm quest, the spring, bushes, rocks and the animals
- both bosses, the ending and the music

## Layout

| Area | Files |
|---|---|
| Core | `main.gd` (Game), `session.gd` (saves and settings), `story.gd`, `level_data.gd`, `level_builder.gd` |
| Hero | `player.gd`: movement, sword and spin, items, grapple, wall-merge |
| Characters | `actors.gd`: the anime character builder, NPCs, enemy models; `npc.gd`; `pip.gd` |
| Enemies | `blob.gd`, `sentry.gd`, `archer.gd`, `knight.gd`, `ghost.gd`, `bat.gd`, `warden.gd`, `wraith.gd`; `foe.gd` is the shared base |
| Wildlife | `animal.gd` (behaviours), `critters.gd` (models), `fish_jump.gd` |
| World | `bush.gd`, `prop.gd`, `chest.gd`, `door.gd`, `bars.gd`, `eye_switch.gd`, `cracked_wall.gd`, `pickup.gd`, `arrow.gd`, `bomb.gd`, `bolt.gd` |
| UI | `hud.gd`, `dialogue.gd` (live 3D portraits), `menus.gd`, `touch_controls.gd`, `input_setup.gd` |
| Audio | `music.gd`, `sfx.gd` |
| Shaders | `toon.gdshader`, `outline.gdshader`, `water.gdshader`, `foliage.gdshader` (wind) |
