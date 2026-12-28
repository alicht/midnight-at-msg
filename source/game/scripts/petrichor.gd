class_name Petrichor extends Node3D
## December 31, 2016: "Petrichor". Masked dancers in overcoats, bead rain, and sixteen lit umbrellas that dance by themselves.
## From stills (Wo4sDIXP5Pk, f50ShVckaDM, gbMTa1yeSyw, gH5L1eOd_Ss, Sb4t1xWz6OM, kPtkKH4h8X4) and JamBase: sixteen white umbrellas with crook handles and a lamp under the canopy, each on its own line, so they only go up and down;
## two rows of eight; white, then amber; black overcoats, fedoras, black face cloths, white shirts, red ties; pellets falling from the front of the rig; violet, gold and blue light; at midnight cat and dog inflatables with blue, violet and clear balloons, dancers back in yellow.
## Estimated: umbrella size (1.3 m), number of dancers (one per umbrella), the flight patterns, steps and timing. Not built: horns and percussion guests, umbrella juggling, tumbling and pyramid, the stage's forward extension, raindrop stress balls.
const START := 222.0; const LINE := 229.0; const RAIN := 231.0; const LIT := 235.0; const LETGO := 241.0; const AMBER := 249.0; const VIOLET := 256.0; const OUT := 260.0; const OVER := 264.0
const N := 16; const DX := 1.28; const HAND := 1.93; const CORNER := 10.25
var mm: MultiMesh; var lines: MultiMesh; var cast: MultiMesh; var sunny: Array[Node3D] = []; var rain: ShaderMaterial; var parts: Array[Node3D] = []; var rng := RandomNumberGenerator.new(); var seedy: Array[float] = []
func _node(m: MultiMesh, mat: Material, box: AABB) -> MultiMeshInstance3D: var n := MultiMeshInstance3D.new(); n.multimesh = m; n.material_override = mat; n.custom_aabb = box; add_child(n); return n
func _mm(mesh: Mesh, n: int, col := true) -> MultiMesh:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.use_colors = col; m.mesh = mesh; m.instance_count = n
	for i in n: m.set_instance_color(i, Color.WHITE)      # without a color per item the mesh colors came out wrong in test renders
	return m
func _umbrella() -> ArrayMesh:                                       # origin at the bottom of the crook; canopy tip at 1.28
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var P := func(x: float, u: float) -> Vector3: var a := x * TAU / 8; var f := sin(fposmod(x, 1.0) * PI); var r := .66 * sin(u * 1.22) / sin(1.22) * (1.0 - .075 * f * u); return Vector3(cos(a) * r, 1.25 - .34 * pow(u, 1.9) + .035 * f * u * u, sin(a) * r)
	for i in 8:
		for a in 5:
			for b in 7:
				var x0 := i + a / 5.0; var x1 := i + (a + 1) / 5.0; var u0 := b / 7.0; var u1 := (b + 1) / 7.0; var c: Vector3 = P.call(x0 + .1, (u0 + u1) / 2); var n: Vector3 = ((P.call(x1, u1) as Vector3) - P.call(x0, u1)).cross((P.call(x0, u1) as Vector3) - P.call(x0, u0 + .001)).normalized(); n *= signf(n.y + .0001 + c.y * 0)
				for q: Array in [[x0, u0], [x1, u0], [x1, u1], [x0, u0], [x1, u1], [x0, u1]]: st.set_normal(n); st.set_color(Color.WHITE); st.set_uv(Vector2(minf(q[0], i + .9999), q[1])); st.add_vertex(P.call(q[0], q[1]))
	var pts: Array[Vector3] = [Vector3(0, 1.33, 0), Vector3(0, .16, 0)]
	for i in 9: var a := PI * i / 8; pts.append(Vector3(.065 - .065 * cos(a), .09 - .075 * sin(a), 0))
	pts.append(Vector3(.13, .14, 0))
	for i in pts.size() - 1:
		var d := (pts[i + 1] - pts[i]).normalized(); var z := Vector3(0, 0, 1); var y := d.cross(z).normalized(); var r := .011 if i < 1 else .017
		for k in 6:
			var a := TAU * k / 6; var b := TAU * (k + 1) / 6; var u := (y * cos(a) + z * sin(a)); var v := (y * cos(b) + z * sin(b))
			for q: Array in [[pts[i], u], [pts[i + 1], u], [pts[i + 1], v], [pts[i], u], [pts[i + 1], v], [pts[i], v]]: st.set_normal(q[1]); st.set_color(Color(.5, .5, .5)); st.set_uv(Vector2.ZERO); st.add_vertex(q[0] + q[1] * r)
	for i in 10:
		for j in 6:
			var S := func(a: int, b: int) -> Vector3: var t := PI * b / 6.0; var h := TAU * a / 10; return Vector3(sin(t) * cos(h), cos(t), sin(t) * sin(h))
			for q: Vector3 in [S.call(i, j), S.call(i + 1, j), S.call(i + 1, j + 1), S.call(i, j), S.call(i + 1, j + 1), S.call(i, j + 1)]: st.set_normal(q); st.set_color(Color.BLACK); st.set_uv(Vector2.ZERO); st.add_vertex(Vector3(0, 1.02, 0) + q * Vector3(.085, .075, .085))
	return st.commit()
func ux(i: int) -> float: return (i - 7.5) * DX
func uz(i: int) -> float: return -17.92 if i % 2 else -18.47
func fly(i: int, t: float) -> float:                                  # height of each handle; straight up and down on its line
	var x := (i - 7.5) / 7.5; var up := i % 2; var tau := t - LETGO; var held := Arena.DECK + HAND; var y := lerpf(16.5, held, smoothstep(LINE - 1.0 + absf(x) * 1.2, LINE + 3.5 + absf(x) * 1.2, t))
	var F := [held + .35 * absf(sin(tau * 1.8 + i)), 6.3 + .25 * sin(tau * 2.0 + i * .8), (6.7 + 3.0 * cos(x * 1.45)) if up else (6.1 - 2.0 * cos(x * 1.45)), 6.6 + 2.3 * sin(x * 4.6 - tau * 1.45 + up * PI), 4.6 + 6.0 * seedy[i] + .5 * sin(tau * 1.2 + i * 2.0), 5.0 + 4.4 * absf(x) + .3 * sin(tau * 2.0 + i), 4.4 + .3 * sin(tau * 2.4 + i * .8), 16.8]
	var K := [LETGO, LETGO + .8, LETGO + 3.6, LETGO + 7.2, LETGO + 11.5, LETGO + 14.2, LETGO + 16.6, OUT - .2]; var W := [.8, 2.4, 2.6, 2.2, 2.2, 2.2, 1.6, 3.2]
	for k in 8: y = lerpf(y, F[k], smoothstep(K[k], K[k] + W[k], t - absf(x) * .35))
	return y
func build(sh: Show, c: Crowd) -> void:
	rng.seed = 2016; for i in N: seedy.append(fposmod(i * .618 + .21, 1.0))
	var box := AABB(Vector3(-13, 0, -31), Vector3(26, 20, 16)); mm = _mm(_umbrella(), N); var um := ShaderMaterial.new(); um.shader = load("res://shaders/umbrella.gdshader"); parts.append(_node(mm, um, box))
	var b := BoxMesh.new(); b.size = Vector3(.014, 1, .014); lines = _mm(b, N, true); var lm := StandardMaterial3D.new(); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lm.albedo_color = Color(.10, .10, .13); lm.disable_fog = true; parts.append(_node(lines, lm, box)); for i in N: lines.set_instance_color(i, Color.WHITE)
	var s: Node = (load("res://models/petrichor.glb") as PackedScene).instantiate(); var M := func(n: String) -> Mesh: return (s.find_child(n, true, false) as MeshInstance3D).mesh
	cast = _mm(M.call("coat"), N); var cm := ShaderMaterial.new(); cm.shader = load("res://shaders/dancer.gdshader"); cm.set_shader_parameter("suit", true); parts.append(_node(cast, cm, box))
	var q := QuadMesh.new(); q.size = Vector2(1, 1); var rm := _mm(q, 3600); rain = ShaderMaterial.new(); rain.shader = load("res://shaders/rain.gdshader"); parts.append(_node(rm, rain, box))
	for i in 3600: var front := i % 3 > 0; rm.set_instance_transform(i, Transform3D(Basis(), Vector3(rng.randf_range(-10.4, 10.4), 0, rng.randf_range(-18.6, -17.1) if front else rng.randf_range(-22.5, -18.6)))); rm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
	for k in 2:
		var y := _mm(M.call("sunny" + str(k)), 5); var m := ShaderMaterial.new(); m.shader = cm.shader; sunny.append(_node(y, m, box))
		for i in 5: y.set_instance_transform(i, Transform3D(Basis(Vector3.UP, PI), Vector3(-7.6 + (i * 2 + k) * 1.7, Arena.DECK + 1.46, -28.6))); y.set_instance_custom_data(i, Color(0, 0, 0, fposmod((i * 2 + k) * .618, 1.0)))
	var f: Shader = load("res://shaders/falling.gdshader"); var toys := [["dog", 90, [Color(.72, .42, .14), Color(.55, .28, .08), Color(.85, .60, .30)]], ["cat", 90, [Color(.80, .42, .12), Color(.40, .40, .43), Color(.16, .15, .17)]]]      # raining cats and dogs
	for T: Array in toys:
		var fm := ShaderMaterial.new(); fm.shader = f; fm.set_shader_parameter("release", Show.MIDNIGHT); fm.set_shader_parameter("speed", 2.5); fm.set_shader_parameter("spread", 7.0); var m := sh._mm(M.call(T[0]), T[1], fm)
		for i: int in T[1]: m.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(rng.randf() * TAU, rng.randf() * TAU, 0)).scaled(Vector3.ONE * rng.randf_range(.75, 1.15)), Vector3(rng.randf_range(-13, 13), rng.randf_range(16.5, 21), rng.randf_range(-25, 27)))); m.set_instance_color(i, T[2][i % 3]); m.set_instance_custom_data(i, sh._r())
	s.free(); var sp := SphereMesh.new(); sp.radius = .30; sp.height = .64; sp.radial_segments = 14; sp.rings = 8; var bm := ShaderMaterial.new(); bm.shader = f; bm.set_shader_parameter("release", Show.MIDNIGHT); bm.set_shader_parameter("speed", 1.9); bm.set_shader_parameter("spread", 7.0); var bl := sh._mm(sp, 260, bm); var P := [Color(.10, .28, .85), Color(.38, .10, .68), Color(.35, .68, .95), Color(.78, .82, .90)]
	for i in 260: bl.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * (2.2 if i % 26 == 0 else rng.randf_range(.8, 1.15))), Vector3(rng.randf_range(-14, 14), rng.randf_range(15.5, 21), rng.randf_range(-24, 28)))); bl.set_instance_color(i, P[i % 4] if i % 26 else P[1]); bl.set_instance_custom_data(i, sh._r())
func _walk(i: int, d: float) -> Array:                                # off along the front, round the corner and upstage past the gear
	var x := ux(i) + .22; var s := signf(ux(i)); var a := CORNER - absf(x)
	if d <= a: return [Vector3(x + s * d, 0, uz(i) - .1), atan2(-s, 0)]
	return [Vector3(s * CORNER, 0, uz(i) - .1 - (d - a)), 0.0]
func apply(t: float, out: float) -> float:                           # returns how far the stage has gone over to the storm
	var on := t > START + .8 and t < OVER + .5 and out > .02; for p in parts: p.visible = on; var mn := t > Show.MIDNIGHT + 3.0 and t < Show.FADE; for y in sunny: y.visible = mn
	if not on: return 0.0
	rain.set_shader_parameter("amount", smoothstep(RAIN, RAIN + 5, t) * (1.0 - smoothstep(OUT - 2, OVER - .5, t)))
	for i in N:
		var y := fly(i, t); var v := (fly(i, t + .1) - fly(i, t - .1)) * 5.0; var p := Vector3(ux(i), y, uz(i)); var free := smoothstep(LETGO, LETGO + 1, t); var sw := Vector2(sin(t * 1.3 + i * 1.7), cos(t * 1.1 + i)) * .045 * free
		var bs := Basis.from_euler(Vector3(sw.x, i * .37 + free * sin(t * .5 + i) * .8, sw.y)); mm.set_instance_transform(i, Transform3D(bs, p + Vector3(0, 1.3, 0) - bs * Vector3(0, 1.3, 0))); lines.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(1, 24.0 - y - 1.3, 1)), Vector3(p.x, (24.0 + y + 1.3) / 2, p.z)))
		var on_at := LIT + absf(i - 7.5) * .22; var c := Color(.80, .80, 1).lerp(Color(1, .50, .04), smoothstep(AMBER + i * .10, AMBER + 1.2 + i * .10, t)).lerp(Color(.42, .52, 1), smoothstep(VIOLET + (15 - i) * .08, VIOLET + 1.0 + (15 - i) * .08, t)); c.a = smoothstep(on_at, on_at + .5, t) * (1.0 - smoothstep(OUT + 1.5, OVER, t)) * (.95 + clampf(v * .06, -.15, .25)); mm.set_instance_custom_data(i, c)
		var hud := Vector3((i % 6 - 2.5) * .62 + (i / 6) * .2, 0, -18.1 - (i / 6) * .75); var k := smoothstep(LINE, LINE + 3.2, t); var w := _walk(i, maxf(t - LETGO - 2.0, 0) * 2.3); var at: Vector3 = hud.lerp(w[0], k); var hd := lerpf(PI, w[1], smoothstep(LETGO + 1.4, LETGO + 2.2, t)) if t > LETGO else PI
		if t > LETGO and (w[1] as float) == 0.0: hd = 0.0
		var gone := at.z < -26.0; at.y = Arena.DECK + .05 if not gone else -9.0; var arm := smoothstep(LINE + 1.8, LINE + 3.6, t) * (1.0 - smoothstep(LETGO + .5, LETGO + 1.6, t)); var step := maxf(smoothstep(LINE - .2, LINE + .2, t) * (1.0 - smoothstep(LINE + 3.0, LINE + 3.4, t)), smoothstep(LETGO + 1.8, LETGO + 2.2, t)); step = maxf(step, .38 * smoothstep(LIT, LIT + 1, t) * (1.0 - smoothstep(LETGO - .5, LETGO, t)))
		cast.set_instance_transform(i, Transform3D(Basis(Vector3.UP, hd), at)); cast.set_instance_custom_data(i, Color(arm, step, 0, 0.0 if t > LINE and t < LETGO + 2 else seedy[i] * .3))
	return smoothstep(START - 1, START + 2, t) * (1.0 - smoothstep(OVER - 1.5, OVER, t))
