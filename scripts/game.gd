extends Node3D
## Adventure Plus: builds the world, the hero, Bryn, Wren, the Thornlings
## and the HUD, and runs items, crafting, quests, the Windworn Hollow and
## Hearthroot Shrine puzzles, hidden caches, Gale Steppes gusts, updraft
## vents, spring pads, block interaction and audio.

const World = preload("res://scripts/world.gd")
const Player = preload("res://scripts/player.gd")
const Thornling = preload("res://scripts/thornling.gd")
const Hud = preload("res://scripts/hud.gd")
const Audio = preload("res://scripts/audio.gd")
const Npc = preload("res://scripts/npc.gd")
const TouchControls = preload("res://scripts/touch.gd")
const GamepadControls = preload("res://scripts/pad.gd")
const Art = preload("res://scripts/art.gd")
const MapData = preload("res://scripts/map.gd")
const Atmosphere = preload("res://scripts/atmos.gd")
const Fx = preload("res://scripts/fx.gd")
const Lore = preload("res://scripts/lore.gd")
const Realm = preload("res://scripts/realm.gd")
const Creature = preload("res://scripts/creature.gd")
const Crafting = preload("res://scripts/crafting.gd")
const InvScreen = preload("res://scripts/invscreen.gd")
const Warps = preload("res://scripts/warps.gd")

var items := {
	"dirt": {"name": "Dirt", "color": Color("865e3b"), "block": World.DIRT},
	"stone": {"name": "Stone", "color": Color("868890"), "block": World.STONE},
	"sand": {"name": "Sand", "color": Color("ddcb8f"), "block": World.SAND},
	"log": {"name": "Log", "color": Color("6b4a2b"), "block": World.LOG},
	"leaves": {"name": "Leaves", "color": Color("3e8538"), "block": World.LEAVES},
	"planks": {"name": "Planks", "color": Color("c79e61"), "block": World.PLANKS},
	"skyglass": {"name": "Skyglass", "color": Color("9fccfa"), "block": World.SKYGLASS},
	"vent": {"name": "Updraft Vent", "color": Color("dcf4ff"), "block": World.VENT},
	"workbench": {"name": "Workbench", "color": Color("a8794a"), "block": World.WORKBENCH},
	"ladder": {"name": "Ladder", "color": Color("b88a52"), "block": World.LADDER},
	"spring": {"name": "Spring Pad", "color": Color("8cf29e"), "block": World.SPRING},
	"bricks": {"name": "Stone Bricks", "color": Color("a3a09c"), "block": World.BRICKS},
	"thatch": {"name": "Thatch", "color": Color("d6b860"), "block": World.THATCH},
	"lantern": {"name": "Lantern", "color": Color("ffd680"), "block": World.LANTERN},
	"stick": {"name": "Stick", "color": Color("a07a48")},
	"wsword": {"name": "Wooden Sword", "color": Color("d6b27a"), "damage": 2},
	"ssword": {"name": "Stone Sword", "color": Color("a9adb6"), "damage": 3},
	"spick": {"name": "Stone Pick", "color": Color("7f848c"), "pick": 1},
	"glider": {"name": "Leaf Glider", "color": Color("5fbf4f")},
	"shard": {"name": "Sky Shard", "color": Color("79f0ff")},
	# Found underground.
	"coal": {"name": "Coal", "color": Color("3a3a40")},
	"iron_ore": {"name": "Iron Ore", "color": Color("c98a62")},
	"iron": {"name": "Iron Ingot", "color": Color("d8dce2")},
	"sunstone": {"name": "Sunstone", "color": Color("ffbe48"), "block": World.SUNSTONE},
	"furnace": {"name": "Furnace", "color": Color("6e6d70"), "block": World.FURNACE},
	"ipick": {"name": "Iron Pick", "color": Color("d8dce2"), "pick": 2},
	"isword": {"name": "Iron Sword", "color": Color("d8dce2"), "damage": 4},
	"sunsword": {"name": "Sunstone Sword", "color": Color("ffc85a"), "damage": 6},
	# Shields work from anywhere in your inventory (the best one is used).
	# "guard" is the stamina a blocked hit costs.
	"wshield": {"name": "Wooden Shield", "color": Color("b48a52"), "shield": 1, "guard": 22.0},
	"ishield": {"name": "Iron Shield", "color": Color("c4cad2"), "shield": 2, "guard": 11.0},
	# From the lore quest, The Seventh Thread: one or the other.
	"shears": {"name": "Unweaver's Shears", "color": Color("b9a8c9"), "damage": 7},
	"needle": {"name": "Mender's Needle", "color": Color("f2d48b"), "damage": 5},
	# Axes chop wood fast (and fell a whole tree from its bottom log) and hit
	# hard, but swing slower than a sword.
	"waxe": {"name": "Wooden Axe", "color": Color("d6b27a"), "axe": 1, "damage": 2, "cd": 0.65},
	"saxe": {"name": "Stone Axe", "color": Color("a9adb6"), "axe": 2, "damage": 3, "cd": 0.65},
	"iaxe": {"name": "Iron Axe", "color": Color("d8dce2"), "axe": 3, "damage": 5, "cd": 0.65},
	# From animals and monsters. Food heals when you use it (right click).
	"meat": {"name": "Raw Meat", "color": Color("d0645a"), "food": 1},
	"roast": {"name": "Roast", "color": Color("a8602e"), "food": 4},
	"hide": {"name": "Hide", "color": Color("9a6a42")},
	"wool": {"name": "Wool", "color": Color("f1ede2")},
	"feather": {"name": "Feather", "color": Color("f6f2ea")},
	"thread": {"name": "Frayed Thread", "color": Color("b48ad8")},
	# Townsfolk pay in marks, and merchants take them.
	"marks": {"name": "Silver Marks", "color": Color("d8dce2")},
	# Armour: wear it in the armour slots. "def" is its armour points
	# (each takes 4% off a blow's damage).
	"hhelm": {"name": "Hide Cap", "color": Color("9a6a42"), "slot": "head", "def": 1},
	"hchest": {"name": "Hide Tunic", "color": Color("9a6a42"), "slot": "chest", "def": 3},
	"hlegs": {"name": "Hide Leggings", "color": Color("9a6a42"), "slot": "legs", "def": 2},
	"hboots": {"name": "Hide Boots", "color": Color("9a6a42"), "slot": "feet", "def": 1},
	"ihelm": {"name": "Iron Helmet", "color": Color("c4cad2"), "slot": "head", "def": 2},
	"ichest": {"name": "Iron Chestplate", "color": Color("c4cad2"), "slot": "chest", "def": 6},
	"ilegs": {"name": "Iron Leggings", "color": Color("c4cad2"), "slot": "legs", "def": 5},
	"iboots": {"name": "Iron Boots", "color": Color("c4cad2"), "slot": "feet", "def": 2},
	"uhelm": {"name": "Sunstone Helmet", "color": Color("ffbe48"), "slot": "head", "def": 3},
	"uchest": {"name": "Sunstone Chestplate", "color": Color("ffbe48"), "slot": "chest", "def": 8},
	"ulegs": {"name": "Sunstone Leggings", "color": Color("ffbe48"), "slot": "legs", "def": 6},
	"uboots": {"name": "Sunstone Boots", "color": Color("ffbe48"), "slot": "feet", "def": 3},
}
var drops := {
	World.GRASS: "dirt", World.DRYGRASS: "dirt", World.DIRT: "dirt", World.STONE: "stone",
	World.SAND: "sand", World.LOG: "log", World.LEAVES: "leaves", World.PLANKS: "planks",
	World.CRYSTAL: "shard", World.SKYGLASS: "skyglass", World.VENT: "vent",
	World.WORKBENCH: "workbench", World.LADDER: "ladder", World.SPRING: "spring",
	World.BRICKS: "bricks", World.THATCH: "thatch", World.LANTERN: "lantern",
	World.COAL_ORE: "coal", World.IRON_ORE: "iron_ore", World.SUNSTONE: "sunstone",
	World.FURNACE: "furnace",
}
var break_time := {
	World.GRASS: 0.5, World.DRYGRASS: 0.5, World.DIRT: 0.45, World.SAND: 0.4, World.LOG: 0.9,
	World.LEAVES: 0.2, World.PLANKS: 0.7, World.STONE: 2.4, World.CRYSTAL: 1.2,
	World.SKYGLASS: 1.0, World.VENT: 0.8, World.WORKBENCH: 0.8, World.LADDER: 0.4,
	World.SPRING: 0.6, World.BRICKS: 2.0, World.THATCH: 0.3, World.LANTERN: 0.3, World.FLAG: 0.3,
	World.COAL_ORE: 2.6, World.IRON_ORE: 3.0, World.SUNSTONE: 3.0, World.FURNACE: 2.0,
}
## Blocks a pick mines much faster: seconds with a Stone Pick, an Iron Pick.
var pick_time := {
	World.STONE: [0.6, 0.35], World.BRICKS: [0.6, 0.35], World.FURNACE: [0.6, 0.35],
	World.COAL_ORE: [0.8, 0.45], World.IRON_ORE: [1.0, 0.55], World.SUNSTONE: [1.4, 0.8],
}
## Ores that need a pick: 1 = Stone Pick or better, 2 = Iron Pick.
var pick_needed := {World.IRON_ORE: 1, World.SUNSTONE: 2}
var break_sound := {
	World.LOG: "break_wood", World.PLANKS: "break_wood", World.STONE: "break_stone",
	World.LEAVES: "break_leaves", World.CRYSTAL: "break_glass", World.SKYGLASS: "break_glass",
	World.VENT: "break_stone", World.WORKBENCH: "break_wood", World.LADDER: "break_wood",
	World.SPRING: "break_wood", World.BRICKS: "break_stone", World.THATCH: "break_leaves",
	World.LANTERN: "break_glass", World.COAL_ORE: "break_stone", World.IRON_ORE: "break_stone",
	World.SUNSTONE: "break_glass", World.FURNACE: "break_stone",
}
## Crafting recipes (shaped, on the grid) are in crafting.gd.
var recipes: Array = Crafting.RECIPES
## Blocks an axe chops much faster: seconds with a Wooden, Stone, Iron Axe.
var axe_time := {
	World.LOG: [0.45, 0.3, 0.18], World.PLANKS: [0.35, 0.25, 0.15], World.WORKBENCH: [0.4, 0.28, 0.16],
	World.LADDER: [0.2, 0.15, 0.1], World.LEAVES: [0.1, 0.08, 0.05], World.PINE: [0.1, 0.08, 0.05],
	World.CACTUS: [0.2, 0.15, 0.1], World.THATCH: [0.15, 0.1, 0.08], World.SPRING: [0.3, 0.2, 0.15],
}
## Blocks that crafting stations are made of.
const STATIONS := {"workbench": World.WORKBENCH, "furnace": World.FURNACE}

# Quests. Steps can be finished in any order; the panel shows the tracked
# quest's finished steps and its next step only. The last step finishes it.
var quests := [
	{"title": "The Stilled Wind", "steps": [
		{"id": "talk", "text": "Talk to Bryn at the camp"},
		{"id": "glider", "text": "Craft a Leaf Glider at a workbench (C): 5 leaves, 3 sticks"},
		{"id": "steppes", "text": "Climb the cliffs east into the Gale Steppes"},
		{"id": "hollow", "text": "Find the Windworn Hollow in the great mesa"},
		{"id": "door", "text": "Open the Hollow's sealed door"},
		{"id": "node", "text": "Ride the updraft and restore the Thread Node"},
		{"id": "return", "text": "Return to Bryn"},
	]},
	{"title": "A Bridge for Wren", "steps": [
		{"id": "wren_talk", "text": "Meet Wren by the river, north-east of camp"},
		{"id": "bridge", "text": "Build a dry bridge across the river by Wren's flag posts"},
		{"id": "wren_return", "text": "Tell Wren the bridge is ready"},
	]},
	{"title": "The Hearthroot Shrine", "steps": [
		{"id": "shrine_find", "text": "Find the shrine in the hills south-east of camp, across the river"},
		{"id": "gate1", "text": "Push the crate onto the plate (F to push)"},
		{"id": "gate2", "text": "Weigh down both plates in the crate hall"},
		{"id": "shrine_node", "text": "Get up to the high ledge and restore the Thread Node"},
		{"id": "shrine_chest", "text": "Open the shrine's chest"},
	]},
]
var tracked := 0
const CACHE_COUNT := 5
var caches_found := 0
## Chests opened in ruins and on floating isles out in the wild lands.
var ruins_found := 0
var side := [
	{"id": "enemy", "text": "Defeat a Thornling"},
	{"id": "shard", "text": "Take the Sky Shard from Needle Rock"},
	{"id": "glide", "text": "Glide far from a high cliff"},
	{"id": "vent", "text": "Build an updraft vent", "needs": "vent_recipe"},
	{"id": "caches", "text": "Find the lost caches (read the tablet at camp)"},
	{"id": "spring", "text": "Launch yourself from a spring pad", "needs": "wren_recipes"},
	{"id": "cave", "text": "Find a cave in the hills of the wild lands"},
	{"id": "iron", "text": "Smelt iron ore at a furnace"},
	{"id": "ipick", "text": "Forge an Iron Pick", "needs": "iron"},
	{"id": "sunstone", "text": "Mine Sunstone deep under a mountain", "needs": "ipick"},
	{"id": "block", "text": "Block a Thornling with a shield", "needs": "shield"},
	{"id": "parry", "text": "Perfect block: raise your shield just as it strikes", "needs": "block"},
	{"id": "axe", "text": "Make an axe at a workbench (C): 3 planks or stone, 2 sticks"},
	{"id": "waystone", "text": "Wake a waystone: walk up to one (towns have them)"},
	{"id": "warp", "text": "Travel to a waystone from the map (M)", "needs": "waystone"},
	{"id": "fell", "text": "Fell a whole tree: chop its bottom log with an axe", "needs": "axe"},
	{"id": "village", "text": "Find a village in the wild lands"},
	{"id": "job_take", "text": "Take a job from a town elder (or the board by the hearth)", "needs": "village"},
	{"id": "job", "text": "Finish a job and get paid in Silver Marks", "needs": "job_take"},
	{"id": "trade", "text": "Trade with a merchant", "needs": "village"},
	{"id": "monster", "text": "Defeat a monster of the wild lands"},
	{"id": "eat", "text": "Cook meat at a furnace and eat it (right click)", "needs": "hunt"},
	{"id": "den", "text": "Clear a monster den", "needs": "monster"},
	{"id": "camp", "text": "Drive the Knotless out of a camp", "needs": "monster"},
]
var done := {}

const TABLETS := {
	"hollow_0": ["Carved in the Loomwright hand, under a feather through a knot, the sign of Aeron:", "Two stones wait for weight. A Mender cannot stand in two places at once... but a Mender can build."],
	"hollow_1": ["The wind remembers the way up. Spread your wings above the vent and let it carry you."],
	"shrine_1": ["A crate cannot climb, but it can be pushed. Stand behind it and press F.", "(If a crate gets stuck, read this tablet again and it slides back.)"],
	"shrine_reset": ["Weight on both plates opens the way. Think before you push: a crate in a corner stays there.", "(If a crate gets stuck, read this tablet again and they slide back.)"],
	"shrine_3": ["This ledge is Loomstone, and no hand can climb it. But what a Mender builds, a Mender may climb."],
	"riddles": [
		"High Loomwright Orsolya Vane had five caches hidden when the war with the Knotless was lost. Her riddles are carved here, and a page of her journal waits in each cache.",
		"One: the small table of the Steppes stands alone to the north. Its top keeps a secret.",
		"Two: a meadow floats above the cliff road, where no foot can reach. Only the wind can take you up.",
		"Three: under the western hills, by the river, a mouth in the grass breathes cold air.",
		"Four: far to the south-east, the last mesa watches the sea.",
		"Five: where Hearthvale runs out of land in the north, the sand remembers.",
	],
}
const REGIONS := {
	"hearthvale": ["Hearthvale", "Where Hessa lit the first hearth"],
	"steppes": ["Gale Steppes", "Aeron's wind country. Mind the gusts"],
	"hollow": ["Windworn Hollow", "A Galeborn wind-hall of the Loomwrights"],
	"shrine": ["Hearthroot Shrine", "A shrine to Hessa, the Hearthmother"],
	"sanctum": ["Sanctum of the Six Knots", "Where the Last Knot was first tied"],
	# The wild lands beyond the island (see World.BIOMES).
	"sea": ["The Open Sea", "Maru's tides. Land lies past the horizon"],
	"plains": ["Sunmeadow Plains", "Ilvy's fields under a wide sky"],
	"forest": ["Bramblewood", "Old trees where the Thornlings were born"],
	"desert": ["Amber Dunes", "Solenne's sands, where the Amber Archive burned"],
	"badlands": ["Rustrock Badlands", "The old Sunwrought forges"],
	"taiga": ["Frostpine Wilds", "Ilvy sleeps under Duun's snow"],
	"peaks": ["Frostspine Peaks", "Duun's mountains, and the sealed Deepkin halls"],
}
## Music and ambience for each region of the wild lands.
const WILD_AUDIO := {
	"sea": ["hearthvale", "steppes"], "plains": ["hearthvale", "meadow"],
	"forest": ["hearthvale", "meadow"], "desert": ["steppes", "steppes"],
	"badlands": ["steppes", "steppes"], "taiga": ["steppes", "meadow"],
	"peaks": ["steppes", "steppes"],
}

var world: World
var player: Player
var hud: Hud
## On-screen controls for phones (hidden on a computer until you touch the screen).
var touch: TouchControls
## Game controller support (takes over as soon as a pad is used).
var pad: GamepadControls
## The world's lore: the Journal, Sable, the Sanctum and The Seventh Thread.
var lore: Lore
## Towns, townsfolk, animals and monsters (see realm.gd).
var realm: Realm
## "high" or "phone": how far the world loads and how many effects are drawn.
var graphics := "high"
var audio: Audio
var bryn: Npc
var wren: Npc
var npcs: Array = []
var camera: Camera3D
var enemies: Array = []
## slots[0..8] are the hotbar, slots[9..35] the pack (the rest of the inventory).
var slots: Array = []
const HOTBAR := 9
const PACK := 27
## The stack picked up with the mouse in the inventory screen, or null.
var cursor = null
## Armour worn: head, chest, legs, feet (stacks or null), and the shield.
var armor: Array = [null, null, null, null]
var offhand = null
## The crafting grid on the inventory screen (row * 3 + column).
var grid: Array = [null, null, null, null, null, null, null, null, null]
## "inv" (your 2 by 2 grid), "table" (a workbench) or "furnace".
var inv_mode := "inv"
var furnaces := {}
var book_open := true
var book_page := 0
var ground_items: Array = []
var warps: Warps
var _furnace_key := ""
var _furnace_redraw := 0.0
var _ghost: Array = []
var _armor_shown: Array = []
var _craft_hinted := false
var _dmg_carry := 0.0
var _warp_pick := ""
var sel := 0
var running := false
var started := false
var mouse_down := false
var jump_pressed := false

var region := ""
var _region_t := 0.0
var _seen_regions := {}
var _dialog: Array = []
var _dialog_i := 0
var _dialog_speaker := ""
var _dialog_done: Callable
var _choice_i := 0
var _plate_state: Array = []
var _door_open := false
var _node_restored := false
var _gust_next := 9.0
var _gust_left := 0.0
var _gust_dir := Vector3.LEFT
var _gust_warned := false
var _vent_fx := {}
var _vent_t := 0.0
var _deny_warned := false
var _shrine_plates: Array = []
var _gate1_open := false
var _gate2_open := false
var _shrine_node := false
var _crates: Array = []
var _bridge_t := 0.0
var _wren_moved := false
var _heavy_hint := false
var _axe_hint := false

## Sky, sun and moon, time of day and graphics effects.
var atmos: Atmosphere
## Particles and trails (fx.gd).
var fx: Fx
var _sun: DirectionalLight3D
var _env: Environment
var _sky_mat: ShaderMaterial
## Lights that make the hero, villagers and Thornlings glow near lanterns
## (the blocks have the lantern light baked in).
var _lamp_lights: Array = []
var _hand_light: OmniLight3D
var _lamp_t := 0.0
## Phone graphics: fewer lantern lights and soft shadows.
var _low_fx := false
var _hand_glow := 0.0
var _dark := 0.0
## Items popping out of broken blocks and flying to the hero.
var _drops: Array = []
var _shadows: Array = []
var _shadow_mesh: QuadMesh
var icons_baked := false
var _beacon: MeshInstance3D
var _water: MeshInstance3D
var _sea_floor: MeshInstance3D
var _beacon_mat: StandardMaterial3D
var _outline: MeshInstance3D
var _crack: MeshInstance3D
var _crack_mat: StandardMaterial3D
var _break_key := Vector3i(-1, -1, -1)
var _break_progress := 0.0
var _rng := RandomNumberGenerator.new()
var _time := 0.0

## Where the world is saved. Set to "" before the game is added to the
## tree to play without saving (the tests do).
## The map that fills in as you explore (map.gd).
var map: MapData
var _map_t := 0.0

## Shield: held up while block_held (right mouse, X, or the Block button).
var block_held := false
var blocking := false
var _block_t := 0.0
var _shield_shown := ""
var _shield_hint := false
const PARRY_WINDOW := 0.3

var save_path := "user://world.save"
const SAVE_VERSION := 1
const AUTOSAVE_EVERY := 45.0
var _autosave_t := AUTOSAVE_EVERY
## True when this game was loaded from a save (the start screen says Continue).
var loaded_save := false
var _new_world_armed := false


func _ready() -> void:
	_rng.seed = 99
	quests.append(Lore.quest())
	_setup_environment()

	audio = Audio.new()
	add_child(audio)

	_add_wild_items()
	_init_stacks()
	map = MapData.new()
	world = World.new()
	add_child(world)
	world.generate()
	atmos.art = world.art
	_add_water()
	_plate_state.resize(world.hollow["plates"].size())
	_plate_state.fill(false)
	_shrine_plates.resize(world.shrine["plates"].size())
	_shrine_plates.fill(false)
	_crates = world.shrine["crates"].duplicate()

	camera = Camera3D.new()
	camera.fov = 72.0
	camera.near = 0.05
	camera.far = 260.0
	add_child(camera)
	camera.current = true

	player = Player.new()
	player.world = world
	player.game = self
	player.camera = camera
	add_child(player)
	player.pos = world.spawn

	bryn = Npc.new()
	add_child(bryn)
	bryn.pos = Vector3(World.CAMP_X + 2.5, 0, World.CAMP_Z + 1.5)
	bryn.pos.y = world.surface_y(bryn.pos.x, bryn.pos.z)
	bryn.rotation.y = -PI / 2.0
	npcs.append(bryn)

	wren = Npc.new()
	wren.look = "wren"
	wren.display_name = "Wren"
	add_child(wren)
	wren.pos = world.ford["wren"]
	wren.pos.y = world.surface_y(wren.pos.x, wren.pos.z)
	wren.rotation.y = -PI / 2.0
	wren.world = world
	npcs.append(wren)

	lore = Lore.new()
	lore.game = self
	add_child(lore)
	lore.setup(self)
	realm = Realm.new()
	add_child(realm)
	realm.setup(self)
	warps = Warps.new()
	add_child(warps)
	warps.setup(self)

	hud = Hud.new()
	hud.audio = audio
	add_child(hud)
	hud.play_pressed.connect(_resume)
	hud.inv_closed.connect(_resume)
	hud.map_closed.connect(_resume)
	hud.map_view.map = map
	hud.inv_clicked.connect(_inv_click)
	hud.respawn_pressed.connect(_respawn)
	hud.inv_screen.slots_spread.connect(inv_spread)
	hud.inv_screen.slot_gather.connect(inv_gather)
	hud.inv_screen.recipe_pressed.connect(fill_recipe)
	hud.inv_screen.book_toggled.connect(book_toggle)
	hud.inv_screen.page_turned.connect(book_turn)
	hud.warp_pressed.connect(travel_to)
	hud.map_view.tapped.connect(_map_tapped)
	hud.music_volume_changed.connect(audio.set_music_volume)
	hud.sound_volume_changed.connect(audio.set_sound_volume)
	hud.journal_pressed.connect(toggle_journal)
	hud.choice_pressed.connect(choice_pick)
	hud.graphics_toggled.connect(func() -> void: set_graphics(next_graphics()))

	touch = TouchControls.new()
	touch.game = self
	add_child(touch)
	pad = GamepadControls.new()
	pad.game = self
	hud.pad = pad
	add_child(pad)
	if TouchControls.is_phone() or OS.has_feature("web"):
		# Phones have small, very sharp screens: draw the menus and buttons
		# at a fixed size in UI units so they are big enough to touch. A
		# web browser window can be any size, so it does the same.
		var win := get_tree().root
		win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		win.content_scale_size = Vector2i(1280, 720)
	if GamepadControls.is_tv():
		# A TV is played with a controller: show its buttons from the start.
		pad.set_enabled.call_deferred(true)
	_load_settings()

	_make_beacon()
	_make_markers()
	_make_lights()
	for i in 6:
		var spot := enemy_spot()
		var e := Thornling.new()
		add_child(e)
		e.pos = Vector3(spot.x, 0, spot.y)
		e.place_on_ground(world)
		enemies.append(e)

	slots.resize(HOTBAR + PACK)
	hud.new_world_pressed.connect(_new_world)
	if save_path != "" and FileAccess.file_exists(save_path):
		loaded_save = load_game()
	hud.set_save_info(loaded_save)
	hud.set_hearts(player.hp, player.max_hp)
	_render_quest()
	_render_hotbar()
	player.animate(0.0)
	player.update_camera(0.0)
	hud.show_screen("start")
	_add_shadow(player, 0.42)
	for n in npcs:
		_add_shadow(n, 0.4)
	_add_shadow(lore.sable, 0.4)
	for e in enemies:
		_add_shadow(e, 0.5)
	_bake_icons()
	audio.play_music("hearthvale")
	audio.play_ambience("meadow")
	region = "hearthvale"


# ---------------------------------------------------------------- scene setup

func _setup_environment() -> void:
	# The sky, sun, time of day and the look of the picture (atmos.gd).
	atmos = Atmosphere.new()
	add_child(atmos)
	fx = Fx.new()
	fx.game = self
	add_child(fx)
	_env = atmos.env
	_sun = atmos.sun
	_sky_mat = atmos.sky_mat


func _flat_mat(color: Color, alpha := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(color, alpha)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _add_water() -> void:
	var center := Vector3(World.W / 2.0, 0, World.D / 2.0)
	var water := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(700, 700)
	var wm := ShaderMaterial.new()
	atmos.set_water(wm)
	pm.material = wm
	water.mesh = pm
	water.position = center + Vector3(0, World.WATER_SURF, 0)
	add_child(water)
	_water = water

	var floor_mi := MeshInstance3D.new()
	var fm := PlaneMesh.new()
	fm.size = Vector2(700, 700)
	fm.material = _flat_mat(Color("bfae7a"))
	floor_mi.mesh = fm
	floor_mi.position = center + Vector3(0, 3.98, 0)
	add_child(floor_mi)
	_sea_floor = floor_mi


func _make_beacon() -> void:
	_beacon = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.25
	cm.bottom_radius = 0.25
	cm.height = 60.0
	cm.cap_top = false
	cm.cap_bottom = false
	_beacon_mat = _flat_mat(Color("8ff4ff"), 0.28)
	cm.material = _beacon_mat
	_beacon.mesh = cm
	_beacon.position = Vector3(World.NEEDLE_X + 0.5, world.needle_top + 33, World.NEEDLE_Z + 0.5)
	add_child(_beacon)


func _make_markers() -> void:
	# Thin black outline around the targeted block.
	var im := ImmediateMesh.new()
	var a := -0.502
	var b := 0.502
	var corners := [
		Vector3(a, a, a), Vector3(b, a, a), Vector3(b, a, b), Vector3(a, a, b),
		Vector3(a, b, a), Vector3(b, b, a), Vector3(b, b, b), Vector3(a, b, b),
	]
	var edges := [[0, 1], [1, 2], [2, 3], [3, 0], [4, 5], [5, 6], [6, 7], [7, 4], [0, 4], [1, 5], [2, 6], [3, 7]]
	im.surface_begin(Mesh.PRIMITIVE_LINES, _flat_mat(Color.BLACK, 0.55))
	for e in edges:
		im.surface_add_vertex(corners[e[0]])
		im.surface_add_vertex(corners[e[1]])
	im.surface_end()
	_outline = MeshInstance3D.new()
	_outline.mesh = im
	_outline.visible = false
	add_child(_outline)

	_crack = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.01, 1.01, 1.01)
	_crack_mat = _flat_mat(Color.BLACK, 0.0)
	bm.material = _crack_mat
	_crack.mesh = bm
	_crack.visible = false
	add_child(_crack)


# ---------------------------------------------------------------- looks

## The 3D model of an item: its block (textured, or a small model like a
## lantern) or its pixel art pressed into a thick sprite.
func item_mesh(id: String, for_icon := false) -> ArrayMesh:
	var it: Dictionary = items[id]
	if it.has("block"):
		var look := world.block_look(it["block"])
		return world.art.item_mesh(id, look["kind"], look["what"], Color.WHITE, for_icon)
	var rows := Art.art_rows(id)
	if rows.is_empty():
		rows = Art.ART["lump"]
	return world.art.item_mesh(id, "sprite", rows, it["color"], for_icon)


## Warm lights that follow the nearest lanterns, so the hero and creatures
## near one are lit by it too, and one for a lantern held in the hand.
func _make_lights() -> void:
	for i in 4:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.76, 0.46)
		l.light_energy = 1.6
		l.omni_range = 8.0
		l.omni_attenuation = 1.3
		l.light_cull_mask = 0xFFFFF & ~2
		l.visible = false
		add_child(l)
		_lamp_lights.append(l)
	_hand_light = OmniLight3D.new()
	_hand_light.light_color = Color(1.0, 0.74, 0.42)
	_hand_light.light_energy = 1.4
	_hand_light.omni_range = 7.0
	_hand_light.omni_attenuation = 1.4
	_hand_light.visible = false
	add_child(_hand_light)


func _update_lights(dt: float) -> void:
	_lamp_t -= dt
	if _lamp_t <= 0.0:
		_lamp_t = 0.25
		var near := world.lights_near(player.pos, 16)
		for i in _lamp_lights.size():
			var l: OmniLight3D = _lamp_lights[i]
			l.visible = i < near.size() and (i < 1 or not _low_fx)
			if l.visible:
				l.position = Vector3(near[i]) + Vector3(0.5, 0.45, 0.5)
	# A lantern in the hand lights the blocks around you as well.
	var holding := false
	var s = slots[sel]
	if s != null and s["id"] == "lantern":
		holding = true
	_hand_glow = move_toward(_hand_glow, 1.0 if holding else 0.0, dt * 4.0)
	var hp := player.held.global_position if player.is_inside_tree() and player.visible else player.pos + Vector3(0, 1.2, 0)
	_hand_light.visible = _hand_glow > 0.01
	_hand_light.global_position = hp + Vector3(0, 0.15, 0)
	_hand_light.light_energy = 1.4 * _hand_glow
	for m in [world.art.terrain_mat, world.art.plant_mat]:
		m.set_shader_parameter("hand_pos", hp)
		m.set_shader_parameter("hand_strength", 0.9 * _hand_glow)
	# Underground the sun can't reach you: characters darken like the caves.
	var want := 1.0 if (started and underground()) else 0.0
	_dark = move_toward(_dark, want, dt * 1.5)
	atmos.dark = _dark


## A soft round shadow on the ground under something that moves.
func _add_shadow(who: Node3D, radius: float) -> void:
	if _shadow_mesh == null:
		var g := Gradient.new()
		g.set_color(0, Color(0, 0, 0, 0.42))
		g.set_color(1, Color(0, 0, 0, 0.0))
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		gt.width = 32
		gt.height = 32
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = gt
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_shadow_mesh = QuadMesh.new()
		_shadow_mesh.size = Vector2(1, 1)
		_shadow_mesh.orientation = PlaneMesh.FACE_Y
		_shadow_mesh.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = _shadow_mesh
	mi.scale = Vector3(radius * 2.0, 1, radius * 2.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_shadows.append([who, mi, radius])


func add_shadow(who: Node3D, radius: float) -> void:
	_add_shadow(who, radius)


func remove_shadow(who: Node3D) -> void:
	for i in range(_shadows.size() - 1, -1, -1):
		if _shadows[i][0] == who:
			(_shadows[i][1] as Node).queue_free()
			_shadows.remove_at(i)


func _update_shadows() -> void:
	for sh in _shadows:
		var who: Node3D = sh[0]
		var mi: MeshInstance3D = sh[1]
		var p: Vector3 = who.get("pos")
		var alive = who.get("alive")
		mi.visible = who.visible and (alive == null or alive) and not (who == player and player.first_person)
		if _low_fx and who != player and who.get("pos").distance_squared_to(player.pos) > 24.0 * 24.0:
			mi.visible = false
		if not mi.visible:
			continue
		var x := floori(p.x)
		var z := floori(p.z)
		var y := floori(p.y + 0.05)
		var lowest := maxi(0, y - 8)
		while y > lowest and world.get_b(x, y - 1, z) == World.AIR:
			y -= 1
		var gap := p.y - y
		mi.visible = gap < 7.0
		var f := clampf(1.0 - gap / 7.0, 0.2, 1.0)
		mi.position = Vector3(p.x, y + 0.03, p.z)
		mi.scale = Vector3(sh[2] * 2.0 * (0.6 + 0.4 * f), 1, sh[2] * 2.0 * (0.6 + 0.4 * f))


## An item model pops out of a broken block, then flies to the hero.
func _spawn_drop(id: String, at: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = item_mesh(id)
	var it: Dictionary = items[id]
	var sc := 0.32 if it.has("block") else 0.42
	mi.scale = Vector3(sc, sc, sc)
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var v := Vector3(_rng.randf_range(-1.0, 1.0), 4.2, _rng.randf_range(-1.0, 1.0))
	_drops.append({"node": mi, "t": 0.0, "v": v})
	while _drops.size() > 16:
		var old: Dictionary = _drops.pop_front()
		(old["node"] as Node).queue_free()


func _update_drops(dt: float) -> void:
	var i := 0
	while i < _drops.size():
		var d: Dictionary = _drops[i]
		var mi: MeshInstance3D = d["node"]
		d["t"] += dt
		var t: float = d["t"]
		mi.rotation.y += dt * 4.0
		if t < 0.45:
			var v: Vector3 = d["v"]
			v.y -= 14.0 * dt
			d["v"] = v
			mi.position += v * dt
		else:
			var target := player.pos + Vector3(0, 1.0, 0)
			mi.position = mi.position.lerp(target, minf(1.0, dt * 10.0))
			mi.scale *= 0.96
			if mi.position.distance_to(target) < 0.35 or t > 1.2:
				mi.queue_free()
				_drops.remove_at(i)
				continue
		i += 1


## Renders a 3D picture of every block item for the hotbar and inventory.
func _bake_icons() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var holder := Node.new()
	add_child(holder)
	var vps := {}
	var dir := Vector3(0.612, 0.5, 0.612).normalized()
	for id in items:
		var it: Dictionary = items[id]
		if not it.has("block"):
			continue
		var vp := SubViewport.new()
		vp.size = Vector2i(72, 72)
		vp.own_world_3d = true
		vp.transparent_bg = true
		vp.msaa_3d = Viewport.MSAA_4X
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		var mesh := item_mesh(id, true)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		var bb := mesh.get_aabb()
		var big := maxf(bb.size.x, maxf(bb.size.y, bb.size.z))
		var sc := (1.0 if world.block_look(it["block"])["kind"] == "block" else 1.3) / maxf(big, 0.01)
		mi.scale = Vector3(sc, sc, sc)
		mi.position = -bb.get_center() * sc
		vp.add_child(mi)
		var cam := Camera3D.new()
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL
		cam.size = 1.78
		cam.position = dir * 6.0
		vp.add_child(cam)
		cam.look_at_from_position(dir * 6.0, Vector3.ZERO, Vector3.UP)
		holder.add_child(vp)
		vps[id] = vp
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	if not is_inside_tree():
		return
	for id in vps:
		var img: Image = (vps[id] as SubViewport).get_texture().get_image()
		if img != null and not img.is_empty():
			Hud.ItemIcon.baked[id] = ImageTexture.create_from_image(img)
	holder.queue_free()
	icons_baked = true
	_render_hotbar()


## A random grassy spot away from the player, the camp and the mesas. Out in
## the wild lands it is somewhere around the player instead.
func enemy_spot() -> Vector2:
	if not world.on_island(player.pos):
		for i in 40:
			var a := _rng.randf() * TAU
			var r := 22.0 + _rng.randf() * 20.0
			var x := player.pos.x + sin(a) * r
			var z := player.pos.z + cos(a) * r
			if world.on_island(Vector3(x, 0, z)):
				continue
			var y := world.surface_y(x, z)
			if y > World.WATER + 2.0 and y < 40.0:
				return Vector2(x, z)
	for i in 300:
		var x := 6.0 + _rng.randf() * (World.W - 12)
		var z := 6.0 + _rng.randf() * (World.D - 12)
		var h := world.heights[floori(x) + floori(z) * World.W]
		if h <= World.WATER + 1 or h > 28:
			continue
		if Vector2(x - player.pos.x, z - player.pos.z).length() < 18.0:
			continue
		if Vector2(x - World.CAMP_X, z - World.CAMP_Z).length() < 14.0:
			continue
		if Vector2(x - World.MESA_CX, z - World.MESA_CZ).length() < 18.0:
			continue
		return Vector2(x, z)
	return Vector2(40, 30)


# ---------------------------------------------------------------- inventory

## How many of an item fit in one slot: 64, or 1 for tools, weapons,
## armour and shields.
func stack_max(id: String) -> int:
	return int(items[id].get("stack", 64)) if items.has(id) else 64


func _init_stacks() -> void:
	for id in items:
		var it: Dictionary = items[id]
		if it.has("damage") or it.has("pick") or it.has("axe") or it.has("shield") or it.has("slot") or id == "glider":
			it["stack"] = 1


## How many of an item are in your hotbar and pack.
func count(id: String) -> int:
	var total := 0
	for s in slots:
		if s != null and s["id"] == id:
			total += int(s["n"])
	return total


## Puts items in the hotbar and pack: first onto stacks of the same kind
## that have room, then into empty slots. Returns how many did not fit.
func _add_to_main(id: String, n: int) -> int:
	var cap := stack_max(id)
	for s in slots:
		if n <= 0:
			break
		if s != null and s["id"] == id and int(s["n"]) < cap:
			var put := mini(n, cap - int(s["n"]))
			s["n"] = int(s["n"]) + put
			n -= put
	for i in slots.size():
		if n <= 0:
			break
		if slots[i] == null:
			var put := mini(n, cap)
			slots[i] = {"id": id, "n": put}
			n -= put
	return n


## Adds items to your inventory. Whatever doesn't fit drops at your feet.
## Returns true if everything fit.
func add_item(id: String, n := 1) -> bool:
	var left := _add_to_main(id, n)
	_render_hotbar()
	if left > 0:
		drop_item(id, left, player.pos + Vector3(0, 0.6, 0), Vector3(_rng.randf_range(-1, 1), 3.0, _rng.randf_range(-1, 1)), 2.5)
		toast("Inventory full: %d %s dropped" % [left, items[id]["name"]])
		return false
	return true


func remove_item(id: String, n: int) -> void:
	for i in slots.size():
		if n <= 0:
			break
		var s = slots[i]
		if s == null or s["id"] != id:
			continue
		var take := mini(n, int(s["n"]))
		s["n"] = int(s["n"]) - take
		n -= take
		if int(s["n"]) <= 0:
			slots[i] = null
	_render_hotbar()


## A block's colour, for the bits that fly when it breaks.
func block_color(b: int) -> Color:
	var c = world.colors.get(b)
	if c is Dictionary and c.has("side"):
		return c["side"]
	return Color(0.6, 0.6, 0.6)


func sel_item() -> Dictionary:
	var s = slots[sel]
	if s == null:
		return {}
	return items[s["id"]]


func _render_hotbar() -> void:
	hud.render_hotbar(slots.slice(0, HOTBAR), sel, items)
	if hud.screens["inv"].visible:
		_render_inv()
	var s = slots[sel]
	# A shield is worn on your arm (and raised to block), not held in hand.
	var show_held: bool = s != null and not items[s["id"]].has("shield")
	player.set_held(sel_item(), item_mesh(s["id"]) if show_held else null)
	var sh := best_shield()
	var sid: String = sh.get("id", "")
	if sid != _shield_shown:
		_shield_shown = sid
		player.set_shield(item_mesh(sid) if sid != "" else null)
	var pts := armor_points()
	hud.set_armor(pts)
	var worn := []
	for a in armor:
		worn.append(null if a == null else items[a["id"]]["color"])
	if worn != _armor_shown:
		_armor_shown = worn
		player.set_armor(worn)


func select_slot(i: int) -> void:
	sel = posmod(i, 9)
	_render_hotbar()
	var it := sel_item()
	hud.show_item_name(it["name"] if not it.is_empty() else "")


## The recipes you know: every one, except those a quest has to unlock
## first. Each is a copy with "need" ({item: count}) and "station"
## ("workbench" for recipes too big for the 2 by 2 pocket grid).
func _known_recipes() -> Array:
	var out := []
	for r in recipes:
		if not r.has("unlock") or done.has(r["unlock"]):
			var c: Dictionary = r.duplicate()
			c["need"] = Crafting.needs(r)
			if not Crafting.fits(r, 2):
				c["station"] = "workbench"
			out.append(c)
	return out


## True when a block of this kind is within a few steps of the hero.
func near_block(b: int, radius := 4) -> bool:
	return _find_block(b, radius) != null


## The nearest block of this kind within a few steps, or null.
func _find_block(b: int, radius := 4) -> Variant:
	var c := Vector3i(floori(player.pos.x), floori(player.pos.y), floori(player.pos.z))
	var best = null
	var bd := 1e9
	for y in range(c.y - 2, c.y + 3):
		for z in range(c.z - radius, c.z + radius + 1):
			for x in range(c.x - radius, c.x + radius + 1):
				if world.get_b(x, y, z) == b:
					var d := Vector3(x - c.x, y - c.y, z - c.z).length_squared()
					if d < bd:
						bd = d
						best = Vector3i(x, y, z)
	return best


## Each known recipe as a row: can you make it straight from your
## inventory here (with a workbench nearby for the big ones)?
func _recipe_rows() -> Array:
	var rows := []
	var bench: bool = near_block(World.WORKBENCH) or (hud.screens["inv"].visible and inv_mode == "table")
	for r in _known_recipes():
		var out: String = r["out"]
		var owned: bool = r.get("once", false) and count(out) > 0
		var ok := not owned
		if r.has("station") and not bench:
			ok = false
		for k in r["need"]:
			if count(k) < int(r["need"][k]):
				ok = false
		var n: int = r["n"]
		rows.append({
			"name": ("%d " % n if n > 1 else "") + str(items[out]["name"]),
			"ok": ok,
			"color": items[out]["color"],
			"id": out,
			"item": items[out],
		})
	return rows


## Makes recipe i (of _known_recipes) straight from your inventory.
func _craft(i: int) -> void:
	var known := _known_recipes()
	var r: Dictionary = known[i]
	if not _recipe_rows()[i]["ok"]:
		return
	for k in r["need"]:
		remove_item(k, r["need"][k])
	add_item(r["out"], r["n"])
	_on_crafted(r)


## After making something: a sound, quest steps and a tip.
func _on_crafted(r: Dictionary) -> void:
	audio.play("craft", -3.0)
	var out: String = r["out"]
	if out == "glider":
		complete("glider")
		toast("Press %s in mid-air to glide" % hud.prompt_key("jump"))
	elif out == "ipick":
		complete(out)
	elif items[out].has("axe"):
		complete("axe")
		toast("Chop a tree's bottom log to fell the whole tree")
	elif items[out].has("slot"):
		toast("Put it on: drop it in its armour slot in your inventory, or hold it and press %s" % hud.prompt_key("place"))
	elif items[out].has("shield"):
		toast("Put it in the shield slot in your inventory, or hold it and press %s" % hud.prompt_key("place"))


# ---------------------------------------------------------------- slots

## Every square on the inventory screen has a number:
##   0..8 hotbar, 9..35 pack, 100..103 armour (head, chest, legs, feet),
##   104 shield, 200..208 crafting grid (row * 3 + column), 300 the
##   crafting output, 400..402 a furnace's input, fuel and output,
##   -1 the bin and -2 outside the panels (drops on the ground).
const SLOT_OUTSIDE := -2
const SLOT_BIN := -1
const ARMOR0 := 100
const SHIELD_SLOT := 104
const GRID0 := 200
const OUTPUT := 300
const F_IN := 400
const F_FUEL := 401
const F_OUT := 402
const ARMOR_SLOTS := ["head", "chest", "legs", "feet"]


func get_slot(i: int) -> Variant:
	if i >= 0 and i < slots.size():
		return slots[i]
	if i >= ARMOR0 and i < ARMOR0 + 4:
		return armor[i - ARMOR0]
	if i == SHIELD_SLOT:
		return offhand
	if i >= GRID0 and i < GRID0 + 9:
		return grid[i - GRID0]
	if i >= F_IN and i <= F_OUT and inv_mode == "furnace":
		return _furnace().get(["in", "fuel", "out"][i - F_IN])
	return null


func set_slot(i: int, v) -> void:
	if v != null and int(v["n"]) <= 0:
		v = null
	if i >= 0 and i < slots.size():
		slots[i] = v
	elif i >= ARMOR0 and i < ARMOR0 + 4:
		armor[i - ARMOR0] = v
	elif i == SHIELD_SLOT:
		offhand = v
	elif i >= GRID0 and i < GRID0 + 9:
		grid[i - GRID0] = v
		_ghost = []
	elif i >= F_IN and i <= F_OUT and inv_mode == "furnace":
		_furnace()[["in", "fuel", "out"][i - F_IN]] = v


## Whether an item may go in a slot (armour in its own slot, and so on).
func can_place(i: int, id: String) -> bool:
	if i >= 0 and i < slots.size():
		return true
	if i >= ARMOR0 and i < ARMOR0 + 4:
		return items[id].get("slot", "") == ARMOR_SLOTS[i - ARMOR0]
	if i == SHIELD_SLOT:
		return items[id].has("shield")
	if i >= GRID0 and i < GRID0 + 9:
		var c := i - GRID0
		return inv_mode == "table" or (c % 3 < 2 and c / 3 < 2)
	if i == F_IN:
		return inv_mode == "furnace"
	if i == F_FUEL:
		return inv_mode == "furnace" and Crafting.FUEL.has(id)
	return false


func slot_cap(i: int, id: String) -> int:
	if (i >= ARMOR0 and i < ARMOR0 + 4) or i == SHIELD_SLOT:
		return 1
	return stack_max(id)


## A click on the inventory screen, like a block game: left click picks up
## or puts down a stack (merging or swapping), right click takes half or
## puts down one, shift-click quick-moves a stack. See the slot numbers above.
func _inv_click(i: int, button: int, shift: bool) -> void:
	if i == SLOT_OUTSIDE:
		if cursor != null:
			var n: int = cursor["n"] if button == MOUSE_BUTTON_LEFT else 1
			_throw(cursor["id"], n)
			cursor["n"] = int(cursor["n"]) - n
			if int(cursor["n"]) <= 0:
				cursor = null
	elif i == SLOT_BIN:
		if cursor != null:
			var n: int = cursor["n"] if button == MOUSE_BUTTON_LEFT else 1
			audio.play("break_soft", -6.0)
			toast("Threw away %d %s" % [n, items[cursor["id"]]["name"]])
			cursor["n"] = int(cursor["n"]) - n
			if int(cursor["n"]) <= 0:
				cursor = null
	elif i == OUTPUT:
		_take_output(shift)
	elif shift:
		_quick_move(i)
	else:
		_click_slot(i, button)
	audio.play("ui_click", -8.0, 0.05)
	_render_hotbar()


func _click_slot(i: int, button: int) -> void:
	var st = get_slot(i)
	var take_only := i == F_OUT
	if cursor == null:
		if st == null:
			return
		if button == MOUSE_BUTTON_LEFT:
			cursor = st
			set_slot(i, null)
		else:
			var half := ceili(int(st["n"]) / 2.0)
			cursor = {"id": st["id"], "n": half}
			st["n"] = int(st["n"]) - half
			set_slot(i, st)
		return
	var id: String = cursor["id"]
	if take_only:
		# Output slots only give: add their stack to the one you hold.
		if st != null and st["id"] == id and int(cursor["n"]) + int(st["n"]) <= stack_max(id):
			cursor["n"] = int(cursor["n"]) + int(st["n"])
			set_slot(i, null)
		return
	var one := button == MOUSE_BUTTON_RIGHT
	if st == null:
		if can_place(i, id):
			var put := 1 if one else mini(int(cursor["n"]), slot_cap(i, id))
			set_slot(i, {"id": id, "n": put})
			cursor["n"] = int(cursor["n"]) - put
	elif st["id"] == id:
		var room := slot_cap(i, id) - int(st["n"])
		if room > 0:
			var put := 1 if one else mini(room, int(cursor["n"]))
			st["n"] = int(st["n"]) + put
			cursor["n"] = int(cursor["n"]) - put
			set_slot(i, st)
	elif can_place(i, id) and int(cursor["n"]) <= slot_cap(i, id):
		set_slot(i, cursor)
		cursor = st
		return
	if cursor != null and int(cursor["n"]) <= 0:
		cursor = null


## Moves the stack in slot i somewhere sensible: armour and shields onto
## you, a furnace's fuel and ore into it, and between the pack and hotbar.
func _quick_move(i: int) -> void:
	var st = get_slot(i)
	if st == null:
		return
	var id: String = st["id"]
	var it: Dictionary = items[id]
	if i >= 0 and i < slots.size():
		if inv_mode == "furnace":
			if Crafting.SMELT.has(id) and _move_into(i, [F_IN]):
				return
			if Crafting.FUEL.has(id) and _move_into(i, [F_FUEL]):
				return
		elif inv_mode == "inv":
			if it.has("slot") and armor[ARMOR_SLOTS.find(it["slot"])] == null:
				_move_into(i, [ARMOR0 + ARMOR_SLOTS.find(it["slot"])])
				return
			if it.has("shield") and offhand == null:
				_move_into(i, [SHIELD_SLOT])
				return
		_move_into(i, range(HOTBAR, HOTBAR + PACK) if i < HOTBAR else range(0, HOTBAR))
	else:
		_move_into(i, range(HOTBAR, HOTBAR + PACK) + range(0, HOTBAR))


## Moves as much of slot i's stack as fits into the target slots: onto
## stacks of the same kind first, then into empty ones. True if any moved.
func _move_into(i: int, targets: Array) -> bool:
	var st = get_slot(i)
	if st == null:
		return false
	var id: String = st["id"]
	var n: int = st["n"]
	var start := n
	for pass_i in 2:
		for t in targets:
			if n <= 0:
				break
			var ts = get_slot(t)
			if pass_i == 0 and ts != null and ts["id"] == id:
				var room := slot_cap(t, id) - int(ts["n"])
				if room > 0:
					var put := mini(room, n)
					ts["n"] = int(ts["n"]) + put
					n -= put
					set_slot(t, ts)
			elif pass_i == 1 and ts == null and can_place(t, id):
				var put := mini(slot_cap(t, id), n)
				set_slot(t, {"id": id, "n": put})
				n -= put
	st["n"] = n
	set_slot(i, st)
	return n < start


## Dragging a held stack across slots: left shares it out evenly, right
## puts one in each.
func inv_spread(indices: Array, button: int) -> void:
	if cursor == null:
		return
	var id: String = cursor["id"]
	var targets := []
	for t in indices:
		if t == OUTPUT or t == F_OUT or t < 0:
			continue
		var ts = get_slot(t)
		if can_place(t, id) and (ts == null or (ts["id"] == id and int(ts["n"]) < slot_cap(t, id))):
			targets.append(t)
	if targets.is_empty():
		return
	var each := 1 if button == MOUSE_BUTTON_RIGHT else maxi(1, int(cursor["n"]) / targets.size())
	for t in targets:
		if cursor == null or int(cursor["n"]) <= 0:
			break
		var ts = get_slot(t)
		var have: int = 0 if ts == null else int(ts["n"])
		var put := mini(mini(each, int(cursor["n"])), slot_cap(t, id) - have)
		set_slot(t, {"id": id, "n": have + put})
		cursor["n"] = int(cursor["n"]) - put
	if int(cursor["n"]) <= 0:
		cursor = null
	audio.play("ui_click", -8.0, 0.05)
	_render_hotbar()


## Double click while holding a stack: gather every stack of that kind
## (from the pack, hotbar and crafting grid) onto it.
func inv_gather(_i: int) -> void:
	if cursor == null:
		return
	var id: String = cursor["id"]
	var cap := stack_max(id)
	var from: Array = range(0, slots.size()) + range(GRID0, GRID0 + 9)
	for t in from:
		if int(cursor["n"]) >= cap:
			break
		var ts = get_slot(t)
		if ts == null or ts["id"] != id:
			continue
		var take := mini(int(ts["n"]), cap - int(cursor["n"]))
		ts["n"] = int(ts["n"]) - take
		cursor["n"] = int(cursor["n"]) + take
		set_slot(t, ts)
	audio.play("ui_click", -8.0, 0.05)
	_render_hotbar()


# ---------------------------------------------------------------- crafting grid

func _grid_w() -> int:
	return 3 if inv_mode == "table" else 2


## The recipe the crafting grid makes right now, or {}.
func _grid_recipe() -> Dictionary:
	var r := Crafting.match_grid(grid, _grid_w(), _known_recipes())
	if not r.is_empty() and r.get("once", false) and count(r["out"]) > 0:
		return {}
	return r


## Takes what the grid makes: one craft onto the held stack, or with
## shift as many as fit into your inventory.
func _take_output(shift: bool) -> void:
	var r := _grid_recipe()
	if r.is_empty():
		return
	if shift:
		var made := 0
		while not r.is_empty() and made < 64:
			if not _fits(r["out"], int(r["n"])):
				break
			_consume_grid()
			_add_to_main(r["out"], int(r["n"]))
			made += int(r["n"])
			_on_crafted(r)
			r = _grid_recipe()
		return
	if cursor == null:
		cursor = {"id": r["out"], "n": int(r["n"])}
	elif cursor["id"] == r["out"] and int(cursor["n"]) + int(r["n"]) <= stack_max(r["out"]):
		cursor["n"] = int(cursor["n"]) + int(r["n"])
	else:
		return
	_consume_grid()
	_on_crafted(r)


func _consume_grid() -> void:
	for c in 9:
		var s = grid[c]
		if s != null:
			s["n"] = int(s["n"]) - 1
			grid[c] = s if int(s["n"]) > 0 else null


## True if n more of an item would fit in the hotbar and pack.
func _fits(id: String, n: int) -> bool:
	var cap := stack_max(id)
	for s in slots:
		if s == null:
			n -= cap
		elif s["id"] == id:
			n -= maxi(0, cap - int(s["n"]))
		if n <= 0:
			return true
	return false


## Puts whatever is on the crafting grid back in your inventory.
func _clear_grid() -> void:
	for c in 9:
		if grid[c] != null:
			var left := _add_to_main(grid[c]["id"], int(grid[c]["n"]))
			if left > 0:
				drop_item(grid[c]["id"], left, player.pos + Vector3(0, 0.6, 0), Vector3.UP * 2.0, 2.5)
			grid[c] = null
	_ghost = []


## The recipes listed in the recipe book (ones you can make first).
func _book_recipes() -> Array:
	var known := _known_recipes()
	var w := _grid_w()
	var ok := []
	var fits := []
	var rest := []
	for r in known:
		if not Crafting.fits(r, w):
			rest.append(r)
		elif _can_make(r):
			ok.append(r)
		else:
			fits.append(r)
	return ok + fits + rest


## True if your inventory and the grid hold enough for one craft.
func _can_make(r: Dictionary) -> bool:
	var need: Dictionary = r["need"]
	for id in need:
		var have := count(id)
		for s in grid:
			if s != null and s["id"] == id:
				have += int(s["n"])
		if have < int(need[id]):
			return false
	return not (r.get("once", false) and count(r["out"]) > 0)


## Clicking a recipe in the book lays it out on the grid from your
## inventory (shift: as many times as you can).
func fill_recipe(k: int, shift: bool) -> void:
	var book := _book_recipes()
	if k < 0 or k >= book.size():
		return
	var r: Dictionary = book[k]
	if not Crafting.fits(r, _grid_w()):
		toast("That needs a workbench's 3 by 3 grid")
		audio.play("deny", -6.0)
		return
	if cursor != null:
		_return_held()
	var lay := Crafting.layout(r)
	var current := _grid_recipe()
	if current.is_empty() or current["out"] != r["out"]:
		_clear_grid()
	var placed := 0
	for t in (64 if shift else 1):
		var can := true
		for c in 9:
			if lay[c] == "":
				continue
			if grid[c] != null and (grid[c]["id"] != lay[c] or int(grid[c]["n"]) >= stack_max(lay[c])):
				can = false
		for id in r["need"]:
			if count(id) < int(r["need"][id]):
				can = false
		if not can:
			break
		for c in 9:
			if lay[c] == "":
				continue
			remove_item(lay[c], 1)
			if grid[c] == null:
				grid[c] = {"id": lay[c], "n": 0}
			grid[c]["n"] = int(grid[c]["n"]) + 1
		placed += 1
	if placed == 0:
		# Not enough: show where everything goes.
		if _grid_empty():
			_ghost = lay
		var miss := PackedStringArray()
		for id in r["need"]:
			if count(id) < int(r["need"][id]):
				miss.append("%d %s" % [int(r["need"][id]) - count(id), items[id]["name"]])
		if not miss.is_empty():
			toast("You need " + ", ".join(miss) + " more")
		audio.play("deny", -8.0)
	else:
		_ghost = []
		audio.play("ui_click", -6.0, 0.05)
	_render_hotbar()


func _grid_empty() -> bool:
	for s in grid:
		if s != null:
			return false
	return true


func book_toggle() -> void:
	book_open = not book_open
	_render_inv()


func book_turn(d: int) -> void:
	var pages := maxi(1, ceili(_book_recipes().size() / float(InvScreen.BOOK_PAGE)))
	book_page = posmod(book_page + d, pages)
	_render_inv()


## Everything the inventory screen draws.
func _inv_state() -> Dictionary:
	var r := _grid_recipe()
	var book := []
	var w := _grid_w()
	for b in _book_recipes():
		var parts := PackedStringArray()
		for id in b["need"]:
			parts.append("%d %s (have %d)" % [int(b["need"][id]), items[id]["name"], count(id)])
		var fits := Crafting.fits(b, w)
		var tip := "%s%s\n%s" % [("%d " % int(b["n"])) if int(b["n"]) > 1 else "", items[b["out"]]["name"], "\n".join(parts)]
		if not fits:
			tip += "\nNeeds a workbench"
		book.append({"id": b["out"], "item": items[b["out"]], "n": b["n"], "fits": fits, "ok": fits and _can_make(b), "tip": tip})
	var f := {}
	if inv_mode == "furnace":
		var fu := _furnace()
		f = {"in": fu["in"], "fuel": fu["fuel"], "out": fu["out"],
			"burn": float(fu["burn"]) / maxf(0.01, float(fu["burn_max"])) if float(fu["burn"]) > 0.0 else 0.0,
			"cook": float(fu["cook"])}
	return {
		"mode": inv_mode, "slots": slots, "armor": armor, "shield": offhand, "grid": grid,
		"output": _stack(r.get("out", ""), int(r.get("n", 0))),
		"ghost": _ghost, "furnace": f, "cursor": cursor, "items": items,
		"armor_points": armor_points(), "book_open": book_open, "book_page": book_page, "book": book,
	}


func _render_inv() -> void:
	hud.inv_screen.pad_slot = pad.inv_slot if pad != null else 0
	hud.inv_screen.render(_inv_state())


# ---------------------------------------------------------------- furnaces

## A furnace's contents, by its block: {"in", "fuel", "out" (stacks or
## null), "burn" (seconds of fuel left), "burn_max", "cook" (0..1)}.
func _furnace(key := "") -> Dictionary:
	if key == "":
		key = _furnace_key
	if not furnaces.has(key):
		furnaces[key] = {"in": null, "fuel": null, "out": null, "burn": 0.0, "burn_max": 0.0, "cook": 0.0}
	return furnaces[key]


static func _bkey(p: Vector3i) -> String:
	return "%d,%d,%d" % [p.x, p.y, p.z]


## Furnaces burn and smelt whether or not you are looking.
func _update_furnaces(dt: float) -> void:
	if furnaces.is_empty():
		return
	for key in furnaces.keys():
		var f: Dictionary = furnaces[key]
		var src = f["in"]
		var out = f["out"]
		var makes: String = Crafting.SMELT.get(src["id"], "") if src != null else ""
		var can: bool = makes != "" and (out == null or (out["id"] == makes and int(out["n"]) < stack_max(makes)))
		if float(f["burn"]) <= 0.0 and can and f["fuel"] != null:
			var fuel: Dictionary = f["fuel"]
			f["burn"] = float(Crafting.FUEL.get(fuel["id"], 0.0))
			f["burn_max"] = f["burn"]
			fuel["n"] = int(fuel["n"]) - 1
			if int(fuel["n"]) <= 0:
				f["fuel"] = null
		if float(f["burn"]) > 0.0:
			f["burn"] = float(f["burn"]) - dt
			if can:
				f["cook"] = float(f["cook"]) + dt / Crafting.SMELT_TIME
				if float(f["cook"]) >= 1.0:
					f["cook"] = 0.0
					src["n"] = int(src["n"]) - 1
					if int(src["n"]) <= 0:
						f["in"] = null
					if out == null:
						f["out"] = {"id": makes, "n": 1}
					else:
						out["n"] = int(out["n"]) + 1
					if makes == "iron":
						complete("iron")
			else:
				f["cook"] = 0.0
		else:
			f["cook"] = maxf(0.0, float(f["cook"]) - dt * 0.5)
		if f["in"] == null and f["fuel"] == null and f["out"] == null and float(f["burn"]) <= 0.0 and key != _furnace_key:
			furnaces.erase(key)
	if hud.screens["inv"].visible and inv_mode == "furnace":
		_furnace_redraw -= dt
		if _furnace_redraw <= 0.0:
			_furnace_redraw = 0.2
			_render_inv()


## A new stack {"id", "n"}, or null for none.
func _stack(id: String, n: int) -> Variant:
	if id == "" or n <= 0:
		return null
	return {"id": id, "n": n}


## A broken furnace gives back what was in it.
func _furnace_broken(bp: Vector3i) -> void:
	var key := _bkey(bp)
	if not furnaces.has(key):
		return
	var f: Dictionary = furnaces[key]
	for k in ["in", "fuel", "out"]:
		if f[k] != null:
			add_item(f[k]["id"], int(f[k]["n"]))
	furnaces.erase(key)


# ---------------------------------------------------------------- armour

## Armour points from everything you wear (0..20). Each point takes 4%
## off the damage of a blow, so a full set of iron (15) takes 60% off.
func armor_points() -> int:
	var pts := 0
	for a in armor:
		if a != null:
			pts += int(items[a["id"]].get("def", 0))
	return mini(pts, 20)


## Puts on the armour or shield in your hand (swapping with what you wore).
func _equip_held() -> void:
	var s = slots[sel]
	if s == null:
		return
	var it: Dictionary = items[s["id"]]
	var target := -1
	if it.has("slot"):
		target = ARMOR0 + ARMOR_SLOTS.find(it["slot"])
	elif it.has("shield"):
		target = SHIELD_SLOT
	if target < 0:
		return
	var old = get_slot(target)
	set_slot(target, {"id": s["id"], "n": 1})
	s["n"] = int(s["n"]) - 1
	slots[sel] = s if int(s["n"]) > 0 else null
	if old != null:
		if slots[sel] == null:
			slots[sel] = old
		else:
			add_item(old["id"], int(old["n"]))
	audio.play("shield_up", -4.0)
	toast("Put on the %s" % it["name"])
	_render_hotbar()


# ---------------------------------------------------------------- items on the ground

## An item lying on the ground: it falls, bobs, and is picked up when you
## walk over it (once it has lain there for `delay` seconds).
func drop_item(id: String, n: int, at: Vector3, vel: Vector3, delay := 1.5) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = item_mesh(id)
	var sc := 0.28 if items[id].has("block") else 0.4
	mi.scale = Vector3(sc, sc, sc)
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	ground_items.append({"id": id, "n": n, "node": mi, "vel": vel, "t": delay, "age": 0.0})


## Throws items out in front of you (from the inventory screen).
func _throw(id: String, n: int) -> void:
	var f := player.forward_flat()
	drop_item(id, n, player.pos + Vector3(0, 1.3, 0) + f * 0.4, f * 4.0 + Vector3.UP * 2.5, 2.0)
	audio.play("swing", -8.0)


func _update_ground_items(dt: float) -> void:
	var i := 0
	while i < ground_items.size():
		var g: Dictionary = ground_items[i]
		var mi: MeshInstance3D = g["node"]
		g["age"] = float(g["age"]) + dt
		g["t"] = float(g["t"]) - dt
		var v: Vector3 = g["vel"]
		v.y -= 18.0 * dt
		var p := mi.position + v * dt
		if world.solid_at(p - Vector3(0, 0.18, 0)):
			p.y = floorf(p.y - 0.18) + 1.18
			v = Vector3(v.x * 0.5, 0.0, v.z * 0.5) if absf(v.y) < 3.0 else Vector3(v.x * 0.4, -v.y * 0.2, v.z * 0.4)
		if world.solid_at(Vector3(p.x, p.y, mi.position.z)) or world.solid_at(Vector3(mi.position.x, p.y, p.z)):
			p.x = mi.position.x
			p.z = mi.position.z
			v.x = 0.0
			v.z = 0.0
		g["vel"] = v
		mi.position = p
		mi.rotation.y += dt * 1.8
		if float(g["age"]) > 300.0:
			mi.queue_free()
			ground_items.remove_at(i)
			continue
		if float(g["t"]) <= 0.0 and not player.dead and mi.position.distance_to(player.pos + Vector3(0, 0.6, 0)) < 1.6:
			var left := _add_to_main(g["id"], int(g["n"]))
			if left < int(g["n"]):
				audio.play("pickup", -6.0, 0.1)
				_render_hotbar()
			if left <= 0:
				mi.queue_free()
				ground_items.remove_at(i)
				continue
			g["n"] = left
		i += 1


# ---------------------------------------------------------------- quest

func quest_done(q: Dictionary) -> bool:
	var steps: Array = q["steps"]
	return done.has(steps[-1]["id"])


func _render_quest() -> void:
	var q: Dictionary = quests[tracked]
	var steps := []
	for g in q["steps"]:
		var text := realm.step_text(g["id"], lore.step_text(g["id"], str(g["text"])))
		steps.append({"text": text.replace("(C)", "(%s)" % hud.prompt_key("craft")), "done": done.has(g["id"])})
	var extra := []
	for g in side:
		if g.has("needs") and not done.has(g["needs"]):
			continue
		# Finished side goals drop off the list, so it stays short.
		if done.has(g["id"]) or extra.size() >= 7:
			continue
		var text: String = g["text"]
		if g["id"] == "caches":
			text = "Find the lost caches (%d/%d)" % [caches_found, CACHE_COUNT]
		text = text.replace("(C)", "(%s)" % hud.prompt_key("craft")).replace("(M)", "(%s)" % hud.prompt_key("map"))
		extra.append({"text": text, "done": done.has(g["id"])})
	var others := 0
	for i in quests.size():
		if i != tracked and not quest_done(quests[i]):
			others += 1
	var footer := "%s  Switch quest (%d more)" % [hud.prompt_key("quest"), others] if others > 0 else ""
	hud.set_quest(q["title"], steps, extra, footer)


func render_quest() -> void:
	_render_quest()


## Q cycles the tracked quest through the ones not finished yet.
func cycle_quest() -> void:
	for k in range(1, quests.size() + 1):
		var i := (tracked + k) % quests.size()
		if not quest_done(quests[i]):
			tracked = i
			break
	_render_quest()
	audio.play("ui_click", -6.0, 0.0)


func complete(id: String) -> void:
	if done.has(id):
		return
	done[id] = true
	var finished := ""
	for i in quests.size():
		var steps: Array = quests[i]["steps"]
		for g in steps:
			if g["id"] == id:
				toast("Quest: " + str(g["text"]))
				if g == steps[-1]:
					finished = quests[i]["title"]
				elif not quest_done(quests[i]):
					tracked = i
	for g in side:
		if g["id"] == id:
			toast("Done: " + (str(g["text"]) if id != "caches" else "Found every lost cache"))
	if quest_done(quests[tracked]):
		for i in quests.size():
			if not quest_done(quests[i]):
				tracked = i
				break
	_render_quest()
	if finished != "":
		audio.play("quest", -2.0, 0.0)
		hud.show_banner("Quest complete", finished)
	elif not (id in ["vent_recipe", "wren_recipes", "hunt"]):
		audio.play("goal", -4.0, 0.0)


func toast(msg: String) -> void:
	hud.toast(msg)


# ---------------------------------------------------------------- dialogue

func _say(speaker: String, lines: Array, on_done := Callable()) -> void:
	_dialog = lines
	_dialog_i = 0
	_dialog_speaker = speaker
	_dialog_done = on_done
	_choice_i = 0
	mouse_down = false
	hud.set_prompt("")
	_show_line()


func _show_line() -> void:
	var line = _dialog[_dialog_i]
	if line is Dictionary:
		hud.show_dialog(_dialog_speaker, str(line["text"]), line["options"], _choice_i)
	else:
		hud.show_dialog(_dialog_speaker, str(line).replace("Press C to craft", "Press %s to craft" % hud.prompt_key("craft")))
	audio.play("talk%d" % (1 + _dialog_i % 3), -6.0, 0.05)


## True while a line with options to pick from is shown.
func choosing() -> bool:
	return talking() and _dialog[_dialog_i] is Dictionary


## Moves the highlighted option up (-1) or down (1).
func choice_move(d: int) -> void:
	if not choosing():
		return
	var n: int = _dialog[_dialog_i]["options"].size()
	_choice_i = (_choice_i + d + n) % n
	audio.play("ui_click", -8.0, 0.0)
	_show_line()


## Picks an option on the current line and goes on.
func choice_pick(i: int) -> void:
	if not choosing():
		return
	var line: Dictionary = _dialog[_dialog_i]
	_dialog = []
	_choice_i = 0
	hud.hide_dialog()
	audio.play("ui_click", -4.0, 0.0)
	var f: Callable = line["pick"]
	f.call(i)


func _advance_dialog() -> void:
	if choosing():
		choice_pick(_choice_i)
		return
	_dialog_i += 1
	if _dialog_i < _dialog.size():
		_show_line()
		return
	_dialog = []
	hud.hide_dialog()
	if _dialog_done.is_valid():
		_dialog_done.call()


func talking() -> bool:
	return not _dialog.is_empty()


func _talk_to_bryn() -> void:
	var ll: Array = lore.bryn_lines()
	if not ll.is_empty():
		_say("Bryn", ll, lore.bryn_done)
		return
	var idle: Array = lore.bryn_idle()
	if not idle.is_empty() and done.has("return"):
		_say("Bryn", idle)
		return
	if not done.has("talk"):
		_say("Bryn", [
			"Ah, a Mender! I hoped one would come. I'm Bryn. I study the old Loomwrights, who kept this land woven tight with living threads of stone.",
			"Their great Loom, the Heartloom, has stood still for three hundred years, and the Fray is pulling the world apart. Feel how still the air is? Even Aeron's wind is fraying.",
			"East, past the river and up the cliffs, lie the Gale Steppes. Inside the great mesa there is a Loomwright place, the Windworn Hollow. Its Thread Node holds the wind.",
			"You'll need wings to ride that wind. Gather leaves and sticks and craft a Leaf Glider. Then find the Hollow, restore the Node, and come back to me.",
		], func() -> void: complete("talk"))
	elif done.has("node") and not done.has("return"):
		_say("Bryn", [
			"You did it! I felt the wind turn over, all the way down here.",
			"The Hollow taught you its trick. Here: the Loomwright updraft vent. Three stone and a piece of Skyglass make one, and you can set it down anywhere.",
			"Every cliff in the land is a glide route now. There are five more Spires out there, each with its own Hollow... and something about that Node troubles me. Come and talk to me again when you've rested.",
		], _reward)
	elif done.has("return"):
		_say("Bryn", [
			"Set a vent at the foot of a cliff and glide over it. Skyglass grows in pale blue clusters across the Steppes.",
			"The Loomwrights hid caches all over the land, too. The riddles are on the tablet by the fire.",
			"And there is a shrine in the hills across the river, south-east of here. Loomstone inside, so bring something to build with.",
		])
	elif not done.has("glider"):
		_say("Bryn", [
			"Leaves come from any tree, and sticks from planks. Four planks make a workbench; stand by it and press C to craft. Five leaves and three sticks make a Leaf Glider.",
		])
	else:
		_say("Bryn", [
			"The great mesa is the biggest one in the Steppes. Its Loomstone doorway faces west, toward us.",
			"And mind the gusts up there. You'll hear a whistle just before one hits.",
		])


func _talk_to_wren() -> void:
	var lw: Array = lore.wren_lines() if done.has("wren_return") and not wren.walking() else []
	if wren.walking():
		_say("Wren", ["Coming, coming! Carts are slow, and so am I."])
	elif not done.has("wren_talk") and done.has("bridge"):
		_say("Wren", [
			"Oh! Hello there! I'm Wren. I build things: gliders, gadgets, anything with a spring in it.",
			"My cart's been stuck on this side of the river since the old ford washed out... and you've built a bridge! Did you read my mind?",
			"Here's my thanks: ladders and spring pads. Craft them at a workbench. Ladders cost no stamina, and they cling to anything, even Loomstone.",
			"A spring pad flings you into the sky, so open your glider at the top. I'll set up a workbench by Bryn's fire.",
		], func() -> void:
			complete("wren_talk")
			_reward_wren())
	elif not done.has("wren_talk"):
		_say("Wren", [
			"Oh! Hello there! I'm Wren. I build things: gliders, gadgets, anything with a spring in it.",
			"My cart's stuck on this side of the river. The old ford washed out, and carts don't swim.",
			"Bryn's camp is just over there, and I'd love to set up shop by the fire. Could you build me a bridge?",
			"Anything across the water near my red flags. Planks, stone, even dirt. It just has to be dry, with no step taller than one block.",
		], func() -> void: complete("wren_talk"))
	elif not done.has("bridge"):
		_say("Wren", [
			"Across the river, somewhere near my red flags. Keep it above the water and no steps taller than one block, or the cart tips over.",
		])
	elif not done.has("wren_return"):
		_say("Wren", [
			"You did it! And it holds! Look at that.",
			"Here's my thanks: ladders and spring pads. Craft them at a workbench. Ladders cost no stamina, and they cling to anything, even Loomstone.",
			"A spring pad flings you into the sky, so open your glider at the top. I'll set up a workbench by Bryn's fire.",
		], _reward_wren)
	elif not lw.is_empty():
		_say("Wren", lw)
	elif not done.has("shrine_chest"):
		_say("Wren", [
			"Stand near a workbench and press C. Four planks make one, if you want your own.",
			"Bryn says the shrine in the hills keeps its treasure on a ledge nobody can climb. Sounds like a job for a ladder!",
		])
	else:
		_say("Wren", [
			"A spring pad next to an updraft vent... now that's a launch. Try it!",
		])


func _reward_wren() -> void:
	complete("wren_return")
	complete("wren_recipes")
	add_item("ladder", 4)
	add_item("spring", 1)
	toast("Learned recipes: Ladder, Spring Pad")
	var h: int = world.spots["camp_h"]
	var bench := Vector3i(World.CAMP_X + 6, h + 1, World.CAMP_Z - 3)
	world.set_block(bench.x, bench.y, bench.z, World.WORKBENCH)
	if not _wren_moved:
		_wren_moved = true
		var route := world.ford_route()
		var pts: Array = []
		for i in range(route.size() - 1, -1, -1):
			var c: Vector3i = route[i]
			pts.append(Vector3(c.x + 0.5, c.y + 1.0, c.z + 0.5))
		pts.append(Vector3(bench.x + 0.5, -1.0, bench.z + 2.0))
		wren.walk(pts)
	_render_quest()


func _reward() -> void:
	complete("return")
	complete("vent_recipe")
	add_item("vent", 2)
	toast("Learned a recipe: Updraft Vent")
	_render_quest()


# ---------------------------------------------------------------- health

func hurt_player(amount: int, from, attacker = null) -> void:
	if player.dead or player.invuln > 0.0:
		return
	if from != null and _try_block(from, attacker):
		return
	var pts := armor_points()
	if pts > 0 and from != null:
		# Armour takes 4% off per point; what is left over carries to the
		# next blow, so light hits still add up.
		var dmg := float(amount) * (1.0 - pts * 0.04) + _dmg_carry
		var whole := floori(dmg)
		_dmg_carry = dmg - whole
		if whole <= 0:
			player.invuln = 0.5
			fx.sparks(player.pos + Vector3(0, 1.0, 0))
			audio.play("shield_block", -6.0)
			return
		amount = whole
	player.hp -= amount
	player.invuln = 0.7
	player.regen_t = 0.0
	hud.set_hearts(player.hp, player.max_hp)
	hud.flash_hurt()
	audio.play("hurt", -3.0)
	if from != null:
		var src: Vector3 = from
		var d := player.pos - src
		d.y = 0.0
		d = d.normalized()
		player.vel = Vector3(d.x * 7.0, 5.0, d.z * 7.0)
		if player.mode != "walk":
			player.stop_glide()
			player.mode = "walk"
	if player.hp <= 0:
		player.dead = true
		running = false
		mouse_down = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		hud.show_screen("dead")


# ---------------------------------------------------------------- food, armour, axes

## Eats the food in your hand: Roast heals two hearts, raw meat half a heart.
func _eat() -> void:
	var id: String = slots[sel]["id"]
	var it: Dictionary = items[id]
	if player.hp >= player.max_hp:
		toast("You're not hungry (your hearts are full)")
		return
	player.hp = mini(player.max_hp, player.hp + int(it["food"]))
	remove_item(id, 1)
	hud.set_hearts(player.hp, player.max_hp)
	audio.play("pickup", -4.0, 0.0)
	player.swing_t = 0.25
	toast("Ate %s" % it["name"])
	if id == "roast":
		complete("eat")


## Chopping the bottom log of a tree with an axe fells the whole trunk, and
## the leaves around its crown fall with it.
func _fell_tree(bp: Vector3i) -> void:
	var below := world.get_b(bp.x, bp.y - 1, bp.z)
	if below == World.LOG:
		return
	var y := bp.y + 1
	while y < World.H and world.get_b(bp.x, y, bp.z) == World.LOG and y - bp.y < 16:
		y += 1
	var crown := world.get_b(bp.x, y, bp.z)
	if y == bp.y + 1 or not (crown == World.LEAVES or crown == World.PINE or world.get_b(bp.x + 1, y - 1, bp.z) in [World.LEAVES, World.PINE] or world.get_b(bp.x - 1, y - 1, bp.z) in [World.LEAVES, World.PINE]):
		return  # a post or a wall, not a tree
	var logs := 0
	for ly in range(bp.y + 1, y):
		world.set_block(bp.x, ly, bp.z, World.AIR)
		logs += 1
	var leaves := 0
	for dy in range(-4, 3):
		for dz in range(-3, 4):
			for dx in range(-3, 4):
				var b := world.get_b(bp.x + dx, y + dy, bp.z + dz)
				if b != World.LEAVES and b != World.PINE:
					continue
				if _log_near(Vector3i(bp.x + dx, y + dy, bp.z + dz), bp):
					continue
				world.set_block(bp.x + dx, y + dy, bp.z + dz, World.AIR)
				leaves += 1
	add_item("log", logs)
	if leaves > 0:
		add_item("leaves", maxi(1, leaves / 6))
		if _rng.randf() < 0.6:
			add_item("stick", 1 + _rng.randi() % 2)
	var top := Vector3(bp) + Vector3(0.5, float(y - bp.y) * 0.5, 0.5)
	fx.block_bits(top, block_color(World.LEAVES))
	fx.block_bits(Vector3(bp) + Vector3(0.5, 1.5, 0.5), block_color(World.LOG))
	_spawn_drop("log", top)
	audio.play_at("break_wood", top, 0.0, 0.0)
	toast("Timber! %d more logs" % logs)
	complete("fell")


## True if another tree's log is close to this leaf (so it stays put).
func _log_near(p: Vector3i, trunk: Vector3i) -> bool:
	for dy in range(-2, 2):
		for dz in range(-2, 3):
			for dx in range(-2, 3):
				var q := p + Vector3i(dx, dy, dz)
				if q.x == trunk.x and q.z == trunk.z:
					continue
				if world.get_b(q.x, q.y, q.z) == World.LOG:
					return true
	return false


# ---------------------------------------------------------------- shield

## The shield in your shield slot, or {} if there is none.
func best_shield() -> Dictionary:
	if offhand == null:
		return {}
	var best: Dictionary = items[offhand["id"]].duplicate()
	best["id"] = offhand["id"]
	return best


func _update_shield(dt: float) -> void:
	var sh := best_shield()
	var want := block_held and not sh.is_empty() and player.mode == "walk" and not player.in_water and not player.exhausted
	if want and not blocking:
		_block_t = 0.0
		audio.play("shield_up", -8.0)
		if not done.has("shield"):
			complete("shield")
	blocking = want
	player.blocking = blocking
	if blocking:
		_block_t += dt
		mouse_down = false
		if not player.first_person:
			player._turn_toward(player.cam_yaw, 16.0 * dt)
	if block_held and sh.is_empty() and not _shield_hint:
		_shield_hint = true
		var have := false
		for s in slots:
			if s != null and items[s["id"]].has("shield"):
				have = true
		if have:
			toast("Put your shield in the shield slot (%s opens your inventory)" % hud.prompt_key("inv"))
		else:
			toast("No shield yet: make a Wooden Shield at a workbench (6 planks, 1 stick)")


## A hit from the front while your shield is up is blocked: it costs some
## stamina instead of a heart, and knocks the attacker back. Raising the
## shield just as the hit lands is a perfect block: it costs nothing and
## stuns the attacker. Returns true if the hit was blocked.
func _try_block(from: Vector3, attacker) -> bool:
	if not blocking:
		return false
	var to := from - player.pos
	to.y = 0.0
	if to.length() < 0.01:
		return false
	var facing := Vector3(-sin(player.yaw), 0.0, -cos(player.yaw))
	if facing.dot(to.normalized()) < 0.25:
		return false  # from the side or behind
	var sh := best_shield()
	var perfect := _block_t <= PARRY_WINDOW
	var cost: float = 0.0 if perfect else float(sh.get("guard", 20.0))
	if player.stamina < cost:
		# Not enough stamina: the guard breaks and the hit gets through.
		player.use_stamina(player.stamina)
		blocking = false
		player.blocking = false
		audio.play("deny", -2.0)
		toast("Your guard broke! Let your stamina refill")
		return false
	player.use_stamina(cost)
	player.invuln = 0.5
	var away := -to.normalized()
	player.vel = Vector3(away.x * 3.0, 1.5, away.z * 3.0)
	if attacker != null and attacker.has_method("hit"):
		attacker.hit(0, player.pos)
		if perfect:
			attacker.vel *= 1.6
			attacker.hurt_t = 1.1
			attacker.hop_t = 1.6
	fx.sparks(player.pos + Vector3(0, 1.1, 0) + player.forward_flat() * 0.6, perfect)
	if perfect:
		audio.play("shield_parry", -2.0, 0.03)
		player.flash_shield(true)
		if not done.has("parry"):
			toast("Perfect block!")
		complete("block")
		complete("parry")
	else:
		audio.play("shield_block", -2.0)
		player.flash_shield(false)
		complete("block")
	return true


func _respawn() -> void:
	player.dead = false
	player.hp = player.max_hp
	player.stamina = player.max_stamina
	player.exhausted = false
	player.stop_glide()
	player.mode = "walk"
	player.pos = world.spawn
	player.vel = Vector3.ZERO
	hud.set_hearts(player.hp, player.max_hp)
	_resume()


# ---------------------------------------------------------------- pause / screens

func _resume() -> void:
	_return_cursor()
	hud.show_screen("")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_web_locked = false
	running = true
	_new_world_armed = false
	if not started:
		started = true
		if loaded_save:
			var r: String = world.region_at(player.pos + Vector3(0, 0.5, 0))
			var region_name: String = REGIONS.get(r, ["Adventure Plus"])[0]
			hud.show_banner("Welcome back", region_name)
		else:
			hud.show_banner("Hearthvale", REGIONS["hearthvale"][1])
			_seen_regions["hearthvale"] = true


func _pause() -> void:
	save_game()
	running = false
	mouse_down = false
	block_held = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.set_paused_title(started)
	hud.show_screen("start")


func _toggle_craft() -> void:
	open_crafting()


## C, the Craft button or the controller's crafting button: the workbench
## you stand by (3 by 3 grid), or your inventory's 2 by 2 grid.
func open_crafting() -> void:
	if hud.screens["inv"].visible:
		_resume()
		return
	var bench = _find_block(World.WORKBENCH)
	if bench != null:
		open_station("table", bench)
	else:
		_open_inv("inv")
		if not _craft_hinted:
			_craft_hinted = true
			toast("Big recipes need a workbench: stand by one (or use it) for a 3 by 3 grid")


func _toggle_inventory() -> void:
	if hud.screens["inv"].visible:
		_resume()
	else:
		_open_inv("inv")


## Opens a workbench ("table") or furnace at block bp.
func open_station(kind: String, bp: Vector3i) -> void:
	_furnace_key = _bkey(bp) if kind == "furnace" else ""
	_open_inv(kind)
	audio.play("chest_open" if kind == "furnace" else "craft", -8.0)


func _open_inv(mode: String) -> void:
	if not running or talking() or player.dead:
		return
	running = false
	mouse_down = false
	block_held = false
	inv_mode = mode
	_ghost = []
	book_page = 0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if pad != null:
		pad.inv_slot = 0
	_render_inv()
	hud.show_screen("inv")


## Closing the inventory: the stack you hold and anything left on the
## crafting grid go back into your pack (or drop if it is full).
func _return_cursor() -> void:
	_return_held()
	_clear_grid()
	inv_mode = "inv"
	_furnace_key = ""


func _return_held() -> void:
	if cursor == null:
		return
	var c: Dictionary = cursor
	cursor = null
	add_item(c["id"], c["n"])


# ---------------------------------------------------------------- input

func _unhandled_input(event: InputEvent) -> void:
	# Taps on a phone also arrive as pretend mouse clicks; the menus use
	# those, but in the world the on-screen controls handle every finger.
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var mm := event as InputEventMouseMotion
		player.cam_yaw -= mm.relative.x * 0.0024
		var top := 1.5 if player.first_person else 1.1
		player.cam_pitch = clampf(player.cam_pitch - mm.relative.y * 0.0024, -1.45, top)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if not running:
			return
		if talking():
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_advance_dialog()
			elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				choice_move(-1)
			elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				choice_move(1)
			return
		if OS.has_feature("web") and mb.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not touch.enabled and not GamepadControls.is_tv():
			# The browser did not lock the mouse yet: this click does it.
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			mouse_down = mb.pressed
			if mb.pressed:
				_deny_warned = false
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			# Right click places the selected block; with anything else in
			# hand, holding it raises your shield.
			if not mb.pressed:
				block_held = false
			elif not secondary_action():
				block_held = true
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			select_slot(sel - 1)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			select_slot(sel + 1)
	elif event is InputEventKey:
		var k := event as InputEventKey
		if k.physical_keycode == KEY_X and not k.echo:
			block_held = k.pressed
		if not k.pressed or k.echo:
			return
		var code := k.physical_keycode
		if running and choosing():
			if code >= KEY_1 and code <= KEY_4:
				var n: int = _dialog[_dialog_i]["options"].size()
				if code - KEY_1 < n:
					choice_pick(code - KEY_1)
				return
			if code == KEY_W or code == KEY_UP:
				choice_move(-1)
				return
			if code == KEY_S or code == KEY_DOWN:
				choice_move(1)
				return
			if code == KEY_ENTER or code == KEY_KP_ENTER:
				choice_pick(_choice_i)
				return
		if code == KEY_J:
			toggle_journal()
		elif code == KEY_M:
			toggle_map()
		elif code == KEY_C:
			open_crafting()
		elif code == KEY_E or code == KEY_I or code == KEY_TAB:
			_toggle_inventory()
		elif code == KEY_ESCAPE:
			if running and talking():
				_dialog = []
				hud.hide_dialog()
			elif running:
				_pause()
			elif hud.screens["inv"].visible or hud.screens["map"].visible or hud.screens["journal"].visible:
				_resume()
		elif not running:
			return
		elif code == KEY_F:
			if talking():
				_advance_dialog()
			else:
				_interact()
		elif talking():
			return
		elif code == KEY_SPACE:
			jump_pressed = true
		elif code == KEY_Q:
			cycle_quest()
		elif code == KEY_V:
			toggle_view()
		elif code == KEY_R:
			player.toggle_climb()
		elif code >= KEY_1 and code <= KEY_9:
			select_slot(code - KEY_1)


func toggle_view() -> void:
	player.first_person = not player.first_person
	toast("First person" if player.first_person else "Third person")


# Used by the on-screen controls (touch.gd) and the controller (pad.gd).
func place_block() -> void:
	secondary_action()


## Right click (the controller's left trigger, the phone's Place button):
## opens a workbench or furnace you look at, puts on armour or a shield
## in your hand, eats food or places a block. Returns false if it did
## none of these (then holding it raises your shield).
func secondary_action() -> bool:
	var tg := _current_target()
	if tg.has("block") and not talking():
		var b: int = tg["block"]["b"]
		if b == World.WORKBENCH:
			open_station("table", tg["block"]["pos"])
			return true
		if b == World.FURNACE:
			open_station("furnace", tg["block"]["pos"])
			return true
	var it := sel_item()
	if it.has("slot") or (it.has("shield") and (offhand == null or offhand["id"] != slots[sel]["id"])):
		_equip_held()
		return true
	if it.has("block") or it.has("food"):
		_place_block()
		return true
	return false


func interact() -> void:
	_interact()


func advance_dialog() -> void:
	_advance_dialog()


func skip_dialog() -> void:
	_dialog = []
	hud.hide_dialog()


func inv_click(i: int, button: int, shift: bool) -> void:
	_inv_click(i, button, shift)


## Closes the crafting, inventory or map screen and goes back to the world.
func close_menu() -> void:
	if hud.screens["inv"].visible or hud.screens["map"].visible or hud.screens["journal"].visible:
		_resume()


## Re-renders text that names keys or buttons, after the input in use changes.
func refresh_prompts() -> void:
	_render_quest()
	if talking():
		_show_line()


func pause() -> void:
	if running and not talking():
		_pause()


func toggle_inventory() -> void:
	_toggle_inventory()


func toggle_craft() -> void:
	open_crafting()


func toggle_map() -> void:
	if hud.screens["map"].visible:
		_resume()
		return
	if hud.screens["inv"].visible:
		_resume()
	if not running or talking():
		return
	running = false
	mouse_down = false
	block_held = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	map.reveal(world, player.pos, _sight(), true)
	_update_map_view(true)
	_warp_pick = ""
	hud.render_warps(warps.list_for_map(player.pos), not player.dead)
	hud.show_screen("map")
	audio.play("map_open", -4.0)


## Fast travel to a woken waystone (from the map's list or a tap on it).
func travel_to(key: String) -> void:
	if not warps.active.has(key) or player.dead or not started:
		return
	var w: Dictionary = warps.active[key]
	var at := Warps.arrive_at(w)
	if Vector2(at.x - player.pos.x, at.z - player.pos.z).length() < 6.0:
		return
	fx.sparks(player.pos + Vector3(0, 1.0, 0), true)
	player.stop_glide()
	player.mode = "walk"
	player.pos = at
	player.vel = Vector3.ZERO
	# Make sure there is room to stand (a player may have built there).
	while player.pos.y < World.H - 2 and (world.solid_at(player.pos + Vector3(0, 0.1, 0)) or world.solid_at(player.pos + Vector3(0, 1.2, 0))):
		player.pos.y += 1.0
	player.cam_yaw = PI
	player.yaw = PI
	_resume()
	world.stream(player.pos)
	player.update_camera(0.0)
	hud.show_banner(str(w["name"]), "Fast travel")
	audio.play("node", -6.0)
	fx.sparks(player.pos + Vector3(0, 1.0, 0), true)
	complete("warp")


## A tap on the map: on a woken waystone it picks it; a second tap travels.
func _map_tapped(at: Vector2) -> void:
	var key := warps.at_map_point(at, 14.0 / hud.map_view.zoom + 2.0)
	if key == "":
		_warp_pick = ""
		return
	if key == _warp_pick:
		travel_to(key)
		return
	_warp_pick = key
	hud.map_info.text = "%s: tap again to travel there" % warps.active[key]["name"]
	audio.play("ui_click", -6.0)


## J (or Journal on the pause screen): everything learned about the world.
func toggle_journal() -> void:
	if hud.screens["journal"].visible:
		_resume()
		return
	if hud.screens["inv"].visible or hud.screens["map"].visible:
		_resume()
	if talking() or not started:
		return
	running = false
	mouse_down = false
	block_held = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.show_journal(lore.journal_text(), lore.journal_count())
	audio.play("map_open", -4.0)


# ---------------------------------------------------------------- graphics

## "ultra" (computers with the Forward+ renderer) and "high" draw the
## world lit by the real sun with shadows and effects; "phone" loads less of
## the world and turns off the costlier effects so it runs smoothly on a
## phone. See atmos.gd for what each level draws.
func set_graphics(level: String) -> void:
	if level == "ultra" and not Atmosphere.renderer_is_forward():
		level = "high"
	graphics = level
	var phone := level == "phone"
	world.set_detail(5 if phone else World.VIEW, not phone)
	atmos.set_level(level)
	var reach := float(world.view * World.CH)
	_env.fog_depth_begin = 30.0 if phone else 70.0
	_env.fog_depth_end = reach - 8.0
	camera.far = reach + 40.0
	var vp := get_viewport()
	# Forward+ smooths edges in screen space (MSAA would hide the depth the
	# water reads); the Compatibility renderer uses MSAA.
	var forward := Atmosphere.renderer_is_forward()
	vp.msaa_3d = Viewport.MSAA_DISABLED if phone or forward else Viewport.MSAA_2X
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if forward and not phone else Viewport.SCREEN_SPACE_AA_DISABLED
	# A TV draws a big screen with a phone-sized chip: draw the world at
	# two thirds of the screen size there and let the TV scale it up.
	vp.scaling_3d_scale = (0.67 if GamepadControls.is_tv() else 0.8) if phone else 1.0
	_low_fx = phone
	fx.full = not phone
	hud.set_graphics_label(level)
	_save_settings()


## The next level for the graphics button: phone, high, then ultra (where
## the computer can draw it), then back to phone.
func next_graphics() -> String:
	match graphics:
		"phone":
			return "high"
		"high":
			return "ultra" if Atmosphere.renderer_is_forward() else "phone"
	return "phone"


func _load_settings() -> void:
	var cf := ConfigFile.new()
	var level := "phone" if TouchControls.is_phone() or GamepadControls.is_tv() else Atmosphere.best_level()
	if save_path != "" and cf.load(_settings_path()) == OK:
		level = cf.get_value("video", "graphics", level)
	set_graphics(level)


func _save_settings() -> void:
	if save_path == "":
		return
	var cf := ConfigFile.new()
	cf.load(_settings_path())
	cf.set_value("video", "graphics", graphics)
	cf.save(_settings_path())


## Settings live next to the save: user://world.settings.cfg.
func _settings_path() -> String:
	return save_path.get_basename() + ".settings.cfg"


## What F would do right now: {"text": prompt, "do": Callable} or {}.
func _interaction() -> Dictionary:
	var folk := realm.interaction(player.pos)
	if not folk.is_empty():
		return folk
	for n in npcs:
		var npc: Npc = n
		if (npc.pos - player.pos).length() < 3.2:
			var f: Callable = _talk_to_bryn if npc == bryn else _talk_to_wren
			return {"text": "F  Talk to " + npc.display_name, "do": f}
	if lore.sable.visible and (lore.sable.pos - player.pos).length() < 3.2:
		return {"text": "F  Talk to Sable", "do": lore.talk_to_sable}
	var tg := _current_target()
	if not tg.has("block"):
		return {}
	var hit: Dictionary = tg["block"]
	var bp: Vector3i = hit["pos"]
	var b: int = hit["b"]
	if b == World.TABLET:
		var key: String = world.tablets.get(bp, "hollow_0")
		var text := "F  Read the tablet"
		if key == "riddles":
			text = "F  Read the riddle tablet"
		elif key.begins_with("ruin_"):
			text = "F  Read the inscription"
		elif key.begins_with("board_"):
			text = "F  Read the job board"
		elif key.begins_with("knotless_"):
			text = "F  Read the note"
		elif lore.is_lore_tablet(key):
			text = "F  Read the carving"
		return {"text": text, "do": func() -> void: _read_tablet(key)}
	if b == World.LOOMDOOR and not lore.guards_done and world.sanctum.has("veil"):
		var v: Array = world.sanctum["veil"]
		var a: Vector3i = v[0]
		var c: Vector3i = v[1]
		if bp.x >= a.x and bp.x <= c.x and bp.y >= a.y and bp.y <= c.y and bp.z >= a.z and bp.z <= c.z:
			return {"text": "A cage of threads holds the Thread Node. Defeat the guardians", "do": lore.use_node}
	if b == World.NODE:
		var which: String = world.nodes.get(bp, "hollow")
		if which == "sanctum":
			var t := lore.node_prompt()
			return {} if t == "" else {"text": t, "do": lore.use_node}
		return {"text": "F  Restore the Thread Node", "do": _restore_node if which == "hollow" else _restore_shrine_node}
	if b == World.CHEST:
		return {"text": "F  Open the chest", "do": func() -> void: _open_chest(bp)}
	if b == World.WORKBENCH:
		return {"text": "F  Use the workbench", "do": func() -> void: open_station("table", bp)}
	if b == World.FURNACE:
		return {"text": "F  Use the furnace", "do": func() -> void: open_station("furnace", bp)}
	if b == World.LOOMSTONE and warps.is_pillar(bp):
		return {"text": "F  Travel to a waystone", "do": toggle_map}
	if b == World.CRATE:
		return {"text": "F  Push the crate", "do": func() -> void: _push_crate(bp)}
	return {}


func _read_tablet(key: String) -> void:
	if key.begins_with("board_"):
		realm.read_board(key)
		return
	if lore.is_lore_tablet(key):
		_say(lore.tablet_speaker(key), lore.tablet_lines(key))
		lore.on_read(key)
		return
	var lines: Array = TABLETS.get(key, TABLETS["hollow_0"])
	_say("Loomwright tablet", lines)
	if key == "shrine_1" and not _gate1_open:
		_reset_crates([0])
	elif key == "shrine_reset" and not _gate2_open:
		_reset_crates([1, 2])


func _interact() -> void:
	var it := _interaction()
	if it.has("do"):
		var f: Callable = it["do"]
		f.call()


# ---------------------------------------------------------------- main loop

func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	_time += delta
	if running and not player.dead and not talking():
		_update_gusts(dt)
		player.update(dt, jump_pressed)
		for e in enemies:
			if e is Creature:
				continue  # the realm moves its own creatures
			# Thornlings left far behind find their way to wherever you are.
			if e.alive and not e.guardian and e.pos.distance_to(player.pos) > 110.0:
				e.alive = false
				e.visible = false
				e.respawn_t = 3.0 + _rng.randf() * 8.0
			e.update(dt, world, player, self)
		realm.update(dt)
		warps.update(dt)
		_update_shield(dt)
		_update_interaction(dt)
		_update_hollow()
		_update_shrine()
		_update_bridge(dt)
		lore.update(dt)
		var it := _interaction()
		hud.set_prompt(it.get("text", ""))
		_check_web_mouse()
	else:
		player.wind = Vector3.ZERO
		player.animate(0.0)
		player.update_camera(0.0)
		hud.set_prompt("")
	jump_pressed = false
	if running and not player.dead:
		_autosave_t -= delta
		if _autosave_t <= 0.0:
			save_game()
	for n in npcs:
		n.update(dt, player.pos)
	world.flush_dirty()
	world.stream(player.pos)
	_water.position.x = snappedf(player.pos.x, 16.0)
	_water.position.z = snappedf(player.pos.z, 16.0)
	_sea_floor.position.x = _water.position.x
	_sea_floor.position.z = _water.position.z
	_update_region(dt)
	_update_map(dt)
	_update_vents(dt)
	_update_lights(dt)
	atmos.update(dt if running and started else 0.0)
	fx.update(dt, player.pos, player.vel, smoothstep(0.0, -0.2, atmos.sun_height), _dark > 0.5, player.mode == "glide")
	_update_shadows()
	_update_drops(dt)
	_update_furnaces(dt)
	if running:
		_update_ground_items(dt)

	var st := player.stamina / player.max_stamina
	hud.set_stamina(st, player.exhausted or st < 0.25)
	var state := "On foot"
	match player.mode:
		"climb", "mantle":
			state = "Climbing"
		"glide":
			state = "Riding the updraft" if world.updraft_at(player.pos) > 0.0 else "Gliding"
		_:
			if player.in_water:
				state = "Swimming"
			elif not player.grounded:
				state = "Falling"
	if player.wind.length() > 1.0:
		state = "Gust!"
	hud.set_state(state)
	hud.set_compass(-player.cam_yaw, _compass_markers())
	_beacon_mat.albedo_color.a = 0.2 + sin(_time * 2.0) * 0.08

	# Wind rushing past while gliding.
	var glide_level := 0.0
	if running and player.mode == "glide":
		glide_level = clampf(player.vel.length() / 14.0, 0.2, 0.7)
	audio.set_loop("glide_wind", glide_level)


## Where the tracked quest wants you to go next, or null.
func _quest_target():
	var title: String = quests[tracked]["title"]
	if title == "The Stilled Wind":
		if not done.has("talk") or done.has("node"):
			return bryn.pos
		return Vector3(World.HOLLOW_X0 - 6, World.HOLLOW_FY, World.MESA_CZ)
	if title == "A Bridge for Wren":
		if done.has("bridge") and done.has("wren_talk") or not done.has("wren_talk"):
			return wren.pos
		var a: Vector2i = world.ford["a"]
		return Vector3(a.x + 3, 0, a.y)
	if title == "The Seventh Thread":
		return lore.target()
	if quests[tracked].get("job", false):
		return realm.target()
	if title == "The Hearthroot Shrine" and not done.has("shrine_chest"):
		if not done.has("shrine_find"):
			return Vector3(World.SHRINE_X0 - 5, World.SHRINE_FY, (World.SHRINE_Z0 + World.SHRINE_Z1) / 2.0)
		return null
	return null


func _bearing(to: Vector3) -> float:
	return atan2(to.x - player.pos.x, -(to.z - player.pos.z))


func _compass_markers() -> Array:
	var out := [{"bearing": _bearing(Vector3(World.CAMP_X, 0, World.CAMP_Z)), "color": Color("f4efe3"), "label": "Camp"}]
	var t = _quest_target()
	if t != null:
		var tv: Vector3 = t
		if Vector2(tv.x - player.pos.x, tv.z - player.pos.z).length() > 4.0:
			out.append({"bearing": _bearing(tv), "color": Color("f2b84b"), "label": "Quest"})
	var town = realm.nearest_town(player.pos)
	if town != null:
		out.append({"bearing": _bearing(town), "color": Color("e6d3a8"), "label": "Town"})
	return out


# ---------------------------------------------------------------- map

## How far you can see to fill in the map: further when high above the ground.
func _sight() -> float:
	var ground := player.pos.y
	var top = world._ctop.get(Vector2i(floori(player.pos.x) >> 4, floori(player.pos.z) >> 4))
	if top != null:
		ground = top[(floori(player.pos.x) & 15) + ((floori(player.pos.z) & 15) << 4)] + 1.0
	var above := clampf((player.pos.y - ground) / 20.0, 0.0, 1.0)
	if underground():
		return 12.0
	return MapData.SIGHT + MapData.SIGHT_HIGH * above


func _update_map(dt: float) -> void:
	_map_t -= dt
	if _map_t > 0.0 or not started:
		return
	_map_t = 0.15
	map.reveal(world, player.pos, _sight())


## Places worth marking on the map: the camp, your quest, and landmarks
## you have found.
func map_markers() -> Array:
	var out := [{"pos": Vector2(World.CAMP_X, World.CAMP_Z), "color": Color("f4efe3"), "label": "Camp"}]
	if _seen_regions.has("hollow") or done.has("hollow"):
		out.append({"pos": Vector2(World.MESA_CX, World.MESA_CZ), "color": Color("9fd8e8"), "label": "Windworn Hollow"})
	if _seen_regions.has("shrine") or done.has("shrine_find"):
		out.append({"pos": Vector2((World.SHRINE_X0 + World.SHRINE_X1) / 2.0, (World.SHRINE_Z0 + World.SHRINE_Z1) / 2.0), "color": Color("9fd8e8"), "label": "Hearthroot Shrine"})
	if lore.sable_here() or _seen_regions.has("sanctum"):
		out.append({"pos": Vector2(World.STONES_X, World.STONES_Z), "color": Color("b9a8c9"), "label": "Stilling Stones"})
	if map.explored(World.NEEDLE_X, World.NEEDLE_Z):
		out.append({"pos": Vector2(World.NEEDLE_X, World.NEEDLE_Z), "color": Color("79f0ff"), "label": "Needle Rock"})
	if map.explored(wren.pos.x, wren.pos.z):
		out.append({"pos": Vector2(wren.pos.x, wren.pos.z), "color": Color("e6d3a8"), "label": "Wren"})
	out.append_array(realm.map_markers())
	out.append_array(warps.map_markers(player.pos))
	var t = _quest_target()
	if t != null:
		var tv: Vector3 = t
		out.append({"pos": Vector2(tv.x, tv.z), "color": Color("f2b84b"), "label": "Quest"})
	return out


func _update_map_view(recenter := false) -> void:
	var v := hud.map_view
	v.you = Vector2(player.pos.x, player.pos.z)
	v.you_yaw = player.yaw
	v.markers = map_markers()
	if recenter or v.follow:
		v.center = v.you
	var r: String = world.region_at(player.pos + Vector3(0, 0.5, 0))
	var region_name: String = REGIONS.get(r, [r.capitalize()])[0]
	hud.map_info.text = "%s    x %d, z %d" % [region_name, floori(player.pos.x), floori(player.pos.z)]
	v.queue_redraw()


func _update_region(dt: float) -> void:
	_region_t -= dt
	if _region_t > 0.0:
		return
	_region_t = 0.3
	if started and not done.has("cave") and not world.on_island(player.pos) and underground():
		complete("cave")
		hud.show_banner("Underground", "Dig for coal and iron. Sunstone hides deep under the mountains")
	var r := world.region_at(player.pos + Vector3(0, 0.5, 0))
	if r == region:
		return
	region = r
	if WILD_AUDIO.has(r):
		audio.play_music(WILD_AUDIO[r][0])
		audio.play_ambience(WILD_AUDIO[r][1])
	else:
		audio.play_music("shrine" if r == "sanctum" else r)
		audio.play_ambience({"hearthvale": "meadow", "steppes": "steppes", "hollow": "hollow", "shrine": "hollow", "sanctum": "hollow"}[r])
	if not started:
		return
	if not _seen_regions.has(r):
		_seen_regions[r] = true
		hud.show_banner(REGIONS[r][0], REGIONS[r][1])
	if r == "steppes":
		complete("steppes")
	elif r == "hollow":
		complete("hollow")
	elif r == "shrine":
		complete("shrine_find")


## True when there is a thick roof of rock over the hero's head.
func underground() -> bool:
	var x := floori(player.pos.x)
	var z := floori(player.pos.z)
	var rock := 0
	for y in range(floori(player.pos.y) + 2, mini(floori(player.pos.y) + 24, World.H)):
		var b := world.get_b(x, y, z)
		if b == World.STONE or b == World.DIRT or b in World.ORES or b == World.SAND or b == World.CLAY:
			rock += 1
	return rock >= 4


## Gusts sweep across the Steppes every so often, with a whistle first.
func _update_gusts(dt: float) -> void:
	_gust_next -= dt
	var exposed := region == "steppes" and world.open_sky(player.pos)
	if _gust_next < 1.2 and not _gust_warned:
		_gust_warned = true
		if exposed:
			audio.play("gust_warn", -4.0)
	if _gust_next <= 0.0:
		_gust_left = 2.6
		_gust_next = _rng.randf_range(9.0, 16.0)
		_gust_warned = false
		_gust_dir = Vector3.LEFT.rotated(Vector3.UP, _rng.randf_range(-0.7, 0.7))
		if exposed:
			audio.play("gust", -2.0)
	var strength := 0.0
	if _gust_left > 0.0:
		_gust_left -= dt
		strength = sin(PI * (1.0 - _gust_left / 2.6)) * 4.5
	player.wind = _gust_dir * strength if exposed else Vector3.ZERO


## The plate puzzle: weight on both plates opens the sealed door.
func _update_hollow() -> void:
	if _door_open or region != "hollow":
		return
	var plates: Array = world.hollow["plates"]
	var pressed_all := true
	for i in plates.size():
		var p: Vector3i = plates[i]
		var on := world.get_b(p.x, p.y + 1, p.z) != World.AIR or _standing_on(p)
		if on != _plate_state[i]:
			_plate_state[i] = on
			world.set_block(p.x, p.y, p.z, World.PLATE_ON if on else World.PLATE)
			audio.play_at("plate_on" if on else "plate_off", Vector3(p) + Vector3(0.5, 1, 0.5))
		if not on:
			pressed_all = false
	if pressed_all:
		_door_open = true
		var a: Vector3i = world.hollow["door"][0]
		var b: Vector3i = world.hollow["door"][1]
		for y in range(a.y, b.y + 1):
			for z in range(a.z, b.z + 1):
				world.set_block(a.x, y, z, World.AIR)
		audio.play_at("door", Vector3(a) + Vector3(0.5, 1.5, 1.0), 2.0, 0.0)
		complete("door")
		toast("The sealed door grinds open")


func _standing_on(p: Vector3i) -> bool:
	var q := player.pos
	return player.grounded and absf(q.y - (p.y + 1)) < 0.15 \
		and q.x + player.hw > p.x and q.x - player.hw < p.x + 1 \
		and q.z + player.hw > p.z and q.z - player.hw < p.z + 1


## True when something (a crate, a block or the hero) weighs down a plate.
func _plate_pressed(p: Vector3i) -> bool:
	return world.get_b(p.x, p.y + 1, p.z) != World.AIR or _standing_on(p)


## The Hearthroot Shrine: one crate opens the first gate, two crates the
## second. Its plates are heavy: only a crate or a block weighs them down.
func _update_shrine() -> void:
	if region != "shrine" or _gate2_open:
		return
	var plates: Array = world.shrine["plates"]
	for i in plates.size():
		var p: Vector3i = plates[i]
		var on := world.get_b(p.x, p.y + 1, p.z) != World.AIR
		if not on and _standing_on(p) and not _heavy_hint:
			_heavy_hint = true
			toast("The plate barely moves. It needs something heavier than you")
		if on != _shrine_plates[i]:
			_shrine_plates[i] = on
			world.set_block(p.x, p.y, p.z, World.PLATE_ON if on else World.PLATE)
			audio.play_at("plate_on" if on else "plate_off", Vector3(p) + Vector3(0.5, 1, 0.5))
	if not _gate1_open and _shrine_plates[0]:
		_gate1_open = true
		_open_box(world.shrine["gate1"])
		complete("gate1")
		toast("The first gate grinds open")
	if _gate1_open and not _gate2_open and _shrine_plates[1] and _shrine_plates[2]:
		_gate2_open = true
		_open_box(world.shrine["gate2"])
		complete("gate2")
		toast("The second gate grinds open")


## Clears a box of blocks [from, to] with the door sound.
func _open_box(box: Array) -> void:
	var a: Vector3i = box[0]
	var b: Vector3i = box[1]
	for y in range(a.y, b.y + 1):
		for z in range(a.z, b.z + 1):
			for x in range(a.x, b.x + 1):
				world.set_block(x, y, z, World.AIR)
	audio.play_at("door", (Vector3(a) + Vector3(b)) / 2.0 + Vector3(0.5, 0.5, 0.5), 2.0, 0.0)


## Pushes a crate one block away from the hero, if the way is clear.
func _push_crate(bp: Vector3i) -> void:
	var to := Vector3(bp) + Vector3(0.5, 0, 0.5) - player.pos
	to.y = 0.0
	if absf(player.pos.y - bp.y) > 0.6 or to.length() > 2.4:
		toast("Stand right behind the crate to push it")
		return
	var d := Vector3i(int(signf(to.x)), 0, 0) if absf(to.x) > absf(to.z) else Vector3i(0, 0, int(signf(to.z)))
	var t := bp + d
	var clear := world.get_b(t.x, t.y, t.z) == World.AIR and world.get_b(t.x, t.y - 1, t.z) != World.AIR
	for e in enemies:
		if e.alive and Vector3i(floori(e.pos.x), floori(e.pos.y), floori(e.pos.z)) == t:
			clear = false
	if not clear:
		audio.play("deny", -6.0)
		toast("Something blocks the crate")
		return
	world.set_block(bp.x, bp.y, bp.z, World.AIR)
	world.set_block(t.x, t.y, t.z, World.CRATE)
	var i := _crates.find(bp)
	if i >= 0:
		_crates[i] = t
	player.swing_t = 0.25
	audio.play_at("crate_push", Vector3(t) + Vector3(0.5, 0.5, 0.5), 0.0, 0.1)


## Sends the shrine crates with these indexes back to where they started.
func _reset_crates(which: Array) -> void:
	var moved := false
	for i in which:
		var start: Vector3i = world.shrine["crates"][i]
		var cur: Vector3i = _crates[i]
		if cur == start:
			continue
		if world.get_b(start.x, start.y, start.z) != World.AIR and world.get_b(start.x, start.y, start.z) != World.CRATE:
			world.set_block(start.x, start.y, start.z, World.AIR)
		if world.get_b(cur.x, cur.y, cur.z) == World.CRATE:
			world.set_block(cur.x, cur.y, cur.z, World.AIR)
		world.set_block(start.x, start.y, start.z, World.CRATE)
		_crates[i] = start
		moved = true
	if moved:
		audio.play("crate_push", -2.0, 0.0)
		toast("The crates slide back to where they started")


func _restore_shrine_node() -> void:
	if _shrine_node:
		return
	_shrine_node = true
	var n: Vector3i = world.shrine["node"]
	world.set_block(n.x, n.y, n.z, World.NODE_ON)
	_open_box(world.shrine["veil"])
	audio.play("node", 0.0, 0.0)
	complete("shrine_node")
	hud.show_banner("The roots stir", "Thread Node restored")
	toast("A niche has opened at the end of the ledge")


## What is inside each chest: items, and sometimes an upgrade.
const CHESTS := {
	"shrine": {"upgrade": "stamina"},
	"isle": {"upgrade": "wings", "items": {"skyglass": 2}},
	"cave": {"upgrade": "heart", "items": {"stone": 4}},
	"mesa": {"items": {"skyglass": 4, "vent": 1}},
	"far_mesa": {"items": {"bricks": 8, "lantern": 3, "spring": 1}},
	"beach": {"items": {"log": 6, "skyglass": 2}},
	"sanctum": {"items": {"sunstone": 2, "iron": 3, "lantern": 4}},
}
## What ruins and floating isles in the wild lands can hold (a few picks each).
const WILD_LOOT := {
	"ruin": [["planks", 8], ["bricks", 6], ["lantern", 2], ["skyglass", 2], ["log", 6], ["stick", 6]],
	"tower": [["skyglass", 3], ["lantern", 3], ["ladder", 4], ["spring", 1], ["bricks", 8]],
	"skyisle": [["skyglass", 4], ["vent", 1], ["spring", 2], ["lantern", 3]],
	# Towns, dens and Knotless camps (see realm.gd).
	"village": [["roast", 2], ["planks", 8], ["lantern", 2], ["marks", 3], ["wool", 2]],
	"keep": [["marks", 10], ["iron", 3], ["sunstone", 1], ["lantern", 4]],
	"den": [["iron", 2], ["marks", 4], ["skyglass", 3], ["sunstone", 1], ["coal", 5]],
	"camp": [["thread", 2], ["marks", 6], ["iron", 3], ["sunstone", 1]],
}


func _open_chest(bp: Vector3i) -> void:
	var key: String = world.chests.get(bp, "")
	if world.get_b(bp.x, bp.y, bp.z) != World.CHEST:
		return
	world.set_block(bp.x, bp.y, bp.z, World.CHEST_OPEN)
	audio.play_at("chest_open", Vector3(bp) + Vector3(0.5, 0.5, 0.5), 0.0, 0.0)
	var loot: Dictionary = CHESTS.get(key, {})
	if WILD_LOOT.has(key):
		loot = {"items": _wild_loot(key, bp)}
	var got := PackedStringArray()
	var items_in: Dictionary = loot.get("items", {})
	for id in items_in:
		add_item(id, items_in[id])
		got.append("%d %s" % [items_in[id], items[id]["name"]])
	match loot.get("upgrade", ""):
		"stamina":
			player.max_stamina += 25.0
			player.stamina = player.max_stamina
			hud.show_banner("Stamina Vessel", "You can climb and glide for longer")
		"heart":
			player.max_hp += 2
			player.hp = player.max_hp
			hud.set_hearts(player.hp, player.max_hp)
			hud.show_banner("Heart Vessel", "One more heart")
		"wings":
			player.set_wings()
			hud.show_banner("Gale Wings", "Your glider flies faster and further")
	if not got.is_empty():
		toast("Found " + ", ".join(got))
	if key == "shrine":
		complete("shrine_chest")
	elif key == "sanctum":
		pass
	elif WILD_LOOT.has(key):
		ruins_found += 1
		if got.is_empty():
			toast("The chest is empty")
	elif key != "":
		caches_found += 1
		toast("Lost cache %d of %d" % [caches_found, CACHE_COUNT])
		lore.on_cache(caches_found)
		if caches_found >= CACHE_COUNT:
			complete("caches")
		else:
			audio.play("goal", -4.0, 0.0)
		_render_quest()


## Two or three picks from a wild chest's loot table, the same for the
## same chest every game.
func _wild_loot(key: String, bp: Vector3i) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = hash(bp) + World.SEED
	var table: Array = WILD_LOOT[key]
	var out := {}
	for i in 2 + r.randi_range(0, 1):
		var pick: Array = table[r.randi_range(0, table.size() - 1)]
		out[pick[0]] = int(out.get(pick[0], 0)) + int(pick[1])
	return out


## Blocks found only in the wild lands: snow, clay, cactus and pine needles.
func _add_wild_items() -> void:
	items["snow"] = {"name": "Snow", "color": Color("eef3fb"), "block": World.SNOW}
	items["clay"] = {"name": "Clay", "color": Color("c7734c"), "block": World.CLAY}
	items["cactus"] = {"name": "Cactus", "color": Color("4d8c3d"), "block": World.CACTUS}
	drops[World.SNOW] = "snow"
	drops[World.CLAY] = "clay"
	drops[World.CACTUS] = "cactus"
	drops[World.PINE] = "leaves"
	break_time[World.SNOW] = 0.35
	break_time[World.CLAY] = 0.9
	break_time[World.CACTUS] = 0.4
	break_time[World.PINE] = 0.2
	break_sound[World.SNOW] = "break_soft"
	break_sound[World.CLAY] = "break_stone"
	break_sound[World.CACTUS] = "break_leaves"
	break_sound[World.PINE] = "break_leaves"


## Watches Wren's crossing for a finished bridge (even one built before
## you've met Wren).
func _update_bridge(dt: float) -> void:
	if done.has("bridge"):
		return
	_bridge_t -= dt
	if _bridge_t > 0.0:
		return
	_bridge_t = 0.75
	var a: Vector2i = world.ford["a"]
	if Vector2(player.pos.x - a.x, player.pos.z - a.y).length() > 40.0:
		return
	if not world.ford_route().is_empty():
		complete("bridge")
		toast("Wren: It looks sturdy! Come and tell me." if done.has("wren_talk") else "Someone by the river is waving at you")


## Called by the hero when a spring pad launches them.
func on_spring(at: Vector3) -> void:
	audio.play_at("spring", at, 0.0, 0.05)
	complete("spring")


func _restore_node() -> void:
	if _node_restored:
		return
	_node_restored = true
	var n: Vector3i = world.hollow["node"]
	world.set_block(n.x, n.y, n.z, World.NODE_ON)
	# The roof opens and the updraft now carries you out of the mesa.
	var a: Vector3i = world.hollow["skylight"][0]
	var b: Vector3i = world.hollow["skylight"][1]
	for y in range(a.y, b.y + 1):
		for z in range(a.z, b.z + 1):
			for x in range(a.x, b.x + 1):
				world.set_block(x, y, z, World.AIR)
	world.vents[world.hollow["vent"]] = 28
	audio.play("node", 0.0, 0.0)
	complete("node")
	hud.show_banner("The wind stirs", "Thread Node restored")
	toast("The roof has opened. Ride the updraft out!")


## Keeps a visible air column over every vent and plays its rush nearby.
func _update_vents(dt: float) -> void:
	_vent_t -= dt
	if _vent_t <= 0.0:
		_vent_t = 0.25
		for k in _vent_fx.keys():
			if not world.vents.has(k):
				_vent_fx[k].queue_free()
				_vent_fx.erase(k)
		for k in world.vents:
			var v: Vector3i = k
			var top := world.vent_top(v)
			var vfx: Node3D = _vent_fx.get(v)
			if vfx == null or not is_equal_approx(vfx.get_meta("top"), top):
				if vfx != null:
					vfx.queue_free()
				vfx = _make_vent_fx(v, top)
				_vent_fx[v] = vfx
	var near := 0.0
	for k in world.vents:
		var v: Vector3i = k
		var c := Vector3(v.x + 0.5, clampf(player.pos.y, v.y + 1, world.vent_top(v)), v.z + 0.5)
		near = maxf(near, 1.0 - c.distance_to(player.pos + Vector3(0, 1, 0)) / 9.0)
	audio.set_loop("vent_loop", near * 0.6 if running else 0.0)


func _make_vent_fx(v: Vector3i, top: float) -> Node3D:
	var root := Node3D.new()
	root.set_meta("top", top)
	var h := maxf(0.5, top - (v.y + 1))
	root.position = Vector3(v.x + 0.5, v.y + 1, v.z + 0.5)
	add_child(root)
	var col := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.75
	cm.bottom_radius = 0.6
	cm.height = h
	cm.cap_top = false
	cm.cap_bottom = false
	cm.material = _flat_mat(Color("e8f8ff"), 0.1)
	col.mesh = cm
	col.position.y = h / 2.0
	root.add_child(col)
	var parts := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.07, 0.35)
	var pm := _flat_mat(Color("ffffff"), 0.7)
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	q.material = pm
	parts.mesh = q
	parts.amount = 28
	parts.lifetime = h / 7.0
	parts.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	parts.emission_box_extents = Vector3(0.5, 0.1, 0.5)
	parts.direction = Vector3.UP
	parts.spread = 4.0
	parts.gravity = Vector3.ZERO
	parts.initial_velocity_min = 6.0
	parts.initial_velocity_max = 8.0
	root.add_child(parts)
	return root


# ---------------------------------------------------------------- interaction

func _ray_box(o: Vector3, d: Vector3, bmin: Vector3, bmax: Vector3) -> float:
	var t0 := 0.0
	var t1 := INF
	for a in 3:
		if absf(d[a]) < 1e-8:
			if o[a] < bmin[a] or o[a] > bmax[a]:
				return -1.0
			continue
		var ta := (bmin[a] - o[a]) / d[a]
		var tb := (bmax[a] - o[a]) / d[a]
		if ta > tb:
			var tmp := ta
			ta = tb
			tb = tmp
		t0 = maxf(t0, ta)
		t1 = minf(t1, tb)
		if t0 > t1:
			return -1.0
	return t0


## What the crosshair points at: {"enemy": node, "t": dist}, {"block": hit} or {}.
func _current_target() -> Dictionary:
	var o := camera.global_position
	var d := player.look_dir()
	var best = null
	var best_t := INF
	for e in enemies:
		if not e.alive:
			continue
		var epos: Vector3 = e.pos
		var t := _ray_box(o, d, epos - Vector3(0.5, 0, 0.5), epos + Vector3(0.5, 0.9, 0.5))
		if t >= 0.0 and epos.distance_to(player.pos) < 3.4 and t < best_t:
			best = e
			best_t = t
	var reach := 5.5 + (0.0 if player.first_person else player.cam_cur)
	var hit := world.raycast(o, d, reach)
	if not hit.is_empty():
		var bp: Vector3i = hit["pos"]
		var eye := player.pos + Vector3(0, Player.EYE, 0)
		if eye.distance_to(Vector3(bp) + Vector3(0.5, 0.5, 0.5)) > 5.5:
			hit = {}
	if best != null and (hit.is_empty() or best_t < float(hit["t"])):
		return {"enemy": best, "t": best_t}
	if not hit.is_empty():
		return {"block": hit}
	return {}


func _place_block() -> void:
	var it := sel_item()
	if it.has("food"):
		_eat()
		return
	if it.is_empty() or not it.has("block"):
		return
	var tg := _current_target()
	if not tg.has("block"):
		return
	var hit: Dictionary = tg["block"]
	var p: Vector3i = hit["pos"] + hit["n"]
	if world.get_b(p.x, p.y, p.z) != World.AIR or p.y >= World.H:
		return
	var bodies: Array = [player]
	for e in enemies:
		if e.alive:
			bodies.append(e)
	for body in bodies:
		var bp: Vector3 = body.pos
		var bhw: float = body.hw
		var bh: float = body.h
		if p.x + 1 > bp.x - bhw and p.x < bp.x + bhw and p.z + 1 > bp.z - bhw and p.z < bp.z + bhw and p.y + 1 > bp.y and p.y < bp.y + bh:
			return
	world.set_block(p.x, p.y, p.z, it["block"])
	remove_item(slots[sel]["id"], 1)
	player.swing_t = 0.2
	if it["block"] == World.VENT:
		audio.play_at("vent_place", Vector3(p) + Vector3(0.5, 1, 0.5))
		complete("vent")
	else:
		audio.play_at("place", Vector3(p) + Vector3(0.5, 0.5, 0.5), -2.0)


func _update_interaction(dt: float) -> void:
	var tg := _current_target()
	if tg.has("block"):
		var bp: Vector3i = tg["block"]["pos"]
		_outline.visible = true
		_outline.position = Vector3(bp) + Vector3(0.5, 0.5, 0.5)
	else:
		_outline.visible = false
	player.attack_cd -= dt
	player.swing_t -= dt
	if mouse_down and player.mode == "walk" and not player.first_person:
		player._turn_toward(player.cam_yaw, 20.0 * dt)

	var breaking := false
	if blocking:
		pass  # the shield is up: no swinging or digging
	elif mouse_down and tg.has("enemy"):
		if player.attack_cd <= 0.0:
			var it := sel_item()
			var dmg: int = it.get("damage", 1)
			var enemy = tg["enemy"]
			var epos: Vector3 = enemy.pos
			audio.play("swing", -6.0)
			fx.sparks(epos + Vector3(0, 0.45, 0))
			if enemy.hit(dmg, player.pos):
				fx.defeat(epos)
				audio.play_at("enemy_defeat", epos)
				if enemy is Creature:
					realm.on_defeated(enemy)
					if not enemy.hostile:
						complete("hunt")
				else:
					toast("Thornling defeated")
					complete("enemy")
					complete("monster")
					lore.on_enemy_defeated(enemy)
			else:
				audio.play_at("enemy_hit", epos)
			player.attack_cd = float(it.get("cd", 0.45))
			player.swing_t = 0.3
	elif mouse_down and tg.has("block") and player.mode != "climb":
		var hit: Dictionary = tg["block"]
		var bp: Vector3i = hit["pos"]
		var b: int = hit["b"]
		var it := sel_item()
		var tier: int = it.get("pick", 0)
		if b in World.UNBREAKABLE or bp == world.hollow["vent"]:
			if not _deny_warned:
				_deny_warned = true
				audio.play("deny", -4.0)
				toast("Loomwright stone can't be mined")
		elif tier < int(pick_needed.get(b, 0)):
			if not _deny_warned:
				_deny_warned = true
				audio.play("deny", -4.0)
				toast("Too hard: Sunstone needs an Iron Pick" if b == World.SUNSTONE else "Too hard: iron ore needs a Stone Pick")
		else:
			breaking = true
			if bp != _break_key:
				_break_key = bp
				_break_progress = 0.0
			var has_pick := tier > 0
			var time: float = break_time.get(b, 0.6)
			if has_pick and pick_time.has(b):
				time = pick_time[b][tier - 1]
			var axe: int = it.get("axe", 0)
			if axe > 0 and axe_time.has(b):
				time = axe_time[b][axe - 1]
			_break_progress += dt / time
			if player.swing_t <= 0.0:
				player.swing_t = 0.3
				audio.play_at("hit_block", Vector3(bp) + Vector3(0.5, 0.5, 0.5), -4.0, 0.15)
				fx.block_bits(Vector3(bp) + Vector3(0.5, 0.5, 0.5), block_color(b), true)
			if _break_progress >= 1.0:
				world.set_block(bp.x, bp.y, bp.z, World.AIR)
				if b == World.FURNACE:
					_furnace_broken(bp)
				fx.block_bits(Vector3(bp) + Vector3(0.5, 0.5, 0.5), block_color(b))
				audio.play_at(break_sound.get(b, "break_soft"), Vector3(bp) + Vector3(0.5, 0.5, 0.5), -2.0)
				if drops.has(b):
					add_item(drops[b], 1)
					_spawn_drop(drops[b], Vector3(bp) + Vector3(0.5, 0.5, 0.5))
				if b == World.CRYSTAL:
					complete("shard")
					_beacon.visible = false
					audio.play("pickup", -2.0, 0.0)
					toast("You found the Sky Shard!")
				if b == World.SKYGLASS or b == World.IRON_ORE or b == World.COAL_ORE:
					audio.play("pickup", -6.0)
				if b == World.SUNSTONE:
					audio.play("pickup", -2.0, 0.0)
					complete("sunstone")
					toast("Sunstone! It glows on its own, and makes a fine sword")
				if b == World.IRON_ORE and count("iron") == 0 and not done.has("iron"):
					toast("Smelt iron ore with coal at a furnace (8 stone, at a workbench)")
				if b == World.STONE and not has_pick and count("spick") == 0:
					toast("Tip: a Stone Pick breaks stone much faster")
				if b == World.LOG and axe > 0:
					_fell_tree(bp)
				elif b == World.LOG and count("waxe") + count("saxe") + count("iaxe") == 0 and not done.has("axe") and not _axe_hint:
					_axe_hint = true
					toast("Tip: an axe (3 planks, 2 sticks, at a workbench) chops wood fast and fells whole trees")
				_break_progress = 0.0
				_break_key = Vector3i(-1, -1, -1)
				breaking = false
			_crack.position = Vector3(bp) + Vector3(0.5, 0.5, 0.5)
			_crack_mat.albedo_color.a = _break_progress * 0.55
	if not breaking:
		_break_key = Vector3i(-1, -1, -1)
		_break_progress = 0.0
	_crack.visible = breaking


## In a web browser, pressing Escape lets go of the mouse without the game
## hearing the key. When that happens, pause like Escape does.
var _web_locked := false

func _check_web_mouse() -> void:
	if not OS.has_feature("web"):
		return
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_web_locked = true
	elif _web_locked:
		_web_locked = false
		if running and not player.dead:
			_pause()


# ---------------------------------------------------------------- saving

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and OS.has_feature("web"):
		# A browser tab was switched or closed: keep the world safe.
		if running and not talking():
			_pause()
		else:
			save_game()
	elif what == NOTIFICATION_APPLICATION_PAUSED:
		# A phone switched to another app (it may close this one later).
		if running and not talking():
			_pause()
		else:
			save_game()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		# Android's back gesture: close a menu or dialogue, or pause. Some
		# Bluetooth pads also send "back" with their B button; that button
		# already does its own thing, so ignore the extra back.
		if pad != null and Time.get_ticks_msec() - pad.last_button_ms < 300:
			return
		if running and talking():
			_dialog = []
			hud.hide_dialog()
		elif running:
			_pause()
		elif hud.screens["inv"].visible or hud.screens["map"].visible:
			_resume()


## Everything needed to pick up where you left off: the world's changed
## blocks, the hero, the inventory, quests and the puzzles' state.
func save_data() -> Dictionary:
	var p := player
	var pos := p.pos
	var hp := p.hp
	if p.dead or hp <= 0:
		pos = world.spawn
		hp = p.max_hp
	var wren_at: Vector3 = wren.pos
	if wren.walking():
		wren_at = wren._path[-1]
		if wren_at.y < 0.0:
			wren_at.y = world.surface_y(wren_at.x, wren_at.z)
	var packed := []
	for s in slots:
		if s == null:
			packed.append(null)
		else:
			packed.append({"id": s["id"], "n": int(s["n"])})
	# A stack held on the mouse, and anything on the crafting grid, goes
	# back into the pack (or is kept on the ground if the pack is full).
	var loose: Array = []
	var held: Array = grid.duplicate()
	held.append(cursor)
	for cur in held:
		if cur == null:
			continue
		var placed := false
		for i in packed.size():
			if packed[i] == null:
				packed[i] = {"id": cur["id"], "n": int(cur["n"])}
				placed = true
				break
		if not placed:
			loose.append({"id": cur["id"], "n": int(cur["n"]), "pos": player.pos + Vector3(0, 0.5, 0)})
	for g in ground_items:
		loose.append({"id": g["id"], "n": int(g["n"]), "pos": (g["node"] as Node3D).position})
	var worn: Array = []
	for a in armor:
		worn.append(_stack(a["id"], 1) if a != null else _stack("", 0))
	var fur := {}
	for key in furnaces:
		var f: Dictionary = furnaces[key]
		if key == "":
			continue
		fur[key] = {"in": f["in"], "fuel": f["fuel"], "out": f["out"], "burn": float(f["burn"]), "burn_max": float(f["burn_max"]), "cook": float(f["cook"])}
	return {
		"version": SAVE_VERSION,
		"seed": World.SEED,
		"saved_at": Time.get_datetime_string_from_system(),
		"edits": world.get_edits(),
		"player": {
			"pos": pos, "yaw": p.yaw, "cam_yaw": p.cam_yaw, "cam_pitch": p.cam_pitch,
			"hp": hp, "max_hp": p.max_hp, "max_stamina": p.max_stamina,
			"wings": p.wings, "first_person": p.first_person,
		},
		"slots": packed,
		"armor": worn,
		"offhand": _stack(offhand["id"], 1) if offhand != null else _stack("", 0),
		"furnaces": fur.duplicate(true),
		"ground": loose,
		"waystones": warps.to_save(),
		"book_open": book_open,
		"sel": sel,
		"done": done.keys(),
		"tracked": tracked,
		"caches_found": caches_found,
		"ruins_found": ruins_found,
		"seen_regions": _seen_regions.keys(),
		"puzzles": {
			"door_open": _door_open, "node_restored": _node_restored,
			"gate1_open": _gate1_open, "gate2_open": _gate2_open, "shrine_node": _shrine_node,
			"crates": _crates.duplicate(), "wren_moved": _wren_moved, "heavy_hint": _heavy_hint,
			"plates": _plate_state.duplicate(), "shrine_plates": _shrine_plates.duplicate(),
		},
		"npcs": {"bryn": bryn.pos, "wren": wren_at},
		"volume": {"music": hud.music_slider.value, "sound": hud.sound_slider.value},
		"map": map.to_save(),
		"time_of_day": atmos.time_of_day,
		"lore": lore.to_save(),
		"realm": realm.to_save(),
	}


## Writes the save file (first to a temporary file, so a crash mid-write
## never ruins the old save). Returns true if it worked.
func save_game() -> bool:
	_autosave_t = AUTOSAVE_EVERY
	if save_path == "":
		return false
	# In a web browser files are kept in the browser's storage, which is
	# only updated when a file is closed (a rename is not stored), so write
	# the save in place there.
	var web := OS.has_feature("web")
	var tmp := save_path if web else save_path + ".tmp"
	var f := FileAccess.open_compressed(tmp, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		push_warning("Could not save the world: %s" % error_string(FileAccess.get_open_error()))
		return false
	f.store_var(save_data())
	f.close()
	if web:
		# A compressed file does not tell the browser to store it when it
		# closes; closing a plain file does, and stores the whole folder.
		var mark := FileAccess.open(save_path.get_base_dir().path_join("saved.txt"), FileAccess.WRITE)
		if mark != null:
			mark.store_string(Time.get_datetime_string_from_system())
			mark.close()
		return true
	var dir := DirAccess.open(save_path.get_base_dir())
	if dir == null:
		return false
	if dir.file_exists(save_path.get_file()):
		dir.remove(save_path.get_file())
	return dir.rename(tmp.get_file(), save_path.get_file()) == OK


## Reads the save file and puts everything back. Returns false (and leaves
## a fresh world) if there is no readable save.
func load_game() -> bool:
	var f := FileAccess.open_compressed(save_path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return false
	var d = f.get_var()
	f.close()
	if typeof(d) != TYPE_DICTIONARY or int(d.get("version", 0)) < 1:
		push_warning("The save file could not be read; starting a new world")
		return false
	apply_save(d)
	return true


func apply_save(d: Dictionary) -> void:
	world.load_edits(d.get("edits", {}))
	atmos.time_of_day = float(d.get("time_of_day", atmos.time_of_day))
	var pl: Dictionary = d.get("player", {})
	player.pos = pl.get("pos", world.spawn)
	player.vel = Vector3.ZERO
	player.yaw = pl.get("yaw", player.yaw)
	player.cam_yaw = pl.get("cam_yaw", player.cam_yaw)
	player.cam_pitch = pl.get("cam_pitch", player.cam_pitch)
	player.max_hp = pl.get("max_hp", player.max_hp)
	player.hp = clampi(pl.get("hp", player.max_hp), 1, player.max_hp)
	player.max_stamina = pl.get("max_stamina", player.max_stamina)
	player.stamina = player.max_stamina
	player.first_person = pl.get("first_person", false)
	if pl.get("wings", false):
		player.set_wings()
	slots.fill(null)
	var saved: Array = d.get("slots", [])
	for i in mini(saved.size(), slots.size()):
		var s = saved[i]
		if s == null:
			continue
		var id: String = OLD_IDS.get(s["id"], s["id"])
		if items.has(id):
			slots[i] = {"id": id, "n": int(s["n"])}
	_split_big_stacks()
	armor = [null, null, null, null]
	var worn = d.get("armor")
	if worn is Array:
		for j in mini(4, worn.size()):
			if worn[j] != null and items.has(worn[j]["id"]):
				armor[j] = {"id": worn[j]["id"], "n": 1}
	else:
		# Saves from before armour slots: armour worked from the pack, so
		# put the best chest piece on.
		_wear_best_from_pack()
	offhand = null
	if d.has("offhand"):
		var oh = d["offhand"]
		if oh != null and items.has(oh["id"]):
			offhand = {"id": oh["id"], "n": 1}
	else:
		# Before the shield slot the best shield in the pack was used.
		_wear_best_from_pack(true)
	furnaces.clear()
	var fur = d.get("furnaces", {})
	if fur is Dictionary:
		for key in fur:
			furnaces[key] = (fur[key] as Dictionary).duplicate(true)
	for g in ground_items:
		(g["node"] as Node).queue_free()
	ground_items.clear()
	for g in d.get("ground", []):
		if items.has(g["id"]):
			drop_item(g["id"], int(g["n"]), g["pos"], Vector3.ZERO, 0.5)
	warps.from_save(d.get("waystones", {}))
	book_open = d.get("book_open", true)
	sel = clampi(d.get("sel", 0), 0, HOTBAR - 1)
	done.clear()
	for id in d.get("done", []):
		done[id] = true
	realm.from_save(d.get("realm", {}))
	tracked = clampi(d.get("tracked", 0), 0, quests.size() - 1)
	caches_found = d.get("caches_found", 0)
	ruins_found = d.get("ruins_found", 0)
	for r in d.get("seen_regions", []):
		_seen_regions[r] = true
	var pz: Dictionary = d.get("puzzles", {})
	_door_open = pz.get("door_open", false)
	_node_restored = pz.get("node_restored", false)
	_gate1_open = pz.get("gate1_open", false)
	_gate2_open = pz.get("gate2_open", false)
	_shrine_node = pz.get("shrine_node", false)
	_wren_moved = pz.get("wren_moved", false)
	_heavy_hint = pz.get("heavy_hint", false)
	var crates: Array = pz.get("crates", [])
	if crates.size() == _crates.size():
		_crates = crates.duplicate()
	var plates: Array = pz.get("plates", [])
	if plates.size() == _plate_state.size():
		_plate_state = plates.duplicate()
	var splates: Array = pz.get("shrine_plates", [])
	if splates.size() == _shrine_plates.size():
		_shrine_plates = splates.duplicate()
	if _node_restored:
		world.vents[world.hollow["vent"]] = 28
	if done.has("shard"):
		_beacon.visible = false
	var np: Dictionary = d.get("npcs", {})
	bryn.pos = np.get("bryn", bryn.pos)
	wren.pos = np.get("wren", wren.pos)
	map.from_save(d.get("map", {}))
	lore.from_save(d.get("lore", {}))
	var vol: Dictionary = d.get("volume", {})
	if vol.has("music"):
		hud.music_slider.value = vol["music"]
	if vol.has("sound"):
		hud.sound_slider.value = vol["sound"]
	_render_quest()
	_render_hotbar()
	hud.set_hearts(player.hp, player.max_hp)


## Item ids renamed since older saves.
const OLD_IDS := {"hidearmor": "hchest", "ironarmor": "ichest"}


## Older saves let stacks grow without limit: split anything over a full
## stack into empty slots (what doesn't fit stays as it is).
func _split_big_stacks() -> void:
	for i in slots.size():
		var s = slots[i]
		if s == null:
			continue
		var cap := stack_max(s["id"])
		while int(s["n"]) > cap:
			var free := slots.find(null)
			if free < 0:
				break
			slots[free] = {"id": s["id"], "n": cap}
			s["n"] = int(s["n"]) - cap


## Puts on the best armour piece for each empty slot (or the best shield)
## from the pack, for saves made before you could wear them.
func _wear_best_from_pack(shield := false) -> void:
	for i in slots.size():
		var s = slots[i]
		if s == null:
			continue
		var it: Dictionary = items[s["id"]]
		var target := -1
		if shield and it.has("shield"):
			if offhand == null or int(it["shield"]) > int(items[offhand["id"]]["shield"]):
				target = SHIELD_SLOT
		elif not shield and it.has("slot"):
			var j := ARMOR_SLOTS.find(it["slot"])
			if armor[j] == null or int(it["def"]) > int(items[armor[j]["id"]]["def"]):
				target = ARMOR0 + j
		if target < 0:
			continue
		var old = get_slot(target)
		set_slot(target, {"id": s["id"], "n": 1})
		s["n"] = int(s["n"]) - 1
		slots[i] = s if int(s["n"]) > 0 else null
		if old != null:
			_add_to_main(old["id"], 1)


## The start screen's New world button: asks once more, then throws the
## save away and starts over.
func _new_world() -> void:
	if not _new_world_armed:
		_new_world_armed = true
		hud.confirm_new_world()
		return
	_new_world_armed = false
	if save_path != "":
		var dir := DirAccess.open(save_path.get_base_dir())
		if dir != null and dir.file_exists(save_path.get_file()):
			dir.remove(save_path.get_file())
	# Don't let the old game save itself again on the way out.
	save_path = ""
	get_tree().reload_current_scene()
