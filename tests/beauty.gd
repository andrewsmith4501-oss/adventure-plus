extends SceneTree
## Screenshots of the world at chosen places, times of day and graphics
## levels, for comparing the look. Saves to user://shots/beauty/.
##
##   godot --path . -s res://tests/beauty.gd -- [level] [names...]

var game
var shots_dir := "user://shots/beauty/"
var fails := 0


func check(ok: bool, what: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + what)
	if not ok:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await process_frame


func settle(limit := 40.0) -> void:
	var t0 := Time.get_ticks_msec()
	while (Time.get_ticks_msec() - t0) / 1000.0 < limit:
		await frames(5)
		var st: Dictionary = game.world.stream_stats()
		if st["all_loaded"] and st["pending"] == 0:
			break
	await frames(12)


func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var img := root.get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(shots_dir))
	img.save_png(shots_dir + name + ".png")
	print("shot ", name)


func tp(p: Vector3, yaw: float, pitch := -0.2) -> void:
	game.player.pos = p
	game.player.vel = Vector3.ZERO
	game.player.mode = "walk"
	game.player.cam_yaw = yaw
	game.player.yaw = yaw
	game.player.cam_pitch = pitch


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var level := "auto" if args.is_empty() else args[0]
	var only := args.slice(1)
	var scene = load("res://main.tscn").instantiate()
	scene.save_path = ""
	root.add_child(scene)
	game = scene
	await frames(3)
	if level != "auto":
		game.set_graphics(level)
	if OS.get_environment("NOMSAA") != "": root.get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	print("renderer ", RenderingServer.get_current_rendering_method(), " graphics ", game.graphics)
	game._resume()
	game.hud.visible = false
	game.atmos.clock_running = false
	var w = game.world
	var camp_h: int = w.heights[w.CAMP_X + w.CAMP_Z * w.W]
	var spots := [
		["camp", Vector3(w.CAMP_X + 8.5, camp_h + 1.0, w.CAMP_Z - 1.5), 0.9, -0.25, 0.36],
		["meadow", Vector3(40.5, 0, 40.5), 2.3, -0.12, 0.33],
		["steppes", Vector3(100.5, 0, 50.5), 1.2, -0.1, 0.45],
		["river", Vector3(30.5, 0, 20.5), 3.6, -0.18, 0.4],
		["sea", Vector3(-30.5, 0, 60.5), 1.6, -0.08, 0.3],
		["sunset", Vector3(40.5, 0, 40.5), 1.2, -0.06, 0.735],
		["night", Vector3(w.CAMP_X + 8.5, camp_h + 1.0, w.CAMP_Z - 1.5), 0.9, -0.2, 0.92],
	]
	for v in spots:
		if not only.is_empty() and not (v[0] in only):
			continue
		var p: Vector3 = v[1]
		if p.y == 0:
			p.y = w.surface_y(p.x, p.z) + 0.05
		tp(p, v[2], v[3])
		game.atmos.time_of_day = v[4]
		await settle()
		shot(v[0] + "_" + game.graphics)
	var t0 := Time.get_ticks_msec()
	await frames(20)
	print("frame ms %.1f" % ((Time.get_ticks_msec() - t0) / 20.0))
	quit(fails)
