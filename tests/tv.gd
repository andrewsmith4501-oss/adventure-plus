extends SceneTree
## Checks the TV mode used in a smart TV's web browser (Samsung, LG...):
## which browsers count as a TV, controller prompts from the start that the
## remote's keys don't switch off, and light graphics.
##
##   godot --path . -s res://tests/tv.gd

const GamepadControls = preload("res://scripts/pad.gd")
const SAVE := "user://test_tv.save"

var game
var fails := 0


func check(ok: bool, what: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + what)
	if not ok:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await process_frame


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# Which browsers are TVs.
	var samsung := "Mozilla/5.0 (SMART-TV; LINUX; Tizen 8.0) AppleWebKit/537.36 (KHTML, like Gecko) 108.0.5359.1/8.0 TV Safari/537.36"
	var lg := "Mozilla/5.0 (Web0S; Linux/SmartTV) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/94.0.4606.128 Safari/537.36 WebAppManager"
	var pc := "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36 "
	var phone := "Mozilla/5.0 (Linux; Android 16; Pixel 10 Pro) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Mobile Safari/537.36 "
	check(GamepadControls.tv_agent(samsung), "a Samsung TV's browser is a TV")
	check(GamepadControls.tv_agent(lg), "an LG TV's browser is a TV")
	check(not GamepadControls.tv_agent(pc), "a computer's browser is not a TV")
	check(not GamepadControls.tv_agent(phone), "a phone's browser is not a TV")
	check(GamepadControls.tv_agent(pc + "?tv"), "?tv on the address turns TV mode on to try it")
	check(not GamepadControls.is_tv(), "outside a browser it is not a TV")

	# Pretend to be a TV.
	GamepadControls._tv = 1
	for f in [SAVE, "user://test_tv.settings.cfg"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	var scene = load("res://main.tscn").instantiate()
	scene.save_path = SAVE
	root.add_child(scene)
	game = scene
	await frames(3)
	var hud = game.hud
	check(game.pad.enabled and hud.pad_mode, "the controller is in use from the start")
	check(hud.pad_grid.visible and not hud.keys_grid.visible, "the start screen shows the controller help")
	check(game.graphics == "phone", "graphics start light (%s)" % game.graphics)
	check(is_equal_approx(root.get_viewport().scaling_3d_scale, 0.67), "the world is drawn at two thirds size")

	# The remote's arrow and OK keys don't switch to keyboard prompts.
	var e := InputEventKey.new()
	e.keycode = KEY_DOWN
	e.physical_keycode = KEY_DOWN
	e.pressed = true
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await frames(2)
	check(game.pad.enabled and hud.pad_grid.visible, "a remote key keeps the controller prompts")

	print("\n%s: %d failed" % ["TV OK" if fails == 0 else "TV FAILED", fails])
	quit(1 if fails > 0 else 0)
