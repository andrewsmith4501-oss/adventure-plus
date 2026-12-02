extends CanvasLayer
## Everything drawn on top of the 3D view: hearts, stamina ring, hotbar,
## goals, toasts and the start, crafting and knocked-out screens.

const MAP_HELP := "Drag to look around, scroll to zoom. Click a waystone twice (or pick it in the list) to travel. M or Esc closes the map."
const MAP_HELP_TOUCH := "Drag to look around, pinch or use + and - to zoom. Tap a waystone twice to travel."

signal play_pressed
signal new_world_pressed
signal inv_closed
signal inv_clicked(index: int, button: int, shift: bool)
signal respawn_pressed
signal warp_pressed(key: String)
signal music_volume_changed(value: float)
signal sound_volume_changed(value: float)
signal graphics_toggled
signal map_closed
signal journal_pressed
signal choice_pressed(index: int)

const Art = preload("res://scripts/art.gd")
const MapData = preload("res://scripts/map.gd")
const InvScreen = preload("res://scripts/invscreen.gd")
const ACCENT := Color("f2b84b")
const INK := Color("f4efe3")
const INK_DIM := Color("c9c2b0")
const PANEL := Color(0.086, 0.11, 0.094, 0.85)
const EDGE := Color(0.957, 0.937, 0.89, 0.18)
const DANGER := Color("e8564a")


class Hearts extends Control:
	var hp := 10
	var max_hp := 10

	func _draw() -> void:
		for i in max_hp / 2:
			var v := hp - i * 2
			var col := Color("ff5a5a")
			if v == 1:
				col = Color("ffaaa0")
			elif v <= 0:
				col = Color(1, 1, 1, 0.25)
			var c := Vector2(16 + i * 30, 16)
			draw_circle(c + Vector2(-5, -3), 6.5, col)
			draw_circle(c + Vector2(5, -3), 6.5, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-11.2, -1), c + Vector2(11.2, -1), c + Vector2(0, 12)]), col)


## Armour points (0..20) as a row of little chestplates under the hearts,
## two points each, like a block game. Hidden with no armour on.
class ArmorBar extends Control:
	var points := 0

	func _draw() -> void:
		if points <= 0:
			return
		for i in 10:
			var v := points - i * 2
			var x := 8.0 + i * 17.0
			var col := Color("d8dce2") if v >= 2 else Color(1, 1, 1, 0.22)
			var pts := PackedVector2Array([Vector2(x, 2), Vector2(x + 4, 2), Vector2(x + 6, 4), Vector2(x + 8, 2), Vector2(x + 12, 2), Vector2(x + 13, 7), Vector2(x + 11, 7), Vector2(x + 11, 15), Vector2(x + 1, 15), Vector2(x + 1, 7), Vector2(x - 1, 7)])
			draw_colored_polygon(pts, col)
			if v == 1:
				# Half a piece: the left half lit.
				draw_colored_polygon(PackedVector2Array([Vector2(x, 2), Vector2(x + 4, 2), Vector2(x + 6, 4), Vector2(x + 6, 15), Vector2(x + 1, 15), Vector2(x + 1, 7), Vector2(x - 1, 7)]), Color("d8dce2"))
			draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0, 0, 0, 0.5), 1.0)


class Ring extends Control:
	var value := 1.0
	var tired := false

	func _draw() -> void:
		var c := size / 2.0
		draw_arc(c, 17.0, 0.0, TAU, 40, Color(0, 0, 0, 0.35), 6.0, true)
		if value > 0.001:
			var col := Color("e8564a") if tired else Color("7bd66a")
			draw_arc(c, 17.0, -PI / 2.0, -PI / 2.0 + TAU * value, 40, col, 6.0, true)


## A small picture of an item: a little cube for blocks, pixel art for tools.
class ItemIcon extends Control:
	## Pictures rendered from each block item's 3D model: id -> Texture2D.
	static var baked := {}
	var id := ""
	var color := Color.WHITE
	var is_block := false

	func _init(item_id: String, item: Dictionary) -> void:
		id = item_id
		color = item["color"]
		is_block = item.has("block")
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(36, 36)
		custom_minimum_size = size

	func _draw() -> void:
		if baked.has(id):
			draw_texture_rect(baked[id], Rect2(Vector2(-2, -2), size + Vector2(4, 4)), false)
			return
		var rows := Art.art_rows(id)
		if not is_block and not rows.is_empty():
			_pixels(rows)
		else:
			_cube()

	func _pixels(rows: Array) -> void:
		var px := size.x / 12.0
		var pal := Art.art_palette(color)
		# A soft shadow first, then the pixels.
		for pass_i in 2:
			for y in rows.size():
				var row: String = rows[y]
				for x in row.length():
					var ch := row[x]
					if ch == ".":
						continue
					var c: Color = pal[ch]
					var at := Vector2(x * px, y * px)
					if pass_i == 0:
						draw_rect(Rect2(at + Vector2(1.5, 1.5), Vector2(px, px)), Color(0, 0, 0, 0.35))
					else:
						draw_rect(Rect2(at, Vector2(px + 0.3, px + 0.3)), c)

	func _cube() -> void:
		var w := size.x
		var c := Vector2(w / 2.0, w / 2.0)
		var r := w * 0.42
		var top := c + Vector2(0, -r)
		var left := c + Vector2(-r * 0.87, -r * 0.5)
		var right := c + Vector2(r * 0.87, -r * 0.5)
		var mid := c
		var bl := c + Vector2(-r * 0.87, r * 0.5)
		var br := c + Vector2(r * 0.87, r * 0.5)
		var bot := c + Vector2(0, r)
		draw_colored_polygon(PackedVector2Array([top, right, mid, left]), color.lightened(0.12))
		draw_colored_polygon(PackedVector2Array([left, mid, bot, bl]), color.darkened(0.12))
		draw_colored_polygon(PackedVector2Array([mid, right, br, bot]), color.darkened(0.3))
		var edge := Color(0, 0, 0, 0.35)
		draw_polyline(PackedVector2Array([top, right, br, bot, bl, left, top]), edge, 1.0, true)
		draw_line(mid, bot, edge, 1.0, true)
		draw_line(left, mid, edge, 1.0, true)
		draw_line(mid, right, edge, 1.0, true)


## A compass strip: the way the camera faces is in the middle, with the
## points of the compass and markers for the camp and the current quest.
class Compass extends Control:
	var heading := 0.0  # radians, clockwise from north
	## [{"bearing": radians, "color": Color, "label": String}]
	var markers: Array = []
	const SPAN := PI * 0.75  # visible range across the whole strip

	func _x_for(bearing: float) -> float:
		var rel := fposmod(bearing - heading + PI, TAU) - PI
		return size.x / 2.0 + rel / (SPAN / 2.0) * (size.x / 2.0)

	func _draw() -> void:
		var font := get_theme_default_font()
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.086, 0.11, 0.094, 0.7)
		bg.set_corner_radius_all(8)
		bg.border_color = Color(0.957, 0.937, 0.89, 0.18)
		bg.set_border_width_all(1)
		draw_style_box(bg, Rect2(Vector2.ZERO, size))
		var names := {0: "N", 45: "NE", 90: "E", 135: "SE", 180: "S", 225: "SW", 270: "W", 315: "NW"}
		for deg in range(0, 360, 15):
			var x := _x_for(deg_to_rad(deg))
			if x < 8.0 or x > size.x - 8.0:
				continue
			if names.has(deg):
				var txt: String = names[deg]
				var fs := 16 if txt.length() == 1 else 12
				var col := Color("f2b84b") if deg == 0 else Color("f4efe3")
				var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				draw_string(font, Vector2(x - tw / 2.0, size.y - 9.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
			else:
				draw_line(Vector2(x, size.y - 16.0), Vector2(x, size.y - 9.0), Color(1, 1, 1, 0.35), 1.0)
		for m in markers:
			var x := _x_for(m["bearing"])
			var col: Color = m["color"]
			var clamped := clampf(x, 10.0, size.x - 10.0)
			var y := 4.0
			draw_colored_polygon(PackedVector2Array([Vector2(clamped - 5, y), Vector2(clamped + 5, y), Vector2(clamped, y + 7)]), col)
		# The middle line: where you're facing.
		draw_line(Vector2(size.x / 2.0, 2.0), Vector2(size.x / 2.0, size.y - 2.0), Color(1, 1, 1, 0.8), 2.0)


var root: Control
var compass: Compass
var hearts: Hearts
var armor_bar: ArmorBar
var inv_screen: InvScreen
var warp_box: VBoxContainer
var warp_hint: Label
var _warp_buttons: Array = []
var ring: Ring
var state_label: Label
var item_label: Label
var hotbar: HBoxContainer
var toasts: VBoxContainer
var goals_box: VBoxContainer
var hurt_rect: ColorRect
var start_title: Label
var play_button: Button
var new_world_button: Button
var save_label: Label
var graphics_button: Button
var keys_grid: GridContainer
var touch_grid: GridContainer
var dialog_hint: Label
var map_view: MapData.View
var map_info: Label
var map_hint: Label
## Phone inventory: what a tap does (0 move a stack, 1 take half or put one,
## 2 quick move between pack and hotbar).
var touch_mode := false
## True while a game controller is in use: prompts name its buttons.
var pad_mode := false
var pad  # pad.gd, for the names of the controller's buttons
var pad_grid: GridContainer
## The inventory slot picked with the controller (-1 is the bin).
var respawn_button: Button
var _prompt_raw := ""
var _has_save := false
var screens := {}
var audio  # audio.gd, for button clicks
var prompt_label: Label
var dialog_panel: PanelContainer
var dialog_name: Label
var dialog_text: Label
## The options of a line that asks you to choose (one label each).
var choice_box: VBoxContainer
var _choice_labels: Array = []
var journal_text: RichTextLabel
var journal_count: Label
var journal_scroll: ScrollContainer
var journal_button: Button
var banner: VBoxContainer
var banner_title: Label
var banner_sub: Label
var music_slider: HSlider
var sound_slider: HSlider
var _name_timer := 0.0
var _banner_tween: Tween


func _ready() -> void:
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	hurt_rect = ColorRect.new()
	hurt_rect.color = Color(0.91, 0.34, 0.29, 0.35)
	hurt_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	hurt_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hurt_rect.modulate.a = 0.0
	root.add_child(hurt_rect)

	# Crosshair.
	for s in [Vector2(2, 18), Vector2(18, 2)]:
		var r := ColorRect.new()
		r.color = Color(1, 1, 1, 0.85)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_place(r, 0.5, 0.5, 0.5, 0.5, -s.x / 2.0, -s.y / 2.0, s.x / 2.0, s.y / 2.0)
		root.add_child(r)

	ring = Ring.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(ring, 0.5, 0.5, 0.5, 0.5, 46, -52, 90, -8)
	root.add_child(ring)

	hearts = Hearts.new()
	hearts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(hearts, 0, 0, 0, 0, 16, 14, 330, 46)
	root.add_child(hearts)

	armor_bar = ArmorBar.new()
	armor_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(armor_bar, 0, 0, 0, 0, 16, 44, 200, 62)
	root.add_child(armor_bar)

	compass = Compass.new()
	compass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(compass, 0.5, 0, 0.5, 0, -190, 12, 190, 46)
	root.add_child(compass)

	state_label = Label.new()
	state_label.add_theme_color_override("font_color", ACCENT)
	state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_place(state_label, 1, 0, 1, 0, -220, 16, -16, 44)
	root.add_child(state_label)

	var goals_panel := PanelContainer.new()
	goals_panel.add_theme_stylebox_override("panel", _style(PANEL, 8, 10, 14, EDGE, 1))
	goals_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(goals_panel, 0, 0, 0, 0, 16, 66, 290, 66)
	root.add_child(goals_panel)
	goals_box = VBoxContainer.new()
	goals_panel.add_child(goals_box)

	hotbar = HBoxContainer.new()
	hotbar.alignment = BoxContainer.ALIGNMENT_CENTER
	hotbar.add_theme_constant_override("separation", 6)
	hotbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(hotbar, 0.5, 1, 0.5, 1, -270, -70, 270, -16)
	root.add_child(hotbar)

	item_label = Label.new()
	item_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_place(item_label, 0.5, 1, 0.5, 1, -200, -104, 200, -78)
	root.add_child(item_label)

	prompt_label = _label("", 16, INK)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	prompt_label.add_theme_constant_override("outline_size", 6)
	_place(prompt_label, 0.5, 0.5, 0.5, 0.5, -260, 40, 260, 70)
	root.add_child(prompt_label)

	banner = VBoxContainer.new()
	banner.alignment = BoxContainer.ALIGNMENT_CENTER
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(banner, 0.5, 0.06, 0.5, 0.06, -400, 0, 400, 90)
	banner_title = _label("", 40, INK)
	banner_sub = _label("", 16, ACCENT)
	for l in [banner_title, banner_sub]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
		l.add_theme_constant_override("outline_size", 8)
		banner.add_child(l)
	banner.modulate.a = 0.0
	root.add_child(banner)

	dialog_panel = PanelContainer.new()
	dialog_panel.add_theme_stylebox_override("panel", _style(Color(0.09, 0.12, 0.1, 0.94), 12, 16, 20, ACCENT.darkened(0.3), 2))
	dialog_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(dialog_panel, 0.5, 1, 0.5, 1, -360, -250, 360, -118)
	var dbox := VBoxContainer.new()
	dbox.add_theme_constant_override("separation", 6)
	dialog_panel.add_child(dbox)
	dialog_name = _label("", 15, ACCENT)
	dbox.add_child(dialog_name)
	dialog_text = _label("", 17, INK, true)
	dbox.add_child(dialog_text)
	choice_box = VBoxContainer.new()
	choice_box.add_theme_constant_override("separation", 4)
	choice_box.visible = false
	dbox.add_child(choice_box)
	var cont := _label("F or click to continue", 12, INK_DIM)
	cont.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dbox.add_child(cont)
	dialog_hint = cont
	dialog_panel.visible = false
	root.add_child(dialog_panel)

	toasts = VBoxContainer.new()
	toasts.alignment = BoxContainer.ALIGNMENT_BEGIN
	toasts.add_theme_constant_override("separation", 6)
	toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(toasts, 0.5, 0.24, 0.5, 0.24, -320, 0, 320, 200)
	root.add_child(toasts)

	_build_start_screen()
	_build_inventory_screen()
	_build_dead_screen()
	_build_map_screen()
	_build_journal_screen()


# ---------------------------------------------------------------- helpers

func _place(c: Control, al: float, at: float, ar: float, ab: float, ol: float, ot: float, o_r: float, ob: float) -> void:
	c.anchor_left = al
	c.anchor_top = at
	c.anchor_right = ar
	c.anchor_bottom = ab
	c.offset_left = ol
	c.offset_top = ot
	c.offset_right = o_r
	c.offset_bottom = ob


func _style(bg: Color, radius: int, pad_v: int, pad_h: int, border := Color.TRANSPARENT, bw := 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	return sb


func _label(text: String, font_size := 16, color := INK, wrap_text := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	if wrap_text:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_stylebox_override("normal", _style(ACCENT, 8, 10, 18))
	b.add_theme_stylebox_override("hover", _style(ACCENT.lightened(0.15), 8, 10, 18))
	b.add_theme_stylebox_override("pressed", _style(ACCENT.darkened(0.1), 8, 10, 18))
	b.add_theme_stylebox_override("focus", _style(Color.TRANSPARENT, 8, 10, 18, Color.WHITE, 2))
	b.add_theme_stylebox_override("disabled", _style(Color("3a423c"), 8, 10, 18))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(state, Color("1d1608"))
	b.add_theme_color_override("font_disabled_color", Color("8b9289"))
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.pressed.connect(_click)
	return b


func _click() -> void:
	if audio != null:
		audio.play("ui_click", -4.0, 0.0)


func _make_screen(key: String, title: String, body: String) -> VBoxContainer:
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.055, 0.047, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(540, 0)
	panel.add_theme_stylebox_override("panel", _style(Color("18201b"), 12, 22, 26, EDGE, 1))
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var t := _label(title, 30)
	box.add_child(t)
	if key == "start":
		start_title = t
	if body != "":
		box.add_child(_label(body, 16, INK_DIM, true))
	screens[key] = dim
	dim.visible = false
	return box


func _build_start_screen() -> void:
	var box := _make_screen("start", "Adventure Plus", "Gather and build in the meadows of Hearthvale, help the villagers, solve the Loomwright shrine and climb into the windswept Gale Steppes, where something stirs inside the great mesa. Talk to Bryn at the camp to begin.")
	# Two keys per row, so the Play button fits on short screens (and in a
	# web browser window).
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 6)
	var keys := [
		["Mouse", "Look around"],
		["W A S D", "Move"],
		["R", "Climb the wall you face, or let go. Ladders you just walk up"],
		["Space", "Jump. In the air: open or close the glider. On a wall: leap up"],
		["Shift", "Sprint. On a wall or glider: let go"],
		["Left click", "Hold to break a block, click to attack"],
		["Right click", "Place the selected block, or eat the food in your hand"],
		["1 to 9, wheel", "Choose a hotbar slot"],
		["F", "Talk, read, use, open, push a crate"],
		["Q", "Switch the quest shown on screen"],
		["C", "Open crafting"],
		["E or I", "Open your inventory"],
		["M", "Open the map. It fills in as you explore"],
		["J", "Open your Journal: all you've learned of the world"],
		["Right click, X", "Hold to raise your shield (when you have one and aren't holding a block)"],
		["V", "Switch between third and first person"],
		["Esc", "Pause"],
	]
	for k in keys:
		grid.add_child(_label(k[0], 15, ACCENT))
		var desc := _label(k[1], 15, INK, true)
		desc.custom_minimum_size = Vector2(250, 0)
		grid.add_child(desc)
	box.add_child(grid)
	keys_grid = grid
	# The same, for the on-screen controls on a phone.
	touch_grid = GridContainer.new()
	touch_grid.columns = 2
	touch_grid.add_theme_constant_override("h_separation", 14)
	var taps := [
		["Left thumb", "Move"],
		["Drag right side", "Look around"],
		["Jump", "Jump. On a wall: leap up. Hold in water to swim up"],
		["Glide", "Open the glider in the air, or close it"],
		["Climb", "Grab the wall you face (also mid-jump or gliding), or let go"],
		["Hit", "Hold to break a block, tap to attack"],
		["Block", "Hold to raise your shield (once you have one)"],
		["Place", "Place the selected block where you aim"],
		["Use", "Talk, read, open, push (shows up when you can)"],
		["Hotbar", "Tap a slot to choose it"],
		["Map, Bag, Craft, Quest, View, II", "Map, inventory, crafting, switch quest, camera, pause"],
	]
	for k in taps:
		touch_grid.add_child(_label(k[0], 15, ACCENT))
		var desc := _label(k[1], 15, INK, true)
		desc.custom_minimum_size = Vector2(380, 0)
		touch_grid.add_child(desc)
	touch_grid.visible = false
	box.add_child(touch_grid)
	# And for a game controller (filled in with its button names when one is used).
	pad_grid = GridContainer.new()
	pad_grid.columns = 2
	pad_grid.add_theme_constant_override("h_separation", 14)
	pad_grid.visible = false
	box.add_child(pad_grid)
	var vol := GridContainer.new()
	vol.columns = 2
	vol.add_theme_constant_override("h_separation", 14)
	music_slider = _slider(0.7)
	music_slider.value_changed.connect(func(v: float) -> void: music_volume_changed.emit(v))
	sound_slider = _slider(1.0)
	sound_slider.value_changed.connect(func(v: float) -> void: sound_volume_changed.emit(v))
	vol.add_child(_label("Music", 15, ACCENT))
	vol.add_child(music_slider)
	vol.add_child(_label("Sound", 15, ACCENT))
	vol.add_child(sound_slider)
	vol.add_child(_label("Graphics", 15, ACCENT))
	graphics_button = _button("High")
	graphics_button.pressed.connect(func() -> void: graphics_toggled.emit())
	for st in ["normal", "hover", "pressed"]:
		var bg := Color("3a423c") if st == "normal" else (Color("4a544d") if st == "hover" else Color("2f3631"))
		graphics_button.add_theme_stylebox_override(st, _style(bg, 8, 8, 14))
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		graphics_button.add_theme_color_override(st, INK)
	vol.add_child(graphics_button)
	box.add_child(vol)
	save_label = _label("", 14, INK_DIM, true)
	save_label.visible = false
	box.add_child(save_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	play_button = _button("Play")
	play_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	play_button.pressed.connect(func() -> void: play_pressed.emit())
	row.add_child(play_button)
	new_world_button = _button("New world")
	new_world_button.pressed.connect(func() -> void: new_world_pressed.emit())
	new_world_button.visible = false
	for st in ["normal", "hover", "pressed"]:
		var bg := Color("3a423c") if st == "normal" else (Color("4a544d") if st == "hover" else Color("2f3631"))
		new_world_button.add_theme_stylebox_override(st, _style(bg, 8, 10, 18))
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		new_world_button.add_theme_color_override(st, INK)
	row.add_child(new_world_button)
	journal_button = _button("Journal")
	journal_button.pressed.connect(func() -> void: journal_pressed.emit())
	journal_button.visible = false
	for st in ["normal", "hover", "pressed"]:
		var bg := Color("3a423c") if st == "normal" else (Color("4a544d") if st == "hover" else Color("2f3631"))
		journal_button.add_theme_stylebox_override(st, _style(bg, 8, 10, 18))
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		journal_button.add_theme_color_override(st, INK)
	row.add_child(journal_button)


func set_graphics_label(level: String) -> void:
	match level:
		"phone":
			graphics_button.text = "Phone (faster: shorter view, fewer effects)"
		"ultra":
			graphics_button.text = "Ultra (soft shadows, light shafts, ambient occlusion)"
		_:
			graphics_button.text = "High (sun shadows, bloom, full view distance)"


## Shows the phone controls' help instead of the keyboard's, and lets taps
## in the inventory do what right-click and shift-click do.
func set_touch_mode(on: bool) -> void:
	touch_mode = on
	_apply_mode()


## Shows a game controller's buttons in the help and prompts (or not).
func set_pad_mode(on: bool) -> void:
	pad_mode = on
	if on:
		_fill_pad_grid()
	_apply_mode()
	if on:
		for k in screens:
			if screens[k].visible:
				focus_screen(k)


func _apply_mode() -> void:
	var p := pad_mode
	keys_grid.visible = not touch_mode and not p
	touch_grid.visible = touch_mode and not p
	pad_grid.visible = p
	if p:
		dialog_hint.text = "%s to continue" % prompt_key("jump")
		map_hint.text = "Sticks look around, %s and %s zoom, %s finds you. %s picks a waystone, %s travels. %s goes back." % [pad.label("lt"), pad.label("rt"), pad.label(JOY_BUTTON_Y), pad.label("dpad"), pad.label(JOY_BUTTON_A), pad.label(JOY_BUTTON_B)]
	else:
		dialog_hint.text = "Tap to continue" if touch_mode else "F or click to continue"
		map_hint.text = MAP_HELP_TOUCH if touch_mode else MAP_HELP
	inv_screen.set_modes(touch_mode, p)
	set_prompt(_prompt_raw)


## What to press for an action with the input in use (keys, touch or pad),
## for prompts like "Press Space in mid-air to glide".
func prompt_key(action: String) -> String:
	if pad_mode and pad != null:
		var b = {"use": JOY_BUTTON_X, "jump": JOY_BUTTON_A, "craft": JOY_BUTTON_DPAD_LEFT,
			"inv": JOY_BUTTON_DPAD_RIGHT, "map": JOY_BUTTON_BACK, "quest": JOY_BUTTON_DPAD_UP,
			"pause": JOY_BUTTON_START, "block": "lt", "view": JOY_BUTTON_DPAD_DOWN,
			"climb": JOY_BUTTON_Y, "sprint": JOY_BUTTON_B, "place": "lt"}.get(action, action)
		return pad.label(b)
	if touch_mode:
		return {"use": "Use", "jump": "Jump", "craft": "Craft", "inv": "Bag", "map": "Map",
			"quest": "Quest", "pause": "II", "block": "Block", "view": "View",
			"climb": "Climb", "sprint": "Sprint", "place": "Place"}.get(action, action)
	return {"use": "F", "jump": "Space", "craft": "C", "inv": "E", "map": "M", "quest": "Q",
		"pause": "Esc", "block": "X", "view": "V", "climb": "R", "sprint": "Shift", "place": "right click"}.get(action, action)


func _fill_pad_grid() -> void:
	for c in pad_grid.get_children():
		c.queue_free()
	var rows := [
		[pad.label("lstick"), "Move (click to sprint)"],
		[pad.label("rstick"), "Look around (click to switch camera)"],
		[pad.label(JOY_BUTTON_A), "Jump. In the air: glider. On a wall: leap up"],
		[pad.label(JOY_BUTTON_B), "Hold to sprint. On a wall or glider: let go"],
		[pad.label("rt"), "Hold to break a block, press to attack"],
		[pad.label("lt"), "Place the selected block, or hold to raise your shield"],
		[pad.label(JOY_BUTTON_X), "Talk, read, use, open, push a crate"],
		[pad.label(JOY_BUTTON_Y), "Climb: grab the wall in front of you, or let go"],
		[pad.label(JOY_BUTTON_LEFT_SHOULDER) + " / " + pad.label(JOY_BUTTON_RIGHT_SHOULDER), "Choose a hotbar slot"],
		[pad.label("dpad"), "Up quest, down camera, left crafting, right inventory"],
		[pad.label(JOY_BUTTON_BACK), "Open the map"],
		[pad.label(JOY_BUTTON_START), "Pause"],
	]
	for k in rows:
		pad_grid.add_child(_label(k[0], 15, ACCENT))
		var desc := _label(k[1], 15, INK, true)
		desc.custom_minimum_size = Vector2(420, 0)
		pad_grid.add_child(desc)


## Gives the controller something to start from on a screen.
func focus_screen(key_: String) -> void:
	match key_:
		"start":
			play_button.grab_focus()
		"dead":
			respawn_button.grab_focus()
		"inv":
			get_viewport().gui_release_focus()
		"map":
			if not _warp_buttons.is_empty():
				_warp_buttons[0].grab_focus()
			else:
				get_viewport().gui_release_focus()


func _slider(value: float) -> HSlider:
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = value
	s.custom_minimum_size = Vector2(240, 24)
	# Focusable, so a controller can set it with left and right.
	s.focus_mode = Control.FOCUS_ALL
	return s


func _build_inventory_screen() -> void:
	inv_screen = InvScreen.new()
	root.add_child(inv_screen)
	inv_screen.setup(self)
	inv_screen.closed.connect(func() -> void: inv_closed.emit())
	inv_screen.slot_pressed.connect(func(i: int, b: int, sh: bool) -> void: inv_clicked.emit(i, b, sh))
	screens["inv"] = inv_screen
	inv_screen.visible = false


## An item's picture, for the inventory screen.
func make_icon(id: String, item: Dictionary) -> Control:
	return ItemIcon.new(id, item)


## One inventory square: a coloured swatch for the item and its count.
func _slot_panel(s, items: Dictionary, border: Color, number := "") -> Panel:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(52, 52)
	p.add_theme_stylebox_override("panel", _style(PANEL, 8, 0, 0, border, 2))
	if number != "":
		var key := _label(number, 10, INK_DIM)
		key.position = Vector2(5, 1)
		key.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(key)
	if s != null:
		_add_stack(p, s, items)
		p.tooltip_text = items[s["id"]]["name"]
	return p


func _add_stack(p: Control, s, items: Dictionary) -> void:
	var icon := ItemIcon.new(s["id"], items[s["id"]])
	icon.position = Vector2(8, 8)
	p.add_child(icon)
	var n: int = s["n"]
	if n > 1:
		var cl := _label(str(n), 13)
		cl.position = Vector2(22, 30)
		cl.size = Vector2(26, 18)
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		cl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
		cl.add_theme_constant_override("outline_size", 4)
		cl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(cl)


## The map: nearly the whole screen, with zoom buttons and a way back.
func _build_map_screen() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.055, 0.047, 0.75)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color("18201b"), 12, 14, 16, EDGE, 1))
	_place(panel, 0, 0, 1, 1, 28, 22, -28, -22)
	dim.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	box.add_child(head)
	head.add_child(_label("Map", 26))
	map_info = _label("", 15, ACCENT)
	map_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(map_info)
	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 10)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(mid)
	map_view = MapData.View.new()
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.add_child(map_view)
	# Waystones you have woken: pick one to travel there.
	var side_box := VBoxContainer.new()
	side_box.custom_minimum_size = Vector2(230, 0)
	side_box.add_theme_constant_override("separation", 6)
	mid.add_child(side_box)
	side_box.add_child(_label("Waystones", 18, ACCENT))
	warp_hint = _label("", 13, INK_DIM, true)
	side_box.add_child(warp_hint)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	side_box.add_child(scroll)
	warp_box = VBoxContainer.new()
	warp_box.add_theme_constant_override("separation", 6)
	warp_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(warp_box)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var zin := _button("+")
	zin.custom_minimum_size = Vector2(52, 0)
	zin.pressed.connect(func() -> void: map_view.zoom_by(1.5))
	row.add_child(zin)
	var zout := _button("-")
	zout.custom_minimum_size = Vector2(52, 0)
	zout.pressed.connect(func() -> void: map_view.zoom_by(1.0 / 1.5))
	row.add_child(zout)
	var me := _button("Find me")
	me.pressed.connect(func() -> void: map_view.recenter())
	row.add_child(me)
	map_hint = _label(MAP_HELP, 14, INK_DIM, true)
	map_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(map_hint)
	var close := _button("Back to the world")
	close.pressed.connect(func() -> void: map_closed.emit())
	row.add_child(close)
	screens["map"] = dim
	dim.visible = false


## The waystones list on the map: [{"key", "name", "dist"}], nearest first.
func render_warps(list: Array, can_travel: bool) -> void:
	for b in _warp_buttons:
		b.queue_free()
	_warp_buttons.clear()
	if list.is_empty():
		warp_hint.text = "Waystones stand in towns and across the land. Walk up to one to wake it, then travel to it from here."
	elif not can_travel:
		warp_hint.text = "You can't travel right now."
	else:
		warp_hint.text = "Pick a waystone to travel there."
	for w in list:
		var b := _button("%s\n%s" % [w["name"], _dist_text(float(w["dist"]))])
		b.add_theme_font_size_override("font_size", 14)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.disabled = not can_travel or float(w["dist"]) < 6.0
		var key: String = w["key"]
		b.pressed.connect(func() -> void: warp_pressed.emit(key))
		b.focus_entered.connect(func() -> void:
			map_view.center = w["pos"]
			map_view.follow = false
			map_view.queue_redraw())
		warp_box.add_child(b)
		_warp_buttons.append(b)


static func _dist_text(d: float) -> String:
	if d < 6.0:
		return "You are here"
	if d < 1000.0:
		return "%d blocks away" % roundi(d)
	return "%.1f km away" % (d / 1000.0)


func _build_dead_screen() -> void:
	var box := _make_screen("dead", "Knocked out", "You wake up back at camp. Your items are safe.")
	var b := _button("Get up")
	b.pressed.connect(func() -> void: respawn_pressed.emit())
	box.add_child(b)
	respawn_button = b


# ---------------------------------------------------------------- API

func show_screen(key: String) -> void:
	for k in screens:
		screens[k].visible = (k == key)
	if key == "start":
		play_button.grab_focus()
	elif pad_mode and key != "":
		focus_screen(key)


func set_paused_title(paused: bool) -> void:
	start_title.text = "Paused" if paused else "Adventure Plus"
	journal_button.visible = paused
	play_button.text = "Resume" if paused else ("Continue" if _has_save else "Play")
	new_world_button.text = "New world"
	if paused:
		save_label.text = "Your world is saved. It also saves itself every minute or so, and when you close the game."
		save_label.visible = true


## Tells the start screen whether a saved world was loaded.
func set_save_info(has_save: bool) -> void:
	_has_save = has_save
	play_button.text = "Continue" if has_save else "Play"
	new_world_button.visible = true
	save_label.visible = has_save
	save_label.text = "Your saved world is loaded. Continue where you left off, or start a new world." if has_save else ""


## The New world button asks once more before throwing a world away.
func confirm_new_world() -> void:
	new_world_button.text = "Erase my world?"
	save_label.text = "Click Erase my world? again to delete your saved world and start over. This can't be undone."
	save_label.visible = true


func set_armor(points: int) -> void:
	armor_bar.points = points
	armor_bar.queue_redraw()


func set_hearts(hp: int, max_hp := 10) -> void:
	hearts.hp = hp
	hearts.max_hp = max_hp
	hearts.queue_redraw()


func set_stamina(value: float, tired: bool) -> void:
	ring.value = value
	ring.tired = tired
	ring.visible = value < 0.999
	ring.queue_redraw()


func set_state(text: String) -> void:
	state_label.text = text.to_upper()


func flash_hurt() -> void:
	hurt_rect.modulate.a = 1.0
	var tw := hurt_rect.create_tween()
	tw.tween_property(hurt_rect, "modulate:a", 0.0, 0.3)


func toast(msg: String) -> void:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _style(PANEL, 999, 6, 14, EDGE, 1))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pc.add_child(_label(msg, 15))
	toasts.add_child(pc)
	if toasts.get_child_count() > 4:
		var old := toasts.get_child(0)
		toasts.remove_child(old)
		old.queue_free()
	var tw := pc.create_tween()
	tw.tween_interval(2.6)
	tw.tween_property(pc, "modulate:a", 0.0, 0.6)
	tw.tween_callback(pc.queue_free)


func show_item_name(text: String) -> void:
	item_label.text = text
	item_label.modulate.a = 1.0
	_name_timer = 1.6


## steps: [{"text", "done"}] for the tracked quest, side: the same for side
## goals, footer: a hint line under the quest (empty for none).
func set_quest(title: String, steps: Array, side: Array, footer := "") -> void:
	for c in goals_box.get_children():
		c.queue_free()
	goals_box.add_child(_label(title.to_upper(), 12, ACCENT))
	# Steps left open behind you stay on the list, and so does the next one
	# after the furthest step you've done. Later steps stay hidden until you
	# get there.
	var last_done := -1
	for i in steps.size():
		if steps[i]["done"]:
			last_done = i
	var shown_next := false
	for i in steps.size():
		var g: Dictionary = steps[i]
		var is_done: bool = g["done"]
		if not is_done and i > last_done:
			if shown_next:
				continue
			shown_next = true
		var l := _label(("✓ " if is_done else "➜ ") + str(g["text"]), 14, INK_DIM if is_done else INK, true)
		goals_box.add_child(l)
	if footer != "":
		goals_box.add_child(_label(footer, 12, INK_DIM))
	if not side.is_empty():
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(0, 4)
		goals_box.add_child(gap)
		goals_box.add_child(_label("ON THE SIDE", 12, ACCENT))
		for g in side:
			var d: bool = g["done"]
			goals_box.add_child(_label(("✓ " if d else "○ ") + str(g["text"]), 13, INK_DIM if d else INK, true))


## heading: radians clockwise from north. markers: see Compass.
func set_compass(heading: float, markers: Array) -> void:
	compass.heading = heading
	compass.markers = markers
	compass.queue_redraw()


func set_prompt(text: String) -> void:
	_prompt_raw = text
	if pad_mode and text.begins_with("F  "):
		# Name the controller's button instead of F.
		prompt_label.text = prompt_key("use") + "  " + text.trim_prefix("F  ")
	elif touch_mode:
		# On a phone the Use button does what F does.
		prompt_label.text = text.trim_prefix("F  ")
	else:
		prompt_label.text = text


func show_dialog(speaker: String, text: String, options: Array = [], sel := 0) -> void:
	dialog_name.text = speaker.to_upper()
	dialog_text.text = text
	dialog_panel.visible = true
	for l in _choice_labels:
		l.queue_free()
	_choice_labels.clear()
	choice_box.visible = not options.is_empty()
	for i in options.size():
		var on := i == sel
		var l := _label(("> " if on else "   ") + "%d  %s" % [i + 1, options[i]], 17, ACCENT if on else INK_DIM, true)
		l.mouse_filter = Control.MOUSE_FILTER_STOP
		var idx := i
		l.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and ev.device != InputEvent.DEVICE_ID_EMULATION:
				choice_pressed.emit(idx))
		choice_box.add_child(l)
		_choice_labels.append(l)
	if options.is_empty():
		_apply_mode()
	else:
		dialog_hint.text = _choice_hint()


func _choice_hint() -> String:
	if pad_mode and pad != null:
		return "D-pad to choose, %s to pick" % prompt_key("jump")
	if touch_mode:
		return "Tap an answer"
	return "1 or 2, or W/S and F, to choose"


## The option under a screen point (a tap), or -1.
func choice_at(p: Vector2) -> int:
	for i in _choice_labels.size():
		var l: Label = _choice_labels[i]
		if l.get_global_rect().grow(6.0).has_point(p):
			return i
	return -1


func hide_dialog() -> void:
	dialog_panel.visible = false


func _build_journal_screen() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.055, 0.047, 0.75)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(Color("18201b"), 12, 18, 22, EDGE, 1))
	_place(panel, 0.5, 0, 0.5, 1, -380, 28, 380, -28)
	dim.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	box.add_child(head)
	head.add_child(_label("Journal", 26))
	journal_count = _label("", 15, ACCENT)
	journal_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(journal_count)
	journal_scroll = ScrollContainer.new()
	journal_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(journal_scroll)
	journal_text = RichTextLabel.new()
	journal_text.bbcode_enabled = true
	journal_text.fit_content = true
	journal_text.scroll_active = false
	journal_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_text.add_theme_font_size_override("normal_font_size", 16)
	journal_text.add_theme_font_size_override("bold_font_size", 17)
	journal_text.add_theme_color_override("default_color", INK)
	journal_scroll.add_child(journal_text)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var hint := _label("Newest first. Everything you learn about the world is kept here.", 14, INK_DIM, true)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(hint)
	var close := _button("Back to the world")
	close.pressed.connect(func() -> void: journal_pressed.emit())
	row.add_child(close)
	screens["journal"] = dim
	dim.visible = false


func show_journal(text: String, count: String) -> void:
	journal_text.text = text
	journal_count.text = count
	journal_scroll.scroll_vertical = 0
	show_screen("journal")


func show_banner(title: String, sub: String) -> void:
	banner_title.text = title
	banner_sub.text = sub
	if _banner_tween != null:
		_banner_tween.kill()
	banner.modulate.a = 0.0
	_banner_tween = banner.create_tween()
	_banner_tween.tween_property(banner, "modulate:a", 1.0, 0.6)
	_banner_tween.tween_interval(2.6)
	_banner_tween.tween_property(banner, "modulate:a", 0.0, 1.0)


func render_hotbar(slots: Array, sel: int, items: Dictionary) -> void:
	for c in hotbar.get_children():
		c.queue_free()
	for i in slots.size():
		var p := _slot_panel(slots[i], items, ACCENT if i == sel else EDGE, str(i + 1))
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hotbar.add_child(p)


func _process(delta: float) -> void:
	if _name_timer > 0.0:
		_name_timer -= delta
		if _name_timer <= 0.0:
			var tw := item_label.create_tween()
			tw.tween_property(item_label, "modulate:a", 0.0, 0.5)
