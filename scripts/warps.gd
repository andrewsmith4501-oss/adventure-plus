extends Node3D
## Waystones: warp points across the map. Each is a Loomstone pillar with a
## crystal floating over it (see world.gd for where they stand). Walk up to
## one to wake it; after that you can travel to it from the map, from
## anywhere. Woken waystones are kept in the save.

const World = preload("res://scripts/world.gd")
const WAKE_R := 3.2
const SHOW_R := 96.0
const NAME_A := ["Mossy", "Windy", "Quiet", "Old", "Bright", "Lonely", "Grey", "High", "Hidden", "Sunken", "Silver", "Amber"]
const NAME_B := {
	"plains": ["Meadow", "Field", "Green"], "forest": ["Grove", "Glade", "Thicket"],
	"desert": ["Dune", "Sands", "Oasis"], "badlands": ["Mesa", "Butte", "Gulch"],
	"taiga": ["Pines", "Fir Wood", "Hollow"], "peaks": ["Crag", "Summit", "Pass"],
}

var game
var world: World
## Woken waystones: key -> {"name", "x", "y", "z"} (y is the pillar block).
var active := {}
var _nodes := {}
var _scan_t := 0.0
var _crystal_mesh: Mesh
var _mat_on: StandardMaterial3D
var _mat_off: StandardMaterial3D
var _time := 0.0


func setup(g) -> void:
	game = g
	world = g.world
	var m := PrismMesh.new()
	m.size = Vector3(0.42, 0.5, 0.42)
	_crystal_mesh = m
	_mat_on = StandardMaterial3D.new()
	_mat_on.albedo_color = Color("8ff4ff")
	_mat_on.emission_enabled = true
	_mat_on.emission = Color("5fe6ff")
	_mat_on.emission_energy_multiplier = 2.2
	_mat_off = StandardMaterial3D.new()
	_mat_off.albedo_color = Color("6f6488")
	_mat_off.emission_enabled = true
	_mat_off.emission = Color("4a3c6a")
	_mat_off.emission_energy_multiplier = 0.6


## Every waystone within r of p: [{"key", "name", "x", "y", "z"}].
func near(p: Vector3, r: float) -> Array:
	var out: Array = []
	for w in world.isle_warps:
		if Vector2(w["x"] - p.x, w["z"] - p.z).length() < r:
			out.append(w)
	if world.on_island(p) and World._island_dist(p.x, p.z) + r < 40.0:
		return out
	for s in world.sites_near(p, r + 4.0):
		if not (s["kind"] in ["village", "capital"]):
			continue
		var x: int = s["x"] + World.TOWN_WARP.x
		var z: int = s["z"] + World.TOWN_WARP.y
		out.append({"key": "town_" + str(s["key"]), "name": "%s Waystone" % game.realm.site_name(s), "x": x, "y": int(s["h"]) + 1, "z": z})
	for s in world.warp_sites_near(p, r):
		out.append({"key": s["key"], "name": _wild_name(s), "x": s["x"], "y": int(s["h"]) + 1, "z": s["z"]})
	return out


func _wild_name(s: Dictionary) -> String:
	var hsh: int = absi(hash(s["key"]))
	var b: Array = NAME_B.get(s["biome"], ["Stone"])
	return "%s %s Waystone" % [NAME_A[hsh % NAME_A.size()], b[(hsh / 7) % b.size()]]


## Where you arrive at a waystone: on the ground just south of the pillar.
static func arrive_at(w: Dictionary) -> Vector3:
	return Vector3(float(w["x"]) + 0.5, float(w["y"]), float(w["z"]) + 1.5)


func update(dt: float) -> void:
	_time += dt
	for key in _nodes:
		var n: Node3D = _nodes[key]
		var c: Node3D = n.get_child(0)
		c.rotation.y = _time * 1.3
		c.position.y = 1.55 + sin(_time * 2.0 + n.position.x) * 0.08
	_scan_t -= dt
	if _scan_t > 0.0:
		return
	_scan_t = 0.25
	var p: Vector3 = game.player.pos
	var seen := {}
	for w in near(p, SHOW_R):
		var key: String = w["key"]
		seen[key] = true
		if not _nodes.has(key):
			_nodes[key] = _make_node(w)
		var d := Vector2(float(w["x"]) + 0.5 - p.x, float(w["z"]) + 0.5 - p.z).length()
		if not active.has(key) and d < WAKE_R and absf(p.y - float(w["y"])) < 3.0 and not game.player.dead:
			wake(w)
	for key in _nodes.keys():
		if not seen.has(key):
			(_nodes[key] as Node).queue_free()
			_nodes.erase(key)


func _make_node(w: Dictionary) -> Node3D:
	var n := Node3D.new()
	n.position = Vector3(float(w["x"]) + 0.5, float(w["y"]), float(w["z"]) + 0.5)
	add_child(n)
	var c := Node3D.new()
	n.add_child(c)
	for flip in [false, true]:
		var mi := MeshInstance3D.new()
		mi.mesh = _crystal_mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.material_override = _mat_on if active.has(w["key"]) else _mat_off
		mi.position.y = -0.25 if flip else 0.25
		if flip:
			mi.rotation.x = PI
		c.add_child(mi)
	return n


## Wakes a waystone: you can travel to it from now on.
func wake(w: Dictionary) -> void:
	var key: String = w["key"]
	active[key] = {"name": w["name"], "x": int(w["x"]), "y": int(w["y"]), "z": int(w["z"])}
	if _nodes.has(key):
		for mi in (_nodes[key] as Node3D).get_child(0).get_children():
			(mi as MeshInstance3D).material_override = _mat_on
	game.audio.play("node", -4.0)
	if game.fx != null:
		game.fx.sparks(Vector3(float(w["x"]) + 0.5, float(w["y"]) + 1.5, float(w["z"]) + 0.5), true)
	game.hud.show_banner("Waystone woken", str(w["name"]))
	if active.size() == 1:
		game.toast("Open the map (%s) to travel to any waystone you have woken" % game.hud.prompt_key("map"))
	game.complete("waystone")


## True if the block at bp is a waystone's pillar.
func is_pillar(bp: Vector3i) -> bool:
	for w in near(Vector3(bp), 4.0):
		if int(w["x"]) == bp.x and int(w["y"]) == bp.y and int(w["z"]) == bp.z:
			return true
	return false


## Waystones for the map's list, nearest first: [{"key", "name", "dist", "pos"}].
func list_for_map(p: Vector3) -> Array:
	var out: Array = []
	for key in active:
		var w: Dictionary = active[key]
		var d := Vector2(float(w["x"]) + 0.5 - p.x, float(w["z"]) + 1.5 - p.z).length()
		out.append({"key": key, "name": w["name"], "dist": d, "pos": Vector2(float(w["x"]) + 0.5, float(w["z"]) + 0.5)})
	out.sort_custom(func(a, b) -> bool: return a["dist"] < b["dist"])
	return out


## Map markers: woken waystones, and sleeping ones close by on explored land.
func map_markers(p: Vector3) -> Array:
	var out: Array = []
	for key in active:
		var w: Dictionary = active[key]
		out.append({"pos": Vector2(float(w["x"]) + 0.5, float(w["z"]) + 0.5), "color": Color("8ff4ff"), "label": w["name"], "warp": true, "key": key})
	for w in near(p, 160.0):
		if active.has(w["key"]) or not game.map.explored(float(w["x"]), float(w["z"])):
			continue
		out.append({"pos": Vector2(float(w["x"]) + 0.5, float(w["z"]) + 0.5), "color": Color("b9a8e8"), "label": "Waystone?", "warp": true, "active": false})
	return out


## The woken waystone nearest a map point, within r blocks, or "".
func at_map_point(at: Vector2, r: float) -> String:
	var best := ""
	var bd := r
	for key in active:
		var w: Dictionary = active[key]
		var d := Vector2(float(w["x"]) + 0.5, float(w["z"]) + 0.5).distance_to(at)
		if d < bd:
			bd = d
			best = key
	return best


func to_save() -> Dictionary:
	return active.duplicate(true)


func from_save(d) -> void:
	active.clear()
	if d is Dictionary:
		for key in d:
			var w = d[key]
			if w is Dictionary and w.has("x"):
				active[key] = w
	for key in _nodes.keys():
		(_nodes[key] as Node).queue_free()
	_nodes.clear()
