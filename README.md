# Paintbound

A cel-shaded, anime-style top-down adventure for Android, built in **Godot 4.3**. It is inspired by
handheld Zelda games, with an original world (Canvasia), original characters and an original
wall-merge mechanic.

All art, music and sound are generated in code, so the project has no asset files.

## What's new in 0.8 (painted ground)

- **A new ground shader** (`shaders/ground.gdshader`) replaces the flat checkerboard.
  - A small per-level map of paths, tall grass and water edges is blended smoothly, so dirt roads fade into the grass with ragged, worn edges.
  - The meadows get sunny and mossy patches, clover clumps, bare earth and damp banks.
- **Gentle bumps**: meadows, dunes and snowfields dip and roll a little. This is only visual and never changes where you walk.
- **Ground clutter**, one batch per kind:
  - pebbles and flat stones on the roads
  - clover and tiny wildflowers
  - fallen leaves, mushrooms and twigs under the trees
  - bones and twigs in the desert
- **Each region has its own ground**:
  - wind ripples in the dune sand
  - blue snow drifts with glitter
  - cooled lava crust with glowing seams in the Cinder Forge
  - marble veins and gold inlay in the Sunken Gallery
  - frost on the temple tiles
  - drifted sand in the ruins
  - moss in the keep and crypt
- **Dungeon floors** now mix big slabs, quartered tiles and offset bricks, with hairline cracks and rubble along the walls. Red runner rugs lead in from each entrance, and the Sunken Gallery has a purple one.

## What's new in 0.7 (greener world, better characters)

- **Grass everywhere**: a swaying carpet of grass blades covers every meadow. It is drawn in one batch, so it stays cheap on phones. Each blade is shaded darker at the root, and the colours vary. The dunes get dry grass and the snow gets frosty tufts.
- **Many more tall-grass patches to cut**, and extra trees scattered through the fields.
- **New tree types**: birches, autumn trees (with fallen leaves) and big oaks with roots and undergrowth, alongside the cherry trees.
- **Forest edges**: thick woods now line the borders of the fields and Frostpeak (snowy pines there), so the world no longer ends at a cliff.
- **Better characters**:
  - glossy "angel ring" highlights on hair
  - shaded irises with a bright lower ring, plus flicked lashes and a lower lash line
  - ears, a small smile and a neck
  - mitten hands with thumbs
  - boots with cuffs, a belt pouch, and a shoulder guard for sword users
  - leather gloves and boots for Rook, black ones for Kestrel
  - companions now breathe and blink

## What's new in 0.6 (Act II: "The Unfinished")

- **A new story arc.** After the ending, the **Curator** appears. He was the voice that drove Vaun, and he wants to frame Canvasia so it never changes again.
  - He traps Brushwick in a painting. Brushwick keeps running his shop from inside the frame.
  - He claims Pip as his runaway creation. Pip's past is revealed in the final dungeon.
  - **Dash** the mailman confesses he has been the Curator's courier all along.
  - **Kestrel**, a masked bounty-painter, duels you three times, then unmasks and joins you.
- **Companions who fight beside you:**
  - Mira throws paint bolts.
  - Vaun's blade staggers enemies.
  - Kestrel makes dashing slashes.
- **Three new dungeons and a new region:**
  - **Ashen Dunes**: a desert with an oasis, a lava river and a bandit-camp ambush.
  - **Sandscar Ruins**:
    - a collapsing-floor chase
    - crystal switches you hit across a chasm
    - **Scarabrass**: flip it with the ring as it rears up, then strike its belly
  - **Cinder Forge**:
    - lava walkways and wooden pegs
    - Kestrel's second duel
    - **Anvilos the Molten Golem**: hammer its white-hot foot, then strike the core
    - a **lava escape** after the boss
  - **Sunken Gallery** under Mirror Lake:
    - the Hall of Frames, a boss rematch against an echo of Gelid
    - **the Curator**, with three phases: reflect his bolts, hammer his giant Hand, then parry while the floor falls away
    - a **flood escape** at the end
- **Better combat:**
  - 3-hit sword combos with a lunging finisher
  - hit-stop, screen shake and rumble on hits
  - attack out of a roll for a **roll-slash**
  - **Ink Strike**: burst out of a wall mid-slash
  - every enemy flashes a red **"!"** before it attacks
- **New weapons:**
  - the **Paint Ring**, a boomerang. It stuns enemies, hits far-off switches, cuts grass, fetches items, and can catch fire from a lit brazier.
  - the **Forge Hammer**. Its shockwave stuns enemies, flips shelled ones, breaks rocks and flattens pegs.
- **Tougher fights:**
  - ambush arenas lock you in for waves of enemies
  - gold **champion** enemies
  - **Marshal Moss's bounty board** with five named champions to hunt (Big Gary, Sir Pinchy, Frostbite Fred, Dusty Dave, Anvil Annie)
- A boss camera that keeps the boss in the shot. A scorpion enemy. New music tracks, plus rival, escape and final-battle themes.

## What's new in 0.5 (the Frostpeak update)

- **Frostpeak**: a snowy mountain region north of the Paint Spring. The pass opens once you have the Sunstone. It has:
  - terraces, a frozen lake and falling snow
  - Fjell's cabin and Yuki the ice-fisher
  - yetis that throw snowballs, plus frost slimes, bats and knights
- **Frostpeak Temple**, the fourth dungeon:
  - slippery ice floors, and push blocks that glide until something stops them
  - braziers to light and ice blocks to melt
  - **Gelid, the Frost Knight** (mini-boss): parry him, then hit him while he staggers
  - **the Rimewyrm** (boss): shoot a fire arrow into its mouth as it inhales, then strike
  - the **Prism Blade** as the reward: double sword damage and a rainbow blade
- **Shield**: hold RT to block. Raise it just as a hit lands to **parry**, which staggers the enemy and reflects bolts.
- **Fire and ice arrows** (cost paint):
  - Fire lights braziers, melts ice and burns bushes.
  - Ice freezes water into a slab you can walk on for 16 seconds.
- **Dapple the horse**:
  - Finish Hollis's chicken quest to get her and the whistle.
  - Ride with A to gallop (uses carrots, which refill), shoot with X, and get off with B.
  - Use the whistle item to call her anywhere in the field.
- **30 Lost Hues** hidden in every area. Bring them to Brushwick for rewards at 10, 20 and 30, including a heart piece and a prism outfit.
- **Lyle's archery range** on the south-west hill: 30 seconds of free arrows, and gold targets are worth 3. Scores of 15 or more win ice arrows, and 25 or more wins a heart piece.

## What's new in 0.4 (the "real Zelda" update)

- **A properly 3D world:**
  - Raised plateaus and hills with stone stairs, rocky cliffs, and ledges you can jump down from.
  - Houses with pitched roofs, smoking chimneys and front doors.
  - Taller dungeon walls and a closer camera (or the classic top-down one, chosen in Settings).
  - Walls and trees fade out when they get between you and the camera.
- **Zelda-style controls:**
  - Hold **LT** to lock on to an enemy.
  - Press **B while moving** to dodge-roll. Rolling into trees shakes loot out of them.
  - Press **A at a pot** to lift it, and A again to throw it.
  - Push-block puzzles, floor switches, and rooms that lock until every enemy is defeated.
- **9 new enemies:** club brute, spiked roller, kamikaze ink bugs, teleporting Smudge Mages, water
  spitters, ceiling spiders, mimic chests, grayfang wolves and elite gray knights.
- **New story:** Vaun the Unpainter, Brushwick's lost apprentice, kidnaps Mira and steals both stones.
- **A third dungeon:** the Gray Spire, with a block puzzle hall, a locked arena and an upper
  gallery.
- **A two-phase final boss:**
  - Vaun hides inside one of four paintings.
  - Then he becomes the **Gray Colossus**: hit his back or grapple him.
- **New characters:**
  - **Juniper** the witch sells potions and a bottle.
  - **Old Reel** runs a fishing minigame.
  - **Kiki** the cat merchant sells a Big Quiver, a Big Bomb Bag and the Hero's Charm.
  - **Dash** the mail carrier, plus villagers who wander around.
- **New objects:** crates, barrels, hay bales, market stalls, benches, a well, and hint statues
  that tell you where to go next.

## Story

The Gray Blight is draining the colour from Canvasia. Rook, an apprentice painter with the rare
*Painted Step*, can merge into walls as a living painting. Rook and Pip, a paint sprite, must
recover the **Sunstone** from the Hollow Keep and the **Moonstone** from the Tidewater Crypt to
repaint the world. Behind the Blight is **Vaun the Unpainter**. He kidnaps Mira, steals both
stones, and raises the **Gray Spire**, where the final battle waits.

## Controls

| Action | Controller (Xbox layout: GameSir, Leadjoy...) | Touch | Keyboard |
|---|---|---|---|
| Move | Left stick / D-pad | Floating stick (left half of the screen) | WASD / arrows |
| Sword / talk / open chests | A (hold after a swing to charge a spin) | A | J / Space |
| Merge into a wall / step out | B or RB | B | K / Shift |
| Use item | X | X | L / E |
| Switch item | Y or LB | Y | Q / Tab |
| Lock on (hold) | LT | ◎ (toggle) | F / Ctrl |
| Shield (hold, tap just in time to parry) | RT | ⛨ | R / C |
| Horse: gallop / get off | A / B | A / B | J / K |
| Sword combo | A, A, A (third hit is a lunging finisher) | A | J |
| Roll-slash | A during a roll | A | J |
| Ink Strike (after Vaun teaches it) | A while merged in a wall | A | J |
| Dodge roll | B while moving | B while moving | K / Shift while moving |
| Lift / throw a pot | A at a pot, then A | A | J |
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
5. **Back in the village:** Vaun steals both stones. Climb the **Gray Spire** on the eastern hill:
   - Push both blocks onto the switches.
   - Clear the arena.
   - Merge along the tower wall to reach the Boss Key.
   - Fight Vaun at the summit:
     - Hit the canvas with glowing eyes.
     - When he becomes the Colossus, strike his back or grapple him.
6. **Heart pieces:**
   - The bombable cave north of the bridge.
   - The river island (grapple there).
   - Brushwick's shop.
   - The bombable secret in the crypt hub.
   - The Mirror Lake island (grapple from the pier).
   - The chasm ledge (merge along the cliff).
   - Hollis's chicken quest.
   - The rock ring in the pines (bomb a rock).
   - The frozen pond on Frostpeak (freeze it with ice arrows).
   - The Frostpeak Temple west wing (melt the ice with fire arrows).
   - Lyle's archery range (25 points).
   - Brushwick's Lost Hue reward (20 hues).
7. **Frostpeak** (after the Sunstone, through the pass north of the Paint Spring):
   - Climb to the summit temple.
   - East wing: push the block along the ice lane onto the switch.
   - Beat Gelid (parry, then strike) for the fire arrows.
   - Light both braziers in the hall to open the west wing and melt the ice around the small key.
   - North hall: melt the ice cage around the Boss Key.
   - Rimewyrm: fire arrow into its mouth while it inhales, then sword.

8. **Act II** (visit the village after the credits):
   - Go south past the lake to the **Ashen Dunes**. Beat Kestrel outside the ruins.
   - **Sandscar Ruins**:
     - East wing: get the small key.
     - West: outrun the collapse and grab the **Paint Ring**. Stand on the plate to open the way back.
     - Ring both crystals across the chasm. Get the Boss Key.
     - Scarabrass: ring it as it rears up, then attack its belly.
   - Back in the dunes, Vaun joins and teaches the Ink Strike. Ring the crystal across the lava to open the forge gate.
   - **Cinder Forge**:
     - Cross the lava walkway (avoid the cracked lane) for the **Forge Hammer**.
     - Pound the pegs. Clear the east ambush for the key.
     - Beat Kestrel again to break the seal.
     - Anvilos: wait for a stomp, hammer the glowing foot, then strike the core. Then run from the lava!
   - In the village, Dash confesses and the lake-bridge seal breaks. Enter the **Sunken Gallery**:
     - Kestrel joins after your third duel.
     - The small key is in the east room. Pound the peg, then clear the Hall of Frames for the Boss Key.
     - Ring the crystals to cross the chasm.
     - The Curator: reflect his bolts, hammer the Hand, then parry. Then escape the flood!

## Build the APK

Push to `main` on GitHub. `.github/workflows/android.yml` runs the gameplay tests, exports a debug
APK and uploads it as the **Paintbound-apk** artifact.

## Tests

`godot --headless --script res://tests/run_tests.gd` plays through every system. It has 210 checks:
- merging, sliding over pits and wrapping round corners
- the shop, bombs and secrets
- the grapple brush (to posts and into walls)
- the bow and eye switches
- the knight's shield, ghosts and the spin attack
- keys, doors and chests
- saving and warps
- that every key spot in the overworld can be reached on foot
- the farm quest, the spring, bushes, rocks and the animals
- 3D terrain: stairs, cliffs and ledges
- lock-on, rolling, lifting and throwing, push blocks, switches and locked arenas
- the new enemies
- potions, fishing and Kiki's shop
- the Gray Spire, Vaun's kidnapping of Mira and theft of the stones, and both boss phases
- shield block and parry, horse riding, Lost Hues and the archery range
- Frostpeak and its temple: ice arrows, gliding blocks, braziers, melting ice, Gelid and the Rimewyrm
- Act II:
  - the twist, sword combos, enemy telegraphs and roll-slashes
  - the dunes, ambush waves, the Paint Ring and the Forge Hammer
  - the collapse and lava chases, crumbling tiles and the Ink Strike
  - all three Kestrel duels, Scarabrass, Anvilos and the Curator's three phases
  - the flood escape, Dash's confession, bounties and the finale
- every boss, the ending and the music

## Layout

| Area | Files |
|---|---|
| Core | `main.gd` (Game), `session.gd` (saves and settings), `story.gd` (Act I), `story2.gd` (Act II, bounties), `level_data.gd`, `level_builder.gd` |
| Hero | `player.gd`: movement, sword and spin, items, grapple, wall-merge |
| Characters | `actors.gd`: the anime character builder, NPCs, enemy models; `npc.gd`; `pip.gd` |
| Enemies | `brute.gd`, `spiker.gd`, `inkbug.gd`, `mage.gd`, `spitter.gd`, `dangler.gd`, `mimic.gd`, `wolf.gd`, `vaun_boss.gd` (models in `monsters.gd`), `blob.gd`, `sentry.gd`, `archer.gd`, `knight.gd`, `ghost.gd`, `bat.gd`, `warden.gd`, `wraith.gd`, `scorpion.gd`, `kestrel.gd` (rival); bosses `scarabrass.gd`, `anvilos.gd`, `curator.gd` + `curator_hand.gd`; `foe.gd` is the shared base (champions, telegraphs) |
| Companions | `ally.gd` (Mira, Vaun, Kestrel) |
| Set pieces | `ambush.gd` (enemy waves), `collapse.gd` (collapse / lava / flood chases), `crumble_tile.gd` |
| Wildlife | `animal.gd` (behaviours), `critters.gd` (models), `fish_jump.gd` |
| Puzzles and minigames | `block.gd`, `plate.gd`, `thrown.gd`, `fishing.gd`, `breakable.gd` |
| World | `bush.gd`, `prop.gd`, `chest.gd`, `door.gd`, `bars.gd`, `eye_switch.gd`, `cracked_wall.gd`, `pickup.gd`, `arrow.gd`, `bomb.gd`, `bolt.gd`, `paint_ring.gd`, `peg.gd`, `crystal_switch.gd` |
| UI | `hud.gd`, `dialogue.gd` (live 3D portraits), `menus.gd`, `touch_controls.gd`, `input_setup.gd` |
| Audio | `music.gd`, `sfx.gd` |
| Shaders | `toon.gdshader`, `outline.gdshader`, `water.gdshader`, `foliage.gdshader` (wind), `ground.gdshader` (painted ground) |
