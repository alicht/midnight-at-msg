class_name Conjurors extends Gag
## December 31, 2024, "Conjurors of Thunder": white swirls and hung cloth, saffron-robed performers, and a carved face that comes down in pieces and locks together as the count ends.
## From stills (ids in docs/GAGS.md #17). Seen: the finished face and crown from the front and side, swirls, two scalloped cloths, screens in an arch, robes with pointed shoulders, capes and halo masks, orange drapes beside the head.
## Estimated: size (6.5 m tall), which lines it splits along and the order the pieces arrive, number of performers (10), timing.
const JOIN := 23.0
## piece: [mesh, start offset, start turn (radians), when it starts down, when it is home]
const PIECES := [["crown", Vector3(0, 5.6, -3.4), Vector3(.25, 0, 0), 9.0, 20.0], ["right", Vector3(-4.6, 6.4, .8), Vector3(0, -.75, .30), 10.5, 22.2], ["left", Vector3(4.6, 6.4, .8), Vector3(0, .75, -.30), 12.0, 22.6], ["cap", Vector3(1.6, 7.4, .5), Vector3(-.5, .5, 0), 13.0, 22.8], ["mid", Vector3(0, 6.8, 2.4), Vector3(.35, -.45, 0), 14.0, JOIN], ["bladeR", Vector3(-2.6, 6.6, 1.8), Vector3(0, 0, -.9), 15.0, JOIN], ["bladeL", Vector3(2.6, 6.6, 1.8), Vector3(0, 0, .9), 15.0, JOIN]]
const FACE := Vector3(0, 7.4, -17.9)
var head := Node3D.new(); var coil: ShaderMaterial; var cloth: ShaderMaterial; var scr: ShaderMaterial; var gold: ShaderMaterial; var swirls: MultiMesh; var hung: Array[Vector3] = []; var drapes: Array[MeshInstance3D] = []; var cloths: Array[MeshInstance3D] = []; var screens := Node3D.new()
func _init() -> void: LONG = 40.0; year = "2024"; title = "Conjurors of Thunder"; line = "A carved face comes down in pieces and locks together over the band as the count ends."; see_from = Vector3(0.6, 0, -6.5); see_at = Vector3(0, 7.0, -18)
func strip(n: int, f: Callable, m := 2) -> ArrayMesh:                      # surface from f(u, v) -> point
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		for j in m:
			for q: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]: var u := float(q[0]) / n; var v := float(q[1]) / m; st.set_uv(Vector2(u, v)); st.add_vertex(f.call(u, v))
	st.index(); st.generate_normals(); return st.commit()
func build() -> void:
	models("y2024"); add_child(head); gold = sh("prop", {shine = 1.5, metal = .8, key = 1.0, glow = .10})
	for q: Array in PIECES: parts[q[0]] = mi(M(q[0]), gold, head)
	people("robe", 10); var cm: MultiMesh = mm(M("cape"), 10, sh("dancer", {role = 11})); cast.cape = cm
	coil = sh("look24", {kind = 0}); var h := func(u: float, v: float) -> Vector3: var a := u * TAU * 4.5; var w := sin(clampf(u, .001, .999) * PI) ** .45; var r := lerpf(.44, .44 - .30 * w, v); return Vector3(cos(a) * r, -u * 3.3, sin(a) * r)
	swirls = mm(strip(70, h, 1), 34, coil)
	for i in 34:                                                         # over the front of the stage, then trailing out both sides of the floor
		if i < 10: hung.append(Vector3(-8.5 + i * 1.9, 13.6 + 1.2 * rnd(i), -12.6 + 2.4 * rnd(i + 50)))
		else: var s := -1.0 if i % 2 else 1.0; hung.append(Vector3(s * (9.4 + 3.6 * rnd(i)), 9.6 + 4.2 * rnd(i + 20), -11.5 + (i - 10) * .75))
	cloth = sh("look24", {kind = 1}); cloth.render_priority = 1
	for s: float in [-1, 1]:
		var f := func(u: float, v: float) -> Vector3: var e := 1.0 - pow(absf(u * 2.0 - 1.0), 2.2); var top := 15.6 - 1.5 * e - .9 * (u if s < 0 else 1.0 - u); return Vector3(s * lerpf(3.9, 9.9, u if s > 0 else 1.0 - u), lerpf(top, top - .15 - 4.9 * pow(e, .62), v), -13.2 + 1.1 * e * sin(v * PI * .8))
		cloths.append(mi(strip(26, f, 12), cloth))
	var dr := sh("prop", {shine = .1}); for s: float in [-1, 1]:                      # orange gauze gathered beside the head
		var f := func(u: float, v: float) -> Vector3: var a := u * TAU; var r := .20 + .16 * v + .05 * sin(a * 6.0); return Vector3(cos(a) * r, -v * 5.4, sin(a) * r * .7)
		var g := strip(36, f, 6); var arr := g.surface_get_arrays(0); var cc := PackedColorArray(); cc.resize((arr[0] as PackedVector3Array).size()); cc.fill(Color(.80, .30, .06)); arr[Mesh.ARRAY_COLOR] = cc; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); drapes.append(mi(am, dr))
	scr = sh("look24", {kind = 2}); add_child(screens)
	for q: Array in [[Vector3(0, 11.6, -25.9), Vector2(9.0, 2.6)], [Vector3(-6.6, 9.4, -25.4), Vector2(3.6, 6.6)], [Vector3(6.6, 9.4, -25.4), Vector2(3.6, 6.6)]]: var qm := QuadMesh.new(); qm.size = q[1]; mi(qm, scr, screens).position = q[0]
	rig_wires(24); rig_smoke(26); confetti(1500, JOIN, [Color(1, .80, .25), Color(.95, .92, .85), Color(1, .55, .12)]); glb.free()
func tint(t: float) -> Color: return keys([[0, Color(.22, .20, 1)], [8, Color(.45, .16, 1)], [18, Color(.62, .22, .95)], [JOIN, Color(1, .86, .74)], [27, Color(1, .86, .10)], [32, Color(.35, 1, .22)], [36, Color(1, .22, .30)]], t)
func power(t: float) -> float: return .62 + .25 * k(16, JOIN, t) + .9 * exp(-maxf(t - JOIN, 0) * 1.4) * k(JOIN - .1, JOIN + .1, t) + .25 * k(26, 28, t)
func room(t: float) -> float: return .26 + .5 * k(JOIN, JOIN + 1.5, t)
func at(t: float) -> void:
	var gone_ := k(LONG - 3.0, LONG - .4, t); var lift := 9.0 * gone_ * gone_
	for q: Array in PIECES:                                              # each drifts and turns on its lines, then eases into place
		var u: float = clampf((t - q[3]) / (q[4] - q[3]), 0, 1); var e := 1.0 - pow(1.0 - u, 2.6); var w := (1.0 - e); var n: MeshInstance3D = parts[q[0]]; var ph := float(q[3])
		n.visible = t > q[3]; n.position = (q[1] as Vector3) * w + Vector3(.35 * sin(t * .7 + ph), .22 * sin(t * .9 + ph * 2.0), 0) * minf(w * 2.5, 1.0); n.basis = Basis.from_euler((q[2] as Vector3) * w * 1.25 + Vector3(0, .22 * sin(t * .6 + ph), 0) * minf(w * 2.5, 1.0)) * Basis(Vector3.UP, PI)      # modelled facing away; turn it to the room
	var thud := exp(-maxf(t - JOIN, 0) * 5.0) * float(t > JOIN); var dance := k(26, 28, t); head.position = FACE + Vector3(0, lift + .05 * sin(t * .8) - .12 * thud, 0); head.rotation = Vector3(.03 * sin(t * 1.6) * dance, .16 * sin(t * .8) * dance, .04 * sin(t * 1.72 * PI) * dance)
	gold.set_shader_parameter("glow", .10 + .55 * thud); if t > 9.0:
		for x: float in [-2.2, 2.2]: wire(head.to_global(Vector3(x, 2.4, -.6)))
	for i in swirls.instance_count:
		var d := (1.0 - k(i % 7 * .5, 6.0 + i % 7 * .5, t)) * 11.0 + lift; swirls.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (.85 + .35 * rnd(i + 9))), hung[i] + Vector3(0, d, 0)))
		if i % 2 == 0: wire(hung[i] + Vector3(0, d - .02, 0))
	for c in cloths: c.position.y = lift + 7.0 * (1.0 - k(1.0, 7.0, t))
	for i in 2: drapes[i].position = Vector3([-3.75, 3.75][i], 9.6 + lift + 7.0 * (1.0 - k(16, 21, t)), -18.3)
	var look := k(JOIN - 7, JOIN - 5, t) + k(27, 29, t) + k(35, 36, t); scr.set_shader_parameter("look", look); cloth.set_shader_parameter("look", look); var lv := k(1.5, 4, t) * (1.0 - gone_); scr.set_shader_parameter("level", lv); cloth.set_shader_parameter("level", lv * .85)
	var A := keys([[0, Color(.35, .30, 1)], [20, Color(.45, .28, .95)], [27, Color(.85, .80, .55)], [35, Color(1, .3, .4)]], t); coil.set_shader_parameter("a_col", A); coil.set_shader_parameter("b_col", keys([[0, Color(.10, .70, .95)], [20, Color(.30, .25, .9)], [27, Color(.15, .85, .45)], [35, Color(.9, .4, .1)]], t)); cloth.set_shader_parameter("b_col", tint(t)); coil.set_shader_parameter("level", (.3 + .7 * k(1, 5, t)) * (1.0 - gone_ * .9))
	screens.position.y = 6.0 * gone_
	for i in 10:                                                         # four on the back deck, two at the wings, four along the front
		var p: Vector3; var yaw := PI; var D := Arena.DECK + .05
		if i < 4: p = Vector3([-7.6, -4.6, 4.6, 7.6][i], Arena.DECK + 1.47, -27.7)
		elif i < 6: var s := -1.0 if i == 4 else 1.0; p = Vector3(s * 9.9, D, -19.6); yaw = PI - s * .5
		else: var s := i - 6; p = Vector3([-7.2, -2.9, 3.4, 7.6][s], D, -17.75)
		var come := k(4.0 + i * .5, 6.5 + i * .5, t) * (1.0 - k(LONG - 3.5, LONG - 1.5, t)); p.y -= 2.6 * (1.0 - come)
		var arms := .10 + .40 * k(8, 10, t) + .10 * sin(t * .9 + i * .8) * (1.0 - k(18, 20, t)) + .42 * k(18.5 + i * .1, JOIN, t) * (1.0 - k(26, 27, t)); var go := 2.0 if t > 27.0 else 0.0
		yaw += (sin(t * .5 + i) * .35 + TAU * k(12 + i % 3, 16 + i % 3, t)) * float(i > 3)
		if come < .02: hide_("robe", i); (cast.cape as MultiMesh).set_instance_transform(i, NIL)
		else: put("robe", i, p, yaw, arms, go); var rm: MultiMesh = cast.robe; (cast.cape as MultiMesh).set_instance_transform(i, rm.get_instance_transform(i)); (cast.cape as MultiMesh).set_instance_custom_data(i, rm.get_instance_custom_data(i))
	for i in 26:                                                         # low mist, thicker as the face closes
		var life := 5.0; var b := floorf((t - i * life / 26) / life) * life + i * life / 26; var a := t - b
		if b > 1.0 and b < LONG - 5: puff(Vector3(-10 + 20 * rnd(b * 3.1 + i), Arena.DECK + .4 + a * .22, -18.4 - 3.0 * rnd(b + i * 7)), .7 + a * .45, .22 * smoothstep(0, 1, a) * (1.0 - a / life), rnd(i))
