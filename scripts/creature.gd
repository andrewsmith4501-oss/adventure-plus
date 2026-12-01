extends Node3D
## Animals and monsters of the wild lands. One script for every kind: a
## table of numbers (KINDS) says how big, fast and fierce each one is and
## what it drops, and _build_* gives it a blocky body.
##
## Tempers:
##   timid:   wanders and grazes, runs from you when you get close or hit it
##   fierce:  wanders, but fights back when hit (boars)
##   hostile: hunts you on sight (monsters)
## Creatures from a den or camp stay near home ("home" and "leash").
## Fraylings only walk at night and come apart at dawn.

const World = preload("res://scripts/world.gd")
const Art = preload("res://scripts/art.gd")

const KINDS := {
	# Animals.
	"sheep": {"name": "Sheep", "hp": 4, "speed": 1.4, "run": 4.0, "temper": "timid", "hw": 0.38, "h": 0.95, "shy": 4.0,
		"drops": [["meat", 1, 1], ["wool", 1, 2]]},
	"cow": {"name": "Cow", "hp": 6, "speed": 1.2, "run": 3.6, "temper": "timid", "hw": 0.45, "h": 1.25, "shy": 3.0,
		"drops": [["meat", 1, 2], ["hide", 1, 1]]},
	"deer": {"name": "Deer", "hp": 5, "speed": 1.8, "run": 6.4, "temper": "timid", "hw": 0.32, "h": 1.4, "shy": 9.0,
		"drops": [["meat", 1, 1], ["hide", 1, 1]]},
	"boar": {"name": "Boar", "hp": 7, "speed": 1.6, "run": 4.8, "temper": "fierce", "hw": 0.4, "h": 0.85, "shy": 0.0, "dmg": 1,
		"drops": [["meat", 1, 2], ["hide", 1, 1]]},
	"rabbit": {"name": "Rabbit", "hp": 2, "speed": 1.6, "run": 6.0, "temper": "timid", "hw": 0.22, "h": 0.45, "shy": 6.0, "hops": true,
		"drops": [["meat", 1, 1]]},
	"goat": {"name": "Goat", "hp": 5, "speed": 1.5, "run": 4.6, "temper": "timid", "hw": 0.32, "h": 1.05, "shy": 5.0, "leap": 8.5,
		"drops": [["meat", 1, 1], ["hide", 1, 1]]},
	"chicken": {"name": "Chicken", "hp": 2, "speed": 1.1, "run": 3.4, "temper": "timid", "hw": 0.2, "h": 0.55, "shy": 2.5,
		"drops": [["meat", 1, 1], ["feather", 1, 2]]},
	# Monsters.
	"skitter": {"name": "Dune Skitter", "hp": 5, "speed": 1.8, "run": 5.2, "temper": "hostile", "hw": 0.42, "h": 0.55, "sight": 14.0, "dmg": 1,
		"drops": [["sand", 1, 2], ["skyglass", 0, 1]]},
	"wolf": {"name": "Rime Wolf", "hp": 7, "speed": 2.0, "run": 5.8, "temper": "hostile", "hw": 0.35, "h": 0.85, "sight": 17.0, "dmg": 1,
		"drops": [["hide", 1, 1], ["meat", 0, 1]]},
	"husk": {"name": "Rustback Husk", "hp": 14, "speed": 1.0, "run": 2.5, "temper": "hostile", "hw": 0.5, "h": 1.7, "sight": 12.0, "dmg": 2,
		"drops": [["iron_ore", 1, 2], ["coal", 0, 2]]},
	"brute": {"name": "Bramble Brute", "hp": 12, "speed": 1.2, "run": 3.1, "temper": "hostile", "hw": 0.5, "h": 1.45, "sight": 13.0, "dmg": 2,
		"drops": [["log", 1, 3], ["stick", 1, 2]]},
	"frayling": {"name": "Frayling", "hp": 4, "speed": 1.4, "run": 4.3, "temper": "hostile", "hw": 0.3, "h": 1.1, "sight": 18.0, "dmg": 1, "flies": true, "night": true,
		"drops": [["thread", 1, 1]]},
	"cutter": {"name": "Knotless Cutter", "hp": 9, "speed": 1.6, "run": 4.4, "temper": "hostile", "hw": 0.3, "h": 1.75, "sight": 15.0, "dmg": 1,
		"drops": [["thread", 0, 1], ["marks", 1, 3], ["coal", 0, 1]]},
	"shearbearer": {"name": "Shearbearer", "hp": 18, "speed": 1.6, "run": 4.6, "temper": "hostile", "hw": 0.32, "h": 1.85, "sight": 16.0, "dmg": 2,
		"drops": [["thread", 1, 2], ["marks", 4, 7], ["iron", 1, 2]]},
}
const MONSTERS := ["skitter", "wolf", "husk", "brute", "frayling", "cutter", "shearbearer"]

var kind := "sheep"
var display_name := "Sheep"
var pos := Vector3.ZERO
var vel := Vector3.ZERO
var hw := 0.38
var h := 0.95
var grounded := false
var hp := 4
var max_hp := 4
var alive := true
## Set when it should be taken out of the world (defeated, or left far behind).
var gone := false
## Thornlings use these too; a shield's perfect block stuns through them.
var guardian := false
var hurt_t := 0.0
var hop_t := 0.0
var attack_cd := 0.0
var face_yaw := 0.0
## The site it belongs to ("" for wanderers), its home and how far it roams.
var site_key := ""
var home := Vector3.ZERO
var leash := 0.0
## For animals kept in a village: they never run off far.
var tame := false
## White coats in the snow (rabbits).
var snowy := false
var spec: Dictionary = {}
var hostile := false

var _state := "idle"
var _state_t := 0.0
var _want := Vector3.ZERO
var _angry := 0.0
var _rng := RandomNumberGenerator.new()
var _body: Node3D
var _head: Node3D
var _legs: Array = []
var _tail: Node3D
var _step := 0.0
var _t := 0.0
var _variant := Color.WHITE


func setup(k: String, at: Vector3, seed_v: int) -> void:
	kind = k
	spec = KINDS[k]
	display_name = spec["name"]
	hp = spec["hp"]
	max_hp = hp
	hw = spec["hw"]
	h = spec["h"]
	hostile = spec["temper"] == "hostile"
	pos = at
	home = at
	_rng.seed = seed_v
	face_yaw = _rng.randf() * TAU
	_state_t = _rng.randf() * 2.0


func _ready() -> void:
	_body = Node3D.new()
	add_child(_body)
	match kind:
		"sheep":
			_build_quad(Color("f1ede2"), Color("3b3330"), Vector3(0.7, 0.55, 0.95), 0.36, 0.12)
			_box(Vector3(0.78, 0.2, 0.7), Color("f7f4ec"), Vector3(0, 0.84, -0.05), _body)
			_box(Vector3(0.36, 0.14, 0.3), Color("f7f4ec"), Vector3(0, 0.2, 0.0), _head)
			for ex in [-0.2, 0.2]:
				_box(Vector3(0.14, 0.06, 0.08), Color("3b3330"), Vector3(ex, 0.08, -0.02), _head)
		"cow":
			_build_quad(Color("f2ece4"), Color("f2ece4"), Vector3(0.75, 0.65, 1.2), 0.5, 0.16)
			for pt in [Vector3(0.2, 0.85, 0.2), Vector3(-0.25, 0.75, -0.3), Vector3(0.1, 0.95, -0.35)]:
				_box(Vector3(0.36, 0.3, 0.36), Color("4a3428"), pt, _body)
			_box(Vector3(0.24, 0.14, 0.06), Color("e8a8a0"), Vector3(0, -0.05, 0.22), _head)
			for ex in [-0.2, 0.2]:
				_box(Vector3(0.06, 0.16, 0.06), Color("efe6c8"), Vector3(ex, 0.26, -0.02), _head)
			_box(Vector3(0.14, 0.14, 0.1), Color("e0c8a0"), Vector3(0.12, 0.28, 0.25), _body).visible = false
		"deer":
			_variant = Color("b98352")
			_build_quad(_variant, _variant.darkened(0.1), Vector3(0.48, 0.45, 0.9), 0.75, 0.09)
			_head.position = Vector3(0, 1.2, 0.48)
			_box(Vector3(0.16, 0.42, 0.18), _variant, Vector3(0, 1.02, 0.4), _body)
			_box(Vector3(0.12, 0.12, 0.08), Color("f4efe0"), Vector3(0, 1.0, -0.47), _body)
			for ex in [-1, 1]:
				_box(Vector3(0.04, 0.28, 0.04), Color("6b4a2b"), Vector3(ex * 0.09, 0.3, -0.02), _head)
				_box(Vector3(0.14, 0.04, 0.04), Color("6b4a2b"), Vector3(ex * 0.15, 0.4, -0.02), _head)
				_box(Vector3(0.04, 0.12, 0.04), Color("6b4a2b"), Vector3(ex * 0.2, 0.48, -0.02), _head)
		"boar":
			_build_quad(Color("5c4232"), Color("4a3428"), Vector3(0.6, 0.5, 0.95), 0.32, 0.13)
			_box(Vector3(0.12, 0.16, 0.7), Color("2e2018"), Vector3(0, 0.84, 0), _body)
			_box(Vector3(0.2, 0.14, 0.12), Color("c88e80"), Vector3(0, 0.02, 0.24), _head)
			for ex in [-0.13, 0.13]:
				_box(Vector3(0.04, 0.12, 0.04), Color("f4efe0"), Vector3(ex, 0.1, 0.22), _head)
		"rabbit":
			_variant = Color("eef2f6") if snowy else Color("a08468")
			_build_quad(_variant, _variant.darkened(0.05), Vector3(0.28, 0.26, 0.42), 0.12, 0.08)
			_head.position = Vector3(0, 0.4, 0.2)
			for ex in [-0.05, 0.05]:
				_box(Vector3(0.05, 0.22, 0.04), _variant, Vector3(ex, 0.22, -0.04), _head)
			_box(Vector3(0.1, 0.1, 0.08), Color("f8f4ec"), Vector3(0, 0.25, -0.23), _body)
		"goat":
			_variant = Color("e6e0d2")
			_build_quad(_variant, _variant.darkened(0.08), Vector3(0.5, 0.5, 0.8), 0.48, 0.1)
			_box(Vector3(0.1, 0.16, 0.08), Color("d8d0c0"), Vector3(0, -0.12, 0.12), _head)
			for ex in [-1, 1]:
				_box(Vector3(0.06, 0.2, 0.06), Color("6a6258"), Vector3(ex * 0.08, 0.3, -0.06), _head).rotation.x = -0.5
		"chicken":
			_build_quad(Color("f6f2ea"), Color("e8b040"), Vector3(0.28, 0.28, 0.36), 0.18, 0.05, 2)
			_head.position = Vector3(0, 0.58, 0.16)
			_box(Vector3(0.05, 0.08, 0.1), Color("d83a2a"), Vector3(0, 0.15, 0.0), _head)
			_box(Vector3(0.08, 0.05, 0.08), Color("e8b040"), Vector3(0, 0.05, 0.13), _head)
			_box(Vector3(0.12, 0.16, 0.1), Color("ece6da"), Vector3(0, 0.42, -0.22), _body)
		"skitter":
			_build_skitter()
		"wolf":
			_variant = Color("c9d3dd")
			_build_quad(_variant, _variant.darkened(0.12), Vector3(0.44, 0.44, 0.95), 0.4, 0.1)
			_box(Vector3(0.18, 0.14, 0.18), _variant.lightened(0.1), Vector3(0, -0.03, 0.24), _head)
			for ex in [-0.11, 0.11]:
				_box(Vector3(0.08, 0.14, 0.06), _variant.darkened(0.2), Vector3(ex, 0.24, -0.05), _head)
			_tail = Node3D.new()
			_tail.position = Vector3(0, 0.72, -0.5)
			_body.add_child(_tail)
			_box(Vector3(0.12, 0.12, 0.42), _variant.lightened(0.15), Vector3(0, -0.05, -0.18), _tail)
			_eyes_glow(Color("8ff0ff"), 0.08)
		"husk":
			_build_husk()
		"brute":
			_build_brute()
		"frayling":
			_build_frayling()
			_body.rotation.y = 0.0
		"cutter", "shearbearer":
			_build_cutter(kind == "shearbearer")


# ---------------------------------------------------------------- bodies

func _box(size: Vector3, color: Color, at: Vector3, parent: Node3D, glow := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = Art.char_mat(color, glow)
	mi.mesh = bm
	mi.position = at
	parent.add_child(mi)
	return mi


## A four-legged animal: a body, a head on the front and four legs.
func _build_quad(fur: Color, leg: Color, size: Vector3, leg_h: float, leg_w: float, legs := 4) -> void:
	var body_y := leg_h + size.y * 0.5
	_box(size, fur, Vector3(0, body_y, 0), _body)
	_head = Node3D.new()
	_head.position = Vector3(0, body_y + size.y * 0.3, size.z * 0.5 + 0.1)
	_body.add_child(_head)
	var hs := clampf(size.y * 0.7, 0.16, 0.42)
	_box(Vector3(hs, hs, hs * 1.1), fur.darkened(0.08) if kind != "sheep" else Color("3b3330"), Vector3(0, 0.05, 0.05), _head)
	for ex in [-hs * 0.28, hs * 0.28]:
		_box(Vector3(0.05, 0.05, 0.02), Color("1e1a18"), Vector3(ex, 0.1, hs * 0.55 + 0.06), _head)
	var spots := [Vector2(-1, 1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1)] if legs == 4 else [Vector2(-0.6, 0), Vector2(0.6, 0)]
	for sp in spots:
		var hip := Node3D.new()
		hip.position = Vector3(sp.x * (size.x * 0.5 - leg_w * 0.6), leg_h, sp.y * (size.z * 0.5 - leg_w))
		_body.add_child(hip)
		_box(Vector3(leg_w, leg_h, leg_w), leg, Vector3(0, -leg_h * 0.5, 0), hip)
		_legs.append(hip)


func _eyes_glow(c: Color, spread: float, y := 0.1, z := 0.0) -> void:
	var hz := z if z != 0.0 else 0.2
	for ex in [-spread, spread]:
		_box(Vector3(0.07, 0.05, 0.03), c, Vector3(ex, y, hz), _head, 1.0)


func _build_skitter() -> void:
	var shell := Color("d6ae72")
	_box(Vector3(0.62, 0.26, 0.7), shell, Vector3(0, 0.34, 0), _body)
	_box(Vector3(0.5, 0.08, 0.6), shell.darkened(0.2), Vector3(0, 0.49, 0), _body)
	_head = Node3D.new()
	_head.position = Vector3(0, 0.34, 0.42)
	_body.add_child(_head)
	_box(Vector3(0.36, 0.2, 0.2), shell.darkened(0.1), Vector3(0, 0, 0.0), _head)
	_eyes_glow(Color("2a1208"), 0.08, 0.06, 0.11)
	for ex in [-1, 1]:
		var claw := _box(Vector3(0.1, 0.08, 0.32), shell.darkened(0.25), Vector3(ex * 0.24, -0.05, 0.2), _head)
		claw.rotation.y = ex * 0.4
	for i in 3:
		for ex in [-1, 1]:
			var hip := Node3D.new()
			hip.position = Vector3(ex * 0.3, 0.34, 0.22 - i * 0.22)
			_body.add_child(hip)
			var leg := _box(Vector3(0.34, 0.06, 0.06), shell.darkened(0.3), Vector3(ex * 0.15, -0.12, 0), hip)
			leg.rotation.z = ex * -0.7
			_legs.append(hip)
	_tail = Node3D.new()
	_tail.position = Vector3(0, 0.42, -0.35)
	_body.add_child(_tail)
	for i in 4:
		var seg := _box(Vector3(0.14 - i * 0.015, 0.14, 0.16), shell.darkened(0.05 * i), Vector3(0, 0.1 + i * 0.14, -0.08 - i * 0.04 + (0.12 if i == 3 else 0.0)), _tail)
		seg.rotation.x = -0.4 * i
	_box(Vector3(0.06, 0.16, 0.06), Color("3a2418"), Vector3(0, 0.62, 0.12), _tail)


func _build_husk() -> void:
	var rust := Color("a85c38")
	var iron := Color("7d828a")
	for sx in [-0.2, 0.2]:
		var hip := Node3D.new()
		hip.position = Vector3(sx, 0.62, 0)
		_body.add_child(hip)
		_box(Vector3(0.28, 0.62, 0.3), rust.darkened(0.15), Vector3(0, -0.31, 0), hip)
		_legs.append(hip)
	_box(Vector3(0.95, 0.75, 0.6), rust, Vector3(0, 1.0, 0), _body)
	_box(Vector3(0.7, 0.36, 0.06), iron, Vector3(0, 1.05, 0.31), _body)
	_box(Vector3(0.3, 0.3, 0.62), iron.darkened(0.2), Vector3(-0.32, 1.38, 0), _body)
	for sx in [-0.62, 0.62]:
		var arm := _box(Vector3(0.28, 0.9, 0.3), rust.darkened(0.1), Vector3(sx, 0.82, 0.05), _body)
		arm.rotation.z = 0.1 if sx < 0 else -0.1
		_box(Vector3(0.34, 0.26, 0.34), iron, Vector3(sx, 0.36, 0.08), _body)
	_head = Node3D.new()
	_head.position = Vector3(0, 1.48, 0.05)
	_body.add_child(_head)
	_box(Vector3(0.44, 0.34, 0.4), rust.darkened(0.25), Vector3(0, 0.1, 0), _head)
	_eyes_glow(Color("ffa040"), 0.1, 0.12, 0.21)


func _build_brute() -> void:
	var bark := Color("4e5e38")
	for sx in [-0.22, 0.22]:
		var hip := Node3D.new()
		hip.position = Vector3(sx, 0.48, 0)
		_body.add_child(hip)
		_box(Vector3(0.28, 0.48, 0.3), Color("3a3020"), Vector3(0, -0.24, 0), hip)
		_legs.append(hip)
	_box(Vector3(0.9, 0.85, 0.8), bark, Vector3(0, 0.9, 0), _body)
	_box(Vector3(0.6, 0.1, 0.5), Color("7bc04a"), Vector3(0, 1.36, 0), _body)
	for sx in [-0.58, 0.58]:
		_box(Vector3(0.26, 0.8, 0.28), bark.darkened(0.15), Vector3(sx, 0.75, 0.08), _body)
	for s in [[0.3, 1.3, 0.2], [-0.3, 1.25, -0.2], [0.42, 1.0, -0.3], [-0.45, 0.95, 0.25], [0.0, 1.4, -0.3]]:
		var spike := _box(Vector3(0.08, 0.3, 0.08), Color("9a7444"), Vector3(s[0], s[1], s[2]), _body)
		spike.rotation.z = -s[0] * 1.2
	_head = Node3D.new()
	_head.position = Vector3(0, 1.0, 0.4)
	_body.add_child(_head)
	_box(Vector3(0.5, 0.1, 0.04), Color("2a1a14"), Vector3(0, -0.12, 0.02), _head)
	_eyes_glow(Color("ffa630"), 0.18, 0.12, 0.03)


func _build_frayling() -> void:
	var c := Color("b48ad8")
	for i in 7:
		var a := TAU * i / 7.0
		var strand := _box(Vector3(0.05, 0.7 + 0.25 * sin(i * 1.7), 0.05), c.lerp(Color("e8d8ff"), 0.3 * (i % 2)), Vector3(sin(a) * 0.18, 0.55, cos(a) * 0.18), _body, 0.5)
		strand.rotation.z = sin(a) * 0.25
		strand.rotation.x = cos(a) * 0.25
		_legs.append(strand)
	_box(Vector3(0.34, 0.3, 0.3), c.darkened(0.3), Vector3(0, 0.95, 0), _body, 0.2)
	_head = Node3D.new()
	_head.position = Vector3(0, 0.95, 0.0)
	_body.add_child(_head)
	_eyes_glow(Color("f4e8ff"), 0.07, 0.03, 0.16)


func _build_cutter(elite: bool) -> void:
	var cloak := Color("2b2833") if not elite else Color("3a1e26")
	var lining := Color("6b2f3a")
	for sx in [-0.11, 0.11]:
		var hip := Node3D.new()
		hip.position = Vector3(sx, 0.72, 0)
		_body.add_child(hip)
		_box(Vector3(0.16, 0.66, 0.18), Color("1e1c24"), Vector3(0, -0.33, 0), hip)
		_legs.append(hip)
	_box(Vector3(0.52, 0.86, 0.34), cloak, Vector3(0, 0.86, -0.02), _body)
	_box(Vector3(0.2, 0.8, 0.04), lining, Vector3(0, 0.84, 0.16), _body)
	for sx in [-0.31, 0.31]:
		_box(Vector3(0.14, 0.56, 0.16), cloak, Vector3(sx, 1.04, 0), _body)
	# Shears held out in the right hand.
	_box(Vector3(0.04, 0.04, 0.42), Color("b8bcc6"), Vector3(0.31, 0.78, 0.24), _body)
	_box(Vector3(0.04, 0.04, 0.42), Color("b8bcc6"), Vector3(0.36, 0.78, 0.24), _body).rotation.y = 0.15
	_head = Node3D.new()
	_head.position = Vector3(0, 1.42, 0)
	_body.add_child(_head)
	_box(Vector3(0.32, 0.32, 0.3), Color("e6e0d4") if not elite else Color("d8c8b0"), Vector3(0, 0.16, 0), _head)
	_box(Vector3(0.3, 0.025, 0.02), lining, Vector3(-0.02, 0.1, 0.16), _head)
	_eyes_glow(Color("ff5a4a") if elite else Color("2a2a3a"), 0.07, 0.2, 0.16)
	_box(Vector3(0.4, 0.12, 0.38), cloak, Vector3(0, 0.36, -0.02), _head)
	_box(Vector3(0.4, 0.38, 0.08), cloak, Vector3(0, 0.17, -0.19), _head)
	if elite:
		_box(Vector3(0.7, 0.06, 0.06), lining, Vector3(0, 1.3, -0.2), _body)


# ---------------------------------------------------------------- behaviour

func place_on_ground(world) -> void:
	pos.y = world.surface_y(pos.x, pos.z)
	if spec.get("flies", false):
		pos.y += 0.8
	position = pos


func is_monster() -> bool:
	return hostile


## Applies a hit. Returns true if this hit defeated it.
func hit(damage: int, from: Vector3) -> bool:
	hp -= damage
	hurt_t = 0.3
	var d := pos - from
	d.y = 0.0
	d = d.normalized() if d.length() > 0.01 else Vector3.FORWARD
	var push := 6.0 if hw < 0.45 else 3.5
	vel = Vector3(d.x * push, 4.0 if not spec.get("flies", false) else 1.5, d.z * push)
	if damage > 0:
		match spec["temper"]:
			"timid":
				_state = "flee"
				_state_t = 3.0 + _rng.randf() * 2.0
			"fierce":
				_angry = 12.0
	if hp <= 0:
		alive = false
		visible = false
		gone = true
		return true
	return false


## What it drops when defeated: {item id: count}.
func loot() -> Dictionary:
	var out := {}
	for d in spec["drops"]:
		var n := _rng.randi_range(int(d[1]), int(d[2]))
		if n > 0:
			out[d[0]] = n
	return out


func update(dt: float, world, player, game, night: bool) -> void:
	if not alive:
		return
	_t += dt
	_state_t -= dt
	hurt_t -= dt
	attack_cd -= dt
	_angry -= dt
	var flies: bool = spec.get("flies", false)
	if spec.get("night", false) and not night:
		# Fraylings come apart in the morning light.
		alive = false
		visible = false
		gone = true
		game.fx.defeat(pos)
		return

	var ppos: Vector3 = player.pos
	var to_p := ppos - pos
	var dist := Vector2(to_p.x, to_p.z).length()
	var pdead: bool = player.dead
	var speed: float = spec["speed"]
	var move := Vector3.ZERO

	var chasing := false
	if (hostile or _angry > 0.0) and not pdead and absf(to_p.y) < 6.0:
		var sight: float = spec.get("sight", 12.0)
		if dist < sight or (_state == "chase" and dist < sight * 1.6):
			chasing = true
		if leash > 0.0 and Vector2(ppos.x - home.x, ppos.z - home.z).length() > leash * 1.8:
			chasing = false
	if chasing:
		_state = "chase"
		move = Vector3(to_p.x, 0, to_p.z).normalized()
		speed = spec["run"]
		if dist < 0.6 + hw:
			move = Vector3.ZERO
	else:
		if _state == "chase":
			_state = "idle"
			_state_t = 1.0
		var shy: float = spec.get("shy", 0.0)
		if not hostile and _state != "flee" and shy > 0.0 and dist < shy and not pdead:
			if _rng.randf() < dt * 2.0:
				_state = "flee"
				_state_t = 2.0 + _rng.randf() * 2.0
		match _state:
			"flee":
				move = -Vector3(to_p.x, 0, to_p.z).normalized()
				speed = spec["run"]
				if _state_t <= 0.0:
					_state = "idle"
					_state_t = 1.0 + _rng.randf() * 2.0
			"walk":
				move = _want
				if _state_t <= 0.0:
					_state = "idle"
					_state_t = 1.5 + _rng.randf() * 4.0
			_:
				if _state_t <= 0.0:
					_state = "walk"
					_state_t = 1.5 + _rng.randf() * 3.0
					var a := _rng.randf() * TAU
					_want = Vector3(sin(a), 0, cos(a))
					# Stay near home (a den, a camp or a village pen).
					var roam := leash if leash > 0.0 else 0.0
					if roam > 0.0 and Vector2(pos.x - home.x, pos.z - home.z).length() > roam * 0.6:
						_want = Vector3(home.x - pos.x, 0, home.z - pos.z).normalized()
		if leash > 0.0 and _state == "flee" and Vector2(pos.x - home.x, pos.z - home.z).length() > leash:
			move = Vector3(home.x - pos.x, 0, home.z - pos.z).normalized()

	if hurt_t > 0.0:
		move = Vector3.ZERO
	var hops: bool = spec.get("hops", false)
	if move != Vector3.ZERO:
		face_yaw = atan2(move.x, move.z)
	var want_v := move * speed
	if flies:
		var ground: float = world.surface_y(pos.x, pos.z)
		var want_y: float = ground + 0.9 + sin(_t * 2.0) * 0.25
		if chasing:
			want_y = maxf(want_y, ppos.y + 0.3)
		vel.x = lerpf(vel.x, want_v.x, minf(1.0, 4.0 * dt))
		vel.z = lerpf(vel.z, want_v.z, minf(1.0, 4.0 * dt))
		vel.y = lerpf(vel.y, clampf((want_y - pos.y) * 3.0, -3.0, 3.0), minf(1.0, 4.0 * dt))
		var before := pos
		world.move_entity(self, dt)
		if (pos - before).length() < 0.001 and move != Vector3.ZERO:
			vel.y = 3.0
	else:
		if grounded:
			if hurt_t <= 0.0:
				if hops and move != Vector3.ZERO:
					if hop_t <= 0.0:
						vel = Vector3(want_v.x, 4.2, want_v.z)
						hop_t = 0.35
				else:
					vel.x = want_v.x
					vel.z = want_v.z
			else:
				vel.x *= pow(0.02, dt)
				vel.z *= pow(0.02, dt)
		hop_t -= dt
		var in_water := pos.y + h * 0.4 < World.WATER_SURF
		if in_water:
			vel.y = minf(vel.y + 14.0 * dt, 2.2)
		else:
			vel.y = maxf(-40.0, vel.y - 24.0 * dt)
		var before := pos
		var was_ground := grounded
		world.move_entity(self, dt)
		# Walked into a step: jump it (goats leap two).
		var moved := Vector2(pos.x - before.x, pos.z - before.z).length()
		if was_ground and move != Vector3.ZERO and moved < want_v.length() * dt * 0.4 and hurt_t <= 0.0:
			vel.y = float(spec.get("leap", 7.0))
			if in_water:
				vel.y = 4.0

	# Attacks: a bite, a sting, a slam, a cut.
	var dmg: int = spec.get("dmg", 0)
	if dmg > 0 and (hostile or _angry > 0.0) and attack_cd <= 0.0 and not pdead:
		var dy := ppos.y - pos.y
		if dist < 0.75 + hw and dy > -1.8 and dy < h:
			game.hurt_player(dmg, pos, self)
			attack_cd = 1.1 if dmg < 2 else 1.5

	_animate(dt, Vector2(vel.x, vel.z).length())


func _animate(dt: float, sp: float) -> void:
	position = pos
	rotation.y = lerp_angle(rotation.y, face_yaw, minf(1.0, 8.0 * dt))
	if sp > 0.2:
		_step += dt * (6.0 + sp * 2.2)
	else:
		_step = lerpf(_step, roundf(_step / PI) * PI, minf(1.0, 6.0 * dt))
	var swing := sin(_step) * clampf(sp / 3.0, 0.0, 0.7)
	if kind == "frayling":
		for i in _legs.size():
			var s: Node3D = _legs[i]
			s.rotation.x = sin(_t * 3.0 + i) * 0.35
	else:
		for i in _legs.size():
			var leg: Node3D = _legs[i]
			var phase := PI * float((i + i / 2) % 2)
			leg.rotation.x = sin(_step + phase) * 0.7 * clampf(sp / 2.0, 0.0, 1.0) if kind != "skitter" else 0.0
			if kind == "skitter":
				leg.rotation.y = sin(_step * 1.5 + i) * 0.35 * clampf(sp, 0.0, 1.0)
	if _head != null:
		# Grazing animals dip their heads now and then.
		var graze := 0.0
		if not hostile and sp < 0.2 and _state == "idle" and kind in ["sheep", "cow", "deer", "goat"]:
			graze = 0.5 * clampf(sin(_t * 0.7 + float(get_instance_id() % 7)) * 2.0, 0.0, 1.0)
		_head.rotation.x = lerpf(_head.rotation.x, graze, minf(1.0, 4.0 * dt))
	if _tail != null:
		_tail.rotation.y = sin(_t * (9.0 if _state == "chase" else 3.0)) * 0.3 + swing * 0.2
	_body.position.y = absf(sin(_step)) * 0.04 * clampf(sp, 0.0, 1.0)
	# A hit makes it flinch: a squash and a shake.
	if hurt_t > 0.0:
		var k := clampf(hurt_t / 0.3, 0.0, 1.0)
		_body.scale = Vector3(1.0 + 0.15 * k, 1.0 - 0.2 * k, 1.0 + 0.15 * k)
		_body.rotation.z = sin(_t * 60.0) * 0.12 * k
	else:
		_body.scale = _body.scale.lerp(Vector3.ONE, minf(1.0, 10.0 * dt))
		_body.rotation.z = 0.0
