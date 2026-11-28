extends Node3D
## Visual effects: bits of block when one breaks, dust when you land or run,
## a trail behind sword swings, sparks when a blow lands, a puff when a
## Thornling is beaten, splashes, wind streaks while gliding, and life in
## the air: pollen and drifting leaves by day, fireflies at night, dust
## motes in caves. All CPU particles, so they work on every renderer.

var game
## false on phone graphics: fewer, simpler effects.
var full := true

var _burst_pool: Array = []
var _burst_i := 0
var _cube: BoxMesh
var _quad: QuadMesh
var _soft_mat: StandardMaterial3D
var _glow_mat: StandardMaterial3D
var _chunk_mat: StandardMaterial3D
var _ambient: CPUParticles3D
var _fireflies: CPUParticles3D
var _motes: CPUParticles3D
var _streaks: CPUParticles3D
var _trail: MeshInstance3D
var _trail_mesh: ImmediateMesh
var _trail_pts: Array = []
var _run_t := 0.0

const POOL := 14


func _ready() -> void:
	_cube = BoxMesh.new()
	_cube.size = Vector3(0.11, 0.11, 0.11)
	_chunk_mat = StandardMaterial3D.new()
	_chunk_mat.vertex_color_use_as_albedo = true
	_chunk_mat.roughness = 0.9
	_cube.material = _chunk_mat
	_soft_mat = _billboard_mat(_soft_tex(), false)
	_glow_mat = _billboard_mat(_soft_tex(), true)
	_quad = QuadMesh.new()
	_quad.size = Vector2(0.5, 0.5)
	_quad.material = _soft_mat
	for i in POOL:
		var p := CPUParticles3D.new()
		p.emitting = false
		p.one_shot = true
		p.explosiveness = 0.95
		p.local_coords = false
		add_child(p)
		_burst_pool.append(p)
	_ambient = _make_ambient()
	_fireflies = _make_fireflies()
	_motes = _make_motes()
	_streaks = _make_streaks()
	_trail_mesh = ImmediateMesh.new()
	_trail = MeshInstance3D.new()
	_trail.mesh = _trail_mesh
	_trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var tm := StandardMaterial3D.new()
	tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	tm.cull_mode = BaseMaterial3D.CULL_DISABLED
	tm.vertex_color_use_as_albedo = true
	tm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_trail.material_override = tm
	add_child(_trail)


static func _soft_tex() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.4, Color(1, 1, 1, 0.55))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 32
	gt.height = 32
	return gt


static func _billboard_mat(tex: Texture2D, glow: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if glow:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m


func _next_burst() -> CPUParticles3D:
	var p: CPUParticles3D = _burst_pool[_burst_i]
	_burst_i = (_burst_i + 1) % POOL
	p.emitting = false
	p.restart()
	return p


func _fade(c: Color) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, c)
	g.set_color(1, Color(c, 0.0))
	return g


## Bits of block flying out when it breaks (or while you dig, small = true).
func block_bits(at: Vector3, color: Color, small := false) -> void:
	var p := _next_burst()
	p.mesh = _cube
	p.amount = (5 if small else 16) if full else (3 if small else 8)
	p.lifetime = 0.9
	p.position = at
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.35, 0.35, 0.35)
	p.direction = Vector3(0, 1, 0)
	p.spread = 70.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 3.5 if not small else 2.0
	p.gravity = Vector3(0, -14, 0)
	p.angular_velocity_min = -360.0
	p.angular_velocity_max = 360.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.3
	var sc := Curve.new()
	sc.add_point(Vector2(0, 1))
	sc.add_point(Vector2(0.75, 1))
	sc.add_point(Vector2(1, 0))
	p.scale_amount_curve = sc
	p.color = color
	p.color_ramp = null
	p.emitting = true


## A puff of dust (landing, running, a block pushed).
func dust(at: Vector3, color: Color, amount := 10, speed := 1.6) -> void:
	var p := _next_burst()
	p.mesh = _quad
	p.amount = amount if full else maxi(3, amount / 2)
	p.lifetime = 0.8
	p.position = at
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = 0.35
	p.emission_ring_inner_radius = 0.1
	p.emission_ring_height = 0.05
	p.direction = Vector3(0, 0.4, 0)
	p.spread = 80.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, 0.6, 0)
	p.damping_min = 2.0
	p.damping_max = 3.0
	p.angular_velocity_min = 0.0
	p.angular_velocity_max = 0.0
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.5))
	sc.add_point(Vector2(1, 1.6))
	p.scale_amount_curve = sc
	p.color = Color.WHITE
	p.color_ramp = _fade(Color(color, 0.55))
	p.emitting = true


## Sparks where a blow lands; gold = true for a perfect shield block.
func sparks(at: Vector3, gold := false) -> void:
	var p := _next_burst()
	p.mesh = _quad
	var qm := QuadMesh.new()
	qm.size = Vector2(0.16, 0.16)
	qm.material = _glow_mat
	p.mesh = qm
	p.amount = 18 if full else 8
	p.lifetime = 0.45
	p.position = at
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.15
	p.direction = Vector3(0, 1, 0)
	p.spread = 180.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 7.0
	p.gravity = Vector3(0, -9, 0)
	p.damping_min = 4.0
	p.damping_max = 6.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	p.scale_amount_curve = null
	p.color = Color.WHITE
	p.color_ramp = _fade(Color(1.6, 1.2, 0.5) if gold else Color(1.4, 1.3, 1.1))
	p.emitting = true


## A burst of leaves and green light when a Thornling is beaten.
func defeat(at: Vector3) -> void:
	dust(at + Vector3(0, 0.2, 0), Color(0.75, 0.85, 0.6), 18, 2.6)
	var p := _next_burst()
	p.mesh = _cube
	p.amount = 14 if full else 6
	p.lifetime = 1.1
	p.position = at + Vector3(0, 0.4, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.3
	p.direction = Vector3(0, 1, 0)
	p.spread = 60.0
	p.initial_velocity_min = 2.5
	p.initial_velocity_max = 5.0
	p.gravity = Vector3(0, -10, 0)
	p.angular_velocity_min = -400.0
	p.angular_velocity_max = 400.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	p.scale_amount_curve = null
	p.color = Color("5e7a3a")
	p.color_ramp = null
	p.emitting = true


## A splash where you hit the water.
func splash(at: Vector3) -> void:
	var p := _next_burst()
	p.mesh = _quad
	p.amount = 22 if full else 10
	p.lifetime = 0.9
	p.position = at
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	p.emission_ring_axis = Vector3.UP
	p.emission_ring_radius = 0.4
	p.emission_ring_inner_radius = 0.2
	p.emission_ring_height = 0.05
	p.direction = Vector3(0, 1, 0)
	p.spread = 25.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 5.5
	p.gravity = Vector3(0, -14, 0)
	p.damping_min = 0.0
	p.damping_max = 0.5
	p.scale_amount_min = 0.3
	p.scale_amount_max = 0.7
	p.scale_amount_curve = null
	p.color = Color.WHITE
	p.color_ramp = _fade(Color(0.85, 0.95, 1.0, 0.85))
	p.emitting = true


## The sword's path through the air: call each frame with the blade's tip
## and base while swinging; it fades on its own.
func trail_point(tip: Vector3, base: Vector3, color: Color) -> void:
	_trail_pts.append([tip, base, 1.0, color])
	if _trail_pts.size() > 14:
		_trail_pts.pop_front()


func _update_trail(dt: float) -> void:
	for pt in _trail_pts:
		pt[2] -= dt * 4.5
	while not _trail_pts.is_empty() and _trail_pts[0][2] <= 0.0:
		_trail_pts.pop_front()
	_trail_mesh.clear_surfaces()
	if _trail_pts.size() < 2:
		return
	_trail_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for pt in _trail_pts:
		var a: float = clampf(pt[2], 0.0, 1.0)
		var c: Color = pt[3]
		_trail_mesh.surface_set_color(Color(c.r, c.g, c.b, a * 0.55))
		_trail_mesh.surface_add_vertex(pt[0])
		_trail_mesh.surface_set_color(Color(c.r, c.g, c.b, 0.0))
		_trail_mesh.surface_add_vertex(pt[1])
	_trail_mesh.surface_end()


func _make_ambient() -> CPUParticles3D:
	# Pollen and the odd leaf drifting on the breeze around you.
	var p := CPUParticles3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.06, 0.06)
	qm.material = _glow_mat
	p.mesh = qm
	p.amount = 60
	p.lifetime = 7.0
	p.preprocess = 7.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(18, 5, 18)
	p.direction = Vector3(1, 0.1, 0.4)
	p.spread = 30.0
	p.initial_velocity_min = 0.3
	p.initial_velocity_max = 0.9
	p.gravity = Vector3(0, -0.02, 0)
	p.color = Color.WHITE
	p.color_ramp = _pulse(Color(1.0, 0.95, 0.7, 0.55))
	add_child(p)
	return p


func _make_fireflies() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.14, 0.14)
	qm.material = _glow_mat
	p.mesh = qm
	p.amount = 40
	p.lifetime = 6.0
	p.preprocess = 6.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(16, 2.5, 16)
	p.direction = Vector3(0, 1, 0)
	p.spread = 180.0
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.5
	p.gravity = Vector3.ZERO
	p.orbit_velocity_min = 0.0
	p.color = Color.WHITE
	p.color_ramp = _pulse(Color(1.6, 1.8, 0.5, 1.0))
	p.emitting = false
	add_child(p)
	return p


func _make_motes() -> CPUParticles3D:
	# Dust hanging in the air underground.
	var p := CPUParticles3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.05, 0.05)
	qm.material = _glow_mat
	p.mesh = qm
	p.amount = 50
	p.lifetime = 8.0
	p.preprocess = 8.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(9, 4, 9)
	p.direction = Vector3(0, 1, 0)
	p.spread = 180.0
	p.initial_velocity_min = 0.02
	p.initial_velocity_max = 0.15
	p.gravity = Vector3.ZERO
	p.color = Color.WHITE
	p.color_ramp = _pulse(Color(0.9, 0.85, 0.7, 0.35))
	p.emitting = false
	add_child(p)
	return p


func _make_streaks() -> CPUParticles3D:
	# Wind rushing past while gliding.
	var p := CPUParticles3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.03, 0.9)
	var m := _billboard_mat(_soft_tex(), true)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	qm.material = m
	p.mesh = qm
	p.amount = 24
	p.lifetime = 0.6
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 2.2
	p.particle_flag_align_y = true
	p.direction = Vector3(0, 0, 1)
	p.spread = 5.0
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 20.0
	p.gravity = Vector3.ZERO
	p.color = Color.WHITE
	p.color_ramp = _pulse(Color(1, 1, 1, 0.22))
	p.emitting = false
	add_child(p)
	return p


func _pulse(c: Color) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color(c, 0.0))
	g.set_color(1, Color(c, 0.0))
	g.add_point(0.25, c)
	g.add_point(0.75, c)
	return g


## Called every frame by the game.
func update(dt: float, pos: Vector3, vel: Vector3, night: float, underground: bool, gliding: bool) -> void:
	_update_trail(dt)
	var open := not underground
	_ambient.position = pos + Vector3(0, 2, 0)
	_ambient.emitting = full and open and night < 0.5
	_fireflies.position = pos + Vector3(0, 1.2, 0)
	_fireflies.emitting = full and open and night > 0.5 and pos.y < 40.0
	_motes.position = pos + Vector3(0, 1.5, 0)
	_motes.emitting = full and underground
	_streaks.emitting = gliding and vel.length() > 4.0
	if _streaks.emitting:
		var f := vel.normalized()
		_streaks.position = pos + Vector3(0, 1.0, 0) + f * 3.0
		_streaks.direction = -f
	if game != null:
		var w: Vector3 = game.player.wind if game.player.get("wind") != null else Vector3.ZERO
		_ambient.direction = Vector3(1.0, 0.1, 0.4) + w * 0.2
