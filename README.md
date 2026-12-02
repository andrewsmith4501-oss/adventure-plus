# Adventure Plus

A co-op sandbox adventure for you and your friends: gather, build and craft like a block game, then climb any cliff, glide off any peak and fight your way through puzzles and dungeons. Built with [Godot 4](https://godotengine.org/).

The design lives in the project's design doc. This repository holds the game itself.

## Run it

1. Install **Godot 4.7** (4.7.2 is tested; the standard build, not .NET) from https://godotengine.org/download.
2. Open Godot, choose **Import**, and pick `project.godot` in this folder.
3. Press **F5** (or the play button) to run.

## Play it on an Android phone

The game runs on Android phones as an app. You need an APK (the Android app file), then you install it once. Later versions install over the top and keep your saved world.

**Get the APK.** Each version is attached to the pull request or sent in the project thread as `AdventurePlus.apk`. To build one yourself, see *Build the APK* below.

**Install it (one time setup, about 2 minutes):**

1. Download `AdventurePlus.apk` on the phone (for example by opening the link in Chrome, or from Google Drive).
2. Open it from the download notification, or from **Files > Downloads**.
3. Android asks whether Chrome (or Files, or Drive) may install unknown apps. Tap **Settings**, turn on **Allow from this source**, then go back.
4. Tap **Install**. If Google Play Protect warns that it doesn't recognise the app, tap **More details > Install anyway**. (It's warning because the app is your own and isn't on the Play Store.)
5. Open **Adventure Plus** from your apps. Hold the phone sideways.

**Updating:** download and install the new APK the same way. It replaces the old one and your world is kept. To start fresh, use **New world** on the pause screen.

**The Godot app on your phone** is the Godot *editor* for Android. It can open this project folder too, but it is slow for a game this size and has no on-screen joystick of its own, so the APK is the better way to play.

### Touch controls

| On screen | Action |
| --- | --- |
| Left thumb, bottom left | Move (the stick appears where you touch) |
| Drag on the right side | Look around |
| Jump | Jump. On a wall: leap up. Hold in water to swim up |
| Glide | In the air: open the glider. Tap again to close it |
| Climb | Grab the wall you're facing (on the ground, mid-jump or gliding into it), or let go. Walls are only climbed when you press it; ladders you just walk up |
| Sprint | Hold to sprint |
| Hit | Hold to break a block, tap to attack |
| Place | Place the selected block where the crosshair aims |
| Block | Hold to raise your shield (shows up once you have one) |
| Use | Shows up when you can talk, read, open or push. Taps also move dialogue on |
| Hotbar slots | Tap to choose |
| Map, Bag, Craft, Quest, View, II | Map, inventory, crafting, switch quest, first or third person, pause |

In the inventory you can tap a stack and tap again to put it down, or drag it with your finger to another slot. The **Tap** button switches what a tap does: move a stack, take half (or put down one), or quick-move (armour onto you, between pack and hotbar). Tap outside the panels to drop the stack you hold.

On a computer with a touchscreen the same controls appear when you touch the screen, and hide again when you press a key.

### Graphics setting

The pause screen has a **Graphics** button that steps through the levels:

- **Ultra** (computers): everything in High, plus four-split soft sun shadows out to 150 blocks, screen-space ambient occlusion and light shafts through a thin volumetric haze. Needs the Forward+ renderer, which the game uses on Windows, macOS and Linux.
- **High** (computers and web browsers): the world is lit by the real sun or moon with shadows (two splits, 80 blocks), soft light that wraps around corners, bloom on the sun, glowing blocks and water glints, filmic tone mapping and a light colour grade, and water with see-through shallows, refraction and foam. Loads 10 chunks (160 blocks) around you with anti-aliasing, grass and flowers, and every lantern light.
- **Phone**: no shadows or post effects (the world works out its own light from what is baked into each block), loads 5 chunks, no anti-aliasing or plant tufts, the 3D view at 80% resolution, one nearby lantern light and only nearby blob shadows.

Phones start on Phone, browsers on High, and computers on the best level they can draw. The choice is remembered.

### Build the APK

1. In Godot, open **Editor > Manage Export Templates** and download the templates for your Godot version.
2. Install a Java JDK 17 or newer and the Android SDK (Android Studio installs it), then set both paths in **Editor > Editor Settings > Export > Android**. Godot makes a debug signing key on its own.
3. **Project > Export**, pick the **Android** preset (already in `export_presets.cfg`) and **Export Project** with *Export With Debug* on. It writes `export/AdventurePlus.apk` (64-bit ARM, the kind every recent phone uses).

From the command line: `godot --headless --export-debug Android export/AdventurePlus.apk`.

## Share it with a link

Friends can play without installing anything at **https://andrewsmith4501-oss.github.io/adventure-plus/**. That page has a **Play in your browser** button (PC, Mac, Android or iPhone) and a **Download for Android** button for the app, with install steps. The site is served by GitHub Pages from the `gh-pages` branch, which holds only the built game.

What the web version does differently:

- It is exported with the **Web** preset (in `export_presets.cfg`) without threads, so it runs on any static host, GitHub Pages included, with no special server headers.
- In a phone's browser the game uses its phone setup (on-screen controls, phone graphics, big menus). The first tap makes the page full screen and sideways.
- The world saves in the browser's own storage on that device.
- In a browser, **Esc** lets go of the mouse; the game notices and pauses. Click to lock the mouse again.

### Update the shared page

1. Export the web build: `godot --headless --export-release Web export/web/index.html`.
2. Build the APK (see *Build the APK*; reuse the same signing key so phones can update).
3. On the `gh-pages` branch, replace `play/` with the contents of `export/web/` and `AdventurePlus.apk` with the new APK, then commit and push. GitHub Pages updates in a minute or two.

## Controls

| Key | Action |
| --- | --- |
| Mouse | Look around (the camera orbits behind your character) |
| W A S D | Move |
| R | Climb: grab the wall you're facing (on the ground, mid-jump or gliding into it), or let go. Walls are only climbed when you press it; ladders you just walk up |
| Space | Jump. In the air: open or close the glider. On a wall: leap up |
| Shift | Sprint. On a wall or glider: let go |
| Left click | Hold to break a block, click to attack |
| Right click | Place the selected block, eat the food in your hand, or put on the armour or shield in your hand. On a workbench or furnace: use it. With anything else in hand (a sword, nothing), hold to raise your shield |
| X | Hold to raise your shield, whatever you hold |
| M | Map: drag to move around, scroll to zoom, M or Esc to close |
| 1 to 9, mouse wheel | Choose a hotbar slot |
| F | Talk, read a tablet or a job board, use a Thread Node, open a chest, push a crate (also advances dialogue) |
| C | Crafting: the workbench you stand by (3 by 3 grid), or your inventory's 2 by 2 grid |
| E or I | Inventory (see **Inventory and crafting** below) |
| M | Map. Pick a waystone in the list (or click one twice on the map) to travel there |
| Q | Switch which quest is shown on screen |
| J | Journal: everything you've learned about the world (also on the pause screen) |
| 1 to 4, or W/S then F | Pick an answer when someone asks you to choose (or a merchant's trade) |
| V | Switch between third and first person |
| Esc | Pause (music and sound volume are on the pause screen). Pausing also saves |

### Controller

Any Xbox, PlayStation or Switch controller works (USB or Bluetooth, on a computer or an Android phone). The game switches to the controller as soon as you press a button on it, and the help, prompts and quest hints then name its buttons (Cross/Circle/Square/Triangle on a PlayStation pad, for example). Pressing a key, moving the mouse or touching the screen switches back.

| Button (Xbox / PlayStation) | Action |
| --- | --- |
| Left stick | Move. Click it to sprint until you stop |
| Right stick | Look around. Click it to switch between third and first person |
| A / Cross | Jump. In the air: open or close the glider. On a wall: leap up. Moves dialogue on |
| B / Circle | Hold to sprint. On a wall or glider: let go. In menus: back |
| X / Square | Talk, read, use, open a chest, push a crate |
| Y / Triangle | Climb: grab the wall in front of you (also mid-jump or gliding), or let go |
| RT / R2 | Hold to break a block, press to attack |
| LT / L2 | Place the selected block. With anything else in hand, hold to raise your shield |
| LB, RB / L1, R1 | Choose a hotbar slot |
| D-pad | Up: switch quest. Down: switch camera. Left: crafting. Right: inventory |
| View / Create | Map (sticks move it, triggers zoom, Y finds you) |
| Menu / Options | Pause |

In menus the D-pad or left stick moves between buttons and A presses. In the inventory the D-pad moves a highlight over the slots (and the recipe book, and the crafting output): A picks up or puts down a stack, X takes half or puts down one, Y quick-moves a stack, LB shows or hides the recipe book, RB turns its page, View drops the held stack, and the bin is below the hotbar. On the map, D-pad left and right pick a waystone and A travels there.

## What's in the game

**The story.** The world is Tessaren, woven on the Heartloom by seven gods, the Weavers: Duun (stone), Maru (sea), Solenne (sun and forge), Aeron (wind), Ilvy (the wild green) and Hessa (hearth and home), and Caedrith, who tied off every ending until he decided the woven world was a cage and began to cut. Three hundred years ago the High Loomwright Orsolya Vane bound him beneath the Heartloom with the Last Knot, and the Loom stopped. Now the knot is slipping, the Fray is spreading, and you are a Mender, someone who can see the threads and tie them again. The whole setting (pantheon, history, peoples, factions, every realm) is written up in the project's lore bible.

**The Seventh Thread.** The main lore quest, once the Windworn Hollow is restored. Bryn tells you the Hollow's thread was cut, not frayed, and the story of the Weavers. Read the Galeborn carving by the Hollow's Node, the Hearthfolk prayer on the shrine's high ledge and three inscriptions in ruins out in the wild lands. Then Sable, a Shearbearer of the Knotless, waits at the Stilling Stones south-east of camp and offers you Caedrith's own Shears: take them and cut the knot's anchor, or refuse and retie it. Either way you go down into the Sanctum of the Six Knots, walk its six plates in the order the world was woven (the hymn by the door names the Weavers by title, the tablets above the plates by name; a wrong step turns them all dark), defeat the three frayed guardians that wake in the Heart of the Knot behind the door (your compass then points at the Node, which glows inside a cage of threads you can see into) and face the Thread Node. Retie it for one more heart and Bryn's Mender's Needle (5 damage), or cut it for a bigger stamina ring and keep the Unweaver's Shears (7 damage). Bryn, Wren and Sable each react to what you chose.

**The Journal.** Press **J** (or **Journal** on the pause screen) to read everything you've learned: what people tell you, every carving and inscription, and Orsolya Vane's journal, whose five pages are in the five lost caches (always in order, whichever cache you open first). Every ruin court and watchtower in the wild lands has a carved inscription about its realm, three different ones per biome. Townsfolk, monsters and Knotless camps add eleven more about the peoples, the kingdoms and the creatures. 47 entries in all; they're saved with your world.

**Hearthvale.** The starting valley: meadows, a river, low terraced cliffs and a camp where Bryn, an old Loomwright scholar, gives you the first quest.

**Gale Steppes.** A high windswept plateau behind a cliff wall, with mesas, Needle Rock (the Sky Shard sits on top) and pale blue Skyglass to mine. Gusts sweep across it every so often: you hear a whistle first, then the wind shoves you and drains stamina while you climb.

**The Windworn Hollow.** The first small dungeon, built into the great mesa. Its walls are Loomstone, which can't be mined or climbed. A sealed door needs weight on two pressure plates at once, then a tall wind shaft needs you to ride an updraft vent with your glider up to the Thread Node. Restoring the Node opens the roof so the wind carries you out.

**Quest: The Stilled Wind.** Talk to Bryn, craft a Leaf Glider, climb into the Steppes, find and solve the Hollow, and return. The reward is the Updraft Vent: a block you craft from stone and Skyglass and place anywhere to make your own glide routes. Side goals: defeat a Thornling, take the Sky Shard, glide far, build a vent.

**Wren and the bridge.** Wren, a tinkerer, is stuck with a cart by the river north-east of camp. Build a dry bridge across the river near the two red flag posts (any blocks and any height, as long as each step is at most one block) and Wren crosses it, moves to camp and sets up a workbench. The reward is the recipes for ladders and spring pads.

**Workbench and new blocks.** Craft a workbench from 4 planks in a square. Its 3 by 3 grid makes tools, weapons, shields, armour and furnaces; Stone Bricks, Thatch and Lanterns fit in your pocket grid. After Wren's quest you can also make Ladders (climb without using stamina, and they stick to anything, even Loomstone) and Spring Pads (step on one to be flung about six blocks up; open your glider at the top).

**The Hearthroot Shrine.** A Loomwright shrine built into the hills south-east of camp, across the river. Three rooms: push a crate onto a heavy plate, then get two crates onto two plates in the crate hall (a tablet slides the crates back if one gets stuck), then build your way up a smooth Loomstone ledge to restore the Thread Node. The reward is a Stamina Vessel (a bigger stamina ring).

**Lost caches.** Five chests hidden around the island, with riddles on a tablet by the camp fire: on a lonely mesa, on a meadow floating above the cliffs (you'll need vents or spring pads), in a glowing cave under the western hills, on the far south-east mesa and on the northern beach. They hold materials plus a Heart Vessel (one more heart) and Gale Wings (a faster glider that sinks more slowly).

**The wild lands.** The island is no longer the edge of the world. Past a short stretch of sea (swim, glide or build a bridge) an endless world goes on in every direction, the same every game because it comes from a fixed seed. It is made of biomes, each with its own name banner and music: the Open Sea, Sunmeadow Plains, Bramblewood forests, the Amber Dunes (cacti and Skyglass), the Rustrock Badlands (striped clay cliffs), the Frostpine Wilds (snowy pine woods) and the Frostspine Peaks (mountains with snow caps). Out there you'll find Loomwright ruins and watchtowers, and floating isles to glide up to, each with a chest of building materials. New blocks: Snow, Clay and Cactus. The world loads in 16 by 16 chunks on background threads as you travel, about 160 blocks around you, and anything you build or dig out there is kept when you walk away. Thornlings follow you out, too. Use the compass's Camp marker to find your way home.

**Saving.** Your world saves itself: every 45 seconds while you play, whenever you pause, and when you close the game window. Next time you start, the button says **Continue** and you pick up right where you were, with every block you placed or dug (on the island and out in the wild lands), your inventory, hearts, stamina, wings, quests, caches and puzzle doors as you left them. **New world** on the start or pause screen erases the save and starts over (it asks twice). Only what you change is saved, so the file stays small; the rest of the world grows back from its seed. On Windows the save is in `%APPDATA%\Godot\app_userdata\Adventure Plus\world.save`.

**Caves and ores.** The hills and mountains of the wild lands are riddled with caves: winding tunnels that break out on hillsides and, deeper in, wide caverns. They always stay above the sea, so they are dry. Underground spaces are shaded darker the lower their roof, so caves feel like caves (the Hollow and the shrine keep their light). The stone holds ore, drawn as stone with coloured flecks: **coal** in clumps near the surface, **iron ore** a little deeper (needs a Stone Pick), and rare glowing **Sunstone** deep under hills and mountains (needs an Iron Pick). Ore is in the island's stone too. Build a **Furnace** (8 stone, at a workbench), smelt **Iron Ingots** there from iron ore and coal, then forge an **Iron Pick** (mines everything much faster), an **Iron Sword** (4 damage) and a **Sunstone Sword** (6 damage). Coal and a stick also make lanterns. New side goals: find a cave, smelt iron, forge an Iron Pick, mine Sunstone.

**Map.** Press **M** (or **Map** on a phone) for a map that fills in as you explore. Everything within about 40 blocks of you is drawn from above as you go, in the colours of the ground (grass, sand, snow, stone, trees, water shaded by depth, hills with light and shadow); places you have never been stay dark. Climb or glide high and you see further (up to 70 blocks); underground you only map what is close. It marks you (an arrow pointing the way you face), the camp, your quest's next stop, and places you've found: the Windworn Hollow, the Hearthroot Shrine, Needle Rock and Wren. Drag to look around, scroll or pinch to zoom, and **Find me** jumps back to you. The explored map is saved with your world, chunk by chunk, so the endless wild lands only cost what you've seen.

**Shields.** Make a **Wooden Shield** (6 planks, 1 stick) or an **Iron Shield** (6 iron ingots, 1 plank) at a workbench, and put it in the **shield slot** in your inventory (or hold it and right click). It is worn on your back. Hold **right click** (with a sword or empty hand; with a block in hand right click still places it), **X**, or **Block** on a phone to raise it: you turn to face where the camera looks and walk at half speed, and can't attack or sprint. Hits from the front are blocked: no heart lost, the Thornling bounces back, and it costs stamina instead (22 for wood, 11 for iron). Raise the shield just as a hit lands (within 0.3 seconds) for a **perfect block**: it costs nothing and stuns the Thornling for a moment, a good time to strike. Hits from the side or behind still get through, and if a block costs more stamina than you have, your guard breaks. New side goals: block a Thornling, and land a perfect block.

**Towns and kingdoms.** The wild lands are full of people now. Villages stand all over them (one in most 144-block squares): a ring of houses round a hearth fire, with paths to every door, lantern posts, a job board, chickens, and sheep or goats. Each village belongs to one of the three peoples of Tessaren, and looks like it: the **Hearthfolk** of the plains and forests (plank houses with thatch roofs), the **Sunwrought** of the dunes and badlands (red clay houses with flat roofs and a furnace inside) and the **Frostfolk** of the snowy pines (log cabins with snow on the roof). Rarer and much bigger are the **capitals**, the seats of the kingdoms: brick walls with battlements, corner towers with flags, a gate, a street of houses, two market stalls and a keep with a great hall, a red carpet and a throne, where the queen, king or jarl holds court. Every village within reach of a capital belongs to its kingdom (the Kingdom of Rushford, the Dominion of Emberforge, the Jarldom of Rimeholt...), and its guards wear the kingdom's colours. Walking into a town shows its name and its kingdom. Towns are safe: no monsters appear near them, and guards strike any that come close.

**Townsfolk.** Everyone has a name, and their own face and clothes. Villagers wander round the hearth and chat when you talk to them (**F**): about their people and the Weavers, and about places nearby, which they mark on your map (with a question mark until you have been there). Guards tell you about their monarch and warn you about the nearest den. Each town has:
- an **elder** (a **steward** in a capital) who stands by the job board and hands out **jobs**: bring them some logs, wool, coal, hide or iron; defeat a few of the monsters that trouble the roads; or clear out a monster den or a Knotless camp nearby (the compass and map point to it). The job is shown as a quest. Go back when it's done to be paid in **Silver Marks**, plus something useful. Reading the job board does the same as asking the elder. One job at a time; you can give one up.
- a **merchant** who sells two things and buys one, for marks: roasts, lanterns, wool, iron, coal, Skyglass, Sunstone, shields, an Iron Axe, and so on, depending on the people.
- in a capital, the **monarch**, who gives a royal task (usually: clear a lair) for a bigger reward, and makes you a Knight of the realm with a **Heart Vessel** the first time (up to four kingdoms).

**Monster dens and Knotless camps.** Between the towns are mounds of rock with a dark room inside: Bramble Dens in the forests, Skitter Nests in the dunes, Wolf Dens in the pines and Husk Pits in the badlands and mountains, each guarded by three or four of its monsters and with a chest at the back. Knotless camps are three red tents round a fire with banners, held by three Knotless Cutters and a Shearbearer, with a chest and a note from the cult (four different notes, which go in your Journal). Beat every guardian and the lair is **cleared** for good (it says so on the map). Wherever you are on land, there's usually a town, den, camp or ruin within about 70 blocks.

**Animals.** Sheep, cows, deer, boars, rabbits, goats and chickens wander the lands that suit them (deer and boars in the forests, goats on the mountains and badlands, white rabbits in the snow...), and graze, dipping their heads. They run if you get close or hit them. Boars fight back. They drop **Raw Meat**, **Hide**, **Wool** and **Feathers**.

**Monsters.** Each land has its own: **Dune Skitters** (fast, low scorpion-like crawlers) in the desert and badlands, **Rime Wolves** in packs in the pines and mountains, slow and tough **Rustback Husks** (rusted stone giants that hit for a whole heart and drop iron ore) in the badlands and peaks, **Bramble Brutes** (big cousins of the Thornlings) in the forests, and patrols of **Knotless Cutters** on the plains. At night more come out, and **Fraylings**, drifting wraiths of loose thread, float out of the dark everywhere, even on the island; morning light pulls them apart. They drop **Frayed Thread**. The Thornlings still follow you everywhere too. Creatures come and go around you as you travel, so there is always something nearby.

**Axes.** Make a **Wooden Axe** (3 planks, 2 sticks) or a **Stone Axe** (3 stone, 2 sticks) anywhere, or an **Iron Axe** (3 iron, 2 sticks) at a workbench. Axes chop logs, planks, workbenches, ladders, leaves and cactus several times faster than bare hands, and chopping the **bottom log** of a tree fells the whole tree: the trunk and the crown of leaves come down at once and the logs (and some leaves and sticks) go into your pack. (Log posts and walls without leaves on top don't fall.) Axes also make good weapons, hitting harder than a sword of the same material (Iron Axe 5) but swinging slower.

**Food and armour.** Eat with **right click** (or Place on a phone, LT on a controller) while holding food: **Raw Meat** heals half a heart, a **Roast** two hearts. Roast meat in a furnace. Armour is below.

**Inventory and crafting.** The inventory works like a block game's. At the top are four armour slots (head, chest, legs, feet) beside a figure of you wearing them, your armour points, the **shield slot**, and a 2 by 2 crafting grid with its output slot; below are the three rows of your pack and the hotbar. Stacks hold up to 64 (tools, weapons, armour and shields 1 each).
- **Click** picks up a stack and puts it down (merging with the same kind, or swapping). **Right click** takes half, or puts down one. **Drag** a stack from one slot and let go on another to move it. Holding a stack, **drag across slots** to share it out evenly (right button: one in each). **Double click** gathers every stack of that kind onto the one you hold. **Shift-click** quick-moves: armour onto you, the shield into its slot, ore and fuel into a furnace, and between the pack and hotbar. Click outside the panels to drop the held stack on the ground (walk over it to pick it up again); the bin throws things away.
- **Crafting is shaped:** lay the items out on the grid in the recipe's shape and the result shows in the output slot. Click it to take one, shift-click to craft as many as you can. Things up to 2 by 2 (planks, sticks, a workbench, lanterns, thatch, bricks, a vent) fit in your pocket grid; tools, weapons, shields, armour, a furnace, a glider, ladders and spring pads need a **workbench** (use it, or press C next to it) for its 3 by 3 grid. Shapes can be mirrored.
- The **recipe book** on the left lists every recipe you know: green ones you can make now, red ones you're short of, dim ones that need a workbench. Hover for what it takes; click one to lay it out on the grid from your inventory (shift-click: as many as you can).
- A **furnace** (8 stone in a ring) has an input, a fuel slot and an output. It smelts one item every 4 seconds while fuel burns, and keeps going when you walk away: iron ore into iron ingots, raw meat into roasts, logs into coal. Coal burns for 8 items, a log or planks for 1.5, a stick for half. Breaking a furnace gives back what's in it.
- Closing the inventory puts the held stack and anything left on the grid back in your pack.

**Armour.** Each material has a helmet (5), chestplate (8), leggings (7) and boots (4), in the classic shapes: **Hide** (1+3+2+1 = 7 points), **Iron** (2+6+5+2 = 15) and **Sunstone** (3+8+6+3 = 20). Put a piece in its slot, shift-click it, or hold it and right click. Every armour point takes 4% off the damage of a blow (a full Iron set 60%, full Sunstone 80%); what's left over carries over, so small hits add up. The armour bar under your hearts shows your points, and the armour shows on your character. Older saves: Hide and Iron Armour from before became a Hide Tunic and an Iron Chestplate, and the best one is put on.

**Waystones (warp points).** Loomstone pillars with a floating crystal stand across the world: one by every village's and capital's hearth, six on the island (camp, Wren's ford, the shrine, the Steppes, the Hollow, Needle Rock) and lone ones on paved squares out in the wild lands, about one every 200 blocks. Walk up to one to **wake** it (the crystal lights up). Then open the **map** from anywhere and pick it in the Waystones list, or click it twice on the map, to travel there. Sleeping waystones you have seen show as hollow diamonds on the map. Using a waystone (F) opens the map too.

**Compass and icons.** A compass strip at the top of the screen shows which way you face, with a white marker for camp and a gold marker for your tracked quest's next stop. In the hotbar, inventory and crafting list, blocks and block items are 3D pictures rendered from their real models (a lantern looks like a lantern, a workbench like a workbench), and tools and materials are pixel-art sprites.

**How things look.** Every block has a painted 16 by 16 pixel texture: grass with a green fringe over dirt, stone with cracks, bark and tree rings, planks, bricks, thatch, ores with coloured flecks (Sunstone's glow), snowy and dry grass, Loomwright stone and more. Lanterns, chests, workbenches, spring pads, flags, the riddle tablet, cacti and the Sky Shard are drawn as small models instead of cubes (they still fill their block for walking and climbing). Whatever you hold is shown in the hero's hand as its 3D model: blocks in the palm, a lantern carried by its handle, and swords, picks and other items as thick pixel-art shapes. Breaking a block pops its item out, and it flies to you. Meadows grow grass tufts, ferns and flowers that sway in the wind (dry tufts on the Steppes, dead bushes on sand); they are only for looks and never get in your way. The hero, Bryn, Wren and the Thornlings have faces, belts, boots, gear and soft shadows under their feet.

**Light and the time of day.** Days pass: the sun rises, climbs and sets in gold (daytime lasts about 18 minutes and the night about 5), then the moon and stars come out and the world turns blue and dim, but never too dark to play. The sun and moon light the world for real: trees, houses, cliffs and you cast shadows, faces turned from the sun fall into soft shade, and the sky light fills the shade with blue. The sky is a deep gradient with a round sun and a halo, and painted clouds lit by the sun, with bright rims and gold undersides at sunrise and sunset. Distant land fades into the sky's colour. On Ultra, sunbeams slant through a thin haze. Caves keep the sun out even far from you. The time of day is saved with your world.

**Water.** The sea and rivers roll with waves, reflect the sky, catch the sun in bright glints, and are clear and green-blue in the shallows (you see the sand and stones under them, bent by the waves), deepening to blue further out, with little squares of foam where the water meets land.

**Effects.** Blocks burst into bits as you dig and break them, dust puffs when you land hard or sprint, swords leave a trail through the air, blows strike sparks (gold on a perfect block), beaten Thornlings burst into leaves, and you splash when you hit water. The air is alive: pollen drifts on the breeze by day, fireflies come out at night, dust hangs in caves, and wind streaks rush past while you glide. Grass bends as gusts roll across the land.

**Characters.** People and creatures have soft, painterly lighting with a cool rim of sky light so they stand out. The hero leans into a run, bobs with each step, breathes when standing still, keeps their head steady and looking where you look, squashes a little on a hard landing, and wears a red scarf that streams behind in the wind (and flaps hard while gliding).

**Lantern light.** A lantern lights the blocks around it: light spreads about 10 blocks, fades with distance, bends around corners into tunnels but never shines through rock. Caves are now properly dark, so bring lanterns. The light is worked out once when a lantern is placed (or a block near one changes) and stored in the world's shape, so dozens of lanterns cost nothing per frame, and because lanterns are blocks it all comes back when you load a save. The hero, villagers and Thornlings near a lantern are lit by it too, and holding a lantern lights the area around you as you walk. The camp has lanterns by Bryn's door and one hanging inside.

**Audio.** Footsteps that match the ground, block, combat, glider, puzzle and quest sounds, ambience for each area and a music track for Hearthvale, the Steppes, the Hollow and the shrine. Everything is generated by `tools/make_audio.py` and released as CC0; see [assets/audio/CREDITS.md](assets/audio/CREDITS.md).

## Project layout

| Path | What it is |
| --- | --- |
| `main.tscn` | Entry scene; everything else is built from code for now |
| `scripts/game.gd` | Sets up the scene; items, inventory slots, crafting grids, furnaces, armour, quests, dialogue, the Hollow and shrine puzzles, chests, gusts, vents, block interaction, mining and saving |
| `scripts/crafting.gd` | The shaped recipes, matching a grid to a recipe (mirrored too), smelting and fuel |
| `scripts/invscreen.gd` | The inventory, workbench and furnace screen: slots, figure, recipe book, mouse clicks and drags, controller navigation |
| `scripts/warps.gd` | Waystones: where they are, waking them, their crystals, map markers and fast travel |
| `scripts/world.gd` | Voxel data, Hearthvale and Gale Steppes terrain, the Hollow, the shrine, the ford, the floating isle, the cave, the endless wild lands (biomes, ruins, villages, capitals, monster dens and Knotless camps, caves and ores, chunk streaming on worker threads), saved edits, chunk meshes, collision and raycasts |
| `scripts/player.gd` | The hero: movement, climbing, gliding, updrafts, footsteps, animation and the camera |
| `scripts/npc.gd` | Bryn, Wren and Sable |
| `scripts/lore.gd` | The world's lore: every carving, inscription and journal page, the Journal, Sable and the choice, the Sanctum's hymn plates and guardians, and The Seventh Thread |
| `scripts/thornling.gd` | The Thornling enemy |
| `scripts/realm.gd` | The living world: town and kingdom names, townsfolk (wandering, talk, rumours, trading, jobs, the monarch's royal tasks), dens and camps waking up as you come near, animals and monsters around you by land and time of day, guards, map markers and saving |
| `scripts/creature.gd` | Every animal and monster: their sizes, tempers and drops, their blocky bodies, and how they wander, graze, flee, hunt, leap and bite |
| `scripts/art.gd` | How things look: paints the block textures, the block models (lanterns, chests...), item models and the terrain (lit and phone looks), item, character and water shaders |
| `scripts/atmos.gd` | The sky shader, sun and moon, time of day, fog, and the graphics levels (shadows, bloom, tone mapping, ambient occlusion, light shafts) |
| `scripts/fx.gd` | Particles and trails: block bits, dust, sparks, splashes, sword trails, pollen, fireflies, cave dust and glide wind |
| `scripts/audio.gd` | Sound effects, ambience and music with cross-fades |
| `scripts/hud.gd` | Hearts, stamina, hotbar, quest panel, dialogue, banners, toasts and menus |
| `scripts/map.gd` | The map: paints explored columns into per-chunk pictures, saves them, and draws the map screen |
| `scripts/touch.gd` | On-screen controls for phones: move stick, look drag and buttons, with every finger tracked |
| `scripts/pad.gd` | Game controller support: sticks, buttons, triggers, menus, inventory and map, and the button names for prompts |
| `export_presets.cfg` | The Android export (signed debug APK, 64-bit ARM, landscape) |
| `assets/audio/` | Generated sounds and music (CC0) |
| `tools/make_audio.py` | Regenerates every sound |
| `tests/playtest.gd` | Scripted playthrough of every quest with checks and screenshots |
| `tests/underground.gd` | Checks saving and loading (island and wild edits, inventory, quests, puzzles), caves, ores, smelting and New world |
| `tests/visuals.gd` | Checks item models and icons, lantern light in a cave (and after saving and loading, and with many lanterns), and takes screenshots of the scenery and characters |
| `tests/touch.gd` | Sends pretend finger touches: stick, look, every button, hotbar taps, inventory tap modes, phone graphics, and screenshots at a phone's shape |
| `tests/pad.gd` | Sends pretend controller input: moving, looking, every button and trigger, the inventory, crafting, map, dialogue, pause and knocked-out screens, and the button names for Xbox, PlayStation and Switch pads |
| `tests/crafting.gd` | Checks recipe shapes, stack sizes, every kind of inventory click and drag (with real mouse events too), the 2 by 2 and workbench grids, the recipe book, furnaces, armour slots and damage, the shield slot, waystones (island, towns, wild, waking, travel) and loading old saves |
| `tests/map_shield.gd` | Checks the map filling in, opening and zooming, the shield recipe, blocking from the front only, perfect blocks, the guard breaking, the Map and Block buttons, and both surviving a save |
| `tests/beauty.gd` | Screenshots of the camp, meadow, Steppes, river, sea, a sunset and a night at any graphics level (`-- ultra`, `-- high`, `-- phone`), for comparing the look |
| `tests/lore.gd` | Plays The Seventh Thread both ways: Bryn's story, carvings and inscriptions, Sable's choice, the hymn plates (and a wrong step), the guardians, the Node, the Journal, Orsolya's pages, saving and loading |
| `tests/realm.gd` | Checks the living world: how many towns, capitals, dens and camps there are and how far apart, a village's hearth, board, houses and people, talking, trading, a job from start to pay, a capital's walls, gate, guards and monarch, a royal task (clearing a den), a Knotless camp, animals by day and monsters and Fraylings by night, a wolf attack, axes, felling a tree, food, armour and saving; screenshots of every kind of creature and town |
| `tests/wild.gd` | Checks the wild lands: every biome appears, chunks stream in fast enough to glide, edits survive leaving, ruins have chests |
| `prototype/web/index.html` | The original browser prototype, kept for reference |

## Next steps

1. Two-player networked movement (co-op)
2. Light from lanterns and torches underground, and cave creatures
3. A Steppes enemy and a boss for the Hollow
4. More shrines and field puzzles, and day and night
