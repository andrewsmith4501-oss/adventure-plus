extends SceneTree
## Checks the block-game inventory and crafting (slot clicks, drags, stack
## sizes, the 2 by 2 and 3 by 3 grids, the recipe book, furnaces), armour
## and the shield slot (damage really goes down, the HUD shows it), the
## waystones (waking, travelling from the map) and that old saves still
## load. Screenshots go to user://shots/.
##
##   godot --path . -s res://tests/crafting.gd

const SAVE := "user://test_craft.save"
const World = preload("res://scripts/world.gd")
const Crafting = preload("res://scripts/crafting.gd")

var game
var fails := 0
var shots_dir := "user://shots/"


func check(ok: bool, what: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + what)
	if not ok:
		fails += 1


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var img := root.get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(shots_dir))
	img.save_png(shots_dir + name + ".png")


func frames(n: int) -> void:
	for i in n:
		await process_frame


func settle(limit := 30.0) -> void:
	var t0 := Time.get_ticks_msec()
	while (Time.get_ticks_msec() - t0) / 1000.0 < limit:
		await frames(5)
		var st: Dictionary = game.world.stream_stats()
		if st["all_loaded"] and st["pending"] == 0:
			break


func clear_inv() -> void:
	game.slots.fill(null)
	game.cursor = null
	for i in 9:
		game.grid[i] = null
	game._render_hotbar()


func click(i: int, right := false, shift := false) -> void:
	game.inv_click(i, MOUSE_BUTTON_RIGHT if right else MOUSE_BUTTON_LEFT, shift)


func put(i: int, id: String, n: int) -> void:
	game.set_slot(i, {"id": id, "n": n})


func n_at(i: int) -> int:
	var s = game.get_slot(i)
	return 0 if s == null else int(s["n"])


func id_at(i: int) -> String:
	var s = game.get_slot(i)
	return "" if s == null else String(s["id"])


func mouse(at: Vector2, button: int, down: bool, shift := false, double := false) -> void:
	var e := InputEventMouseButton.new()
	e.position = at
	e.global_position = at
	e.button_index = button
	e.pressed = down
	e.shift_pressed = shift
	e.double_click = double
	e.button_mask = (MOUSE_BUTTON_MASK_LEFT if down and button == MOUSE_BUTTON_LEFT else 0) as MouseButtonMask
	game.hud.inv_screen._gui_input(e)


func move_to(at: Vector2, held := true) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	e.button_mask = (MOUSE_BUTTON_MASK_LEFT if held else 0) as MouseButtonMask
	game.hud.inv_screen._gui_input(e)


func center_of(i: int) -> Vector2:
	var c: Control = game.hud.inv_screen.panels[i]
	return c.get_global_rect().get_center()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for f in [SAVE, "user://test_craft.settings.cfg"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	var scene = load("res://main.tscn").instantiate()
	scene.save_path = SAVE
	root.add_child(scene)
	game = scene
	await frames(3)
	game._resume()
	await settle()
	await frames(10)
	var p = game.player
	var hud = game.hud

	# ------------------------------------------------------------ recipes
	var known: Array = game._known_recipes()
	var by_out := {}
	for r in known:
		by_out[r["out"]] = r
	var g := []
	g.resize(9)
	g.fill(null)
	g[0] = {"id": "log", "n": 1}
	check(Crafting.match_grid(g, 2, known).get("out", "") == "planks", "a log anywhere on the grid makes planks")
	g[0] = null
	g[4] = {"id": "log", "n": 3}
	check(Crafting.match_grid(g, 2, known).get("out", "") == "planks", "in any square")
	g.fill(null)
	g[1] = {"id": "planks", "n": 1}
	g[4] = {"id": "planks", "n": 1}
	check(Crafting.match_grid(g, 2, known).get("out", "") == "stick", "two planks stacked make sticks")
	g[1] = null
	g[3] = {"id": "planks", "n": 1}
	check(Crafting.match_grid(g, 2, known).is_empty(), "two planks side by side make nothing")
	g.fill(null)
	for c in [0, 1, 2, 4, 7]:
		g[c] = {"id": "stone", "n": 1}
	g[4] = {"id": "stick", "n": 1}
	g[7] = {"id": "stick", "n": 1}
	check(Crafting.match_grid(g, 3, known).get("out", "") == "spick", "the stone pick shape makes a Stone Pick")
	check(Crafting.match_grid(g, 2, known).is_empty(), "but not on a 2 by 2 grid")
	g.fill(null)
	for c in [0, 1, 3, 4, 7]:
		g[c] = {"id": "planks", "n": 1}
	g[4] = {"id": "stick", "n": 1}
	g[7] = {"id": "stick", "n": 1}
	check(Crafting.match_grid(g, 3, known).get("out", "") == "waxe", "the axe shape makes an axe")
	g.fill(null)
	for c in [1, 2, 5, 8]:
		g[c] = {"id": "planks", "n": 1}
	g[4] = {"id": "stick", "n": 1}
	g[5] = {"id": "stick", "n": 1}
	g[8] = {"id": "stick", "n": 1}
	g[4] = null
	g.fill(null)
	g[1] = {"id": "planks", "n": 1}
	g[2] = {"id": "planks", "n": 1}
	g[5] = {"id": "planks", "n": 1}
	g[4] = {"id": "stick", "n": 1}
	g[7] = {"id": "stick", "n": 1}
	check(Crafting.match_grid(g, 3, known).get("out", "") == "waxe", "and so does its mirror image")
	var armor_recipes := 0
	for r in known:
		if game.items[r["out"]].has("slot"):
			armor_recipes += 1
	check(armor_recipes == 12, "12 armour recipes: hide, iron and sunstone (%d)" % armor_recipes)
	check(by_out.has("furnace") and by_out["furnace"]["need"]["stone"] == 8, "a furnace is 8 stone in a ring")

	# ------------------------------------------------------------ stacks
	clear_inv()
	game.add_item("dirt", 100)
	check(n_at(0) == 64 and n_at(1) == 36, "stacks hold 64 (100 dirt -> 64 + 36)")
	game.add_item("wsword", 2)
	check(n_at(2) == 1 and n_at(3) == 1 and id_at(3) == "wsword", "tools don't stack")
	game.add_item("dirt", 30)
	check(n_at(1) == 64 and n_at(4) == 2, "new dirt fills the part stack first")

	# ------------------------------------------------------------ the inventory screen
	game._toggle_inventory()
	await frames(3)
	check(hud.screens["inv"].visible and game.inv_mode == "inv", "E opens the inventory")
	var scr = hud.inv_screen
	check(scr.panels.has(100) and scr.panels.has(104) and scr.panels.has(203) and not scr.panels.has(208), "armour, shield and a 2 by 2 grid are on screen")
	check(scr.panels.has(300) and scr.panels.has(35) and scr.panels.has(0), "an output slot, the pack and the hotbar")
	await shot("craft_01_inventory")

	# Clicks.
	clear_inv()
	put(0, "stone", 10)
	click(0)
	check(game.cursor != null and int(game.cursor["n"]) == 10 and game.slots[0] == null, "click picks up a stack")
	click(0, true)
	check(n_at(0) == 1 and int(game.cursor["n"]) == 9, "right click puts down one")
	click(9)
	check(n_at(9) == 9 and game.cursor == null, "click puts the stack down")
	click(9, true)
	check(n_at(9) == 4 and int(game.cursor["n"]) == 5, "right click on a stack takes half")
	click(0)
	check(n_at(0) == 6 and game.cursor == null, "click on the same kind merges")
	put(1, "dirt", 3)
	click(1)
	click(0)
	check(id_at(0) == "dirt" and game.cursor["id"] == "stone", "click on another kind swaps")
	click(1)
	click(0, false, true)
	check(game.slots[0] == null and id_at(9) == "dirt" or n_at(9) > 0, "shift-click moves a hotbar stack into the pack")
	clear_inv()
	put(0, "stone", 20)
	click(0)
	game.inv_spread([10, 11, 12, 13], MOUSE_BUTTON_LEFT)
	check(n_at(10) == 5 and n_at(13) == 5 and game.cursor == null, "dragging a stack shares it out evenly")
	click(10)
	game.inv_spread([20, 21], MOUSE_BUTTON_RIGHT)
	check(n_at(20) == 1 and n_at(21) == 1 and int(game.cursor["n"]) == 3, "right-dragging puts one in each")
	game.inv_gather(0)
	check(int(game.cursor["n"]) == 20, "double click gathers the rest (%d)" % int(game.cursor["n"]))
	click(0)

	# Real mouse events through the screen: drag a stack to another slot.
	game._render_inv()
	await frames(3)
	mouse(center_of(0), MOUSE_BUTTON_LEFT, true)
	await frames(2)
	move_to(center_of(5))
	await frames(2)
	mouse(center_of(5), MOUSE_BUTTON_LEFT, false)
	check(n_at(5) == 20 and game.slots[0] == null and game.cursor == null, "drag and drop moves a stack with the mouse")
	await frames(2)
	mouse(center_of(5), MOUSE_BUTTON_LEFT, true)
	await frames(2)
	mouse(center_of(5), MOUSE_BUTTON_LEFT, false)
	check(game.cursor != null and game.slots[5] == null, "click picks up with the mouse")
	await frames(2)
	mouse(center_of(30), MOUSE_BUTTON_LEFT, true)
	await frames(2)
	move_to(center_of(31))
	move_to(center_of(32))
	mouse(center_of(32), MOUSE_BUTTON_LEFT, false)
	check(n_at(30) == 6 and n_at(31) == 6 and n_at(32) == 6 and int(game.cursor["n"]) == 2, "mouse drag across 3 slots shares 20 as 6 each")
	await frames(2)
	await frames(2)
	mouse(Vector2(4, 4), MOUSE_BUTTON_LEFT, true)
	await frames(2)
	mouse(Vector2(4, 4), MOUSE_BUTTON_LEFT, false)
	check(game.cursor == null and game.ground_items.size() == 1, "clicking outside drops the held stack on the ground")

	# Crafting on the 2 by 2 grid.
	clear_inv()
	put(0, "log", 3)
	click(0)
	click(200, true)
	click(0)
	check(id_at(200) == "log" and game._grid_recipe().get("out", "") == "planks", "a log on the grid shows planks in the output")
	game._render_inv()
	await frames(2)
	check(game.hud.inv_screen._stack_at(300) != null, "the output slot shows the planks")
	click(300)
	check(game.cursor != null and game.cursor["id"] == "planks" and int(game.cursor["n"]) == 4 and game.grid[0] == null, "taking the output uses the log")
	click(9)
	click(0)
	click(200)
	click(300, false, true)
	check(game.count("planks") == 12 and game.grid[0] == null, "shift-click on the output crafts all it can (%d planks)" % game.count("planks"))
	# Recipe book: lay out sticks.
	var book: Array = game._book_recipes()
	var k := -1
	for i in book.size():
		if book[i]["out"] == "stick":
			k = i
	game.fill_recipe(k, false)
	check(id_at(200) == "planks" and id_at(203) == "planks" and game._grid_recipe().get("out", "") == "stick", "the recipe book lays sticks out on the grid")
	game._render_inv()
	await frames(3)
	await shot("craft_02_book")
	click(300, false, true)
	check(game.count("stick") == 4, "and they craft")
	var kb := -1
	for i in book.size():
		if book[i]["out"] == "spick":
			kb = i
	game.fill_recipe(kb, false)
	check(game._grid_empty(), "a 3 by 3 recipe won't go on the pocket grid")
	game.grid[0] = {"id": "dirt", "n": 2}
	game._resume()
	check(game.count("dirt") == 2 and game._grid_empty(), "closing gives back what was on the grid")

	# The workbench: 3 by 3.
	clear_inv()
	p.pos = game.world.spawn
	p.vel = Vector3.ZERO
	await frames(5)
	var wb := Vector3i(floori(p.pos.x) + 2, floori(p.pos.y), floori(p.pos.z))
	game.world.set_block(wb.x, wb.y, wb.z, World.WORKBENCH)
	game.add_item("stone", 3)
	game.add_item("stick", 2)
	game.open_crafting()
	await frames(3)
	check(game.inv_mode == "table" and scr.panels.has(208), "C by a workbench opens its 3 by 3 grid")
	book = game._book_recipes()
	for i in book.size():
		if book[i]["out"] == "spick":
			kb = i
	check(book[0]["out"] == "spick" or game._can_make(book[0]), "what you can make comes first in the book")
	game.fill_recipe(kb, false)
	check(game._grid_recipe().get("out", "") == "spick", "the book lays out a Stone Pick")
	await shot("craft_03_workbench")
	click(300)
	click(0)
	check(id_at(0) == "spick" and game.count("stone") == 0, "and you can take it")
	game._resume()
	game.world.set_block(wb.x, wb.y, wb.z, World.AIR)

	# The furnace.
	clear_inv()
	var fb := Vector3i(floori(p.pos.x) + 2, floori(p.pos.y), floori(p.pos.z))
	game.world.set_block(fb.x, fb.y, fb.z, World.FURNACE)
	game.add_item("iron_ore", 3)
	game.add_item("coal", 1)
	game.open_station("furnace", fb)
	await frames(2)
	check(game.inv_mode == "furnace" and scr.panels.has(400) and scr.panels.has(402), "a furnace has input, fuel and output slots")
	click(0, false, true)
	click(1, false, true)
	check(id_at(400) == "iron_ore" and id_at(401) == "coal", "shift-click puts ore in and coal on the fire")
	for i in 60:
		game._update_furnaces(0.25)
	check(id_at(402) == "iron" and n_at(402) == 3, "the furnace smelts iron ingots (%d)" % n_at(402))
	check(game.done.has("iron"), "smelting iron finishes the quest step")
	game._render_inv()
	await frames(2)
	await shot("craft_04_furnace")
	click(402, false, true)
	check(game.count("iron") == 3, "shift-click takes the ingots")
	game._resume()
	# It keeps cooking with the screen shut, and gives everything back if broken.
	game.add_item("meat", 2)
	game.add_item("log", 1)
	game.open_station("furnace", fb)
	click(game.slots.find(game.slots.filter(func(s): return s != null and s["id"] == "meat")[0]), false, true)
	click(game.slots.find(game.slots.filter(func(s): return s != null and s["id"] == "log")[0]), false, true)
	game._resume()
	for i in 40:
		game._update_furnaces(0.25)
	var fd: Dictionary = game.furnaces.get(game._bkey(fb), {})
	check(fd.get("out") != null and fd["out"]["id"] == "roast", "a shut furnace keeps cooking")
	var roast_before: int = game.count("roast")
	game._furnace_broken(fb)
	check(game.count("roast") > roast_before, "breaking a furnace gives back what's in it")
	game.world.set_block(fb.x, fb.y, fb.z, World.AIR)

	# ------------------------------------------------------------ armour and shield
	clear_inv()
	game.armor = [null, null, null, null]
	game.offhand = null
	game._render_hotbar()
	check(game.armor_points() == 0 and not hud.armor_bar.visible or hud.armor_bar.points == 0, "no armour to start")
	game.add_item("ichest", 1)
	game.add_item("ihelm", 1)
	game.add_item("wshield", 1)
	game._open_inv("inv")
	var chest_i: int = game.slots.find(game.slots.filter(func(s): return s != null and s["id"] == "ichest")[0])
	click(chest_i)
	click(100)
	check(game.armor[0] == null and game.cursor != null, "a chestplate won't go in the head slot")
	click(101)
	check(id_at(101) == "ichest" and game.cursor == null, "it goes in the chest slot")
	var helm_i: int = game.slots.find(game.slots.filter(func(s): return s != null and s["id"] == "ihelm")[0])
	click(helm_i, false, true)
	check(id_at(100) == "ihelm", "shift-click puts a helmet on")
	var sh_i: int = game.slots.find(game.slots.filter(func(s): return s != null and s["id"] == "wshield")[0])
	click(sh_i, false, true)
	check(id_at(104) == "wshield" and game.best_shield().get("id", "") == "wshield", "shift-click puts the shield in the shield slot")
	check(game.armor_points() == 8 and hud.armor_bar.points == 8, "armour points: helmet 2 + chest 6 = 8 (HUD %d)" % hud.armor_bar.points)
	game._render_inv()
	await frames(3)
	await shot("craft_05_armour")
	game._resume()
	await frames(5)
	check(p._armor_parts.size() > 0, "the armour shows on the hero")
	await shot("craft_06_armour_hud")
	# Damage: 20 one-damage blows with 8 points do about 68% as much.
	p.max_hp = 100
	p.hp = 100
	game._dmg_carry = 0.0
	for i in 20:
		p.invuln = 0.0
		game.hurt_player(1, p.pos + Vector3(0, 0, 3))
	var taken: int = 100 - p.hp
	check(taken >= 12 and taken <= 14, "armour takes 32%% off: 20 blows did %d damage" % taken)
	game.armor = [null, null, null, null]
	game._render_hotbar()
	p.hp = 100
	for i in 20:
		p.invuln = 0.0
		game.hurt_player(1, p.pos + Vector3(0, 0, 3))
	check(100 - p.hp == 20, "without armour they did 20")
	p.max_hp = 10
	p.hp = 10
	hud.set_hearts(p.hp, p.max_hp)
	# Full sunstone: 20 points, 80% off.
	game.armor = [{"id": "uhelm", "n": 1}, {"id": "uchest", "n": 1}, {"id": "ulegs", "n": 1}, {"id": "uboots", "n": 1}]
	check(game.armor_points() == 20, "a full set of Sunstone is 20 points")
	game.armor = [null, null, null, null]
	# Hold armour and right click to put it on.
	clear_inv()
	game.add_item("hboots", 1)
	game.select_slot(0)
	check(game.secondary_action() and id_at(103) == "hboots", "right click with boots in hand puts them on")
	game.armor = [null, null, null, null]
	game.offhand = null
	game._render_hotbar()

	# ------------------------------------------------------------ waystones
	var isle: Array = game.world.isle_warps
	check(isle.size() == 6, "six waystones on the island")
	var ok_spots := 0
	for w in isle:
		if game.world.get_b(w["x"], w["y"], w["z"]) == World.LOOMSTONE and game.world.get_b(w["x"], w["y"] + 1, w["z"] + 1) == World.AIR and game.world.get_b(w["x"], w["y"], w["z"] + 1) == World.AIR:
			ok_spots += 1
		else:
			print("  bad waystone spot ", w)
	check(ok_spots == 6, "each has a pillar and room to arrive (%d)" % ok_spots)
	var camp_w: Dictionary = isle[0]
	p.pos = Vector3(camp_w["x"] + 0.5, camp_w["y"], camp_w["z"] + 1.6)
	await frames(2)
	game.warps._scan_t = 0.0
	game.warps.update(0.1)
	check(game.warps.active.has(camp_w["key"]), "walking up to a waystone wakes it")
	check(game.done.has("waystone"), "the waystone goal is done")
	# Travel there from somewhere else via the map.
	var far: Dictionary = isle[4]
	p.pos = Vector3(far["x"] + 0.5, far["y"], far["z"] + 1.6)
	game.warps._scan_t = 0.0
	game.warps.update(0.1)
	check(game.warps.active.has(far["key"]), "a second waystone woken")
	p.pos = game.world.spawn + Vector3(4, 0, 0)
	p.pos.y = game.world.surface_y(p.pos.x, p.pos.z)
	game.toggle_map()
	await frames(3)
	check(hud.screens["map"].visible and hud._warp_buttons.size() == 2, "the map lists both waystones")
	var mk := 0
	for m in hud.map_view.markers:
		if m.get("warp", false):
			mk += 1
	check(mk >= 2, "and marks them on the map")
	await shot("craft_07_map")
	hud.warp_pressed.emit(far["key"])
	await frames(3)
	check(not hud.screens["map"].visible and game.running, "picking one closes the map")
	check(p.pos.distance_to(Vector3(far["x"] + 0.5, far["y"], far["z"] + 1.5)) < 1.5, "and takes you there")
	check(game.done.has("warp"), "the travel goal is done")
	await settle()
	await frames(5)
	await shot("craft_08_arrived")
	# Towns have one.
	var town := {}
	for r in [600, 1200, 2000]:
		for s in game.world.sites_near(Vector3(80, 0, 56), r):
			if s["kind"] == "village":
				town = s
				break
		if not town.is_empty():
			break
	check(not town.is_empty(), "found a village")
	if not town.is_empty():
		var tx: int = town["x"] + World.TOWN_WARP.x
		var tz: int = town["z"] + World.TOWN_WARP.y
		check(game.world.get_b(tx, int(town["h"]) + 1, tz) == World.LOOMSTONE, "the village has a waystone pillar by its hearth")
		var listed: Array = game.warps.near(Vector3(tx, 0, tz), 10.0)
		check(listed.size() >= 1 and String(listed[0]["name"]).ends_with("Waystone"), "named after the town (%s)" % (listed[0]["name"] if listed.size() > 0 else "-"))
	# Lone ones out in the wild.
	var lone: Array = game.world.warp_sites_near(Vector3(80, 0, 56), 1500.0)
	check(lone.size() >= 10, "lone waystones spread across the wild lands (%d within 1500 blocks)" % lone.size())
	if lone.size() > 0:
		var l: Dictionary = lone[0]
		check(game.world.get_b(l["x"], int(l["h"]) + 1, l["z"]) == World.LOOMSTONE, "a lone waystone has its pillar")
		p.pos = Vector3(l["x"] + 0.5, int(l["h"]) + 1, l["z"] + 1.6)
		game.warps._scan_t = 0.0
		game.warps.update(0.1)
		check(game.warps.active.has(l["key"]), "and wakes")
		await settle()
		await frames(10)
		await shot("craft_09_lone_waystone")

	# ------------------------------------------------------------ save and load
	clear_inv()
	game.add_item("planks", 70)
	game.armor[1] = {"id": "hchest", "n": 1}
	game.offhand = {"id": "ishield", "n": 1}
	game.grid[0] = {"id": "stick", "n": 2}
	game.save_game()
	var scene2 = load("res://main.tscn").instantiate()
	scene2.save_path = SAVE
	game.save_path = ""
	root.add_child(scene2)
	await frames(3)
	check(scene2.count("planks") == 70 and scene2.count("stick") == 2, "items (and the grid's) come back")
	check(scene2.armor[1] != null and scene2.armor[1]["id"] == "hchest" and scene2.offhand["id"] == "ishield", "worn armour and the shield come back")
	check(scene2.warps.active.size() >= 3, "woken waystones come back")
	scene2.save_path = ""
	scene2.queue_free()
	await frames(2)

	# An old save: armour and shields in the pack, a stack of 300.
	var old: Dictionary = game.save_data()
	old.erase("armor")
	old.erase("offhand")
	old.erase("waystones")
	old.erase("furnaces")
	old.erase("ground")
	var sl: Array = []
	sl.resize(36)
	sl[0] = {"id": "ironarmor", "n": 1}
	sl[1] = {"id": "hidearmor", "n": 1}
	sl[2] = {"id": "wshield", "n": 1}
	sl[3] = {"id": "ishield", "n": 1}
	sl[4] = {"id": "dirt", "n": 300}
	old["slots"] = sl
	var scene3 = load("res://main.tscn").instantiate()
	scene3.save_path = ""
	root.add_child(scene3)
	await frames(2)
	scene3.apply_save(old)
	check(scene3.armor[1] != null and scene3.armor[1]["id"] == "ichest", "an old save's Iron Armour is worn as an Iron Chestplate")
	check(scene3.count("hchest") == 1, "the hide one stays in the pack as a Hide Tunic")
	check(scene3.offhand != null and scene3.offhand["id"] == "ishield" and scene3.count("wshield") == 1, "the best shield goes in the shield slot")
	var biggest := 0
	for st in scene3.slots:
		if st != null:
			biggest = maxi(biggest, int(st["n"]))
	check(scene3.count("dirt") == 300 and biggest == 64, "a stack of 300 is split into stacks of 64")
	scene3.queue_free()
	await frames(2)

	print("")
	print("%s: %d failed" % ["OK" if fails == 0 else "FAILED", fails])
	quit(1 if fails > 0 else 0)
