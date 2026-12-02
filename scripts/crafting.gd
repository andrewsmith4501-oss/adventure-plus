extends RefCounted
## Shaped crafting, like a block game: lay items out on a grid in the
## shape of a recipe. The pocket grid in your inventory is 2 by 2, so
## anything wider or taller needs the 3 by 3 grid of a workbench. Some
## recipes are shapeless: the items can go anywhere on the grid.
## Furnaces smelt one item at a time while they have fuel burning.

## Each recipe: "out" item, "n" made, and either "shape" (rows, where each
## letter is an item from "keys" and "." is an empty square) or
## "shapeless" (a list of items). "unlock" names a quest step that has to
## be done first; "once" means you only ever need one.
const RECIPES := [
	{"out": "planks", "n": 4, "shapeless": ["log"]},
	{"out": "stick", "n": 4, "shape": ["P", "P"], "keys": {"P": "planks"}},
	{"out": "workbench", "n": 1, "shape": ["PP", "PP"], "keys": {"P": "planks"}},
	{"out": "lantern", "n": 2, "shape": ["G", "k"], "keys": {"G": "skyglass", "k": "stick"}},
	{"out": "lantern", "n": 2, "shape": ["c", "k"], "keys": {"c": "coal", "k": "stick"}},
	{"out": "thatch", "n": 2, "shape": ["LL", "LL"], "keys": {"L": "leaves"}},
	{"out": "bricks", "n": 4, "shape": ["SS", "SS"], "keys": {"S": "stone"}},
	{"out": "vent", "n": 1, "shape": ["SG", "SS"], "keys": {"S": "stone", "G": "skyglass"}, "unlock": "vent_recipe"},
	# Tools and weapons: a workbench's grid.
	{"out": "wsword", "n": 1, "shape": ["P", "P", "k"], "keys": {"P": "planks", "k": "stick"}},
	{"out": "ssword", "n": 1, "shape": ["S", "S", "k"], "keys": {"S": "stone", "k": "stick"}},
	{"out": "isword", "n": 1, "shape": ["I", "I", "k"], "keys": {"I": "iron", "k": "stick"}},
	{"out": "sunsword", "n": 1, "shape": [".U.", "IUI", ".k."], "keys": {"U": "sunstone", "I": "iron", "k": "stick"}},
	{"out": "spick", "n": 1, "shape": ["SSS", ".k.", ".k."], "keys": {"S": "stone", "k": "stick"}},
	{"out": "ipick", "n": 1, "shape": ["III", ".k.", ".k."], "keys": {"I": "iron", "k": "stick"}},
	{"out": "waxe", "n": 1, "shape": ["PP", "Pk", ".k"], "keys": {"P": "planks", "k": "stick"}},
	{"out": "saxe", "n": 1, "shape": ["SS", "Sk", ".k"], "keys": {"S": "stone", "k": "stick"}},
	{"out": "iaxe", "n": 1, "shape": ["II", "Ik", ".k"], "keys": {"I": "iron", "k": "stick"}},
	{"out": "wshield", "n": 1, "shape": ["PkP", "PPP", ".P."], "keys": {"P": "planks", "k": "stick"}},
	{"out": "ishield", "n": 1, "shape": ["IPI", "III", ".I."], "keys": {"I": "iron", "P": "planks"}},
	{"out": "glider", "n": 1, "shape": ["LLL", "LkL", "k.k"], "keys": {"L": "leaves", "k": "stick"}, "once": true},
	# Building.
	{"out": "furnace", "n": 1, "shape": ["SSS", "S.S", "SSS"], "keys": {"S": "stone"}},
	{"out": "ladder", "n": 3, "shape": ["k.k", "kkk", "k.k"], "keys": {"k": "stick"}, "unlock": "wren_recipes"},
	{"out": "spring", "n": 1, "shape": [".G.", "PPP"], "keys": {"G": "skyglass", "P": "planks"}, "unlock": "wren_recipes"},
	# Armour: a helmet, a chestplate, leggings and boots of each material.
	{"out": "hhelm", "n": 1, "shape": ["XXX", "X.X"], "keys": {"X": "hide"}},
	{"out": "hchest", "n": 1, "shape": ["X.X", "XXX", "XXX"], "keys": {"X": "hide"}},
	{"out": "hlegs", "n": 1, "shape": ["XXX", "X.X", "X.X"], "keys": {"X": "hide"}},
	{"out": "hboots", "n": 1, "shape": ["X.X", "X.X"], "keys": {"X": "hide"}},
	{"out": "ihelm", "n": 1, "shape": ["XXX", "X.X"], "keys": {"X": "iron"}},
	{"out": "ichest", "n": 1, "shape": ["X.X", "XXX", "XXX"], "keys": {"X": "iron"}},
	{"out": "ilegs", "n": 1, "shape": ["XXX", "X.X", "X.X"], "keys": {"X": "iron"}},
	{"out": "iboots", "n": 1, "shape": ["X.X", "X.X"], "keys": {"X": "iron"}},
	{"out": "uhelm", "n": 1, "shape": ["XXX", "X.X"], "keys": {"X": "sunstone"}},
	{"out": "uchest", "n": 1, "shape": ["X.X", "XXX", "XXX"], "keys": {"X": "sunstone"}},
	{"out": "ulegs", "n": 1, "shape": ["XXX", "X.X", "X.X"], "keys": {"X": "sunstone"}},
	{"out": "uboots", "n": 1, "shape": ["X.X", "X.X"], "keys": {"X": "sunstone"}},
]

## What a furnace turns each item into.
const SMELT := {"iron_ore": "iron", "meat": "roast", "log": "coal"}
## Seconds one of each fuel burns for (one item takes SMELT_TIME).
const FUEL := {"coal": 32.0, "log": 6.0, "planks": 6.0, "stick": 2.0, "workbench": 6.0, "ladder": 2.0}
const SMELT_TIME := 4.0


## The width and height of a recipe's shape.
static func size_of(r: Dictionary) -> Vector2i:
	if r.has("shapeless"):
		var n: int = r["shapeless"].size()
		return Vector2i(mini(n, 2), (n + 1) / 2)
	var rows: Array = r["shape"]
	return Vector2i(String(rows[0]).length(), rows.size())


## True if the recipe fits on a grid of this size (2 in your pocket, 3 at
## a workbench).
static func fits(r: Dictionary, grid_w: int) -> bool:
	var s := size_of(r)
	return s.x <= grid_w and s.y <= grid_w


## How many of each item one craft uses: {id: count}.
static func needs(r: Dictionary) -> Dictionary:
	var out := {}
	if r.has("shapeless"):
		for id in r["shapeless"]:
			out[id] = int(out.get(id, 0)) + 1
		return out
	var keys: Dictionary = r["keys"]
	for row in r["shape"]:
		for ch in String(row):
			if ch != ".":
				var id: String = keys[ch]
				out[id] = int(out.get(id, 0)) + 1
	return out


## The item id for each square of the recipe laid out from the top-left
## corner of a grid this wide (index row * 3 + column), or "" for empty.
static func layout(r: Dictionary) -> Array:
	var out := []
	out.resize(9)
	out.fill("")
	if r.has("shapeless"):
		var i := 0
		for id in r["shapeless"]:
			out[(i / 2) * 3 + i % 2] = id
			i += 1
		return out
	var keys: Dictionary = r["keys"]
	var rows: Array = r["shape"]
	for y in rows.size():
		var row := String(rows[y])
		for x in row.length():
			if row[x] != ".":
				out[y * 3 + x] = keys[row[x]]
	return out


## The recipe the items on the grid make, or {} if none. grid: 9 squares
## (row * 3 + column), each null or {"id", "n"}; grid_w is 2 or 3 (on a
## 2-wide grid the third row and column are not used). known: the
## recipes you may use.
static func match_grid(grid: Array, grid_w: int, known: Array) -> Dictionary:
	var x0 := 9
	var y0 := 9
	var x1 := -1
	var y1 := -1
	var ids := []
	for y in grid_w:
		for x in grid_w:
			var s = grid[y * 3 + x]
			if s == null:
				continue
			ids.append(s["id"])
			x0 = mini(x0, x)
			y0 = mini(y0, y)
			x1 = maxi(x1, x)
			y1 = maxi(y1, y)
	if ids.is_empty():
		return {}
	var w := x1 - x0 + 1
	var h := y1 - y0 + 1
	ids.sort()
	for r in known:
		if r.has("shapeless"):
			var want: Array = r["shapeless"].duplicate()
			want.sort()
			if want == ids:
				return r
			continue
		var rows: Array = r["shape"]
		if rows.size() != h or String(rows[0]).length() != w:
			continue
		# The shape, or its mirror image, as in most block games.
		for mirror in [false, true]:
			var ok := true
			for y in h:
				var row := String(rows[y])
				for x in w:
					var ch := row[(w - 1 - x) if mirror else x]
					var s = grid[(y0 + y) * 3 + x0 + x]
					if ch == ".":
						if s != null:
							ok = false
					elif s == null or s["id"] != r["keys"][ch]:
						ok = false
					if not ok:
						break
				if not ok:
					break
			if ok:
				return r
	return {}
