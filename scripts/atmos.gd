extends Node3D
## The sky, the sun and moon, the time of day, fog and the look of the
## picture (shadows, bloom, ambient occlusion, light shafts, colour grade).
##
## Three graphics levels:
##   "phone"  no shadows or post effects; the world works out its own light
##            (cheap, for phones).
##   "high"   the world is lit by the real sun with shadows, plus bloom and a
##            colour grade (every computer and web browser).
##   "ultra"  high plus 4-split shadows, screen-space ambient occlusion and
##            light shafts through volumetric fog (needs the Forward+
##            renderer, so not in a browser or on a phone).

const Art := preload("res://scripts/art.gd")

## 0..1 through the day: 0.25 sunrise, 0.5 noon, 0.75 sunset, 0/1 midnight.
var time_of_day := 0.34
## Seconds of daytime (sunrise to sunset); the night goes by faster.
var day_seconds := 1080.0
var night_speed := 2.6
## Set to false to stop the clock (tests and screenshots).
var clock_running := true

var env: Environment
var sun: DirectionalLight3D
var sky_mat: ShaderMaterial
var level := "high"
## 0 out in the open, 1 deep underground (set by the game).
var dark := 0.0
## Materials that want the sky colours and sun direction (water).
var listeners: Array = []
## The world's terrain materials (for the phone look's daylight colour).
var art: Art

## Sun elevation (sin of its angle above the horizon), from -1 to 1.
var sun_height := 1.0
var _sun_dir := Vector3.UP
var _cols := {}
var water_mat: ShaderMaterial
var _water_shaders := {}


func _ready() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_mat = ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = SKY_SHADER
	sky_mat.shader = sh
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_sky_affect = 0.0
	# Depth fog hides where the loaded world ends.
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 70.0
	env.fog_depth_end = 152.0
	env.fog_depth_curve = 1.3
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.light_energy = 0.9
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.2
	sun.shadow_blur = 1.0
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_fade_start = 0.85
	add_child(sun)
	apply(0.0)


static func renderer_is_forward() -> bool:
	return RenderingServer.get_current_rendering_method() == "forward_plus"


## The best level this computer can draw.
static func best_level() -> String:
	return "ultra" if renderer_is_forward() else "high"


func set_level(new_level: String) -> void:
	if new_level == "ultra" and not renderer_is_forward():
		new_level = "high"
	level = new_level
	var phone := level == "phone"
	var ultra := level == "ultra"
	if art != null:
		art.set_lit(not phone)
	_update_water()
	sun.shadow_enabled = not phone
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if ultra else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 150.0 if ultra else 80.0
	sun.directional_shadow_split_1 = 0.08 if ultra else 0.22
	sun.directional_shadow_split_2 = 0.22
	sun.directional_shadow_split_3 = 0.5
	RenderingServer.directional_shadow_atlas_set_size(4096 if ultra else 2048, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if ultra else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	# Tone mapping and grade: the lit looks are drawn in HDR.
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR if phone else Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0 if phone else 1.08
	env.tonemap_white = 6.0
	env.adjustment_enabled = not phone
	env.adjustment_saturation = 1.04
	env.adjustment_contrast = 1.06
	env.adjustment_brightness = 1.0
	env.glow_enabled = not phone
	env.glow_intensity = 0.55
	env.glow_strength = 1.0
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.05
	env.glow_hdr_scale = 2.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	for i in 7:
		env.set_glow_level(i, 1.0 if i in [1, 2, 3, 4] else 0.0)
	env.ssao_enabled = ultra
	env.ssao_radius = 1.4
	env.ssao_intensity = 1.6
	env.ssao_power = 1.4
	env.ssao_light_affect = 0.15
	env.ssil_enabled = false
	env.volumetric_fog_enabled = ultra
	env.volumetric_fog_density = 0.0045
	env.volumetric_fog_anisotropy = 0.7
	env.volumetric_fog_length = 90.0
	env.volumetric_fog_detail_spread = 2.0
	env.volumetric_fog_gi_inject = 0.0
	env.volumetric_fog_ambient_inject = 0.15
	env.volumetric_fog_sky_affect = 0.0
	env.volumetric_fog_temporal_reprojection_enabled = true
	apply(0.0)


## Time of day as "6:30 AM".
func clock_text() -> String:
	var mins := int(fposmod(time_of_day, 1.0) * 1440.0)
	var h := mins / 60
	var m := mins % 60
	var h12 := h % 12
	if h12 == 0:
		h12 = 12
	return "%d:%02d %s" % [h12, m, "AM" if h < 12 else "PM"]


func is_night() -> bool:
	return sun_height < -0.05


func update(dt: float) -> void:
	if clock_running:
		var daytime := time_of_day > 0.22 and time_of_day < 0.78
		var speed := 0.56 / day_seconds
		time_of_day = fposmod(time_of_day + dt * speed * (1.0 if daytime else night_speed), 1.0)
	apply(dt)


## Works out the sky, sun and fog for the current time of day.
func apply(_dt: float) -> void:
	var a := (time_of_day - 0.25) * TAU
	var s := Vector3(cos(a), sin(a) * 0.92, 0.42).normalized()
	_sun_dir = s
	sun_height = s.y
	var h := s.y
	# Colour keys from night through dawn to noon.
	var day_k := smoothstep(-0.02, 0.45, h)
	var gold := smoothstep(0.42, 0.04, h) * smoothstep(-0.2, 0.02, h)
	var night := smoothstep(0.02, -0.28, h)
	var top := Color("2f6fd6").lerp(Color("4d93ef"), day_k)
	top = top.lerp(Color("3a4f96"), gold * 0.5).lerp(Color("070d24"), night)
	var horizon := Color("cfe6ff").lerp(Color("ffb27a"), gold * 0.85).lerp(Color("1c2a52"), night)
	var ground := Color("8fb3cc").lerp(Color("b98a70"), gold * 0.6).lerp(Color("0c1428"), night)
	var sun_col := Color("fff1dc").lerp(Color("ff9a52"), gold)
	var moon_col := Color("9db4ff")
	_cols = {"top": top, "horizon": horizon, "ground": ground, "sun": sun_col}
	sky_mat.set_shader_parameter("top_color", top)
	sky_mat.set_shader_parameter("horizon_color", horizon)
	sky_mat.set_shader_parameter("ground_color", ground)
	sky_mat.set_shader_parameter("sun_dir", s)
	sky_mat.set_shader_parameter("sun_color", sun_col)
	sky_mat.set_shader_parameter("night", night)
	sky_mat.set_shader_parameter("clouds", 1.0)
	# One light: the sun by day, the moon (opposite the sun) by night.
	var sun_e := smoothstep(-0.03, 0.18, h)
	var moon_e := smoothstep(0.03, -0.18, h)
	var dirv := s if h >= 0.0 else -s
	sun.light_color = sun_col if h >= 0.0 else moon_col
	var energy := 1.15 * sun_e + 0.32 * moon_e
	if level == "phone":
		energy = 0.9 * sun_e + 0.3 * moon_e
	sun.light_energy = lerpf(energy, energy * 0.12, dark)
	var up := Vector3.UP if absf(dirv.y) < 0.98 else Vector3.FORWARD
	sun.transform = Transform3D(Basis.looking_at(-dirv, up), Vector3.ZERO)
	# Ambient light: the sky's colour, weaker at night and underground.
	var amb := top.lerp(horizon, 0.5).lerp(Color(0.92, 0.92, 0.9), 0.55 * day_k)
	# Moonlit nights stay readable: a soft blue fill.
	amb = amb.lerp(Color(0.34, 0.42, 0.66), night)
	var amb_e := lerpf(0.42, 0.5, day_k) if level != "phone" else lerpf(0.4, 0.7, day_k)
	env.ambient_light_color = amb
	env.ambient_light_energy = lerpf(amb_e, amb_e * 0.35, dark)
	env.fog_light_color = horizon.lerp(top, 0.15)
	env.volumetric_fog_albedo = Color(0.9, 0.92, 1.0).lerp(sun_col, 0.4)
	env.volumetric_fog_density = lerpf(0.0045, 0.009, gold) * (1.0 - dark)
	# The phone look: how bright and what colour daylight is.
	if art != null:
		var sl := Color(1, 1, 1).lerp(Color(1.0, 0.82, 0.66), gold * 0.6).lerp(Color(0.32, 0.4, 0.66), night)
		art.terrain_mat.set_shader_parameter("sky_light", sl)
		art.plant_mat.set_shader_parameter("sky_light", sl)
	for m in listeners:
		_feed(m)


func _feed(m: ShaderMaterial) -> void:
	m.set_shader_parameter("sky_top", _cols["top"])
	m.set_shader_parameter("horizon", _cols["horizon"])
	m.set_shader_parameter("sun_dir", _sun_dir)
	m.set_shader_parameter("sun_color", _cols["sun"])
	m.set_shader_parameter("daylight", clampf(smoothstep(-0.25, 0.3, sun_height), 0.12, 1.0))


## The sea's material: it gets the sky colours, and the lit graphics
## levels give it depth-based shallows, foam and refraction.
func set_water(m: ShaderMaterial) -> void:
	water_mat = m
	_update_water()
	add_listener(m)


func _update_water() -> void:
	if water_mat == null:
		return
	var depth := level != "phone"
	var key := "depth" if depth else "flat"
	if not _water_shaders.has(key):
		var sh := Shader.new()
		sh.code = Art.WATER_SHADER.replace("//DEPTH", "#define DEPTH" if depth else "")
		_water_shaders[key] = sh
	water_mat.shader = _water_shaders[key]


func add_listener(m: ShaderMaterial) -> void:
	listeners.append(m)
	if not _cols.is_empty():
		_feed(m)


func colors() -> Dictionary:
	return _cols


## Sky: a deep gradient, a soft sun with a halo, painted clouds lit by the
## sun (gold at sunrise and sunset), and stars and a moon at night.
const SKY_SHADER := """
shader_type sky;
uniform vec3 top_color : source_color = vec3(0.36, 0.62, 0.96);
uniform vec3 horizon_color : source_color = vec3(0.70, 0.86, 1.0);
uniform vec3 ground_color : source_color = vec3(0.55, 0.68, 0.78);
uniform vec3 sun_color : source_color = vec3(1.0, 0.95, 0.86);
uniform vec3 sun_dir = vec3(0.4, 0.75, 0.5);
uniform float night = 0.0;
uniform float clouds = 1.0;
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * vnoise(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		a *= 0.5;
	}
	return v;
}
float cloud_at(vec2 uv) {
	float n = fbm(uv * 0.09);
	float detail = fbm(uv * 0.33 + 4.0);
	return smoothstep(0.5, 0.78, n * 0.78 + detail * 0.32);
}
void sky() {
	vec3 d = EYEDIR;
	float t = d.y;
	vec3 s = normalize(sun_dir);
	float sd = dot(d, s);
	// Gradient, with a warm glow around the sun near the horizon.
	vec3 col = mix(horizon_color, top_color, pow(clamp(t, 0.0, 1.0), 0.5));
	float near_sun = pow(max(sd, 0.0), 6.0) * (1.0 - clamp(t * 1.5, 0.0, 1.0));
	col += sun_color * near_sun * 0.35 * (1.0 - night);
	if (t < 0.0) {
		col = mix(horizon_color, ground_color, clamp(-t * 4.0, 0.0, 1.0));
	}
	// Stars and the moon at night.
	if (night > 0.01 && t > 0.0) {
		vec3 sp = d * 180.0;
		vec3 cell = floor(sp);
		float h = fract(sin(dot(cell, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
		float star = step(0.9965, h) * smoothstep(0.65, 0.0, length(fract(sp) - 0.5));
		float tw = 0.6 + 0.4 * sin(TIME * 2.0 + h * 50.0);
		col += vec3(0.85, 0.9, 1.0) * star * tw * night * smoothstep(0.0, 0.2, t) * 1.4;
		vec3 m = -s;
		float md = dot(d, m);
		col = mix(col, vec3(0.92, 0.94, 1.0) * 1.3, smoothstep(0.99935, 0.9996, md) * night);
		col += vec3(0.5, 0.6, 0.9) * pow(max(md, 0.0), 120.0) * 0.25 * night;
	}
	// The sun: a bright round disc (it blooms) and a soft halo.
	if (sd > 0.0) {
		float disc = smoothstep(0.9985, 0.9992, sd);
		col = mix(col, sun_color * 5.0, disc * (1.0 - night));
		col += sun_color * (pow(sd, 64.0) * 0.45 + pow(sd, 900.0) * 1.5) * (1.0 - night);
	}
	if (t > 0.01 && clouds > 0.0 && !AT_CUBEMAP_PASS) {
		vec2 uv = d.xz / (t + 0.06) * 30.0 + vec2(TIME * 0.6, TIME * 0.2);
		float c = cloud_at(uv);
		if (c > 0.001) {
			// Light the cloud: thicker toward the sun means a darker body and
			// a bright rim where the sun shines through the edge.
			vec2 toward = normalize(s.xz + vec2(0.0001)) * 2.5;
			float c2 = cloud_at(uv + toward);
			float shade = clamp(1.0 - (c2 - c) * 1.6, 0.35, 1.0);
			vec3 lit = mix(vec3(1.0), sun_color, 0.55) * (0.75 + 0.45 * shade);
			vec3 body = mix(horizon_color * 0.78 + top_color * 0.12, lit, shade);
			body += sun_color * pow(max(sd, 0.0), 10.0) * (1.0 - c) * 1.2 * (1.0 - night);
			body = mix(body, vec3(0.12, 0.15, 0.25), night * 0.85);
			float fade = smoothstep(0.01, 0.2, t);
			col = mix(col, body, c * fade * 0.94);
		}
	}
	COLOR = col;
}
"""
