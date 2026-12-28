class_name Ocean extends Node3D
## April 22, 2022 (the rescheduled New Year's Eve 2021 show): a drone whale and dolphins over the floor during "Waves".
## From stills and phish.net: look, colors, haze, faceted stage screens; dolphins first, then the whale from the side of the stage; bubbles from the scoreboard; seaweed from the rig.
## Estimated: whale 12 m, dolphins 2.4 m and five of them, routes, speeds, kelp shape. The real stage also lifted; this one does not.
const DOLPHINS := 31.0; const WHALE := 44.0; const FULL := 79.0; const KELP := 104.0; const OVER := 128.0; const LAP := 58.0; const SIZE := 1.2; const GAP := 5.0
var whale: MeshInstance3D; var pod: Array[MeshInstance3D] = []; var bubbles: MultiMeshInstance3D; var kelp: MultiMeshInstance3D; var screens: MeshInstance3D; var rays: MultiMeshInstance3D; var mist: MultiMeshInstance3D; var ray_mm: MultiMesh; var rng := RandomNumberGenerator.new(); var pos := Vector3.ZERO
func _mesh(m: Mesh, len: float, dol: bool, ph: float) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = m; var s := ShaderMaterial.new(); s.shader = load("res://shaders/sea.gdshader"); s.set_shader_parameter("len", len); s.set_shader_parameter("dolphin", dol); s.set_shader_parameter("phase", ph); n.material_override = s; n.extra_cull_margin = 1.5; add_child(n); return n
func build(a: Arena, sh: Show) -> void:
	rng.seed = 422; var src: Node = (load("res://models/whale.glb") as PackedScene).instantiate(); whale = _mesh((src.find_child("whale", true, false) as MeshInstance3D).mesh, 10.0, false, 0.0)
	for i in 5: pod.append(_mesh((src.find_child("dolphin", true, false) as MeshInstance3D).mesh, 2.4, true, i * 1.7))
	src.free(); var q := QuadMesh.new(); q.size = Vector2(2, 2); var bm := ShaderMaterial.new(); bm.shader = load("res://shaders/bubble.gdshader"); var m := sh._mm(q, 420, bm)
	for i in 420: m.set_instance_transform(i, Transform3D()); m.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	bubbles = sh.get_child(sh.get_child_count() - 1)
	var mm := ShaderMaterial.new(); mm.shader = load("res://shaders/mist.gdshader"); m = sh._mm(q, 11, mm); mist = sh.get_child(sh.get_child_count() - 1)
	for i in 11: m.set_instance_transform(i, Transform3D(Basis(), Vector3(rng.randf_range(-12, 12), rng.randf_range(5.5, 13), -14 + i * 4.0))); m.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	var g := SurfaceTool.new(); g.begin(Mesh.PRIMITIVE_TRIANGLES)     # one frond: a stem with paired leaves
	var tri := func(p: Array, e: float) -> void:
		var nn: Vector3 = (p[1] - p[0]).cross(p[2] - p[0]).normalized()
		for k in 3: g.set_normal(nn); g.set_uv(Vector2(e if k == 2 else 0.0, -p[k].y * .1)); g.add_vertex(p[k])
	for i in 34:
		var y := -i * .24; var w := .03; tri.call([Vector3(-w, y, 0), Vector3(w, y, 0), Vector3(w, y - .24, 0)], 0.0); tri.call([Vector3(-w, y, 0), Vector3(w, y - .24, 0), Vector3(-w, y - .24, 0)], 0.0)
		var an := i * 2.4; var d := Vector3(cos(an), -.75, sin(an)) * (.62 - .006 * i); var c := Vector3(-sin(an), .15, cos(an)) * .085; var o := Vector3(0, y, 0); tri.call([o - c * .4, o + c * .4, o + d * .5 + c], .6); tri.call([o - c * .4, o + d * .5 + c, o + d * .5 - c], .8); tri.call([o + d * .5 - c, o + d * .5 + c, o + d], 1.0)
	var km := ShaderMaterial.new(); km.shader = load("res://shaders/kelp.gdshader"); m = sh._mm(g.commit(), 44, km); kelp = sh.get_child(sh.get_child_count() - 1)
	for i in 44: m.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, rng.randf_range(.75, 1.2), 1)), Vector3(-9.3 + (i % 15) * 1.33 + rng.randf_range(-.4, .4), 12.6 + rng.randf(), [-18.6, -22.0, -26.0][i % 3] + rng.randf_range(-.8, .8)))); m.set_instance_custom_data(i, Color(0, 0, 0, rng.randf()))
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var top := [-10.75, -6.4, -1.2, 3.8, 7.6, 10.72]; var low := [-10.95, -8.6, -3.6, 1.6, 6.2, 9.4, 10.74]; var lz := [-16.2, -15.45, -15.95, -15.42, -16.0, -15.45, -16.3]      # faceted ice front below the deck
	var f := func(p: Vector3, b: Vector3, c: Vector3) -> void:
		var nn := (b - p).cross(c - p).normalized()
		for v: Vector3 in [p, b, c]: st.set_normal(nn); st.add_vertex(v)
	for i in 6: f.call(Vector3(top[i], 1.88, -16.96), Vector3(low[i], .02, lz[i]), Vector3(low[i + 1], .02, lz[i + 1]))
	for i in 5: f.call(Vector3(top[i], 1.88, -16.96), Vector3(low[i + 1], .02, lz[i + 1]), Vector3(top[i + 1], 1.88, -16.96))
	screens = MeshInstance3D.new(); screens.mesh = st.commit(); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/screen.gdshader"); screens.material_override = sm; add_child(screens)
	var rm := a.beam_mat.duplicate() as ShaderMaterial; rm.set_shader_parameter("sweep", .10); rm.set_shader_parameter("gain", .16); ray_mm = sh._mm(a.cone, 11, rm); rays = sh.get_child(sh.get_child_count() - 1)
	for i in 11: var an := TAU * i / 11.0; ray_mm.set_instance_transform(i, Transform3D(Basis(Vector3(sin(an), 0, -cos(an)), .22).scaled(Vector3(3.4, 23, 3.4)), Vector3(cos(an) * 11.5, 22.3, sin(an) * 15))); ray_mm.set_instance_custom_data(i, Color(.35, .85, 1.0, i * .09))
func lap(t: float) -> Vector3: var p := t * TAU / LAP; return Vector3(-7.2 * cos(p), 8.7 + 1.5 * sin(p * 2.0 + .6), 3.5 + 16.0 * sin(p))
func _aft(t: float) -> float: return smoothstep(Hourglass.LIFT + 2, Hourglass.LIFT + 24, t)   # the animals move back to give the sail room
func _mid(t: float) -> float: return smoothstep(122.0, 150.0, t)     # and before that, forward to leave room for the hourglass
func whale_at(t: float) -> Vector3: var w := _whale(t); w.z = lerpf(w.z, .5 + (w.z - 3.5) * .62, _mid(t)); w.z = lerpf(w.z, 11.5 + (w.z - .5), _aft(t)); return w
func _whale(t: float) -> Vector3:                                 # swims in low beside the stage, under the speakers, then laps the floor
	var D := 13.0; var u := (t - WHALE) / D
	if u >= 1.0: return lap(t - WHALE - D)
	var a := Vector3(-11.6, 7.2, -28); var va := Vector3(0, -7, 26); var b := lap(0); var vb := (lap(.05) - lap(-.05)) / .1 * D; u = maxf(u, 0.0); var u2 := u * u; var u3 := u2 * u; return a * (2 * u3 - 3 * u2 + 1) + va * (u3 - 2 * u2 + u) + b * (-2 * u3 + 3 * u2) + vb * (u3 - u2)
func dolphin_at(i: int, t: float) -> Vector3:
	var p := (t - DOLPHINS) * TAU / (27.0 + i * 1.3) + i * .42 + (0.0 if i < 3 else 2.7); var r := 1.0 - .13 * (i % 3); var enter := 1.0 - smoothstep(DOLPHINS, DOLPHINS + 9, t - i * .5)
	var q := Vector3(-9.6 * r * cos(p), 7.4 + i * .75 + 1.15 * sin(p * 3.0 + i) + enter * 12.0, 3.0 + 17.5 * r * sin(p) - enter * 10.0)
	q.z = lerpf(q.z, -.5 + (q.z - 3.0) * .68, _mid(t)); q.z = lerpf(q.z, q.z + 10.0, _aft(t))
	if t < WHALE: return q
	var c := whale_at(t); var d := (whale_at(t + .3) - whale_at(t - .3)).normalized() * 5.5; var v := q - Geometry3D.get_closest_point_to_segment(q, c - d, c + d); v.y += .6 * exp(-v.length_squared())   # they part around the whale
	var l := maxf(v.length(), .01); q += v / l * GAP * exp(-l * l / (GAP * GAP)) * smoothstep(WHALE, WHALE + 4, t); var bt := Gamehendge.bird_time(t)
	if bt > 0.0: var bv := q - Gamehendge.bird_at(bt); var bl := maxf(bv.length(), .01); q += bv / bl * 5.5 * exp(-bl * bl / 20.0) * smoothstep(Gamehendge.BIRD - 1, Gamehendge.BIRD + 2, bt)   # give the mockingbird room
	q.y = 13.0 - .4 * log(1.0 + exp((13.0 - q.y) / .4)); q.y = 4.0 + .4 * log(1.0 + exp((q.y - 4.0) / .4)); return q   # and stay under the scoreboard
func _place(n: MeshInstance3D, f: Callable, t: float, h: float, roll: float) -> void:
	var p: Vector3 = f.call(t); var d: Vector3 = (f.call(t + h) - f.call(t - h)) / (2 * h); var d0: Vector3 = f.call(t) - f.call(t - h * 2); var d1: Vector3 = f.call(t + h * 2) - f.call(t); d.y *= .8
	var turn := clampf(Vector2(d0.x, d0.z).angle_to(Vector2(d1.x, d1.z)) / (2 * h) * roll, -.75, .75); var b := Basis.looking_at(d.normalized(), Vector3.UP); n.transform = Transform3D(b * Basis(Vector3(0, 0, 1), -turn), p); (n.material_override as ShaderMaterial).set_shader_parameter("turn", turn * .8)
func _fog(n: MeshInstance3D, k: float) -> void: (n.material_override as ShaderMaterial).set_shader_parameter("emerge", k)
func apply(t: float, fade: float) -> float:                          # returns how much of the room is under water, 0..1
	var o := smoothstep(FULL - 3, FULL + 5, t) * (1.0 - smoothstep(OVER, OVER + 4, t)); RenderingServer.global_shader_parameter_set("ocean", o * fade)
	var mine := t > FULL - 8.0 and t < OVER + 5.0 or t > Show.COUNT - 1.0      # only in its own show, and at the shared midnight
	whale.visible = mine and fade > .02; if whale.visible: _place(whale, whale_at, t, .5, 2.6); whale.scale = Vector3.ONE * SIZE; _fog(whale, smoothstep(WHALE, WHALE + 3.5, t)); pos = whale.position
	for i in 5:
		pod[i].visible = mine and fade > .02
		if pod[i].visible: _place(pod[i], func(x: float) -> Vector3: return dolphin_at(i, x), t, .12, .9); _fog(pod[i], smoothstep(DOLPHINS + i * .5, DOLPHINS + i * .5 + 2, t))
	bubbles.visible = o > .01; screens.visible = o > .01; rays.visible = o > .01; mist.visible = o > .01; var k := smoothstep(KELP, KELP + 9, t) * (1.0 - smoothstep(OVER, OVER + 5, t)); kelp.visible = k > .01; ((kelp.material_override) as ShaderMaterial).set_shader_parameter("drop", k)
	screens.scale.y = maxf(smoothstep(FULL - 3, FULL + 1, t) * (1.0 - smoothstep(OVER + 1, OVER + 4, t)), .001); return o
