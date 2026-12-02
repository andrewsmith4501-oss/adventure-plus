extends Control
## The inventory screen, laid out like a block game's: armour and shield
## slots beside a little figure of you, a crafting grid with its output
## slot, the three rows of your pack and the hotbar under them. At a
## workbench the crafting grid is 3 by 3; at a furnace it shows the
## furnace's input, fuel and output instead. A recipe book on the left
## lists what you can make and lays a recipe out on the grid for you.
##
## Everything you can click is a "slot" with an index (the game's
## numbering, see game.gd SLOT_*). The screen does its own hit testing, so
## a press, a drag across slots and the release all arrive here even while
## the slots are rebuilt:
##   click        pick up / put down / swap a stack (right: half / one)
##   drag         press on a stack and let go on another slot to move it;
##                holding a stack, drag across slots to share it out
##                (right button: one on each)
##   double click gather every stack of that kind onto the one you hold
##   shift click  quick move (into armour, between pack and hotbar, ...)
##   outside      drops the held stack on the ground

signal slot_pressed(index: int, button: int, shift: bool)
signal slots_spread(indices: Array, button: int)
signal slot_gather(index: int)
signal recipe_pressed(k: int, shift: bool)
signal book_toggled
signal page_turned(d: int)
signal closed

const SLOT := 50
const GAP := 4
const BOOK_COLS := 4
const BOOK_ROWS := 5
const BOOK_PAGE := BOOK_COLS * BOOK_ROWS
## Indices of the screen's own buttons, for the controller.
const NAV_BOOK := -11
const NAV_PREV := -12
const NAV_NEXT := -13
const NAV_CLOSE := -14
## Faint letters in empty equipment slots.
const EQUIP_HINT := {100: "Head", 101: "Chest", 102: "Legs", 103: "Feet", 104: "Shield"}

var hud  # hud.gd, for its styles, labels and item icons
var state := {}
## index -> Control, every slot and recipe on screen.
var panels := {}
var pad_slot := 0
var pad_mode := false
var touch_mode := false
## The phone's tap mode: 0 move, 1 take half / put one, 2 quick move.
var tap_mode := 0

var _center: CenterContainer
var _row: HBoxContainer
var _main: PanelContainer
var _book: PanelContainer
var _top: HBoxContainer
var _pack: GridContainer
var _hotbar: HBoxContainer
var _book_grid: GridContainer
var _page_label: Label
var _title: Label
var _help: Label
var _bin: Panel
var _book_button: Button
var _prev_button: Button
var _next_button: Button
var _tap_button: Button
var _close_button: Button
var _cursor: Control
var _tip: PanelContainer
var _tip_label: Label
var _doll: Doll

# Mouse drag state.
var _press_i := -99
var _press_button := 0
var _had_cursor := false
var _drag: Array = []
var _moved := false


## A little blocky figure of the hero wearing whatever armour is on.
class Doll extends Control:
	## Colours of the armour on head, chest, legs, feet (or null).
	var armor: Array = [null, null, null, null]
	var points := 0

	func _init() -> void:
		custom_minimum_size = Vector2(92, 4 * 54 - 4)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _part(r: Rect2, base: Color, worn) -> void:
		draw_rect(r, base)
		if worn != null:
			var c: Color = worn
			draw_rect(r.grow(2.0), c)
			draw_rect(Rect2(r.position + Vector2(-2, -2), Vector2(r.size.x + 4, 4)), c.lightened(0.3))
		draw_rect(r.grow(2.0 if worn != null else 0.0), Color(0, 0, 0, 0.35), false, 1.0)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.28))
		var cx := size.x / 2.0
		var top := 14.0
		# Legs, then boots, arms, the body and the head on top.
		for sx in [-1.0, 1.0]:
			_part(Rect2(cx + (sx * 9.0) - 8.0, top + 98.0, 16.0, 46.0), Color("3b4a5c"), armor[2])
			_part(Rect2(cx + (sx * 9.0) - 9.0, top + 144.0, 18.0, 16.0), Color("5a3d26"), armor[3])
			_part(Rect2(cx + sx * 30.0 - 7.0, top + 40.0, 14.0, 50.0), Color("2f8f83"), armor[1])
		_part(Rect2(cx - 22.0, top + 38.0, 44.0, 60.0), Color("2f8f83"), armor[1])
		_part(Rect2(cx - 16.0, top + 4.0, 32.0, 32.0), Color("e8b48a"), armor[0])
		if armor[0] == null:
			draw_rect(Rect2(cx - 17.0, top, 34.0, 10.0), Color("5a3a22"))
		draw_rect(Rect2(cx - 9.0, top + 18.0, 5.0, 5.0), Color("2a2a3a"))
		draw_rect(Rect2(cx + 4.0, top + 18.0, 5.0, 5.0), Color("2a2a3a"))
		var f := get_theme_default_font()
		var txt := "Armour %d" % points
		draw_string(f, Vector2(0, size.y - 6.0), txt, HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, Color("f2b84b") if points > 0 else Color("c9c2b0"))


func setup(h) -> void:
	hud = h
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.055, 0.047, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_center = CenterContainer.new()
	_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 10)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_center.add_child(_row)
	_build_book()
	_build_main()
	_cursor = Control.new()
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.z_index = 20
	_cursor.visible = false
	add_child(_cursor)
	_tip = PanelContainer.new()
	_tip.add_theme_stylebox_override("panel", hud._style(Color(0.08, 0.05, 0.12, 0.95), 6, 5, 9, Color("6a4fa0"), 2))
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.z_index = 30
	_tip.visible = false
	_tip_label = hud._label("", 14)
	_tip_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_tip.add_child(_tip_label)
	add_child(_tip)
	set_modes(false, false)


func _ignore(c: Control) -> Control:
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _build_main() -> void:
	_main = PanelContainer.new()
	_main.add_theme_stylebox_override("panel", hud._style(Color("18201b"), 12, 14, 16, hud.EDGE, 1))
	_main.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_child(_main)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_main.add_child(box)
	_title = _ignore(hud._label("Inventory", 22)) as Label
	box.add_child(_title)
	_top = HBoxContainer.new()
	_top.add_theme_constant_override("separation", GAP)
	_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top.custom_minimum_size = Vector2(0, 4 * (SLOT + GAP) - GAP)
	box.add_child(_top)
	_pack = GridContainer.new()
	_pack.columns = 9
	_pack.add_theme_constant_override("h_separation", GAP)
	_pack.add_theme_constant_override("v_separation", GAP)
	_pack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_pack)
	_hotbar = HBoxContainer.new()
	_hotbar.add_theme_constant_override("separation", GAP)
	_hotbar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_hotbar)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 8)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(bottom)
	_bin = Panel.new()
	_bin.custom_minimum_size = Vector2(SLOT, 40)
	_bin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bl := _ignore(hud._label("BIN", 12)) as Label
	bl.position = Vector2(12, 11)
	_bin.add_child(bl)
	bottom.add_child(_bin)
	_book_button = _small_button("Recipe book")
	_book_button.pressed.connect(func() -> void: book_toggled.emit())
	bottom.add_child(_book_button)
	_tap_button = _small_button("Tap: move")
	_tap_button.pressed.connect(_cycle_tap)
	_tap_button.visible = false
	bottom.add_child(_tap_button)
	_help = _ignore(hud._label("", 12, hud.INK_DIM, true)) as Label
	_help.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_help.custom_minimum_size = Vector2(150, 0)
	bottom.add_child(_help)
	_close_button = _small_button("Done")
	_close_button.pressed.connect(func() -> void: closed.emit())
	bottom.add_child(_close_button)


func _small_button(text: String) -> Button:
	var b: Button = hud._button(text)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 14)
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb: StyleBoxFlat = b.get_theme_stylebox(st).duplicate()
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		b.add_theme_stylebox_override(st, sb)
	b.focus_mode = Control.FOCUS_NONE
	return b


func _build_book() -> void:
	_book = PanelContainer.new()
	_book.add_theme_stylebox_override("panel", hud._style(Color("1d1a14"), 12, 14, 14, Color("6b5532"), 2))
	_book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.visible = false
	_row.add_child(_book)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(box)
	box.add_child(_ignore(hud._label("Recipe book", 20)))
	box.add_child(_ignore(hud._label("Click a recipe to lay it\nout on the grid.", 12, hud.INK_DIM)))
	_book_grid = GridContainer.new()
	_book_grid.columns = BOOK_COLS
	_book_grid.add_theme_constant_override("h_separation", GAP)
	_book_grid.add_theme_constant_override("v_separation", GAP)
	_book_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book_grid.custom_minimum_size = Vector2(BOOK_COLS * (SLOT + GAP) - GAP, BOOK_ROWS * (SLOT + GAP) - GAP)
	box.add_child(_book_grid)
	var pages := HBoxContainer.new()
	pages.add_theme_constant_override("separation", 8)
	pages.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(pages)
	_prev_button = _small_button("<")
	_prev_button.pressed.connect(func() -> void: page_turned.emit(-1))
	pages.add_child(_prev_button)
	_page_label = _ignore(hud._label("1 / 1", 14, hud.INK_DIM)) as Label
	_page_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pages.add_child(_page_label)
	_next_button = _small_button(">")
	_next_button.pressed.connect(func() -> void: page_turned.emit(1))
	pages.add_child(_next_button)


func _cycle_tap() -> void:
	tap_mode = (tap_mode + 1) % 3
	_tap_button.text = ["Tap: move", "Tap: half / one", "Tap: quick move"][tap_mode]


func set_modes(touch: bool, pad: bool) -> void:
	touch_mode = touch
	pad_mode = pad
	_tap_button.visible = touch and not pad
	if pad and hud.pad != null:
		var p = hud.pad
		_help.text = "%s pick up / put down   %s half or one   %s quick move   %s recipe book   %s back" % [p.label(JOY_BUTTON_A), p.label(JOY_BUTTON_X), p.label(JOY_BUTTON_Y), p.label(JOY_BUTTON_LEFT_SHOULDER), p.label(JOY_BUTTON_B)]
	elif touch:
		_help.text = "Tap to pick up and put down, or drag a stack to a slot. Tap outside to drop it."
	else:
		_help.text = "Drag or click stacks. Right-click: half / one. Shift-click: quick move. Double-click: gather. Click outside to drop."
	_refresh_pad()


# ---------------------------------------------------------------- render

## Draws everything from the game's state (see game.gd _inv_state).
func render(st: Dictionary) -> void:
	state = st
	panels.clear()
	for parent in [_top, _pack, _hotbar, _book_grid]:
		for c in parent.get_children():
			parent.remove_child(c)
			c.queue_free()
	var mode: String = st.get("mode", "inv")
	_title.text = {"inv": "Inventory", "table": "Workbench", "furnace": "Furnace"}[mode]
	var slots: Array = st["slots"]
	match mode:
		"inv":
			_render_equipment(st)
			var sp := Control.new()
			sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_top.add_child(sp)
			_top.add_child(_craft_area(st, 2))
		"table":
			_top.alignment = BoxContainer.ALIGNMENT_CENTER
			_top.add_child(_craft_area(st, 3))
		"furnace":
			_top.alignment = BoxContainer.ALIGNMENT_CENTER
			_top.add_child(_furnace_area(st))
	if mode == "inv":
		_top.alignment = BoxContainer.ALIGNMENT_BEGIN
	for i in range(9, slots.size()):
		_pack.add_child(_slot(i, slots[i]))
	for i in 9:
		_hotbar.add_child(_slot(i, slots[i], str(i + 1)))
	panels[-1] = _bin
	_bin.add_theme_stylebox_override("panel", hud._style(Color(0.35, 0.12, 0.1, 0.85), 6, 0, 0, Color.WHITE if pad_mode and pad_slot == -1 else hud.DANGER, 3 if pad_mode and pad_slot == -1 else 2))
	_render_book(st)
	for c in _cursor.get_children():
		_cursor.remove_child(c)
		c.queue_free()
	var cur = st.get("cursor")
	_cursor.visible = cur != null
	if cur != null:
		_add_stack(_cursor, cur)
	_refresh_pad()


func _render_equipment(st: Dictionary) -> void:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", GAP)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var armor: Array = st["armor"]
	for j in 4:
		col.add_child(_slot(100 + j, armor[j]))
	_top.add_child(col)
	_doll = Doll.new()
	var colors := []
	for j in 4:
		colors.append(null if armor[j] == null else st["items"][armor[j]["id"]]["color"])
	_doll.armor = colors
	_doll.points = int(st.get("armor_points", 0))
	_top.add_child(_doll)
	var col2 := VBoxContainer.new()
	col2.add_theme_constant_override("separation", GAP)
	col2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col2.alignment = BoxContainer.ALIGNMENT_END
	col2.add_child(_slot(104, st["shield"]))
	_top.add_child(col2)


## The crafting grid (2 or 3 wide), an arrow and the output slot.
func _craft_area(st: Dictionary, w: int) -> Control:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 6)
	box.add_child(_ignore(hud._label("Crafting", 13, hud.ACCENT)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(row)
	var g := GridContainer.new()
	g.columns = w
	g.add_theme_constant_override("h_separation", GAP)
	g.add_theme_constant_override("v_separation", GAP)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grid: Array = st["grid"]
	var ghost: Array = st.get("ghost", [])
	for y in w:
		for x in w:
			var i := y * 3 + x
			var p := _slot(200 + i, grid[i])
			if grid[i] == null and ghost.size() == 9 and ghost[i] != "":
				var gi: Control = hud.make_icon(ghost[i], st["items"][ghost[i]])
				gi.position = Vector2(7, 7)
				gi.modulate = Color(1, 1, 1, 0.3)
				p.add_child(gi)
			g.add_child(p)
	row.add_child(g)
	row.add_child(_arrow(-1.0))
	var out := _slot(300, st.get("output"), "", true)
	out.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(out)
	return box


func _furnace_area(st: Dictionary) -> Control:
	var f: Dictionary = st["furnace"]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(_slot(400, f.get("in")))
	var flame := Flame.new()
	flame.value = float(f.get("burn", 0.0))
	col.add_child(flame)
	col.add_child(_slot(401, f.get("fuel")))
	row.add_child(col)
	row.add_child(_arrow(float(f.get("cook", 0.0))))
	var out := _slot(402, f.get("out"), "", true)
	out.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(out)
	return row


## A fire that burns down as the fuel does.
class Flame extends Control:
	var value := 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(50, 34)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(size.x / 2.0, size.y - 4.0)
		var pts := PackedVector2Array([c + Vector2(-12, 0), c + Vector2(-10, -14), c + Vector2(-4, -10), c + Vector2(0, -26), c + Vector2(5, -12), c + Vector2(10, -16), c + Vector2(12, 0)])
		draw_colored_polygon(pts, Color(1, 1, 1, 0.12))
		if value > 0.0:
			var h := 26.0 * value
			var lit := PackedVector2Array()
			for p in pts:
				lit.append(Vector2(p.x, maxf(p.y, c.y - h)))
			draw_colored_polygon(lit, Color("ff9a3a"))


## The arrow from the grid to the output; for a furnace it fills up as
## the item cooks (value 0..1), or -1 for a plain arrow.
class Arrow extends Control:
	var value := -1.0

	func _init() -> void:
		custom_minimum_size = Vector2(40, 30)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var y := size.y / 2.0
		var body := Rect2(2, y - 5, 24, 10)
		var head := PackedVector2Array([Vector2(26, y - 12), Vector2(38, y), Vector2(26, y + 12)])
		draw_rect(body, Color(1, 1, 1, 0.25))
		draw_colored_polygon(head, Color(1, 1, 1, 0.25))
		if value > 0.0:
			var w := 36.0 * value
			draw_rect(Rect2(2, y - 5, minf(24.0, w), 10), Color.WHITE)
			if w > 24.0:
				var t := (w - 24.0) / 12.0
				draw_colored_polygon(PackedVector2Array([Vector2(26, y - 12 * (1.0 - t)), Vector2(26 + 12 * t, y), Vector2(26, y + 12 * (1.0 - t))]), Color.WHITE)
				draw_colored_polygon(PackedVector2Array([Vector2(26, y - 12), Vector2(26 + 12 * t, y - 12 * (1.0 - t)), Vector2(26 + 12 * t, y + 12 * (1.0 - t)), Vector2(26, y + 12)]), Color.WHITE)


func _arrow(v: float) -> Control:
	var a := Arrow.new()
	a.value = v
	return a


func _render_book(st: Dictionary) -> void:
	var open: bool = st.get("book_open", false) and st.get("mode", "inv") != "furnace"
	_book.visible = open
	_book_button.visible = st.get("mode", "inv") != "furnace"
	_book_button.text = "Hide recipes" if open else "Recipe book"
	if not open:
		return
	var book: Array = st.get("book", [])
	var pages := maxi(1, ceili(book.size() / float(BOOK_PAGE)))
	var page := clampi(int(st.get("book_page", 0)), 0, pages - 1)
	_page_label.text = "%d / %d" % [page + 1, pages]
	for k in range(page * BOOK_PAGE, mini(book.size(), (page + 1) * BOOK_PAGE)):
		var e: Dictionary = book[k]
		var bg := Color(0.2, 0.42, 0.2, 0.9) if e["ok"] else (Color(0.42, 0.18, 0.16, 0.85) if e["fits"] else Color(0.2, 0.2, 0.2, 0.7))
		var p := Panel.new()
		p.custom_minimum_size = Vector2(SLOT, SLOT)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.set_meta("bg", bg)
		p.add_theme_stylebox_override("panel", hud._style(bg, 6, 0, 0, hud.EDGE, 2))
		var icon: Control = hud.make_icon(e["id"], e["item"])
		icon.position = Vector2(7, 7)
		if not e["fits"]:
			icon.modulate = Color(1, 1, 1, 0.45)
		p.add_child(icon)
		if int(e["n"]) > 1:
			_count(p, int(e["n"]))
		panels[1000 + k] = p
		_book_grid.add_child(p)
	panels[NAV_PREV] = _prev_button
	panels[NAV_NEXT] = _next_button


## One square: the item's icon and how many.
func _slot(i: int, s, number := "", big := false) -> Panel:
	var p := Panel.new()
	var sz := SLOT + (8 if big else 0)
	p.custom_minimum_size = Vector2(sz, sz)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if number != "":
		var key := _ignore(hud._label(number, 10, hud.INK_DIM)) as Label
		key.position = Vector2(4, 0)
		p.add_child(key)
	if s == null and EQUIP_HINT.has(i):
		var hint := _ignore(hud._label(EQUIP_HINT[i], 11, Color(1, 1, 1, 0.28))) as Label
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hint.size = Vector2(sz, sz)
		p.add_child(hint)
	if s != null:
		_add_stack(p, s, Vector2(7, 7) + Vector2(4, 4) * (1 if big else 0))
	panels[i] = p
	return p


func _add_stack(p: Control, s, at := Vector2(7, 7)) -> void:
	var items: Dictionary = state["items"]
	var icon: Control = hud.make_icon(s["id"], items[s["id"]])
	icon.position = at
	p.add_child(icon)
	var n: int = s["n"]
	if n > 1:
		_count(p, n, at - Vector2(7, 7))


func _count(p: Control, n: int, off := Vector2.ZERO) -> void:
	var cl := _ignore(hud._label(str(n), 13)) as Label
	cl.position = Vector2(18, 29) + off
	cl.size = Vector2(28, 18)
	cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	cl.add_theme_constant_override("outline_size", 4)
	p.add_child(cl)


## Outlines the slot under the mouse, or the one the controller is on.
func _refresh_pad() -> void:
	var hover := _hovered if not pad_mode else pad_slot
	for i in panels:
		var p = panels[i]
		if not (p is Panel) or not is_instance_valid(p) or i == -1:
			continue
		var on: bool = i == hover
		var bg: Color = p.get_meta("bg") if p.has_meta("bg") else (Color(0.12, 0.15, 0.13, 0.95) if i != 300 and i != 402 else Color(0.16, 0.2, 0.15, 0.95))
		if on and not pad_mode:
			bg = bg.lightened(0.18)
		p.add_theme_stylebox_override("panel", hud._style(bg, 6, 0, 0, Color.WHITE if on and pad_mode else hud.EDGE, 3 if on and pad_mode else 2))
	if is_instance_valid(_bin):
		var on_bin: bool = pad_mode and pad_slot == -1
		_bin.add_theme_stylebox_override("panel", hud._style(Color(0.35, 0.12, 0.1, 0.85), 6, 0, 0, Color.WHITE if on_bin else hud.DANGER, 3 if on_bin else 2))
	for b in [[_book_button, NAV_BOOK], [_prev_button, NAV_PREV], [_next_button, NAV_NEXT], [_close_button, NAV_CLOSE]]:
		var btn: Button = b[0]
		btn.modulate = Color(1.25, 1.25, 1.25) if pad_mode and pad_slot == b[1] else Color.WHITE
	_update_tip()


# ---------------------------------------------------------------- mouse and touch

var _hovered := -99
var _last_press_t := 0
var _last_press_i := -99


## The slot (or recipe) under a point on the screen, -2 outside the
## panels, or -99 on the panels but not on a slot.
func slot_at(p: Vector2) -> int:
	for i in panels:
		var c = panels[i]
		if i < -1 or not is_instance_valid(c) or not c.is_visible_in_tree():
			continue
		if (c as Control).get_global_rect().has_point(p):
			return i
	if _main.get_global_rect().has_point(p) or (_book.visible and _book.get_global_rect().has_point(p)):
		return -99
	return -2


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion:
		var over := slot_at(ev.position + get_global_rect().position)
		if over != _hovered:
			_hovered = over
			_refresh_pad()
		if _press_i != -99 and (ev as InputEventMouseMotion).button_mask != 0:
			_moved = true
			if _had_cursor and over >= 0 and over < 300 and not _drag.has(over):
				_drag.append(over)
		return
	if not (ev is InputEventMouseButton):
		return
	var mb := ev as InputEventMouseButton
	if mb.button_index != MOUSE_BUTTON_LEFT and mb.button_index != MOUSE_BUTTON_RIGHT:
		return
	accept_event()
	var at := slot_at(mb.position + get_global_rect().position)
	var button := mb.button_index
	var shift := mb.shift_pressed
	if touch_mode and mb.device == InputEvent.DEVICE_ID_EMULATION and button == MOUSE_BUTTON_LEFT:
		if tap_mode == 1:
			button = MOUSE_BUTTON_RIGHT
		elif tap_mode == 2:
			shift = true
	if mb.pressed:
		_press(at, button, shift, mb.double_click)
	else:
		_release(at)


func _press(at: int, button: int, shift: bool, double: bool) -> void:
	_press_i = -99
	_drag.clear()
	_moved = false
	if at == -99:
		return
	if at >= 1000:
		recipe_pressed.emit(at - 1000, shift)
		return
	if at == -2:
		if state.get("cursor") != null:
			slot_pressed.emit(-2, button, false)
		return
	var holding: bool = state.get("cursor") != null
	var now := Time.get_ticks_msec()
	if (double or (now - _last_press_t < 350 and _last_press_i == at)) and holding and button == MOUSE_BUTTON_LEFT and not shift and at >= 0:
		_last_press_t = 0
		slot_gather.emit(at)
		return
	_last_press_t = now
	_last_press_i = at
	if shift or at == -1 or at == 300 or at == 402 or not holding:
		# Picks up straight away (or quick moves): a drag then carries it.
		slot_pressed.emit(at, button, shift)
		_press_i = at
		_press_button = button
		_had_cursor = false
		if shift:
			_press_i = -99
		return
	# Holding a stack: wait to see if this is a click or a drag across slots.
	_press_i = at
	_press_button = button
	_had_cursor = true
	_drag.append(at)


func _release(at: int) -> void:
	var from := _press_i
	_press_i = -99
	if from == -99:
		return
	if _had_cursor:
		if _drag.size() > 1:
			slots_spread.emit(_drag.duplicate(), _press_button)
		else:
			slot_pressed.emit(from, _press_button, false)
	elif _moved and at != from and at != -99 and at < 1000 and state.get("cursor") != null:
		# Dragged a stack from one slot and let go on another: put it there.
		slot_pressed.emit(at, MOUSE_BUTTON_LEFT, false)
	_drag.clear()


func _update_tip() -> void:
	var i := pad_slot if pad_mode else _hovered
	var text := ""
	if state.is_empty():
		_tip.visible = false
		return
	var items: Dictionary = state["items"]
	if i >= 1000:
		var book: Array = state.get("book", [])
		if i - 1000 < book.size():
			text = book[i - 1000]["tip"]
	elif state.get("cursor") == null:
		var s = _stack_at(i)
		if s != null:
			text = items[s["id"]]["name"]
			var it: Dictionary = items[s["id"]]
			if it.has("def"):
				text += "\n+%d armour" % int(it["def"])
			elif it.has("damage"):
				text += "\n%d attack damage" % int(it["damage"])
			elif it.has("shield"):
				text += "\nShield: hold to block"
	_tip_label.text = text
	_tip.visible = text != ""
	if _tip.visible:
		_tip.reset_size()
		var p = panels.get(i)
		var at := get_viewport().get_mouse_position() + Vector2(16, 12)
		if pad_mode and p != null and is_instance_valid(p):
			at = (p as Control).get_global_rect().end + Vector2(4, -10)
		at.x = minf(at.x, size.x - _tip.size.x - 4)
		at.y = minf(at.y, size.y - _tip.size.y - 4)
		_tip.global_position = at


func _stack_at(i: int) -> Variant:
	if i >= 0 and i < 36:
		return state["slots"][i]
	if i >= 100 and i <= 103:
		return state["armor"][i - 100]
	if i == 104:
		return state["shield"]
	if i >= 200 and i < 209:
		return state["grid"][i - 200]
	if i == 300:
		return state.get("output")
	if i >= 400 and i <= 402:
		return state["furnace"].get(["in", "fuel", "out"][i - 400])
	return null


func _process(_dt: float) -> void:
	if not visible:
		return
	if _cursor.visible:
		var p = panels.get(pad_slot) if pad_mode else null
		if p != null and is_instance_valid(p):
			_cursor.global_position = (p as Control).global_position + Vector2(18, -18)
		else:
			_cursor.global_position = get_viewport().get_mouse_position() - Vector2(25, 25)
	if _tip.visible and not pad_mode:
		_update_tip()


# ---------------------------------------------------------------- controller

## Moves the controller's selection to the nearest slot in a direction.
func nav(d: Vector2i) -> void:
	var nav_list := panels.duplicate()
	if _book_button.visible:
		nav_list[NAV_BOOK] = _book_button
	nav_list[NAV_CLOSE] = _close_button
	var cur = nav_list.get(pad_slot)
	if cur == null or not is_instance_valid(cur):
		pad_slot = 0
		_refresh_pad()
		return
	var from: Vector2 = (cur as Control).get_global_rect().get_center()
	var dir := Vector2(d)
	var best := pad_slot
	var best_score := INF
	for i in nav_list:
		var c = nav_list[i]
		if i == pad_slot or not is_instance_valid(c) or not (c as Control).is_visible_in_tree():
			continue
		var r: Rect2 = (c as Control).get_global_rect()
		var to := r.get_center() - from
		var along := to.dot(dir)
		if along < 8.0:
			continue
		var across := absf(to.dot(Vector2(-dir.y, dir.x)))
		var score := along + across * 2.5
		if score < best_score:
			best_score = score
			best = i
	pad_slot = best
	_refresh_pad()


## The controller's A (left), X (right) or Y (shift) on the selection.
func pad_press(button: int, shift: bool) -> void:
	match pad_slot:
		NAV_BOOK:
			book_toggled.emit()
		NAV_PREV:
			page_turned.emit(-1)
		NAV_NEXT:
			page_turned.emit(1)
		NAV_CLOSE:
			closed.emit()
		_:
			if pad_slot >= 1000:
				recipe_pressed.emit(pad_slot - 1000, shift)
			else:
				slot_pressed.emit(pad_slot, button, shift)
