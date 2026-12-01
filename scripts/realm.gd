extends Node
## The living world: the kingdoms, towns and people of Tessaren, and the
## animals and monsters that roam it.
##
## The towns, dens and camps themselves are blocks, stamped into the world
## from the seed (see world.gd, "settlements"). This script brings them to
## life when you come near: townsfolk who wander, chat, trade and pin jobs
## on the board; guards who fight off monsters; a monarch in every capital's
## keep; monsters that guard their dens and Knotless camps; and animals and
## monsters that wander every land, more of them at night.

const World = preload("res://scripts/world.gd")
const Creature = preload("res://scripts/creature.gd")
const Npc = preload("res://scripts/npc.gd")

# ---------------------------------------------------------------- names

const NAME_A := {
	"hearth": ["Ash", "Bram", "Wheat", "Hollin", "Elder", "Thorn", "Barley", "Apple", "Mill", "Oak", "Fern", "Honey", "Rush", "Willow", "Clover", "Briar", "Hearth", "Kettle"],
	"sun": ["Amber", "Ember", "Sol", "Kiln", "Brass", "Saffra", "Dun", "Cinder", "Gild", "Ochre", "Rust", "Topaz", "Flint", "Mirage"],
	"frost": ["Rime", "Frost", "Pine", "Hoar", "Elk", "Snow", "Ice", "Grey", "Bear", "Winter", "Fell", "Birch", "Lynx", "Cold"],
}
const NAME_B := {
	"hearth": ["ford", "wick", "stead", "holm", "by", "field", "combe", "mere", "ton", "well", "dale", "hollow"],
	"sun": ["forge", "hold", "reach", "kiln", "gate", "spire", "mark", "anvil", "crest", "well"],
	"frost": ["holt", "stead", "fell", "vik", "heim", "lodge", "watch", "barrow", "ness", "garth"],
}
const FIRST := {
	"hearth": ["Hanna", "Tobin", "Maddy", "Arlo", "Wilda", "Perrin", "Elsie", "Cobb", "Rosalind", "Hugo", "Nell", "Dunstan", "Ivy", "Merrin", "Tamsin", "Oswin"],
	"sun": ["Saffi", "Oren", "Kadira", "Tamar", "Idris", "Nasreen", "Zev", "Amaru", "Leila", "Corvin", "Yara", "Bastian", "Imre", "Solveig"],
	"frost": ["Sigrun", "Haldor", "Eira", "Bjorn", "Ylva", "Torvald", "Runa", "Kettil", "Astrid", "Leif", "Ingrid", "Orm", "Hilde", "Stig"],
}
const PEOPLE := {"hearth": "Hearthfolk", "sun": "Sunwrought", "frost": "Frostfolk"}
const REALM_FMT := {"hearth": "Kingdom of %s", "sun": "Dominion of %s", "frost": "Jarldom of %s"}
const RULER := {"hearth": ["Queen", "King"], "sun": ["Sun-Queen", "Sun-King"], "frost": ["Jarl", "Jarl"]}
const BANNERS := [Color("b03a2e"), Color("2e5fa8"), Color("2e8a4a"), Color("8a3aa8"), Color("c89a2a"), Color("2a8a8a")]
const DEN_NAME := {
	"plains": "Bramble Den", "forest": "Bramble Den", "desert": "Skitter Nest", "badlands": "Husk Pit",
	"taiga": "Wolf Den", "peaks": "Husk Pit",
}
## Who guards each kind of den.
const DEN_MOBS := {
	"plains": ["brute", "brute", "boar"], "forest": ["brute", "brute", "brute"],
	"desert": ["skitter", "skitter", "skitter", "skitter"], "badlands": ["skitter", "skitter", "husk"],
	"taiga": ["wolf", "wolf", "wolf"], "peaks": ["husk", "husk", "wolf"],
}

# ---------------------------------------------------------------- who lives where

const ANIMALS_OF := {
	"plains": ["sheep", "sheep", "cow", "rabbit", "boar", "cow"], "forest": ["deer", "boar", "rabbit", "deer"],
	"desert": ["rabbit"], "badlands": ["goat", "rabbit", "goat"], "taiga": ["deer", "rabbit", "rabbit"],
	"peaks": ["goat", "goat", "rabbit"], "hearthvale": ["sheep", "rabbit", "deer", "cow", "sheep"],
	"steppes": ["goat", "rabbit"],
}
const MONSTERS_OF := {
	"plains": ["cutter"], "forest": ["brute"], "desert": ["skitter", "skitter"], "badlands": ["skitter", "husk"],
	"taiga": ["wolf", "wolf"], "peaks": ["wolf", "husk"],
}
## How many come together.
const PACK := {"wolf": [2, 3], "skitter": [1, 2], "cutter": [2, 2], "sheep": [2, 4], "cow": [1, 3], "deer": [1, 3], "goat": [2, 3], "rabbit": [1, 2], "boar": [1, 2]}

## What townsfolk ask for on the job board, by people: [item, how many].
const GATHER := {
	"hearth": [["log", 8], ["wool", 3], ["meat", 4], ["planks", 12], ["feather", 3], ["leaves", 10]],
	"sun": [["iron_ore", 3], ["coal", 5], ["clay", 8], ["skyglass", 2], ["hide", 3], ["sand", 12]],
	"frost": [["hide", 3], ["meat", 4], ["log", 10], ["coal", 4], ["iron", 2], ["snow", 10]],
}
## Bonus rewards, by people.
const REWARD := {
	"hearth": [["roast", 3], ["lantern", 3], ["planks", 12], ["wool", 3]],
	"sun": [["iron", 2], ["skyglass", 3], ["coal", 6], ["sunstone", 1]],
	"frost": [["roast", 3], ["iron", 2], ["hide", 3], ["lantern", 2]],
}
## Merchants' goods: [item, how many, price in marks] to buy, and one thing
## they buy from you: [item, how many, marks paid].
const SELLS := {
	"hearth": [["roast", 3, 3], ["lantern", 4, 3], ["wool", 3, 2], ["iron", 2, 6], ["wshield", 1, 4]],
	"sun": [["iron", 3, 7], ["coal", 6, 3], ["skyglass", 2, 4], ["sunstone", 1, 9], ["ishield", 1, 12]],
	"frost": [["roast", 3, 3], ["hide", 3, 3], ["iron", 2, 6], ["lantern", 3, 3], ["iaxe", 1, 10]],
}
const BUYS := {
	"hearth": [["meat", 3, 2], ["feather", 3, 2], ["log", 10, 2]],
	"sun": [["hide", 2, 2], ["iron_ore", 3, 3], ["cactus", 6, 2]],
	"frost": [["wool", 2, 2], ["meat", 3, 2], ["coal", 5, 2]],
}

const GREET := {
	"hearth": [
		"Hessa keep your hearth warm, traveller. You look like you've walked a long way.",
		"Welcome to %s. Mind the chickens; they think they own the place.",
		"Bread's on at the hearth if you're hungry. We share here. That's the Hearthfolk way.",
		"My gran says the Menders used to come through here every spring, tying up loose threads. None since the Stilling.",
	],
	"sun": [
		"Solenne's light on you. Mind the heat; noon in the dunes can cook a fool.",
		"Welcome to %s. Every forge here has burned since before the Stilling, and we mean to keep it so.",
		"An oath sworn on Sunstone can't be broken. We don't swear many. We keep them all.",
		"You've the look of someone who mends things. We Sunwrought make them. We should talk.",
	],
	"frost": [
		"Cold out, eh? Come in by the fire. Ilvy sleeps under the snow, but she still listens.",
		"Welcome to %s. Take one, leave two: that's the law in the pines.",
		"The Deepkin used to trade iron for our furs, every autumn. Their doors have been shut three hundred winters.",
		"The wolves have gone strange. Pale, with eyes like ice. Something has frayed in them.",
	],
}

# ---------------------------------------------------------------- state

var game
var world: World
## Sites you've been to or heard of: key -> {name, kind, x, z, culture, heard}.
var known := {}
## Dens and camps you've cleared: key -> true.
var cleared := {}
## The job you're doing, or {}.
var job := {}
var job_n := 0
var jobs_done := 0
## Capitals whose monarch has rewarded you: key -> true.
var honours := {}
var creatures: Array = []
var folk: Array = []
var _sites := {}
var _here := ""
var _scan_t := 0.0
var _spawn_t := 1.0
var _guard_t := 0.0
var _rng := RandomNumberGenerator.new()


func setup(g) -> void:
	game = g
	world = g.world
	_rng.seed = 4242


func phone() -> bool:
	return game.graphics == "phone"


# ---------------------------------------------------------------- names and kingdoms

func site_name(s: Dictionary) -> String:
	var sd: int = s["seed"]
	match s["kind"]:
		"den":
			return DEN_NAME.get(s["biome"], "Monster Den")
		"camp":
			return "Knotless Camp"
	var c: String = s["culture"]
	var a: Array = NAME_A[c]
	var b: Array = NAME_B[c]
	return str(a[sd % a.size()]) + str(b[(sd / 7) % b.size()])


## The capital whose kingdom a site belongs to, or {}.
func capital_of(s: Dictionary) -> Dictionary:
	if s.get("kind", "") == "capital":
		return s
	var best := {}
	var bd := 650.0
	var cell: int = World.SITE_CELL["capital"]
	var x: int = s["x"]
	var z: int = s["z"]
	for gz in range(floori((z - 650) / float(cell)), floori((z + 650) / float(cell)) + 1):
		for gx in range(floori((x - 650) / float(cell)), floori((x + 650) / float(cell)) + 1):
			var c := world.site_info("capital", gx, gz)
			if c.is_empty():
				continue
			var d := Vector2(c["x"] - x, c["z"] - z).length()
			if d < bd:
				bd = d
				best = c
	return best


func realm_name(cap: Dictionary) -> String:
	return REALM_FMT[cap["culture"]] % site_name(cap)


func ruler_name(cap: Dictionary) -> String:
	var sd: int = cap["seed"]
	var c: String = cap["culture"]
	var first: Array = FIRST[c]
	return "%s %s" % [RULER[c][sd % 2], first[(sd / 3) % first.size()]]


func banner_of(cap: Dictionary) -> Color:
	if cap.is_empty():
		return Color("6a5a4a")
	return BANNERS[int(cap["seed"]) % BANNERS.size()]


## A townsperson's name: same person, same name, every game.
func person_name(s: Dictionary, i: int) -> String:
	var first: Array = FIRST[s["culture"]]
	return str(first[(int(s["seed"]) * 7 + i * 13) % first.size()])


## "a Hearthfolk village of the Kingdom of Ashford" and so on.
func site_blurb(s: Dictionary) -> String:
	var cap := capital_of(s)
	match s["kind"]:
		"capital":
			return "Seat of %s, the %s" % [ruler_name(s), realm_name(s)]
		"village":
			if cap.is_empty():
				return "A free %s village" % PEOPLE[s["culture"]]
			return "A %s village of the %s" % [PEOPLE[s["culture"]], realm_name(cap)]
		"den":
			return "Monsters lair here. Clear it for the chest inside" if not cleared.has(s["key"]) else "Cleared. It's quiet now"
		"camp":
			return "Shearbearers of the Knotless. They won't talk" if not cleared.has(s["key"]) else "Abandoned. The Knotless have fled"
	return ""


static func dir_name(from: Vector3, to: Vector3) -> String:
	var a := atan2(to.x - from.x, -(to.z - from.z))
	var names := ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"]
	return names[posmod(roundi(a / (TAU / 8.0)), 8)]


# ---------------------------------------------------------------- every frame

func update(dt: float) -> void:
	var p: Vector3 = game.player.pos
	_scan_t -= dt
	if _scan_t <= 0.0:
		_scan_t = 0.5
		_scan(p)
	_spawn_t -= dt
	if _spawn_t <= 0.0:
		_spawn_t = 0.6
		_populate(p)
		_check_job()
	var night: bool = game.atmos.is_night()
	var i := 0
	while i < creatures.size():
		var c: Creature = creatures[i]
		if c.gone or _too_far(c, p):
			_remove_creature(c)
			continue
		c.update(dt, world, game.player, game, night)
		i += 1
	for n in folk:
		_update_folk(n, dt, p)
	_guard_t -= dt
	if _guard_t <= 0.0:
		_guard_t = 0.6
		_guards_fight()


## Brings sites near you to life and lets far ones rest.
func _scan(p: Vector3) -> void:
	var near := world.sites_near(p, 140.0)
	var keep := {}
	var inside := ""
	for s in near:
		var key: String = s["key"]
		var d := Vector2(s["x"] - p.x, s["z"] - p.z).length()
		if d < float(s["reach"]) + 4.0 and inside == "":
			inside = key
		var wake := 75.0 if s["kind"] in ["village", "capital"] else 55.0
		if d < wake or (_sites.has(key) and d < 120.0):
			keep[key] = true
			if not _sites.has(key) and world.chunk_ready(s["x"], s["z"]):
				_wake(s)
	for key in _sites.keys():
		if not keep.has(key):
			_rest(key)
	if inside != _here:
		_here = inside
		if inside != "":
			_entered(_sites.get(inside, {}).get("site", _find_site(near, inside)))


func _find_site(list: Array, key: String) -> Dictionary:
	for s in list:
		if s["key"] == key:
			return s
	return {}


func _entered(s: Dictionary) -> void:
	if s.is_empty():
		return
	var key: String = s["key"]
	var first: bool = not known.has(key) or known[key].get("heard", false)
	_remember(s, false)
	if first and game.started:
		game.hud.show_banner(site_name(s), site_blurb(s))
		if s["kind"] in ["village", "capital"]:
			game.audio.play("goal", -6.0, 0.0)
			game.complete("village")
			game.lore.learn("people_" + str(s["culture"]))
			if s["kind"] == "capital":
				game.lore.learn("kingdoms")
		elif s["kind"] == "camp":
			game.lore.learn("knotless_camps")


func _remember(s: Dictionary, heard: bool) -> void:
	var key: String = s["key"]
	if known.has(key) and (heard or not known[key].get("heard", false)):
		return
	known[key] = {"name": site_name(s), "kind": s["kind"], "x": s["x"], "z": s["z"], "culture": s["culture"], "heard": heard}


## Spawns a site's people or monsters.
func _wake(s: Dictionary) -> void:
	var key: String = s["key"]
	var rec := {"site": s, "folk": [], "mobs": []}
	_sites[key] = rec
	var cx: float = s["x"] + 0.5
	var cz: float = s["z"] + 0.5
	var h: float = s["h"] + 1.0
	match s["kind"]:
		"village":
			var cap := capital_of(s)
			rec["folk"].append(_person(s, "elder", Vector3(cx + 2.5, h, cz - 3.0), 0))
			rec["folk"].append(_person(s, "merchant", Vector3(cx - 3.0, h, cz + 2.0), 1))
			var n := 3 + int(s["seed"]) % 3
			if phone():
				n = 2
			for i in n:
				var a := TAU * i / n
				rec["folk"].append(_person(s, "folk", Vector3(cx + sin(a) * 3.5, h, cz + cos(a) * 3.5), 2 + i))
			if not cap.is_empty():
				rec["folk"].append(_person(s, "guard", Vector3(cx - 4.0, h, cz - 2.0), 9))
			# Livestock round the hearth.
			for i in 3:
				rec["mobs"].append(_spawn("chicken", Vector3(cx + _rng.randf_range(-5, 5), h, cz + _rng.randf_range(-5, 5)), key, 8.0, true))
			var stock := "sheep" if s["culture"] == "hearth" else "goat"
			for i in 2:
				rec["mobs"].append(_spawn(stock, Vector3(cx + _rng.randf_range(-6, 6), h, cz + _rng.randf_range(-6, 6)), key, 9.0, true))
		"capital":
			var kz0: int = s["z"] - 19
			var m := _person(s, "monarch", Vector3(cx, h + 1.0, kz0 + 3.5), 0)
			m.rotation.y = 0.0
			rec["folk"].append(m)
			rec["folk"].append(_person(s, "elder", Vector3(cx + 2.5, h, cz - 3.0), 1))
			for gx in [-2.5, 2.5]:
				rec["folk"].append(_person(s, "guard", Vector3(cx + gx, h, cz + 24.0), 2 + int(gx)))
				rec["folk"].append(_person(s, "guard", Vector3(cx + gx, h, kz0 + 12.5), 6 + int(gx)))
			# Merchants under the front of their market stalls.
			rec["folk"].append(_person(s, "merchant", Vector3(cx - 5.0, h, cz + 9.0), 11))
			rec["folk"].append(_person(s, "merchant", Vector3(cx + 5.0, h, cz + 9.0), 12))
			var nf := 3 if phone() else 6
			for i in nf:
				var a := TAU * i / nf
				rec["folk"].append(_person(s, "folk", Vector3(cx + sin(a) * 3.5, h, cz + cos(a) * 3.5), 20 + i))
			for i in 3:
				rec["mobs"].append(_spawn("chicken", Vector3(cx + _rng.randf_range(-4, 4), h, cz + _rng.randf_range(3, 6)), key, 6.0, true))
		"den":
			if cleared.has(key):
				return
			var kinds: Array = DEN_MOBS.get(s["biome"], ["brute", "brute"])
			var dir: Vector2i = s["dir"]
			for i in kinds.size():
				var at := Vector3(cx + dir.x * (1.5 + i * 1.5) + _rng.randf_range(-1, 1), h, cz + dir.y * (1.5 + i * 1.5) + _rng.randf_range(-1, 1))
				rec["mobs"].append(_spawn(kinds[i], at, key, 16.0))
		"camp":
			if cleared.has(key):
				return
			for i in 3:
				var a := TAU * i / 3.0 + 0.6
				rec["mobs"].append(_spawn("cutter", Vector3(cx + sin(a) * 3.0, h, cz + cos(a) * 3.0), key, 18.0))
			rec["mobs"].append(_spawn("shearbearer", Vector3(cx + 1.5, h, cz - 1.5), key, 18.0))


func _rest(key: String) -> void:
	var rec: Dictionary = _sites[key]
	for n in rec["folk"]:
		folk.erase(n)
		game.remove_shadow(n)
		(n as Node).queue_free()
	for c in rec["mobs"]:
		if is_instance_valid(c) and creatures.has(c):
			_remove_creature(c)
	_sites.erase(key)


func _person(s: Dictionary, role: String, at: Vector3, i: int) -> Npc:
	var n := Npc.new()
	n.look = "villager"
	n.culture = s["culture"]
	n.role = role
	n.seed_n = int(s["seed"]) * 101 + i * 7919
	n.site_key = s["key"]
	n.banner = banner_of(capital_of(s))
	n.local_ground = true
	n.world = world
	var nm := person_name(s, i)
	match role:
		"elder":
			nm = ("Steward " if s["kind"] == "capital" else "Elder ") + nm
		"merchant":
			nm = nm + " the trader"
		"guard":
			nm = "Guard " + nm
		"monarch":
			nm = ruler_name(s)
	n.display_name = nm
	game.add_child(n)
	# Stand on the town's ground (not on a roof or an awning above it).
	n.pos = Vector3(at.x, _floor_y(Vector3(at.x, at.y + 0.5, at.z)), at.z)
	n.position = n.pos
	n.rotation.y = _rng.randf() * TAU
	n.set_meta("home", at)
	n.set_meta("wait", _rng.randf() * 3.0)
	folk.append(n)
	game.add_shadow(n, 0.36)
	return n


## The floor under a point inside a building (the first solid block below it).
func _floor_y(at: Vector3) -> float:
	var y := floori(at.y) + 1
	while y > 0 and world.get_b(floori(at.x), y - 1, floori(at.z)) == World.AIR:
		y -= 1
	return float(y)


func _spawn(kind: String, at: Vector3, site_key := "", leash := 0.0, tame := false) -> Creature:
	var c := Creature.new()
	c.setup(kind, at, _rng.randi())
	c.site_key = site_key
	c.leash = leash
	c.tame = tame
	c.snowy = world.region_at(at) in ["taiga", "peaks"]
	game.add_child(c)
	c.place_on_ground(world)
	c.home = c.pos
	creatures.append(c)
	game.enemies.append(c)
	game.add_shadow(c, maxf(0.25, c.hw * 1.1))
	return c


func _remove_creature(c: Creature) -> void:
	creatures.erase(c)
	game.enemies.erase(c)
	game.remove_shadow(c)
	c.queue_free()


func _too_far(c: Creature, p: Vector3) -> bool:
	if c.site_key != "":
		return false  # the site decides when its creatures go
	return Vector2(c.pos.x - p.x, c.pos.z - p.z).length() > 90.0


## Keeps a few animals and monsters around you, wherever you are.
func _populate(p: Vector3) -> void:
	if not game.started:
		return
	var night: bool = game.atmos.is_night()
	var animals := 0
	var monsters := 0
	for c in creatures:
		if c.site_key != "":
			continue
		if c.hostile:
			monsters += 1
		else:
			animals += 1
	var island: bool = world.on_island(p)
	var cap_a := (5 if phone() else 9) if not island else (4 if phone() else 6)
	var cap_m := 0
	if night:
		cap_m = (4 if phone() else 7) if not island else 2
	else:
		cap_m = (3 if phone() else 5) if not island else 0
	var want := ""
	if animals < cap_a and (monsters >= cap_m or _rng.randf() < 0.5):
		want = "animal"
	elif monsters < cap_m:
		want = "monster"
	if want == "":
		return
	for tries in 6:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(24.0, 46.0)
		var x := p.x + sin(a) * r
		var z := p.z + cos(a) * r
		if not world.chunk_ready(floori(x), floori(z)):
			continue
		var y := world.surface_y(x, z)
		if y < World.WATER_SURF + 0.6 or absf(y - p.y) > 24.0:
			continue
		var below := world.get_b(floori(x), floori(y) - 1, floori(z))
		if below in [World.LEAVES, World.PINE, World.LOG, World.LOOMSTONE, World.THATCH, World.PLANKS, World.BRICKS, World.CLAY]:
			continue
		var region: String = world.region_at(Vector3(x, y + 0.5, z))
		var kind := ""
		if want == "animal":
			var list: Array = ANIMALS_OF.get(region, [])
			if list.is_empty():
				continue
			kind = list[_rng.randi() % list.size()]
		else:
			if world.near_town(floori(x), floori(z), 40.0):
				continue
			var list: Array = MONSTERS_OF.get(region, []).duplicate()
			if night:
				list.append_array(["frayling", "frayling", "frayling"])
			if list.is_empty():
				continue
			kind = list[_rng.randi() % list.size()]
		var pk: Array = PACK.get(kind, [1, 1])
		var n := _rng.randi_range(pk[0], pk[1])
		for i in n:
			var at := Vector3(x + _rng.randf_range(-2.0, 2.0), y, z + _rng.randf_range(-2.0, 2.0))
			if world.chunk_ready(floori(at.x), floori(at.z)):
				_spawn(kind, at)
		return


func _update_folk(n: Npc, dt: float, p: Vector3) -> void:
	n.update(dt, p)
	if n.walking() or n.role in ["monarch", "merchant", "elder"]:
		return
	var w: float = n.get_meta("wait", 0.0) - dt
	n.set_meta("wait", w)
	if w > 0.0:
		return
	n.set_meta("wait", 2.0 + _rng.randf() * 5.0)
	# Don't walk off while you're talking to them.
	if n.pos.distance_to(p) < 3.0:
		return
	var rec: Dictionary = _sites.get(n.site_key, {})
	if rec.is_empty():
		return
	var s: Dictionary = rec["site"]
	var c := Vector3(s["x"] + 0.5, 0, s["z"] + 0.5)
	var home: Vector3 = n.get_meta("home")
	if n.role == "guard":
		# Guards pace up and down by their post.
		var off := Vector3(_rng.randf_range(-2.0, 2.0), 0, _rng.randf_range(-1.0, 1.0))
		n.walk([Vector3(home.x + off.x, -1.0, home.z + off.z)])
		return
	var a := atan2(n.pos.x - c.x, n.pos.z - c.z) + _rng.randf_range(-1.1, 1.1)
	var r := _rng.randf_range(2.6, 4.6)
	n.walk([Vector3(c.x + sin(a) * r, -1.0, c.z + cos(a) * r)])


## Guards strike monsters that come close.
func _guards_fight() -> void:
	for n in folk:
		if n.role != "guard":
			continue
		for c in creatures:
			if not c.alive or not c.hostile:
				continue
			if c.pos.distance_to(n.pos) < 6.0:
				var to: Vector3 = c.pos - n.pos
				n.rotation.y = atan2(to.x, to.z)
				game.fx.sparks(c.pos + Vector3(0, 0.5, 0))
				game.audio.play_at("enemy_hit", c.pos)
				if c.hit(3, n.pos):
					game.fx.defeat(c.pos)
					game.audio.play_at("enemy_defeat", c.pos)
				break


# ---------------------------------------------------------------- defeating creatures

## Called when you defeat an animal or monster: drops, jobs, lore.
func on_defeated(c: Creature) -> void:
	var got := c.loot()
	var parts := PackedStringArray()
	for id in got:
		if not game.items.has(id):
			continue
		game.add_item(id, got[id])
		game._spawn_drop(id, c.pos + Vector3(0, 0.5, 0))
		parts.append("%d %s" % [got[id], game.items[id]["name"]])
	if c.hostile:
		game.toast("%s defeated%s" % [c.display_name, (": " + ", ".join(parts)) if not parts.is_empty() else ""])
		game.complete("monster")
	elif not parts.is_empty():
		game.toast("Got " + ", ".join(parts))
	match c.kind:
		"frayling":
			game.lore.learn("fraylings")
		"skitter", "wolf", "husk", "brute":
			game.lore.learn("frayed_beasts")
		"cutter", "shearbearer":
			game.lore.learn("knotless_camps")
	if not job.is_empty() and job["type"] == "hunt" and not game.done.has(_jid("do")):
		if job["what"] == c.kind or (job["what"] == "any" and c.hostile):
			job["got"] = int(job["got"]) + 1
			if int(job["got"]) >= int(job["count"]):
				game.complete(_jid("do"))
			else:
				game.toast("Job: %d of %d" % [job["got"], job["count"]])
				game.render_quest()
	if c.site_key != "" and _sites.has(c.site_key):
		var rec: Dictionary = _sites[c.site_key]
		var s: Dictionary = rec["site"]
		if s["kind"] in ["den", "camp"] and not cleared.has(s["key"]):
			var left := 0
			for m in rec["mobs"]:
				if is_instance_valid(m) and m.alive:
					left += 1
			if left == 0:
				_clear_site(s)


func _clear_site(s: Dictionary) -> void:
	cleared[s["key"]] = true
	_remember(s, false)
	game.hud.show_banner(site_name(s) + " cleared", "The chest inside is yours")
	game.audio.play("quest", -4.0, 0.0)
	game.complete("den" if s["kind"] == "den" else "camp")
	if not job.is_empty() and job["type"] == "clear" and job["target"] == s["key"]:
		game.complete(_jid("do"))


# ---------------------------------------------------------------- talking

## The person you can talk to here, as {"text", "do"}, or {}.
func interaction(p: Vector3) -> Dictionary:
	var best: Npc = null
	var bd := 3.2
	for n in folk:
		var d: float = (n.pos - p).length()
		if d < bd:
			bd = d
			best = n
	if best == null:
		return {}
	var who := best
	return {"text": "F  Talk to " + who.display_name, "do": talk.bind(who)}


func _site_of(n: Npc) -> Dictionary:
	var rec: Dictionary = _sites.get(n.site_key, {})
	return rec.get("site", {})


func talk(n: Npc) -> void:
	var s := _site_of(n)
	if s.is_empty():
		return
	var face: Vector3 = game.player.pos - n.pos
	n.rotation.y = atan2(face.x, face.z)
	game.lore.learn("people_" + str(s["culture"]), true)
	match n.role:
		"elder":
			_talk_elder(n, s)
		"monarch":
			_talk_monarch(n, s)
		"merchant":
			_talk_merchant(n, s)
		"guard":
			_talk_guard(n, s)
		_:
			_talk_folk(n, s)


func _talk_folk(n: Npc, s: Dictionary) -> void:
	var pool: Array = GREET[s["culture"]]
	var line: String = pool[(n.seed_n / 3 + _rng.randi()) % pool.size()]
	if "%s" in line:
		line = line % site_name(s)
	var lines: Array = [line]
	var rumor := _rumor(s)
	if rumor != "":
		lines.append(rumor)
	game._say(n.display_name, lines)


func _talk_guard(n: Npc, s: Dictionary) -> void:
	var cap := capital_of(s)
	var lines: Array = []
	if cap.is_empty():
		lines.append("Keep your blade sheathed in town, Mender. We keep the peace here.")
	else:
		lines.append("By order of %s, keep the peace in the %s." % [ruler_name(cap), realm_name(cap)])
		if s["kind"] != "capital":
			lines.append("The royal seat is %s, to the %s. %s holds court in the keep." % [site_name(cap), dir_name(Vector3(s["x"], 0, s["z"]), Vector3(cap["x"], 0, cap["z"])), ruler_name(cap)])
	var threat := _nearest(s, ["den", "camp"], 300.0, true)
	if not threat.is_empty():
		_remember(threat, true)
		lines.append("Watch yourself out there. There's a %s about %d blocks %s of here. I've marked it on your map." % [site_name(threat), roundi(_dist(s, threat) / 10.0) * 10, dir_name(Vector3(s["x"], 0, s["z"]), Vector3(threat["x"], 0, threat["z"]))])
	else:
		lines.append("Monsters come out at night, and Fraylings with them. Stay near a lantern.")
	game._say(n.display_name, lines)


## Something a townsperson has heard about: another town, a den, a camp.
func _rumor(s: Dictionary) -> String:
	var t := _nearest(s, ["village", "capital", "den", "camp"], 380.0, true)
	if t.is_empty():
		return "Nobody comes this way much. It's a big world out there, and most of it nobody's seen since the Stilling."
	_remember(t, true)
	var where := "about %d blocks to the %s" % [roundi(_dist(s, t) / 10.0) * 10, dir_name(Vector3(s["x"], 0, s["z"]), Vector3(t["x"], 0, t["z"]))]
	match t["kind"]:
		"capital":
			return "Have you seen %s? It's the royal seat of the %s, %s. Walls as tall as three men. (Marked on your map.)" % [site_name(t), realm_name(t), where]
		"village":
			return "My cousin lives in %s, %s. Say hello if you pass through. (Marked on your map.)" % [site_name(t), where]
		"den":
			return "Stay clear of the %s %s. Or don't, if you're brave; they say there's a chest at the back. (Marked on your map.)" % [site_name(t), where]
		_:
			return "Knotless have made camp %s. Masks and shears. They steal thread from the land itself. (Marked on your map.)" % where


## The nearest site of these kinds within r of s that you haven't been to.
func _nearest(s: Dictionary, kinds: Array, r: float, unknown_only: bool) -> Dictionary:
	var best := {}
	var bd := r
	for t in world.sites_near(Vector3(s["x"], 0, s["z"]), r):
		if t["key"] == s["key"] or not (t["kind"] in kinds):
			continue
		if unknown_only and known.has(t["key"]):
			continue
		if t["kind"] in ["den", "camp"] and cleared.has(t["key"]):
			continue
		var d := _dist(s, t)
		if d < bd:
			bd = d
			best = t
	return best


static func _dist(a: Dictionary, b: Dictionary) -> float:
	return Vector2(a["x"] - b["x"], a["z"] - b["z"]).length()


func _talk_merchant(n: Npc, s: Dictionary) -> void:
	var sells: Array = SELLS[s["culture"]]
	var buys: Array = BUYS[s["culture"]]
	var sd := n.seed_n
	var a: Array = sells[sd % sells.size()]
	var b: Array = sells[(sd / 5 + 1) % sells.size()]
	if a == b:
		b = sells[(sd + 1) % sells.size()]
	var c: Array = buys[sd % buys.size()]
	var offers := [a, b]
	var opts := PackedStringArray()
	for o in offers:
		opts.append("Buy %d %s for %d marks" % [o[1], game.items[o[0]]["name"], o[2]])
	opts.append("Sell %d %s for %d marks" % [c[1], game.items[c[0]]["name"], c[2]])
	opts.append("Just looking")
	var line := {
		"text": "Fine goods, fair prices! You have %d marks. What'll it be?" % game.count("marks"),
		"options": Array(opts),
		"pick": _trade.bind(n, offers, c),
	}
	game._say(n.display_name, [line])


func _trade(i: int, n: Npc, offers: Array, c: Array) -> void:
	if i < 2:
		var o: Array = offers[i]
		if game.count("marks") < int(o[2]):
			game._say(n.display_name, ["You'll need %d marks for that. Townsfolk pay for work: try the job board by the hearth." % o[2]])
			return
		game.remove_item("marks", o[2])
		game.add_item(o[0], o[1])
		game.audio.play("pickup", -4.0, 0.0)
		game.toast("Bought %d %s" % [o[1], game.items[o[0]]["name"]])
		game.complete("trade")
	elif i == 2:
		if game.count(c[0]) < int(c[1]):
			game._say(n.display_name, ["Come back when you have %d %s. I pay %d marks for them." % [c[1], game.items[c[0]]["name"], c[2]]])
			return
		game.remove_item(c[0], c[1])
		game.add_item("marks", c[2])
		game.audio.play("pickup", -4.0, 0.0)
		game.toast("Sold %d %s for %d marks" % [c[1], game.items[c[0]]["name"], c[2]])
		game.complete("trade")


# ---------------------------------------------------------------- jobs

func _jid(step: String) -> String:
	return "job%d_%s" % [job_n, step]


## The job board by every town's hearth: reading it is the same as asking
## the elder.
func read_board(key: String) -> void:
	var site_key := key.trim_prefix("board_")
	for n in folk:
		if n.site_key == site_key and n.role == "elder":
			_talk_elder(n, _site_of(n))
			return
	game._say("Job board", ["Notes pinned to the board ask for help. The town elder hands out the work; they must be nearby."])


func _talk_elder(n: Npc, s: Dictionary) -> void:
	if not job.is_empty() and job["site"] == s["key"]:
		_job_progress(n, s)
		return
	if not job.is_empty():
		game._say(n.display_name, [{
			"text": "You're already doing a job for %s in %s. Finish that first, or give it up?" % [job["giver"], job["town"]],
			"options": ["I'll finish it", "Give up that job"],
			"pick": _give_up.bind(n, s),
		}])
		return
	var j := _new_job(s, n, false)
	_offer(n, j, ["Welcome to %s, Mender. The board's full of work and short of hands." % site_name(s)])


func _talk_monarch(n: Npc, s: Dictionary) -> void:
	game.lore.learn("kingdoms")
	var lines: Array = ["Kneel or don't, Mender; I won't stand on ceremony with one of your kind. I am %s, and this is the %s." % [ruler_name(s), realm_name(s)]]
	if not job.is_empty() and job["site"] == s["key"]:
		_job_progress(n, s)
		return
	if not job.is_empty():
		lines.append("Finish the work you promised %s, and then come to me. I may have something worthy of you." % job["giver"])
		game._say(n.display_name, lines)
		return
	lines.append("Since the Stilling the crowns have held the land together with walls and swords. Thread we cannot hold. The Fray takes a little more every year.")
	var j := _new_job(s, n, true)
	_offer(n, j, lines)


func _offer(n: Npc, j: Dictionary, lines: Array) -> void:
	lines.append({
		"text": str(j["ask"]),
		"options": ["I'll do it", "Not now"],
		"pick": _accept.bind(n, j),
	})
	game._say(n.display_name, lines)


func _accept(i: int, n: Npc, j: Dictionary) -> void:
	if i == 0:
		_take_job(j)
		game._say(n.display_name, ["Thank you. Come back to me when it's done."])


func _give_up(i: int, n: Npc, s: Dictionary) -> void:
	if i == 1:
		_drop_job()
		game.toast("Job given up")
		_talk_elder(n, s)


func _new_job(s: Dictionary, n: Npc, royal: bool) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = int(s["seed"]) * 31 + jobs_done * 977 + (5 if royal else 0)
	var c: String = s["culture"]
	var j := {"site": s["key"], "town": site_name(s), "giver": n.display_name, "royal": royal,
		"tx": s["x"], "tz": s["z"], "got": 0, "target": ""}
	var threat := _nearest(s, ["den", "camp"] if not royal else ["camp", "den"], 320.0 if royal else 220.0, false)
	var types := ["gather", "hunt"]
	if not threat.is_empty():
		types.append("clear")
		types.append("clear")
	var t: String = "clear" if royal and not threat.is_empty() else types[r.randi() % types.size()]
	j["type"] = t
	match t:
		"gather":
			var g: Array = (GATHER[c] as Array)[r.randi() % (GATHER[c] as Array).size()]
			j["what"] = g[0]
			j["count"] = g[1]
			j["ask"] = "We're short of %s. Bring me %d %s and I'll pay you well." % [str(game.items[g[0]]["name"]).to_lower(), g[1], game.items[g[0]]["name"]]
		"hunt":
			var biome: String = s["biome"]
			var list: Array = MONSTERS_OF.get(biome, [])
			var what := "any" if list.is_empty() or r.randf() < 0.3 else str(list[r.randi() % list.size()])
			j["what"] = what
			j["count"] = 4 if what == "any" else (3 if what in ["wolf", "skitter", "cutter"] else 2)
			if royal:
				j["count"] = int(j["count"]) * 2
			var nm: String = "monsters" if what == "any" else Creature.KINDS[what]["name"] + "s"
			j["ask"] = "%s have been troubling the roads. Defeat %d of them (night brings out more)." % [nm.capitalize() if what == "any" else nm, j["count"]]
		"clear":
			j["target"] = threat["key"]
			j["tx"] = threat["x"]
			j["tz"] = threat["z"]
			_remember(threat, true)
			var where := "%d blocks %s of here" % [roundi(_dist(s, threat) / 10.0) * 10, dir_name(Vector3(s["x"], 0, s["z"]), Vector3(threat["x"], 0, threat["z"]))]
			if threat["kind"] == "camp":
				j["ask"] = "Knotless have made camp %s. Drive them out, every one, and the realm will remember it." % where
			else:
				j["ask"] = "A %s, %s, has been sending its beasts after our flocks. Clear it out." % [site_name(threat), where]
	var marks := r.randi_range(5, 9) + (2 if t == "clear" else 0)
	if royal:
		marks += 12
	var bonus: Array = (REWARD[c] as Array)[r.randi() % (REWARD[c] as Array).size()]
	j["reward"] = {"marks": marks, bonus[0]: bonus[1]}
	if royal:
		j["reward"]["sunstone"] = int(j["reward"].get("sunstone", 0)) + 1
		j["heart"] = not honours.has(s["key"]) and honours.size() < 4
	return j


func _take_job(j: Dictionary) -> void:
	job_n += 1
	job = j
	_add_job_quest()
	game.complete("job_take")
	game.toast("Job taken: see the quest panel")
	game.render_quest()


func _job_title() -> String:
	return ("Royal task: " if job.get("royal", false) else "Job for ") + str(job["town"])


func _add_job_quest() -> void:
	var what := ""
	match job["type"]:
		"gather":
			what = "Gather %d %s" % [job["count"], game.items[job["what"]]["name"]]
		"hunt":
			what = "Defeat %d %s" % [job["count"], "monsters" if job["what"] == "any" else Creature.KINDS[job["what"]]["name"] + "s"]
		"clear":
			var k: Dictionary = known.get(job["target"], {})
			what = "Clear the %s" % k.get("name", "lair")
	var q := {"title": _job_title(), "job": true, "steps": [
		{"id": _jid("do"), "text": what},
		{"id": _jid("back"), "text": "Return to %s in %s" % [job["giver"], job["town"]]},
	]}
	game.quests.append(q)
	game.tracked = game.quests.size() - 1


## Progress shown in the quest panel.
func step_text(id: String, text: String) -> String:
	if job.is_empty() or id != _jid("do") or game.done.has(id):
		return text
	match job["type"]:
		"gather":
			return "%s (%d/%d)" % [text, mini(game.count(job["what"]), job["count"]), job["count"]]
		"hunt":
			return "%s (%d/%d)" % [text, job["got"], job["count"]]
	return text


func _check_job() -> void:
	if job.is_empty() or game.done.has(_jid("do")):
		return
	if job["type"] == "gather" and game.count(job["what"]) >= int(job["count"]):
		game.complete(_jid("do"))


func _job_progress(n: Npc, s: Dictionary) -> void:
	if not game.done.has(_jid("do")):
		var left := ""
		match job["type"]:
			"gather":
				left = "I still need %d more %s." % [int(job["count"]) - game.count(job["what"]), game.items[job["what"]]["name"]]
			"hunt":
				left = "%d down, %d to go." % [job["got"], int(job["count"]) - int(job["got"])]
			"clear":
				left = "The %s still stands. It's marked on your map." % known.get(job["target"], {}).get("name", "lair")
		game._say(n.display_name, [str(job["ask"]), left])
		return
	if job["type"] == "gather":
		if game.count(job["what"]) < int(job["count"]):
			game._say(n.display_name, ["You had them a moment ago! Bring me %d %s." % [job["count"], game.items[job["what"]]["name"]]])
			return
		game.remove_item(job["what"], job["count"])
	var got := PackedStringArray()
	var rw: Dictionary = job["reward"]
	for id in rw:
		game.add_item(id, rw[id])
		got.append("%d %s" % [rw[id], game.items[id]["name"]])
	var lines: Array = ["Well done, Mender. Here, as promised: %s." % ", ".join(got)]
	if job.get("heart", false):
		honours[s["key"]] = true
		game.player.max_hp += 2
		game.player.hp = game.player.max_hp
		game.hud.set_hearts(game.player.hp, game.player.max_hp)
		lines.append("And take this: a Heart Vessel from the royal vaults. Rise, Knight of the %s." % realm_name(s))
		game.hud.show_banner("Knight of the " + realm_name(s), "A Heart Vessel: one more heart")
	elif job.get("royal", false):
		honours[s["key"]] = true
	jobs_done += 1
	game.complete(_jid("back"))
	game.complete("job")
	_drop_job()
	game._say(n.display_name, lines)


func _drop_job() -> void:
	if job.is_empty():
		return
	var title := _job_title()
	for i in range(game.quests.size() - 1, -1, -1):
		if game.quests[i].get("job", false) and game.quests[i]["title"] == title:
			game.quests.remove_at(i)
	job = {}
	game.tracked = 0
	for i in game.quests.size():
		if not game.quest_done(game.quests[i]):
			game.tracked = i
			break
	game.render_quest()


## Where the job wants you to go next, or null.
func target():
	if job.is_empty():
		return null
	if game.done.has(_jid("do")) or job["type"] != "clear":
		var k: Dictionary = known.get(job["site"], {})
		if game.done.has(_jid("do")) and not k.is_empty():
			return Vector3(k["x"] + 0.5, 0, k["z"] + 0.5)
		return null
	return Vector3(job["tx"] + 0.5, 0, job["tz"] + 0.5)


# ---------------------------------------------------------------- map

const MARK_COLOR := {"capital": Color("f2c84b"), "village": Color("e6d3a8"), "den": Color("d86a4a"), "camp": Color("b9586a")}


func map_markers() -> Array:
	var out: Array = []
	for key in known:
		var k: Dictionary = known[key]
		var c: Color = MARK_COLOR.get(k["kind"], Color.WHITE)
		if k["kind"] in ["den", "camp"] and cleared.has(key):
			c = Color("8a8a8a")
		if k.get("heard", false):
			c.a = 0.6
		out.append({"pos": Vector2(k["x"] + 0.5, k["z"] + 0.5), "color": c, "label": str(k["name"]) + ("?" if k.get("heard", false) else "")})
	return out


## The nearest town you know, for the compass.
func nearest_town(p: Vector3):
	var best = null
	var bd := 600.0
	for key in known:
		var k: Dictionary = known[key]
		if not (k["kind"] in ["village", "capital"]):
			continue
		var d := Vector2(k["x"] - p.x, k["z"] - p.z).length()
		if d < bd and d > 30.0:
			bd = d
			best = Vector3(k["x"] + 0.5, 0, k["z"] + 0.5)
	return best


# ---------------------------------------------------------------- saving

func to_save() -> Dictionary:
	return {"known": known.duplicate(true), "cleared": cleared.keys(), "job": job.duplicate(true), "job_n": job_n,
		"jobs_done": jobs_done, "honours": honours.keys()}


func from_save(d: Dictionary) -> void:
	known = (d.get("known", {}) as Dictionary).duplicate(true)
	cleared.clear()
	for k in d.get("cleared", []):
		cleared[k] = true
	honours.clear()
	for k in d.get("honours", []):
		honours[k] = true
	job_n = int(d.get("job_n", 0))
	jobs_done = int(d.get("jobs_done", 0))
	job = (d.get("job", {}) as Dictionary).duplicate(true)
	if not job.is_empty():
		_add_job_quest()
