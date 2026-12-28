class_name Hourglass extends Node3D
## December 31, 2015: the band crosses the floor to a small round stage and plays "No Men In No Man's Land" inside a giant hourglass.
## From stills (20ZB53D0_YU, jHbj-5sPOxI, UQ1p1uXEwPY, L3Ig4zkWK_I, w1wXcJJ74gA, AXM_G_lO-lQ) and JamBase / Moment Factory: a round stage at the back of the floor; a funnel screen hanging over it with video all round;
## white sheets let down from it to make a see-through tent; the skirt in one color matching the video; pairs of white-blue beams fanned round it; haze; a cone full of balloons at midnight.
## Estimated: 12.8 m tall and 7 m wide (from people standing beside it), eight panels, order and length of the video looks, which are redrawn and not the real footage, where each player stands.
const START := 174.0; const PLAY := 178.0; const SHEET := 182.0; const FULL := 188.0; const LOOK := 5.2; const SMOKE := 213.0; const LIFT := 217.0; const OVER := 222.0
const Z := 25.6; const WAIST := 6.95; const HU := 6.4; const RT := 3.55; const RW := .8; const UP := 8.4; const DECK := .85; const RS := 3.15
const COLS := [Color(1, .40, .10), Color(.03, .85, .36), Color(.05, .30, 1), Color(.62, .36, 1), Color(1, .55, .16)]
var top: Node3D; var fm: ShaderMaterial; var skirts: Array[MeshInstance3D] = []; var players: Array[Node3D] = []; var rays: MultiMeshInstance3D; var set_: Node3D; var phones: Node3D
func _kit() -> Arena: var k := Arena.new(); k.surf.shader = load("res://shaders/surface.gdshader"); return k
func _flush(k: Arena) -> void:
	var b := BoxMesh.new(); b.size = Vector3.ONE; var c := CylinderMesh.new(); c.top_radius = 1; c.bottom_radius = 1; c.height = 1; c.radial_segments = 32; c.rings = 1
	for q: Array in [[b, k.boxes], [c, k.cyls]]:
		if not (q[1] as Array).is_empty(): k.mm(q[0], q[1], k.surf)
func build(a: Arena, sh: Show, c: Crowd) -> void:
	position.z = Z; phones = c.lit; var blk := Color(.05, .05, .055); var steel := Color(.22, .23, .24); var chrome := Color(.75, .75, .78)
	set_ = Node3D.new(); add_child(set_); var k := _kit(); set_.add_child(k); k.cyl(Vector3(0, DECK * .5, 0), RS, DECK, blk); k.cyl(Vector3(0, DECK + .01, 0), RS, .03, Color(.16, .165, .17)); k.cyl(Vector3(0, DECK - .06, 0), RS + .03, .05, Color(.5, .5, .5)); k.cyl(Vector3(0, DECK + .03, 0), 1.9, .012, Color(.30, .07, .07))
	for i in 24: var an := TAU * i / 24; var u := Vector3(cos(an), 0, sin(an)); k.bar(u * 3.92, u * 3.92 + Vector3(0, 1.05, 0), .045, steel); var w := Vector3(cos(an + TAU / 24), 0, sin(an + TAU / 24)); k.bar(u * 3.92 + Vector3(0, 1.05, 0), w * 3.92 + Vector3(0, 1.05, 0), .05, steel)      # rail
	var D := DECK + .03; Arena.piece("keys", set_, Vector3(0, D, 1.24), 0, Color(.45, .05, .05))
	for s: float in [-1, 1]: k.box(Vector3(s * 2.55, D + .36, .95), Vector3(.5, .72, .62), Color(.07, .07, .075), k.boxes, s * 1.0)      # two small amps
	for q: Vector3 in [Vector3(-1.12, 0, 0), Vector3(1.12, 0, 0), Vector3(.62, 0, 1.0)]: k.cyl(q + Vector3(0, D + .02, 0), .15, .03, blk); k.cyl(q + Vector3(0, D + .77, 0), .013, 1.5, chrome); k.cyl(q + Vector3(0, D + 1.54, 0), .028, .09, blk)
	_flush(k); Arena.drumkit(set_, Vector3(0, D, -2.05), 0)
	for q: Array in [[0, Vector3(0, D, 1.78), 0.0], [1, Vector3(-1.62, D, 0), -PI / 2], [2, Vector3(1.62, D, 0), PI / 2], [3, Vector3(0, D - .46, -2.35), PI]]: var n := sh.band[q[0]].duplicate() as Node3D; n.position = q[1]; n.rotation = Vector3(0, q[2], 0); set_.add_child(n); players.append(n)
	top = Node3D.new(); add_child(top); var r := _kit(); top.add_child(r); var RG := RT + .55; var Y := WAIST + HU + .45
	for i in 8:
		var p := Vector3(cos(TAU * i / 8), 0, sin(TAU * i / 8)); var q := Vector3(cos(TAU * (i + 1) / 8), 0, sin(TAU * (i + 1) / 8)); r.truss(p * RG + Vector3(0, Y, 0), q * RG + Vector3(0, Y, 0), .3, steel); r.bar(p * RG + Vector3(0, Y, 0), p * RT + Vector3(0, Y - .5, 0), .03, steel)
		r.bar(p * (RT + .012) + Vector3(0, Y - .45, 0), p * (RW + .012) + Vector3(0, WAIST, 0), .045, Color(.62, .64, .68)); r.bar(p * (RW + .06) + Vector3(0, WAIST, 0), q * (RW + .06) + Vector3(0, WAIST, 0), .13, Color(.02, .02, .022))
		if i % 2 == 0: r.bar(p * RG + Vector3(0, Y, 0), p * RG + Vector3(0, Y + 11.5, 0), .035, Color(.13, .13, .13)); r.box(p * RG + Vector3(0, Y + .5, 0), Vector3(.28, .5, .28), Color(.10, .10, .11))
	for i in 12: var an := _ray_a(i); r.box(Vector3(cos(an) * RG, Y - .32, sin(an) * RG), Vector3(.34, .4, .34), blk)
	_flush(r)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var P := func(x: float, v: float) -> Vector3:
		var f := x - floorf(x); var A := Vector2.from_angle(floorf(x) * TAU / 8); var B := Vector2.from_angle((floorf(x) + 1) * TAU / 8); var u := A.lerp(B, f) * lerpf(RW, RT, v); u *= 1.0 - .05 * sin(f * PI) * sin(v * PI); return Vector3(u.x, WAIST + HU * v - .42 * sin(f * PI) * smoothstep(.7, 1.0, v), u.y)
	for i in 8:
		for a1 in 10:
			for b1 in 16:
				var x0 := i + a1 * .0999; var x1 := i + (a1 + 1) * .0999; var v0 := b1 / 16.0; var v1 := (b1 + 1) / 16.0; var mid: Vector3 = P.call((x0 + x1) / 2, .5); var n := Vector3(mid.x, 0, mid.z).normalized(); n = (n - Vector3(0, (RT - RW) / HU, 0)).normalized()
				for q: Array in [[x0, v0], [x1, v0], [x1, v1], [x0, v0], [x1, v1], [x0, v1]]: st.set_normal(n); st.set_uv(Vector2(q[0], q[1])); st.add_vertex(P.call(q[0], q[1]))
	fm = ShaderMaterial.new(); fm.shader = load("res://shaders/funnel.gdshader"); fm.set_shader_parameter("t0", FULL - 1.0); fm.set_shader_parameter("len", LOOK); var fn := MeshInstance3D.new(); fn.mesh = st.commit(); fn.material_override = fm; top.add_child(fn)
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 160:
		for j in 24:
			for q: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: st.set_normal(Vector3.UP); st.set_uv(Vector2((i + q[0]) / 20.0 - (.0005 if q[0] and i % 20 == 19 else 0.0), (j + q[1]) / 24.0)); st.add_vertex(Vector3.ZERO)
	var sm := st.commit()
	for i in 2:
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/skirt.gdshader"); m.set_shader_parameter("inner", i == 0); m.set_shader_parameter("rw", RW); m.set_shader_parameter("rb", RT); m.set_shader_parameter("hh", WAIST - .45); m.render_priority = i
		var n := MeshInstance3D.new(); n.mesh = sm; n.material_override = m; n.position.y = WAIST; n.custom_aabb = AABB(Vector3(-4, -7, -4), Vector3(8, 8, 8)); add_child(n); skirts.append(n)
	var bm := a.beam_mat.duplicate() as ShaderMaterial; bm.set_shader_parameter("sweep", .035); bm.set_shader_parameter("gain", .62); bm.set_shader_parameter("own", true); bm.render_priority = 2; var mm := sh._mm(a.cone, 12, bm); rays = sh.get_child(sh.get_child_count() - 1)
	for i in 12:
		var an := _ray_a(i); var o := Vector3(cos(an) * RG, Y - .5, Z + sin(an) * RG); var g := _hit(i); var y := (o - g).normalized(); var ln := (o - g).length() * 1.12; var x := y.cross(Vector3(-sin(an), 0, cos(an))).normalized(); mm.set_instance_transform(i, Transform3D(Basis(x * .62, y * ln, x.cross(y) * .62), o)); mm.set_instance_custom_data(i, Color(.50, .78, 1.0, i * .083))
func _ray_a(i: int) -> float: return TAU * (i / 2) / 6.0 + (.10 if i % 2 else -.10) + .26
func _hit(i: int) -> Vector3: var an := _ray_a(i); return Vector3(cos(an) * 10.6, .6, Z + sin(an) * 10.6)
static func low(t: float) -> float: return smoothstep(START - 1, START + 7, t) * (1.0 - smoothstep(LIFT + 1.5, OVER + 5, t))      # 1 = funnel down over the stage, 0 = stored under the ceiling
func apply(t: float, out: float) -> float:                           # returns how far the room has turned to the hourglass
	var k := smoothstep(START, START + 3, t) * (1.0 - smoothstep(LIFT + 1, OVER, t)); var here := t > START + 1.2 and t < LIFT + .5; top.position.y = UP * (1.0 - low(t)); top.visible = t > START - .5 and t < OVER + .5 or t > Show.COUNT - 1.0; for p in players: p.visible = here
	var d := clampf((t - SHEET) / (FULL - SHEET), 0, 1) * (1.0 - smoothstep(LIFT, LIFT + 3.0, t)); var sk := smoothstep(SMOKE, SMOKE + 2.5, t) * (1.0 - smoothstep(LIFT + 1.5, LIFT + 3.5, t))
	for s in skirts: s.visible = d > .004; var m := s.material_override as ShaderMaterial; m.set_shader_parameter("drop", d); m.set_shader_parameter("smoke", sk)
	var mn := t > Show.MIDNIGHT; var pwr := maxf(smoothstep(PLAY - 1, PLAY + 2, t) * (1.0 - smoothstep(LIFT + 1, OVER, t)), .9 if mn else 0.0) * out; fm.set_shader_parameter("power", pwr); fm.set_shader_parameter("party_look", 1.0 if mn or t > SMOKE + 1.0 else 0.0)
	var q := clampf((t - FULL + 1.0) / LOOK, 0, 4.0); var i := int(q); var c: Color = COLS[i]; if i < 4: c = c.lerp(COLS[i + 1], smoothstep(.86, 1.0, q - i))
	if t < FULL: c = Color(1, .86, .70).lerp(c, smoothstep(SHEET, FULL, t))
	c = c.lerp(Color(.85, .93, 1), sk); RenderingServer.global_shader_parameter_set("glass", Vector4(c.r, c.g, c.b, k * out)); rays.visible = k > .02; (rays.material_override as ShaderMaterial).set_shader_parameter("gain", .62 * smoothstep(SHEET, FULL, t) * k); phones.visible = k < .02
	return k * out
