extends SceneTree
## Checks that walls are only climbed when you press the Climb button (R on
## a keyboard, Y on a controller, Climb on a phone): walking or gliding into
## a wall never grabs it, the button grabs it on the ground, mid-jump and
## while gliding, and lets go again. Ladders are still walked up.
##
##   godot --path . -s res://tests/climb.gd

const SAVE := "user://test_climb.save"

var game
var p
var fails := 0
var cx := 0
var cz := 0
var fy := 44


func check(ok: bool, what: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + what)
	if not ok:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await process_frame


func hold(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func tap_key(k: Key) -> void:
	hold(k, true)
	await frames(2)
	hold(k, false)
	await frames(2)


func joy(b: JoyButton, down: bool) -> void:
	var e := InputEventJoypadButton.new()
	e.device = 0
	e.button_index = b
	e.pressed = down
	e.pressure = 1.0 if down else 0.0
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func toasts() -> String:
	var out := ""
	for pc in game.hud.toasts.get_children():
		for c in pc.get_children():
			if c is Label:
				out += c.text + " | "
	return out


## A stone floor with open air above, and a wall of `b` blocks `h` tall
## two blocks east of the start (the hero faces east, +x).
func arena(b: int, h: int) -> void:
	var w = game.world
	for x in range(cx - 4, cx + 6):
		for z in range(cz - 4, cz + 5):
			w.set_block(x, fy - 1, z, w.STONE)
			for y in range(fy, fy + 10):
				w.set_block(x, y, z, w.AIR)
	for z in range(cz - 4, cz + 5):
		for y in range(fy, fy + h):
			w.set_block(cx + 2, y, z, b)


func tp() -> void:
	p.pos = Vector3(cx + 0.5, fy, cz + 0.5)
	p.vel = Vector3.ZERO
	p.mode = "walk"
	p.glider.visible = false
	p.yaw = -PI / 2.0
	p.cam_yaw = -PI / 2.0
	p.cam_pitch = -0.1
	p.stamina = p.max_stamina
	p.exhausted = false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if FileAccess.file_exists(SAVE):
		DirAccess.remove_absolute(SAVE)
	var scene = load("res://main.tscn").instantiate()
	scene.save_path = ""
	root.add_child(scene)
	game = scene
	await frames(3)
	game._resume()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	p = game.player
	var w = game.world
	cx = w.CAMP_X + 6
	cz = w.CAMP_Z + 6
	await frames(30)

	check(game.hud.prompt_key("climb") == "R", "the keyboard's climb key is R")

	# Walking into a wall no longer climbs it.
	arena(w.STONE, 5)
	tp()
	hold(KEY_W, true)
	await frames(90)
	check(p.mode == "walk", "walking into a tall wall does not climb it (mode %s)" % p.mode)
	check(p.pos.y < fy + 0.3, "the hero stays on the ground (y=%.2f)" % (p.pos.y - fy))
	check(p.pos.x > cx + 1.4, "the hero walked up to the wall (x=%.2f)" % (p.pos.x - cx))
	check(p._climb_hinted, "a hint says to press R to climb")

	# R grabs the wall, W climbs, and the hero pulls up over the top.
	await tap_key(KEY_R)
	check(p.mode == "climb", "R grabs the wall (mode %s)" % p.mode)
	var top := -99.0
	for i in 200:
		await frames(1)
		top = maxf(top, p.pos.y)
		if p.mode == "walk":
			break
	check(top > fy + 4.9, "holding W climbs up and over the top (y=%.2f)" % (top - fy))
	check(p.mode == "walk", "and back to walking on top (mode %s)" % p.mode)
	hold(KEY_W, false)
	await frames(5)

	# R again lets go.
	tp()
	p.pos.x = cx + 1.45
	await frames(3)
	await tap_key(KEY_R)
	check(p.mode == "climb", "R grabs the wall again")
	hold(KEY_W, true)
	await frames(30)
	hold(KEY_W, false)
	var y_on: float = p.pos.y
	check(y_on > fy + 0.5, "climbed partway up (y=%.2f)" % (y_on - fy))
	await tap_key(KEY_R)
	check(p.mode == "walk", "R on the wall lets go (mode %s)" % p.mode)
	await frames(60)
	check(p.pos.y < y_on - 0.3, "and the hero drops (y=%.2f)" % (p.pos.y - fy))

	# Mid-jump.
	tp()
	p.pos.x = cx + 1.45
	await frames(3)
	await tap_key(KEY_SPACE)
	await frames(8)
	check(not p.grounded, "the hero is in the air")
	await tap_key(KEY_R)
	check(p.mode == "climb", "R mid-jump grabs the wall (mode %s)" % p.mode)

	# No wall in front: R stays walking and says so.
	tp()
	p.yaw = PI / 2.0
	await frames(3)
	await tap_key(KEY_R)
	check(p.mode == "walk", "R with no wall in front stays walking")
	check("Face a wall" in toasts(), "and says to face a wall")

	# Gliding into a wall bumps it, R grabs it.
	game.add_item("glider", 1)
	tp()
	p.pos = Vector3(cx - 3.5, fy + 3.0, cz + 0.5)
	p.grounded = false
	p.start_glide()
	check(p.mode == "glide", "gliding")
	hold(KEY_W, true)
	await frames(40)
	check(p.mode != "climb", "gliding into a wall does not grab it (mode %s)" % p.mode)
	hold(KEY_W, false)
	tp()
	p.pos = Vector3(cx + 1.45, fy + 2.0, cz + 0.5)
	p.grounded = false
	p.start_glide()
	await frames(2)
	await tap_key(KEY_R)
	check(p.mode == "climb" and not p.glider.visible, "R while gliding at a wall grabs it and closes the glider (mode %s)" % p.mode)

	# Loomstone stays too smooth.
	arena(w.LOOMSTONE, 5)
	tp()
	p.pos.x = cx + 1.45
	await frames(3)
	await tap_key(KEY_R)
	check(p.mode == "walk", "R at Loomstone does not grab it")
	check("too smooth" in toasts(), "and says it's too smooth")

	# Ladders are still walked up, with no button.
	arena(w.STONE, 1)
	for y in range(fy, fy + 5):
		w.set_block(cx + 2, y, cz, w.LADDER)
	tp()
	hold(KEY_W, true)
	var high := -99.0
	for i in 150:
		await frames(1)
		high = maxf(high, p.pos.y)
	hold(KEY_W, false)
	check(high > fy + 2.0, "walking into a ladder still climbs it (y=%.2f)" % (high - fy))

	# Controller Y grabs and lets go.
	arena(w.STONE, 5)
	tp()
	p.pos.x = cx + 1.45
	await frames(3)
	joy(JOY_BUTTON_Y, true)
	await frames(2)
	joy(JOY_BUTTON_Y, false)
	await frames(2)
	check(game.pad.enabled, "the controller is in use")
	check(p.mode == "climb", "controller Y grabs the wall (mode %s)" % p.mode)
	check(game.hud.prompt_key("climb") == game.pad.label(JOY_BUTTON_Y), "the climb prompt names the Y button")
	joy(JOY_BUTTON_Y, true)
	await frames(2)
	joy(JOY_BUTTON_Y, false)
	await frames(2)
	check(p.mode == "walk", "Y again lets go")

	# The phone's Climb button.
	tp()
	p.pos.x = cx + 1.45
	await frames(3)
	game.touch._button_down("climb")
	check(p.mode == "climb", "the phone's Climb button grabs the wall")
	game.touch._button_down("climb")
	check(p.mode == "walk", "and lets go")

	print("\n%d failures" % fails)
	quit(1 if fails > 0 else 0)
