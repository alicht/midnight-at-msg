class_name Show extends Node3D
## The gag as one deterministic timeline: everything is a function of T, so it can be scrubbed, tested and looped.
## Order comes from the fan-video frames. Durations, height (6 m) and speed (about 1 m/s) are estimates.
const MARK := [Vector3(-7.0, Arena.DECK + .10, -21.6), Vector3(-2.4, Arena.DECK + .09, -20.5), Vector3(1.6, Arena.DECK + .09, -20.5), Vector3(6.1, Arena.DECK - .38, -23.0)]
const RISE := 9.0; const GO := 15.0; const ARRIVE := 65.0; const LAND := 72.0; const OFF := 76.0; const BACK := 78.0; const NEW := 376.0; const LATER := 431.0; const COUNT := 417.0 + LATER; const MIDNIGHT := 427.0 + LATER; const FADE := 461.0 + LATER; const END := 464.0 + LATER      # NEW to NEW + LATER: the later productions, one after another
const RED := 27.0; const FLY_Y := 6.0; const Z0 := 28.3; const Z1 := -19.7; const DECKY := 1.87
var ocean := Ocean.new(); var ship := Ship.new(); var golf := Golf.new(); var glass := Hourglass.new(); var storm := Petrichor.new(); var hendge := Gamehendge.new(); var extra: Array[Gag] = [Conjurors.new(), Quiet.new(), IceCream.new(), Clones.new(), Steam.new(), Mercury.new(), Truck.new(), Machine.new(), Snow.new(), Creatures.new(), Factory.new(), Sphere.new()]; var crowd: Crowd; var red_mm: MultiMesh; var dancers: Array[Node3D] = []; var T := 0.0; var last := 1e9; var running := true
var arena: Arena; var dog: Node3D; var riders: Array[Node3D] = []; var band: Array[Node3D] = []; var lines: Array[MeshInstance3D] = []; var trolley := MeshInstance3D.new()
var follow: Array[SpotLight3D] = []; var fbeam: MultiMesh; var fflare: MultiMesh; var stage_lights: Array[SpotLight3D] = []; var dog_lights: Array[OmniLight3D] = []
var red: ShaderMaterial; var conf: Array[ShaderMaterial] = []; var labels: Array[Label3D] = []; var strips: Array[MeshInstance3D] = []; var puffs: MultiMesh; var minis: Array[Node3D] = []; var rng := RandomNumberGenerator.new()
const FROM := [Vector3(27, 20.5, 30), Vector3(-30, 20, 14), Vector3(3, 14.2, -15.5)]
func g(n: String, v: Variant) -> void: RenderingServer.global_shader_parameter_set(n, v)
func build(a: Arena) -> void:
	arena = a; rng.seed = 94; dog = Node3D.new(); add_child(dog); dog.rotation_order = EULER_ORDER_YXZ; trolley.visible = false; add_child(trolley); _lights(); _dancers(); _balloons(); _countdown(); _puffs(); _minis()
	for x: Node3D in [ocean, golf, glass, storm, hendge, ship]: add_child(x)
	_extra()
	if not lazy: for y: String in PARTS: raise_(y)
	apply()
# Each show is built the first time it is wanted. A browser starts with only the room and the audience and fetches the rest while the visitor watches (main.gd bring()); the downloads build everything at the start.
const PARTS := {"2010": ["hotdog", "riders"], "April 2022": ["whale"], "2012": ["cart"], "2015": [], "2016": ["petrichor"], "2023": ["gamehendge"], "2024": ["y2024"], "The Garden": [], "2025": ["y2025"], "2019": ["y2019"], "2011": ["y2011"], "2018": ["y2018"], "2013": ["y2013"], "2022": ["y2022"], "2002": ["y2002"], "1998": ["y1998"], "1995": ["y1995"], "1997": ["y1997"], "2017": []}
const ALL_AT_ONCE := ["2010", "April 2022", "2012", "2015", "2016", "2023", "2017"]      # what the midnight finale shows
static func wants(year: String) -> Array: return ALL_AT_ONCE if year == "Midnight" else [year]
var nets := Nets.new(); var built := {}; var lazy := OS.has_feature("web") or OS.has_environment("LAZY")
func has(year: String) -> bool: return wants(year).all(func(y: String) -> bool: return built.has(y))
func raise_(y: String) -> void:
	if built.has(y): return
	match y:
		"2010": _dog()
		"April 2022": ocean.build(arena, self)
		"2012": golf.build(self)
		"2015": glass.build(arena, self, crowd)
		"2016": storm.build(self, crowd)
		"2023": hendge.build()
		"2017": ship.build(arena, self, crowd)
		_: for x in extra: if x.year == y: x.build()
	built[y] = true
func _dog() -> void:
	var d: Node = (load("res://models/hotdog.glb") as PackedScene).instantiate(); dog.add_child(d)
	for m: MeshInstance3D in dog.find_children("*", "MeshInstance3D", true, false):
		var mt := m.mesh.surface_get_material(0) as BaseMaterial3D
		if mt and m.mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_COLOR: mt.vertex_color_use_as_albedo = true
		if m.name.begins_with("Lift"): m.visible = false
	var rs: Node = (load("res://models/riders.glb") as PackedScene).instantiate()
	for q: Array in [["riderFish", 1.22, 22], ["riderTrey", .46, 19], ["riderMike", -.30, 19], ["riderPage", -1.06, 19]]:      # seated in single file, facing the front of the bun
		var x := MeshInstance3D.new(); x.mesh = (rs.find_child(q[0], true, false) as MeshInstance3D).mesh; var m := ShaderMaterial.new(); m.shader = load("res://shaders/dancer.gdshader"); m.set_shader_parameter("role", q[2]); x.material_override = m; x.position = Vector3(q[1], -.06, 0); x.rotation.y = -PI / 2; dog.add_child(x); riders.append(x)
	rs.free(); var rope := StandardMaterial3D.new(); rope.albedo_color = Color(.5, .52, .55); rope.metallic = .6; rope.roughness = .4
	for i in 4: var l := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = .012; c.bottom_radius = .012; c.height = 1; c.radial_segments = 6; c.rings = 0; l.mesh = c; l.material_override = rope; add_child(l); lines.append(l)
	var tb := BoxMesh.new(); tb.size = Vector3(.8, .3, 3.9); trolley.mesh = tb; trolley.material_override = rope
func _extra() -> void:
	var t := NEW
	for x in extra: x.START = t; x.OVER = t + x.LONG; t += x.LONG; add_child(x); x.setup(self, crowd)
	assert(is_equal_approx(t, NEW + LATER), "LATER must equal the sum of the slots: %s" % (t - NEW))
func second(c: Color) -> Color:                                          # a rig never hangs in one color: the partner of whatever the show is in
	if c.s < .35: return Color(.42, .30, 1.0).lerp(Color(1, .55, .22), .5 + .5 * sin(T * .17))
	var h := fposmod(c.h + [.12, -.16, .38, -.10][int(T / 9.0) % 4], 1.0); return Color.from_hsv(h, minf(c.s, .92), 1.0)
func spot(p: Vector3, to: Vector3, ang: float, r: float, sh := false) -> SpotLight3D:
	var s := SpotLight3D.new(); add_child(s); s.look_at_from_position(p, to); s.spot_angle = ang; s.spot_range = r; s.spot_attenuation = .7; s.shadow_enabled = sh; s.shadow_bias = .25; s.shadow_normal_bias = 4.0; return s
func _mm(mesh: Mesh, n: int, mat: Material, colors := false) -> MultiMesh:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.use_custom_data = true; m.mesh = mesh; m.instance_count = n
	for i in n: m.set_instance_color(i, Color.WHITE)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.material_override = mat; mi.custom_aabb = AABB(Vector3(-62, -5, -62), Vector3(124, 45, 124)); add_child(mi); return m
func _lights() -> void:
	stage_lights = [spot(Vector3(0, 16, -11), Vector3(0, 2, -23), 42, 30, true), spot(Vector3(-9, 12, -28), Vector3(-3, 2, -21), 45, 30), spot(Vector3(9, 12, -28), Vector3(3, 2, -21), 45, 30)]
	for p: Vector3 in FROM: follow.append(spot(p, Vector3.ZERO, 6, 75))
	for q: Array in [[Vector3(3.0, .9, 0), Color(1, .72, .4), 2.2, 5.0], [Vector3(0, -4.2, 0), Color(.8, .66, .66), 1.7, 8.0], [Vector3(-.4, 3.2, 2.2), Color(.85, .92, 1), 1.5, 6.0], [Vector3(-.4, 3.2, -2.2), Color(1, .93, .85), 1.5, 6.0]]:
		var o := OmniLight3D.new(); o.position = q[0]; o.light_color = q[1]; o.light_energy = q[2]; o.omni_range = q[3]; o.set_meta("e", q[2]); dog.add_child(o); dog_lights.append(o)
	var bm := arena.beam_mat.duplicate() as ShaderMaterial; bm.set_shader_parameter("sweep", 0.0); bm.set_shader_parameter("gain", 0.34); fbeam = _mm(arena.cone, 5, bm)
	var q := QuadMesh.new(); q.size = Vector2(2, 2); fflare = _mm(q, 5, arena.flare_mat)
func _dancers() -> void:
	var s: Node = (load("res://models/crowd.glb") as PackedScene).instantiate(); var mat := ShaderMaterial.new(); mat.shader = load("res://shaders/dancer.gdshader"); var L := {}
	var D := Arena.DECK; var still := mat.duplicate() as ShaderMaterial; still.set_shader_parameter("amount", .3); var drum_ := mat.duplicate() as ShaderMaterial; drum_.set_shader_parameter("role", 22)
	for i in 13: _put(L, [0, 9, 4, 3, 6, 5, 2, 8, 0, 9, 4, 7, 3][i], Vector3(-8.7 + i * 1.45, D + 1.46, -28.0))
	for i in 15: if absf(-9.1 + i * 1.3 - 3.9) > .8: _put(L, [2, 3, 1, 0, 8, 4, 6, 3, 5, 9, 0, 7, 2, 4, 6][i], Vector3(-9.1 + i * 1.3, D + .05, -18.25 - .35 * (i % 2)))
	for k: int in L:
		var m := _mm((s.find_child("cos%d" % k, true, false) as MeshInstance3D).mesh, L[k].size(), mat); dancers.append(get_child(get_child_count() - 1))
		for i: int in L[k].size(): m.set_instance_transform(i, Transform3D(Basis(Vector3.UP, PI + rng.randf_range(-.08, .08)), L[k][i])); m.set_instance_custom_data(i, Color(0, 0, 0, rng.randf()))
	for b: Array in [["bandPage", Vector3(-7.0, D + .06, -21.6), PI - .9], ["bandTrey", Vector3(-2.4, D + .05, -20.5), PI], ["bandMike", Vector3(1.6, D + .05, -20.5), PI], ["bandFish", Vector3(6.1, D - .42, -23.0), PI]]:
		var mi := MeshInstance3D.new(); mi.mesh = (s.find_child(b[0], true, false) as MeshInstance3D).mesh; mi.material_override = mat; mi.position = b[1]; mi.rotation.y = b[2]; var pm := (drum_ if b[0] == "bandFish" else still).duplicate() as ShaderMaterial; pm.set_shader_parameter("play", Gag.PLAY[b[0]]); mi.material_override = pm; add_child(mi); band.append(mi)
	s.free()
func _put(L: Dictionary, k: int, p: Vector3) -> void:
	if not L.has(k): L[k] = []
	L[k].append(p)
func _balloons() -> void:
	var sh: Shader = load("res://shaders/falling.gdshader"); red = ShaderMaterial.new(); red.shader = sh; red.set_shader_parameter("spread", 7.0); red.set_shader_parameter("release", RED)
	var cap := CapsuleMesh.new(); cap.radius = .07; cap.height = 1.25; cap.radial_segments = 8; cap.rings = 1; var m := _mm(cap, 520, red); red_mm = m
	for i in 520:
		var p := Vector3(rng.randf_range(-11, 14), rng.randf_range(17, 21), rng.randf_range(-12, 27)); m.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, 0)), p)); m.set_instance_color(i, Color(.86, .03, .03).lerp(Color(1, .15, .08), rng.randf() * .5)); m.set_instance_custom_data(i, _r())
	nets.build(); add_child(nets)
	var q := QuadMesh.new(); q.size = Vector2(.075, .05)
	for r: Array in [[RED, 1800], [MIDNIGHT, 3200]]:
		var c := ShaderMaterial.new(); c.shader = sh; c.set_shader_parameter("confetti", true); c.set_shader_parameter("speed", 1.25); c.set_shader_parameter("release", r[0]); c.set_shader_parameter("spread", 9.0); conf.append(c); m = _mm(q, r[1], c)
		for i: int in r[1]: m.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, 0)), Vector3(rng.randf_range(-14, 14), rng.randf_range(15, 21), rng.randf_range(-24, 28)))); m.set_instance_color(i, [Color(.98, .82, .15), Color(.95, .93, .85), Color(.95, .70, .10)][i % 3]); m.set_instance_custom_data(i, _r())
func _r() -> Color: return Color(rng.randf(), rng.randf(), rng.randf(), rng.randf())
func _countdown() -> void:
	for i in 8:
		var a := TAU * (i + .5) / 8; var d := Vector3(sin(a), 0, cos(a)); var l := Label3D.new(); l.font_size = 300; l.pixel_size = .0075; l.outline_size = 0; l.modulate = Color(1.6, 1.5, 1.9); l.shaded = false; l.position = d * 4.83 + Vector3(0, 18.4, 0); l.rotation.y = a; add_child(l); labels.append(l)
		var s := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(3.65 if i % 2 == 0 else 2.95, .65, .04); s.mesh = b; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(.75, .12, 1.0); m.disable_fog = true; s.material_override = m; s.position = d * 4.81 + Vector3(0, 16.35, 0); s.rotation.y = a; add_child(s); strips.append(s)
func _puffs() -> void: var m := ShaderMaterial.new(); m.shader = load("res://shaders/puff.gdshader"); var q := QuadMesh.new(); q.size = Vector2(2, 2); puffs = _mm(q, 150, m)
func _minis() -> void:
	for i in 14:
		var n := Node3D.new(); add_child(n); minis.append(n)
		for p: Array in [[Vector3(-.03, 0, 0), .033, .24, Color(.86, .60, .30)], [Vector3(.03, 0, 0), .033, .24, Color(.86, .60, .30)], [Vector3(0, .028, 0), .023, .28, Color(.75, .18, .10)]]:
			var x := MeshInstance3D.new(); var c := CapsuleMesh.new(); c.radius = p[1]; c.height = p[2]; c.radial_segments = 10; c.rings = 3; x.mesh = c; x.position = p[0]; x.rotation.x = PI / 2; var m := StandardMaterial3D.new(); m.albedo_color = p[3]; m.emission_enabled = true; m.emission = p[3]; m.emission_energy_multiplier = .35; x.material_override = m; n.add_child(x)

func dog_at(t: float) -> Vector3:
	var y := .45; var z := Z0
	if t >= RISE: y = lerpf(.45, FLY_Y, smoothstep(RISE, GO, t))
	if t >= GO:                                                       # trolley eases away, cruises, eases in
		var u := clampf((t - GO) / (ARRIVE - GO), 0, 1); var e := .12; var q := 0.0
		if u < e: q = u * u / (2 * e)
		elif u < 1 - e: q = u - e / 2
		else: q = 1 - e - (1 - u) * (1 - u) / (2 * e) + 0.0
		z = lerpf(Z0, Z1, q / (1 - e))
	if t > ARRIVE: y = lerpf(FLY_Y, DECKY, smoothstep(ARRIVE, LAND, t))
	return Vector3(Arena.TRUSS_X + .5 * smoothstep(OFF + .4, BACK - .2, t), y, z)      # nudged clear of the 2012 cart track in the blackout
var hit := 1e9; var pop := 99.0      # when this show has its big moment (the tour sets it), and seconds since
func _process(dt: float) -> void:
	if running: T += minf(dt, .1)
	T = minf(T, last)                                                # the tour restarts it
	apply()
func apply() -> void:
	var p := dog_at(T); var air := smoothstep(RISE, GO, T) * (1.0 - smoothstep(ARRIVE, LAND, T)); var acc := smoothstep(GO, GO + 3, T) - smoothstep(GO + 5, GO + 9, T) - smoothstep(ARRIVE - 7, ARRIVE - 4, T) + smoothstep(ARRIVE - 1, ARRIVE + 3, T)
	dog.position = p; dog.rotation = Vector3(0, PI / 2 + sin(T * .41) * .035 * air, acc * .03 + sin(T * .9) * .012 * air); g("dog_pos", p)
	var aboard := T > RISE - 4 and T < OFF
	dog.visible = T < BACK or T > COUNT - 1.0; trolley.visible = dog.visible
	for l in lines: l.visible = dog.visible
	for r in riders: r.visible = aboard
	for b in band: b.visible = (T > BACK and T < END or T < 3.0) and not (T > Hourglass.START + 1.2 and T < Hourglass.LIFT + .5)      # in 2015 they slip across the floor in the dark
	for i in lines.size():
		var top := dog.to_global(Vector3(-1.62 if i < 2 else 1.62, 2.62, -.035 if i % 2 else .035)); var h := Arena.TRUSS_Y - top.y; lines[i].position = Vector3(top.x, top.y + h * .5, top.z); lines[i].scale = Vector3(1, h, 1)
	trolley.position = Vector3(p.x, Arena.TRUSS_Y - .05, p.z)
	# --- lighting cues. Warm yellow/red/green dance looks and cool white flight look are from the frames
	var col := Color(1, .72, .22); var pw := 1.0; var hs := .85; var hy := .35
	var dance := [Color(1, .70, .16), Color(1, .22, .10), Color(.45, 1, .30), Color(.40, .95, .90)]; var c4 := T / 4.0; col = (dance[int(c4) % 4] as Color).lerp(dance[(int(c4) + 1) % 4], smoothstep(.7, 1.0, fmod(c4, 1.0)))
	var old := false
	var ride := smoothstep(RISE - 1.5, RISE + 1.5, T) * (1.0 - smoothstep(OFF - 1, OFF, T)); col = col.lerp(Color(.72, .93, 1), ride); pw = lerpf(pw, lerpf(.5, .85, smoothstep(GO + 8, ARRIVE, T)), ride); hs = lerpf(hs, 1.15, ride); hy = lerpf(hy, .85, ride)
	if T > OFF: var k := smoothstep(OFF, BACK, T); col = Color(.72, .93, 1).lerp(Color(.55, .25, 1), k); pw = lerpf(.12, .55, k); hs = lerpf(.35, .7, k); hy = .5
	if T > MIDNIGHT: var m := fmod((T - MIDNIGHT) / 2.4, 5.0); var pal := [Color(1, .97, .9), Color(1, .25, .3), Color(1, .75, .2), Color(.3, .6, 1), Color(.4, 1, .5)]; col = (pal[int(m)] as Color).lerp(pal[(int(m) + 1) % 5], smoothstep(.75, 1, fmod(m, 1.0))); pw = 1.35 + exp(-(T - MIDNIGHT) * 1.5) * 1.6; hs = 1.25; hy = 1.0
	var sea := smoothstep(Ocean.FULL - 3, Ocean.FULL + 5, T) * (1.0 - smoothstep(Ocean.OVER, Ocean.OVER + 4, T)); col = col.lerp(Color(.16, .74, .92).lerp(Color(.10, .85, .55), smoothstep(108, 116, T) * .6), sea); pw = lerpf(pw, .95, sea); hs = lerpf(hs, .75, sea); hy = lerpf(hy, .6, sea)
	var up := 1e9 if T > FADE else MIDNIGHT      # the nets hold until midnight, and in the later shows until just after their big moment
	for x in extra: if T >= x.START and T < x.OVER: up = hit + 1.5
	nets.drop(up)
	red_mm.visible_instance_count = int(520 * (1.0 - smoothstep(38.0, 74.0, T))) if T > 38.0 and T < MIDNIGHT else (520 if T <= 38.0 else 0)   # the crowd pops them one by one
	for d in dancers: d.visible = T < OFF
	for u in arena.umbrellas: u.visible = T < OFF + 1.0      # the 2010 set is struck in the blackout
	var out := 1.0 - smoothstep(FADE, END - .6, T) * (1.0 if T < END else 0.0); out *= smoothstep(-.01, 1.2, T) if T < 1.2 else 1.0
	var party: float = (golf.apply(T, out) if built.has("2012") else 0.0); g("party", party); col = col.lerp(Color(.40, .17, 1).lerp(Color(.62, .22, .95), .5 + .5 * sin(T * .7)), party); pw = lerpf(pw, 1.0, party); hs = lerpf(hs, .72, party); hy = lerpf(hy, .95, party)
	if T > Golf.START - 2 and T < Golf.UP: pw *= .25 + .75 * smoothstep(Golf.START, Golf.UP, T)
	var gl: float = (glass.apply(T, out) if built.has("2015") else 0.0); col = col.lerp(Color(.10, .16, .42), gl); pw = lerpf(pw, .22, gl); hs = lerpf(hs, .34, gl); hy = lerpf(hy, .7, gl)
	var st: float = (storm.apply(T, out) if built.has("2016") else 0.0); var sc := Color(.46, .14, 1).lerp(Color(1, .70, .10), smoothstep(Petrichor.RAIN, Petrichor.RAIN + 2, T)).lerp(Color(.14, .20, 1), smoothstep(Petrichor.LIT, Petrichor.LIT + 2, T)).lerp(Color(.50, .12, 1), smoothstep(Petrichor.AMBER, Petrichor.AMBER + 2, T)).lerp(Color(.08, .38, 1), smoothstep(Petrichor.VIOLET, Petrichor.VIOLET + 2, T)); col = col.lerp(sc, st); pw = lerpf(pw, .92, st); hs = lerpf(hs, .34, st); hy = lerpf(hy, .7, st)
	if T > Petrichor.START - 1 and T < Petrichor.START + 4: pw *= smoothstep(Petrichor.START, Petrichor.START + 3, T)
	var gh: float = (hendge.apply(T, out) if built.has("2023") else 0.0); col = col.lerp(hendge.tint(T), gh); pw = lerpf(pw, .80, gh); hs = lerpf(hs, .40, gh); hy = lerpf(hy, .85, gh)
	arena.wedges.visible = arena.wedges.visible and gh < .01       # the cast needs the front of the stage
	if T > Gamehendge.START - 1 and T < Gamehendge.START + 5: pw *= .10 + .55 * smoothstep(Gamehendge.START + 1, Gamehendge.START + 4, T)
	elif T > Gamehendge.START and T < Gamehendge.FOLD + 2: pw *= lerpf(.65, 1.0, smoothstep(Gamehendge.FOLD, Gamehendge.FOLD + 2, T))
	if gh > .01: pw *= 1.0 - .93 * Gamehendge.dip(T); hs *= 1.0 - .7 * Gamehendge.dip(T)
	if T > Gamehendge.SHUT and T < Gamehendge.OVER + 1: pw *= 1.0 - .9 * smoothstep(Gamehendge.SHUT + 2, Gamehendge.OVER - .3, T)
	arena.back.visible = true
	arena.beam_mat.set_shader_parameter("gain", 1.0); crowd.visible = true                                        # the empty-building stop turns the beams off and hides everyone; undo that for every other moment
	var late := T > OFF + 1.0 and T < Golf.START or T > Hourglass.START
	for x in extra: if T > x.START - .1 and T < x.OVER + .1: late = x.year == "The Garden" or x.year.to_int() >= 2013
	arena.era(late)
	var foc := Vector4(0, 9.5, -11.0, 1.0 * st * smoothstep(Petrichor.START + 2, Petrichor.LINE, T)); var hole := Vector4.ZERO; for i in 4: band[i].position = MARK[i]
	for x in extra:
		if not built.has(x.year): continue
		var w := x.apply(T, out)
		if x.visible: foc = x.focus(T - x.START); foc.w *= w; hole = x.hole(); for i in 4: band[i].position += x.shift(i, T - x.START); if x.away(i, T - x.START): band[i].visible = false
		if w > .001 or x.visible:
			var q := T - x.START; col = col.lerp(x.tint(q), w); pw = lerpf(pw, x.power(q), w); hs = lerpf(hs, maxf(x.room(q), .60) if x.year in ["1998", "2002"] else x.room(q), w); if x.year < "2007" and w > .5: old = true; hy = lerpf(hy, x.hazy(q), w); pw *= .06 + .94 * minf(smoothstep(0, 1.4, q), 1.0 - smoothstep(x.LONG - 1.2, x.LONG - .1, q))
			if x.clears_front: arena.wedges.visible = false
			if x.hides_gear: arena.back.visible = false
			if x.hides_band: for b in band: b.visible = false
	g("hole", hole); Player.hole = hole
	var sail: float = (ship.apply(T, out) if built.has("2017") else 0.0); var dim := sail * (.42 + .30 * smoothstep(Ship.SET, Ship.FULL, T)); col = col.lerp(Color(1, .62, .14), sail); pw = lerpf(pw, dim, sail); hs = lerpf(hs, .26, sail); hy = lerpf(hy, .75, sail)
	if T > Ship.DARK - 1.5 and T < Ship.IN + 2: pw *= maxf(smoothstep(Ship.IN, Ship.IN + 2, T), 1.0 - smoothstep(Ship.DARK - 1.5, Ship.DARK, T))   # the room goes dark first
	var eve := smoothstep(COUNT, COUNT + 2.5, T) * (1.0 - smoothstep(MIDNIGHT, MIDNIGHT + .6, T)); hs = lerpf(hs, .95, eve); pw = lerpf(pw, .85, eve); if eve > 0: foc = Vector4(0, 13.0, 15.0, 1.1 * eve)      # the count: the whole room is seen waiting
	if built.has("April 2022"): ocean.apply(T, out)
	pw *= out; foc.w *= out; hs *= maxf(out, .12); var lamp := smoothstep(RISE - .5, RISE + .6, T) * (1.0 - smoothstep(OFF - 1, OFF, T))
	pop = 99.0; if hit < 1e8: pop = T - hit
	if pop > -1.3 and pop < 7.0:                                    # the big moment of the show: a held breath in the dark, then all of it at once
		var dark := smoothstep(-1.3, -.35, pop) * (1.0 - smoothstep(-.03, .03, pop)); var bang := exp(-maxf(pop, 0) * .9) * smoothstep(-.03, .05, pop); pw = pw * (1.0 - .88 * dark) + 1.25 * bang; hs = hs * (1.0 - .75 * dark) + .55 * bang; foc.w *= 1.0 - .8 * dark; hy = lerpf(hy, 1.15, bang); col = col.lerp(Color(1, .97, .9), .75 * bang)
	g("pop", pop if pop > -.2 else 99.0)
	var held := smoothstep(.62, .34, hs) * (1.0 - sail) * (1.0 - sea) * minf(1.0, .35 + pw); g("torch", Vector4(3.2, 1.7, .5, held) if old else Vector4(2.2, 2.6, 3.2, held))
	g("stage_col", col); g("stage_b", second(col)); g("stage_power", pw); g("house", hs); g("hype", hy); g("lamp", lamp); g("focus", foc); g("show_t", T)
	for i in 3: stage_lights[i].light_color = Color(1, .95, .9).lerp(col, .35) if i == 0 else col; stage_lights[i].light_energy = [5.0, 8.0, 8.0][i] * pw * (1.0 + 0.9 * sail)
	for l in dog_lights: l.light_energy = l.get_meta("e") * maxf(lamp, .15)
	var aim := p + Vector3(0, .9, 0)
	for i in 5:
		var o: Vector3; var d: Vector3; var ln: float; var rd: float; var cl: Color
		if i < 3:
			o = FROM[i]; d = aim - o; ln = d.length() * 1.05; rd = ln * .075; cl = [Color(.62, .76, 1), Color(1, .95, .86), Color(.85, .94, 1)][i]
			if i == 2 and d.length() < 6: cl = Color.BLACK
			follow[i].look_at_from_position(o, aim); follow[i].light_color = cl.lerp(Color(1, .95, .88), .6) if cl != Color.BLACK else cl; follow[i].light_energy = [15.0, 15.0, 8.0][i] * lamp
		else: o = dog.to_global(Vector3(2.02, .62, -.4 if i == 3 else .4)); d = Vector3(0, -.10, -1); ln = 13; rd = 1.5; cl = Color(1, .80, .50) * 1.8
		cl *= lamp / maxf(maxf(col.r, col.g), .3); cl.a = 0; var y := -d.normalized(); var x := y.cross(Vector3.RIGHT).normalized()
		fbeam.set_instance_transform(i, Transform3D(Basis(x * rd, y * ln, x.cross(y) * rd), o)); fbeam.set_instance_custom_data(i, cl); fflare.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (.62 if i > 2 else .9)), o)); fflare.set_instance_custom_data(i, cl)
	# --- vapor: 150 recycled puffs, each a function of its birth time
	for i in 150:
		var life := 3.0; var step := life / 75; var side := i % 2; var j := i / 2; var born := floorf((T - j * step) / life) * life + j * step; var age := T - born; var on := born > GO - .5 and born < ARRIVE - 2 and fmod(born, 6.0) < 2.6
		if not on: puffs.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .001), Vector3(0, -4, 0))); continue
		var o := dog_at(born) + Vector3(-.4 if side else .4, .62, 2.05); var h := fposmod(sin(i * 12.9898 + born) * 43758.5, 1.0); var tr := 1.0 - exp(-age * 2.4)
		puffs.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (.10 + tr * .62 + age * .16)), o + Vector3((h - .5) * tr * 1.0, tr * .1 + age * .10 + sin(h * 40) * tr * .25, tr * 3.6))); puffs.set_instance_custom_data(i, Color((1.0 - age / life) * .34, 0, 0, h))
	for i in 14:                                                      # thrown foam souvenirs
		var gap := 1.1; var n := floorf((T - i * gap) / (14 * gap)); var born := n * 14 * gap + i * gap; var age := T - born; var ok := born > GO + 2 and born < ARRIVE - 2 and age < 3.0; minis[i].visible = ok
		if ok:
			var h := fposmod(sin(born * 78.2) * 4375.5, 1.0); var s := -1.0 if h < .72 else .5; var pp := dog_at(born) + Vector3(s * .35, 1.5, [-1.2, -.5, .3, 1.1][int(h * 40) % 4]) + Vector3(s * (2.0 + h * 2.4), 2.4 + h, -1.0 + h * 1.5) * age + Vector3(0, -4.9 * age * age, 0); minis[i].visible = pp.y > 1.7; minis[i].position = pp; minis[i].rotation = Vector3(age * 6, age * 4 + h * 6, 0)
	var left := MIDNIGHT - T; var cd := left > 0 and left <= 10.0; var ny := T >= MIDNIGHT and T < FADE
	for i in 8: labels[i].visible = cd or ny; strips[i].visible = cd or ny; labels[i].text = ":%02d" % ceili(left)
	if ny: for l in labels: l.text = "2011"
