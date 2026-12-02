extends SceneTree
## Checks the living world: towns, capitals, dens and Knotless camps spread
## over the wild lands, townsfolk who talk, trade and give jobs, animals and
## monsters everywhere (more at night), axes that fell trees, food and armour.
## Saves screenshots to user://shots/.
##
##   godot --path . -s res://tests/realm.gd

const Creature = preload("res://scripts/creature.gd")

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
		if game.world.stream_stats()["all_loaded"] and game.world.stream_stats()["pending"] == 0:
			break


func tp(x: float, z: float, yaw := 0.0, pitch := -0.25) -> void:
	game.player.pos = Vector3(x, game.world.surface_y(x, z), z)
	game.player.vel = Vector3.ZERO
	game.player.mode = "walk"
	game.player.cam_yaw = yaw
	game.player.yaw = yaw
	game.player.cam_pitch = pitch


## Teleports, waits for the land to load, then stands on its surface.
func go(x: float, z: float, yaw := 0.0, pitch := -0.25) -> void:
	tp(x, z, yaw, pitch)
	game.world.stream(game.player.pos)
	await settle()
	tp(x, z, yaw, pitch)
	await frames(30)


## The nearest site of a kind to (x, z), searching outwards.
func find_site(kind: String, x := 80.0, z := 56.0, culture := "") -> Dictionary:
	var w = game.world
	var cell: int = w.SITE_CELL[kind]
	var best := {}
	var bd := INF
	for gz in range(-8, 9):
		for gx in range(-8, 9):
			var s: Dictionary = w.site_info(kind, floori(x / cell) + gx, floori(z / cell) + gz)
			if s.is_empty() or (culture != "" and s["culture"] != culture):
				continue
			var d := Vector2(s["x"] - x, s["z"] - z).length()
			if d < bd:
				bd = d
				best = s
	return best


func folk_of(key: String, role := "") -> Array:
	var out := []
	for n in game.realm.folk:
		if n.site_key == key and (role == "" or n.role == role):
			out.append(n)
	return out


## Clicks through a conversation, picking `pick` on any choice.
func finish_talk(pick := 0) -> void:
	var guard := 0
	while game.talking() and guard < 20:
		guard += 1
		if game.choosing():
			game.choice_pick(pick)
		else:
			game.advance_dialog()
		await frames(1)


func give(id: String, n: int) -> void:
	game.add_item(id, n)


func select(id: String) -> void:
	for i in game.HOTBAR:
		if game.slots[i] != null and game.slots[i]["id"] == id:
			game.select_slot(i)
			return
	# Put it in the first hotbar slot.
	for i in game.slots.size():
		if game.slots[i] != null and game.slots[i]["id"] == id:
			var tmp = game.slots[0]
			game.slots[0] = game.slots[i]
			game.slots[i] = tmp
			game.select_slot(0)
			return


func _init() -> void:
	var scene = load("res://main.tscn").instantiate()
	scene.save_path = ""
	root.add_child(scene)
	game = scene
	_run.call_deferred()


func _run() -> void:
	await frames(3)
	game._resume()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var w = game.world
	var r = game.realm

	# ------------------------------------------------ the sites, from the seed
	var counts := {"capital": 0, "village": 0, "den": 0, "camp": 0}
	var all: Array = []
	var span := 3000
	for kind in counts:
		var cell: int = w.SITE_CELL[kind]
		for gz in range(-span / cell, span / cell + 1):
			for gx in range(-span / cell, span / cell + 1):
				var s: Dictionary = w.site_info(kind, gx, gz)
				if not s.is_empty():
					counts[kind] += 1
					all.append(s)
	print("sites in a 6 x 6 km square: ", counts)
	check(counts["capital"] >= 8, "capitals across the land (%d)" % counts["capital"])
	check(counts["village"] >= 150, "villages across the land (%d)" % counts["village"])
	check(counts["den"] >= 150, "monster dens across the land (%d)" % counts["den"])
	check(counts["camp"] >= 60, "Knotless camps across the land (%d)" % counts["camp"])
	var overlap := 0
	for a in all:
		for b in all:
			if a["key"] < b["key"] and Vector2(a["x"] - b["x"], a["z"] - b["z"]).length() < float(a["reach"] + b["reach"]) * 0.8:
				overlap += 1
	check(overlap == 0, "no two sites stamped on top of each other (%d)" % overlap)
	# Something to do wherever you are: the nearest town, den, camp or ruin
	# is never far from any dry land.
	var rr := RandomNumberGenerator.new()
	rr.seed = 7
	var dists: Array = []
	var land := 0
	for i in 400:
		var x := rr.randf_range(-2500.0, 2500.0)
		var z := rr.randf_range(-2500.0, 2500.0)
		if w._island_dist(x, z) < 200.0 or w._column(floori(x), floori(z)).y == w.B_SEA:
			continue
		land += 1
		var near: Array = w.sites_near(Vector3(x, 0, z), 400.0)
		dists.append(Vector2(near[0]["x"] - x, near[0]["z"] - z).length() if not near.is_empty() else 999.0)
	dists.sort()
	var median: float = dists[dists.size() / 2]
	var p90: float = dists[floori(dists.size() * 0.9)]
	print("nearest site from %d random places on land: median %.0f, 90%% within %.0f blocks" % [land, median, p90])
	check(median < 80.0, "half of all land is within 80 blocks of a site")
	check(p90 < 140.0, "nine tenths of all land is within 140 blocks of a site")
	var cultures := {}
	for s in all:
		if s["kind"] == "village":
			cultures[s["culture"]] = true
	check(cultures.size() == 3, "villages of all three peoples: %s" % str(cultures.keys()))

	# ------------------------------------------------ a village
	var v := find_site("village")
	print("nearest village: ", v["key"], " ", r.site_name(v), " at ", v["x"], ", ", v["z"], " (", v["culture"], ")")
	await go(v["x"] + 0.5, v["z"] + 8.5, 0.0, -0.2)
	await frames(30)
	var h: int = v["h"]
	check(w.get_b(v["x"], h + 1, v["z"]) == w.LANTERN, "a fire burns in the village hearth")
	check(w.get_b(v["x"] + 4, h + 1, v["z"] - 4) == w.TABLET, "the job board stands by the hearth")
	check(w.tablets.get(Vector3i(v["x"] + 4, h + 1, v["z"] - 4), "") == "board_" + str(v["key"]), "the board is the town's")
	var hs: Array = v["houses"][0]
	var walls := 0
	for y in range(h + 1, h + 4):
		if w.get_b(hs[0], y, hs[1]) != w.AIR:
			walls += 1
	check(walls == 3, "the elder's house has walls")
	var chest_found := false
	for p in w.chests:
		if w.chests[p] == "village" and Vector2(p.x - v["x"], p.z - v["z"]).length() < 20.0:
			chest_found = true
	check(chest_found, "the elder's house has a chest")
	var people := folk_of(v["key"])
	print("townsfolk: ", people.map(func(n): return "%s (%s)" % [n.display_name, n.role]))
	check(people.size() >= 5, "townsfolk live there (%d)" % people.size())
	check(folk_of(v["key"], "elder").size() == 1, "one elder")
	check(folk_of(v["key"], "merchant").size() == 1, "one merchant")
	var stock := 0
	for c in r.creatures:
		if c.site_key == v["key"]:
			stock += 1
	check(stock >= 4, "chickens and livestock round the hearth (%d)" % stock)
	check(game.done.has("village"), "finding a village finishes the side goal")
	check(r.known.has(v["key"]), "the village is on your map")
	shot("r01_village")
	game.player.cam_yaw = PI
	await frames(10)
	shot("r02_village_back")
	# They wander about.
	var walker = null
	for n in people:
		if n.role == "folk":
			walker = n
	var start_pos: Vector3 = walker.pos
	game.player.pos += Vector3(0, 0, 6)
	for i in 300:
		await process_frame
	print("walker: wait %s walking %s pos %s start %s" % [walker.get_meta("wait"), walker.walking(), walker.pos, start_pos])
	check(walker.pos.distance_to(start_pos) > 0.5, "townsfolk wander round the plaza")
	var on_ground: bool = absf(walker.pos.y - (h + 1)) < 1.2
	check(on_ground, "and walk on the ground (y %.1f, ground %d)" % [walker.pos.y, h + 1])

	# Talk to a townsperson: a greeting and a rumour marked on the map.
	var before: int = r.known.size()
	r.talk(walker)
	check(game.talking(), "townsfolk talk")
	await finish_talk()
	check(r.known.size() > before, "and tell you about places nearby (on the map)")
	check(game.lore.has_entry("people_" + str(v["culture"])), "the journal learns about their people")

	# The merchant: buy something with marks, sell something for marks.
	var merchant = folk_of(v["key"], "merchant")[0]
	give("marks", 30)
	r.talk(merchant)
	check(game.choosing(), "the merchant offers trades")
	var opts: Array = game._dialog[game._dialog_i]["options"]
	print("trades: ", opts)
	var marks_before: int = game.count("marks")
	game.choice_pick(0)
	await frames(2)
	check(game.count("marks") < marks_before, "buying costs marks")
	check(game.done.has("trade"), "trading finishes the side goal")
	await finish_talk()

	# The elder gives a job; doing it pays marks.
	var elder = folk_of(v["key"], "elder")[0]
	r.talk(elder)
	await finish_talk(0)
	check(not r.job.is_empty(), "the elder gives you a job")
	var jq: Dictionary = game.quests[game.tracked]
	check(jq.get("job", false), "the job is the tracked quest: %s" % jq.get("title", ""))
	print("job: ", r.job["ask"])
	match r.job["type"]:
		"gather":
			give(r.job["what"], r.job["count"])
			await frames(60)
		"hunt":
			for i in int(r.job["count"]):
				var k: String = r.job["what"] if r.job["what"] != "any" else "wolf"
				var c = r._spawn(k, game.player.pos + Vector3(3, 0, 0))
				c.hit(99, game.player.pos)
				r.on_defeated(c)
		"clear":
			var target: Dictionary = {}
			for s in all:
				if s["key"] == r.job["target"]:
					target = s
			r._clear_site(target)
	check(game.done.has(r._jid("do")), "the job's work is done")
	var have: int = game.count("marks")
	r.talk(elder)
	await finish_talk()
	check(game.count("marks") > have, "the elder pays in marks (%d -> %d)" % [have, game.count("marks")])
	check(r.job.is_empty() and game.done.has("job"), "the job is finished")

	# The board does the same as the elder.
	game._read_tablet("board_" + str(v["key"]))
	check(game.talking(), "reading the job board talks to the elder")
	await finish_talk(1)

	# ------------------------------------------------ a capital
	var cap := find_site("capital")
	print("nearest capital: ", r.site_name(cap), " — ", r.site_blurb(cap), " at ", cap["x"], ", ", cap["z"])
	await go(cap["x"] + 0.5, cap["z"] + 36.5, 0.0, 0.05)
	var ch: int = cap["h"]
	check(w.get_b(cap["x"] + 22, ch + 3, cap["z"]) in [w.BRICKS, w.CLAY], "the capital has walls")
	check(w.get_b(cap["x"], ch + 2, cap["z"] + 22) == w.AIR, "and a gate")
	shot("r03_capital_gate")
	await go(cap["x"] + 0.5, cap["z"] + 4.5, PI, 0.0)
	shot("r04_capital_street")
	var king = folk_of(cap["key"], "monarch")
	check(king.size() == 1, "a monarch holds court in the keep")
	check(folk_of(cap["key"], "guard").size() >= 4, "guards keep the gate and the keep")
	check(folk_of(cap["key"], "merchant").size() == 2, "two market stalls")
	if king.size() == 1:
		var kz: float = king[0].pos.z
		game.player.pos = Vector3(cap["x"] + 0.5, ch + 1.0, cap["z"] - 9.5)
		game.player.cam_yaw = 0.0
		game.player.yaw = 0.0
		game.player.cam_pitch = -0.1
		await frames(20)
		check(absf(king[0].pos.y - (ch + 1.0)) < 0.6, "the monarch stands before the throne (y %.1f)" % king[0].pos.y)
		shot("r05_throne_room")
		print("monarch: ", king[0].display_name, " at z ", kz)
		# A royal task: clear a lair, and be knighted with a heart.
		var hp0: int = game.player.max_hp
		r.talk(king[0])
		await finish_talk(0)
		check(not r.job.is_empty() and r.job["royal"], "the monarch gives a royal task")
		if not r.job.is_empty():
			print("royal task: ", r.job["ask"])
			if r.job["type"] == "clear":
				var t: Dictionary = {}
				for s in all:
					if s["key"] == r.job["target"]:
						t = s
				if t.is_empty():
					t = find_site("den", r.job["tx"], r.job["tz"])
				var tv = game._quest_target()
				check(tv != null and Vector2(tv.x - t["x"], tv.z - t["z"]).length() < 2.0, "the compass points at the lair")
				await go(t["x"] + 0.5 + t["dir"].x * 11.0, t["z"] + 0.5 + t["dir"].y * 11.0, atan2(-t["dir"].x, t["dir"].y) + PI, -0.05)
				var mobs: Array = []
				for c in r.creatures:
					if c.site_key == t["key"]:
						mobs.append(c)
				check(mobs.size() >= 3, "%s guarded by %s" % [r.site_name(t), str(mobs.map(func(c): return c.display_name))])
				shot("r06_lair")
				for c in mobs:
					if c.hit(99, game.player.pos):
						r.on_defeated(c)
				await frames(5)
				check(r.cleared.has(t["key"]), "beating them all clears the lair")
				check(game.done.has(r._jid("do")), "and finishes the royal task's work")
				await go(cap["x"] + 0.5, cap["z"] - 9.5, 0.0, -0.1)
				var kk = folk_of(cap["key"], "monarch")
				if kk.size() == 1:
					game.player.pos = kk[0].pos + Vector3(0, 0, 2.0)
					r.talk(kk[0])
					await finish_talk()
					check(game.player.max_hp == hp0 + 2, "a Heart Vessel for your first royal task")
			else:
				r._drop_job()

	# ------------------------------------------------ the other peoples' villages
	for cul in ["sun", "frost"]:
		var vv := find_site("village", 80.0, 56.0, cul)
		if vv.is_empty():
			check(false, "a %s village exists" % cul)
			continue
		await go(vv["x"] + 0.5, vv["z"] + 9.5, 0.0, -0.15)
		check(folk_of(vv["key"]).size() >= 4, "%s: %s" % [r.site_name(vv), r.site_blurb(vv)])
		shot("r09_village_" + cul)

	# ------------------------------------------------ a Knotless camp
	var camp := find_site("camp")
	await go(camp["x"] + 0.5 + camp["dir"].x * 6.0, camp["z"] + 0.5 + camp["dir"].y * 6.0, atan2(-camp["dir"].x, camp["dir"].y) + PI, -0.3)
	var cutters := 0
	for c in r.creatures:
		if c.site_key == camp["key"] and c.kind in ["cutter", "shearbearer"]:
			cutters += 1
	check(cutters == 4, "three Cutters and a Shearbearer hold the camp (%d)" % cutters)
	var note := Vector3i(camp["x"] + camp["dir"].x * 2 + camp["dir"].y, camp["h"] + 1, camp["z"] + camp["dir"].y * 2 + camp["dir"].x)
	check(w.get_b(note.x, note.y, note.z) == w.TABLET and str(w.tablets.get(note, "")).begins_with("knotless_"), "a Knotless note in the camp")
	shot("r07_knotless_camp")

	# ------------------------------------------------ animals and monsters
	game.atmos.time_of_day = 0.45 if "time_of_day" in game.atmos else 0.0
	var forest := Vector2(-1, -1)
	for i in 4000:
		var x := rr.randf_range(-1500.0, 1500.0)
		var z := rr.randf_range(-1500.0, 1500.0)
		if w._island_dist(x, z) > 150.0 and w._column(floori(x), floori(z)).y == w.B_PLAINS and not w.near_town(floori(x), floori(z), 80.0):
			forest = Vector2(x, z)
			break
	await go(forest.x, forest.y, 0.0, -0.2)
	for i in 600:
		await process_frame
		if r.creatures.size() >= 8:
			break
	var animals := 0
	for c in r.creatures:
		if not c.hostile and c.site_key == "":
			animals += 1
	check(animals >= 3, "animals graze the plains (%d)" % animals)
	# Line up every kind for a picture.
	var row := 0
	var lineup: Array = []
	for k in Creature.KINDS:
		var at: Vector3 = game.player.pos + Vector3(-9.0 + row * 1.5, 0, -6.0)
		var c = r._spawn(k, at, "lineup", 0.5)
		c.face_yaw = 0.0
		c.rotation.y = 0.0
		c.hostile = false
		c.spec = c.spec.duplicate()
		c.spec["temper"] = "timid"
		c.spec["shy"] = 0.0
		c.spec.erase("night")
		lineup.append(c)
		row += 1
	game.player.cam_yaw = 0.0
	game.player.cam_pitch = -0.15
	await frames(40)
	shot("r08_creatures")
	for c in lineup:
		r._remove_creature(c)

	# Night: monsters come out, Fraylings among them.
	for c in r.creatures.duplicate():
		r._remove_creature(c)
	game.atmos.time_of_day = 0.0
	await frames(5)
	var night_on: bool = game.atmos.is_night()
	check(night_on, "night falls")
	for i in 40:
		r._populate(game.player.pos)
	await frames(10)
	var fray := 0
	var mon := 0
	for c in r.creatures:
		if c.hostile:
			mon += 1
		if c.kind == "frayling":
			fray += 1
	print("night creatures: ", r.creatures.map(func(c): return c.kind))
	check(mon >= 3, "monsters come out at night (%d)" % mon)
	check(fray >= 1, "Fraylings drift about in the dark (%d)" % fray)

	# A Rime Wolf hunts you down and bites.
	for c in r.creatures.duplicate():
		r._remove_creature(c)
	game.player.hp = game.player.max_hp
	var wolf = r._spawn("wolf", game.player.pos + Vector3(7, 0, 0))
	var hp_before: int = game.player.hp
	for i in 240:
		await process_frame
		game.player.invuln = 0.0
		if game.player.hp < hp_before:
			break
	check(game.player.hp < hp_before, "a Rime Wolf chases and bites")
	# Hitting it with an axe.
	give("iaxe", 1)
	select("iaxe")
	var whp: int = wolf.hp
	wolf.hit(game.items["iaxe"]["damage"], game.player.pos)
	check(wolf.hp == whp - 5, "an Iron Axe hits for 5")
	# Day comes and the Fraylings unravel.
	var fr = r._spawn("frayling", game.player.pos + Vector3(10, 0, 0))
	game.atmos.time_of_day = 0.4
	await frames(10)
	check(not game.atmos.is_night() and (not is_instance_valid(fr) or fr.gone), "Fraylings come apart at dawn")

	# A sheep runs when hit, and drops wool and meat when beaten.
	var sheep = r._spawn("sheep", game.player.pos + Vector3(2, 0, 0))
	sheep.hit(1, game.player.pos)
	check(sheep._state == "flee", "a hit sheep runs away")
	var wool0: int = game.count("wool")
	sheep.hit(99, game.player.pos)
	r.on_defeated(sheep)
	check(game.count("wool") > wool0 and game.count("meat") > 0, "sheep give wool and meat")

	# ------------------------------------------------ axes
	game.slots.fill(null)
	give("planks", 3)
	give("stick", 2)
	var idx := -1
	var known: Array = game._known_recipes()
	for i in known.size():
		if known[i]["out"] == "waxe":
			idx = i
	check(idx >= 0, "the Wooden Axe recipe is known from the start")
	var pp: Vector3 = game.player.pos
	var bench := Vector3i(floori(pp.x) + 2, floori(pp.y), floori(pp.z))
	var under: int = w.get_b(bench.x, bench.y, bench.z)
	w.set_block(bench.x, bench.y, bench.z, w.WORKBENCH)
	game._craft(idx)
	w.set_block(bench.x, bench.y, bench.z, under)
	check(game.count("waxe") == 1 and game.done.has("axe"), "crafting a Wooden Axe")
	check(game.axe_time[w.LOG][0] < game.break_time[w.LOG] * 0.6, "an axe chops logs much faster")
	# Fell a tree on the island.
	await go(30.5, 40.5)
	var tree := Vector3i(-1, -1, -1)
	for z in range(10, 100):
		for x in range(6, 90):
			for y in range(8, 30):
				if w.get_b(x, y, z) == w.LOG and w.get_b(x, y - 1, z) in [w.GRASS, w.DIRT] and w.get_b(x, y + 1, z) == w.LOG:
					tree = Vector3i(x, y, z)
					break
			if tree.x >= 0:
				break
		if tree.x >= 0:
			break
	check(tree.x >= 0, "found a tree to fell at %s" % str(tree))
	if tree.x >= 0:
		var logs0: int = game.count("log")
		var height := 0
		while w.get_b(tree.x, tree.y + height, tree.z) == w.LOG:
			height += 1
		w.set_block(tree.x, tree.y, tree.z, w.AIR)
		game._fell_tree(tree)
		check(w.get_b(tree.x, tree.y + 1, tree.z) == w.AIR, "the whole trunk falls")
		check(game.count("log") - logs0 == height - 1, "and its logs are yours (%d)" % (game.count("log") - logs0))
		check(game.done.has("fell"), "felling finishes the side goal")
		var post := Vector3i(tree.x, tree.y, tree.z)
		w.set_block(post.x, post.y, post.z, w.LOG)
		w.set_block(post.x, post.y + 1, post.z, w.LOG)
		w.set_block(post.x, post.y + 2, post.z, w.AIR)
		w.set_block(post.x, post.y, post.z, w.AIR)
		game._fell_tree(post)
		check(w.get_b(post.x, post.y + 1, post.z) == w.LOG, "a log post (no leaves on top) isn't felled")

	# ------------------------------------------------ food and armour
	game.player.hp = 2
	give("roast", 1)
	select("roast")
	game.place_block()
	check(game.player.hp == 6, "a Roast heals two hearts")
	check(game.done.has("eat"), "eating a Roast finishes the side goal")
	check(preload("res://scripts/crafting.gd").SMELT.get("meat", "") == "roast", "a furnace roasts meat")
	give("ichest", 1)
	select("ichest")
	game.place_block()
	check(game.armor_points() == 6, "an Iron Chestplate, put on, gives 6 armour")
	var glances := 0
	for i in 60:
		game.player.hp = game.player.max_hp
		game.player.invuln = 0.0
		var hb: int = game.player.hp
		game.hurt_player(1, game.player.pos + Vector3(0, 0, 1))
		if game.player.hp == hb:
			glances += 1
	game.armor[1] = null
	game._render_hotbar()
	check(glances >= 12 and glances <= 16, "armour soaks up about a quarter of light blows (%d of 60)" % glances)

	# ------------------------------------------------ saving
	var site_v: Dictionary = v
	await go(v["x"] + 0.5, v["z"] + 8.5)
	var el = folk_of(v["key"], "elder")
	if el.size() == 1:
		r.talk(el[0])
		await finish_talk(0)
	var had_job: bool = not r.job.is_empty()
	var d: Dictionary = game.save_data()
	var saved_realm: Dictionary = d["realm"]
	check(saved_realm["known"].size() == r.known.size(), "known places are saved")
	check(saved_realm["cleared"].size() == r.cleared.size(), "cleared lairs are saved")
	r._drop_job()
	r.known.clear()
	r.from_save(saved_realm)
	check(r.known.size() == saved_realm["known"].size(), "and come back")
	var job_back := false
	for q in game.quests:
		if q.get("job", false):
			job_back = true
	check(job_back == had_job, "a job in progress comes back with its quest")
	check(game.map_markers().size() > 5, "the map marks towns and lairs (%d markers)" % game.map_markers().size())
	print("site: ", site_v["key"])

	print("\n%s: %d failed" % ["ALL PASSED" if fails == 0 else "SOME FAILED", fails])
	quit(1 if fails > 0 else 0)
