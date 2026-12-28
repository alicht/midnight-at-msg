class_name Gamehendge extends Node3D
## December 31, 2023: Gamehendge. A neon-edged rhombus frames the band and the story is acted out in and around it.
## From video stills (ids in docs/GAGS.md #16) and JamBase. Grandma in red reads to Jimmy on a bed that rides a stage lift, turntable at the headboard; the rhombus lies flat around the band, then hinges up as one solid box; lizards; Forbin in plaid on the top beam;
## Tela in a teal dress rides in on the big multibeast and flies from one hand; three long-necked beasts come up the floor; Wilson in a maroon tunic and flat black crown; Errand Wolfe in pale clothes among smoke jets; the Sloth in a white suit with crossed black straps, very slow;
## the white mockingbird with top hat and book; a line of lizards across the whole stage.  Estimated: sizes, counts, timing, faces, which parts of the stage people enter by (the side platform and ramp are ours), the close-up look of Errand Wolfe.
## Not built: Poster Nutbag (no picture found), Mr. Palmer's scene, the grandmother's return before "Colonel Forbin's Ascent", confetti.
const START := 264.0; const FOLD := 278.0; const LIZ := 286.0; const TELA := 302.0; const KING := 322.0; const SLOTH := 334.0; const LOW := 346.0; const CLIMB := 352.0; const BIRD := 356.0; const SHUT := 372.0; const OVER := 376.0
const W := 9.0; const L := 9.2; const X0 := -10.0; const ZF := -18.75; const DEEP := 4.75; const B := .42; const NL := 12; const NF := 6; const LANE := 4.5; const LANE2 := 0.15; const LIFT := Vector3(1.0, 0, -17.72)
static var lane := Vector4(LANE, 0, 0, 0); static var lane2 := Vector4(LANE2, 0, 0, 0)        # x, front z, back z, how open: people step aside, and so does the player
var neon: ShaderMaterial; var beams: MultiMesh; var liz: MultiMesh; var cast := {}; var bed: Node3D; var pit: MeshInstance3D; var ramp: Node3D; var beast: Node3D; var calves: Array[MeshInstance3D] = []; var bird: MeshInstance3D; var flag: Node3D; var wires: MultiMesh; var smoke: MultiMesh; var mats := {}; var on_ := false; var show_ := Vector2.ZERO; var spots := {}; var note_spots := false      # spots: where everyone is, for tools/hendge_clearance.gd
func _mi(m: Mesh, mat: Material, into: Node = self) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = m; n.material_override = mat; n.extra_cull_margin = 2.0; into.add_child(n); return n
func _mm(mesh: Mesh, n: int, mat: Material) -> MultiMesh:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.use_colors = true; m.mesh = mesh; m.instance_count = n
	for i in n: m.set_instance_color(i, Color.WHITE); m.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .001), Vector3(0, -9, 0)))
	var x := MultiMeshInstance3D.new(); x.multimesh = m; x.material_override = mat; x.custom_aabb = AABB(Vector3(-16, -2, -31), Vector3(32, 28, 48)); add_child(x); return m
func _beam() -> ArrayMesh:                                            # unit bar along X
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f in 6:
		var bs := Basis(Vector3.RIGHT, f * PI / 2) if f < 4 else Basis(Vector3.UP, PI / 2 if f == 4 else -PI / 2)
		for q: Array in [[-.5, 0], [.5, 0], [.5, 1], [-.5, 0], [.5, 1], [-.5, 1]]: st.set_normal(bs * Vector3(0, 0, 1)); st.set_uv(Vector2(q[1], q[0] + .5)); st.add_vertex(bs * Vector3(q[0], q[1] - .5, .5))
	return st.commit()
func _puppet(k: int) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/puppet.gdshader"); m.set_shader_parameter("kind", k); mats[k] = m; return m
func build() -> void:
	neon = ShaderMaterial.new(); neon.shader = load("res://shaders/neon.gdshader"); beams = _mm(_beam(), 12, neon)
	var s: Node = (load("res://models/gamehendge.glb") as PackedScene).instantiate(); var M := func(n: String) -> Mesh: return (s.find_child(n, true, false) as MeshInstance3D).mesh
	var names := ["lizard", "forbin", "rutherford", "maroon", "wilson", "sloth", "tela", "handler", "wolfe"]; var counts := [NL + NF, 1, 1, 1, 1, 1, 1, 8, 1]
	for i in 9: var m := ShaderMaterial.new(); m.shader = load("res://shaders/dancer.gdshader"); m.set_shader_parameter("role", i + 1 if i < 8 else 10); cast[names[i]] = _mm(M.call(names[i]), counts[i], m)
	liz = cast.lizard; bed = Node3D.new(); add_child(bed); var bm := _puppet(3); _mi(M.call("bed"), bm, bed).rotation.y = PI
	for q: Array in [["jimmy", 4, .42, -.62], ["grandma", 9, -.42, .10]]: var jm := ShaderMaterial.new(); jm.shader = load("res://shaders/dancer.gdshader"); jm.set_shader_parameter("role", q[1]); jm.set_shader_parameter("amount", 0.0); var j := _mi(M.call(q[0]), jm, bed); j.position = Vector3(q[2], -.25, .12); j.rotation.y = PI + (q[3] as float)
	var bk := _mi(M.call("book"), bm, bed); bk.position = Vector3(-.42 - .05, .98, .62); bk.rotation = Vector3(.75, .10, 0)
	var dk := StandardMaterial3D.new(); dk.albedo_color = Color(.035, .035, .04); dk.roughness = .7; var bk2 := StandardMaterial3D.new(); bk2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bk2.albedo_color = Color.BLACK; var pl := PlaneMesh.new(); pl.size = Vector2(1, 1); pit = _mi(pl, bk2)
	ramp = Node3D.new(); add_child(ramp)                               # platform beside the stage and a ramp down behind it: how the cast comes and goes
	for q: Array in [[Vector3(-12.45, Arena.DECK * .5 + .01, -17.85), Vector3(3.4, Arena.DECK, 2.1), 0.0], [Vector3(-13.3, Arena.DECK * .5 - .03, -21.15), Vector3(1.7, .10, 4.86), -.3805]]: var bb := BoxMesh.new(); bb.size = q[1]; var n := _mi(bb, dk, ramp); n.position = q[0]; n.rotation.x = q[2]
	var pu := _puppet(2); beast = Node3D.new(); add_child(beast); _mi(M.call("beast"), pu, beast)
	for i in 3: calves.append(_mi(M.call("calf"), pu))
	bird = _mi(M.call("bird"), _puppet(1)); s.free(); bird.scale = Vector3.ONE * 1.12; var sail := _puppet(4)
	for i in 2: var pm2 := PlaneMesh.new(); pm2.size = Vector2(1.5, 1.15); pm2.subdivide_width = 12; pm2.subdivide_depth = 4; pm2.orientation = PlaneMesh.FACE_Z; var sl := _mi(pm2, sail, beast); sl.position = Vector3([-.22, .22][i], 2.30, 1.05 + i * .22); sl.rotation = Vector3(0, -PI / 2 + [.30, -.22][i], .55)
	flag = Node3D.new(); add_child(flag); var cl := PlaneMesh.new(); cl.size = Vector2(1.35, .85); cl.subdivide_width = 14; cl.subdivide_depth = 4; cl.orientation = PlaneMesh.FACE_Z; var f := _mi(cl, sail, flag); f.position = Vector3(.70, 3.0, 0); var pole := CylinderMesh.new(); pole.top_radius = .018; pole.bottom_radius = .018; pole.height = 2.4; var pm := StandardMaterial3D.new(); pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; pm.albedo_color = Color(.12, .09, .07); _mi(pole, pm, flag).position = Vector3(0, 2.3, 0)
	var bx := BoxMesh.new(); bx.size = Vector3(.014, 1, .014); wires = _mm(bx, 4, pm)
	var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/puff.gdshader"); var q := QuadMesh.new(); q.size = Vector2(2, 2); smoke = _mm(q, 44 + JETS, sm)
static func angle(t: float) -> float:                                 # flat on the stage, steep, low for the king, steep, low for Forbin to board, steep, flat
	var a := lerpf(3.0, 54.0, smoothstep(FOLD, FOLD + 7.0, t)); a = lerpf(a, 38.0, smoothstep(KING - 1, KING + 3, t)); a = lerpf(a, 54.0, smoothstep(SLOTH, SLOTH + 4, t)); a = lerpf(a, 33.0, smoothstep(LOW - 4, LOW, t)); a = lerpf(a, 54.0, smoothstep(CLIMB, CLIMB + 5, t)); return deg_to_rad(lerpf(a, 3.0, smoothstep(SHUT - 1.0, OVER - .4, t)))
static func corners(t: float) -> Array[Vector3]:
	var a := angle(t); var e := Vector3(L * cos(a), L * sin(a), 0); var P: Array[Vector3] = []
	for k in 2: var o := Vector3(X0, Arena.DECK + .27, ZF - DEEP * k); P.append_array([o, o + Vector3(W, 0, 0), o + Vector3(W, 0, 0) + e, o + e])
	return P
static func top(t: float) -> Vector3: return corners(t)[3]             # upper left corner of the front face
static func dip(t: float) -> float: return maxf(_dip(TELA, t), _dip(KING, t))      # quick blackouts between scenes
static func path(s: float, off := 0.0) -> Transform3D:                # along the stage front (s = -x), round the side platform, down the ramp and away behind the stage; faces the way out
	var D := Arena.DECK + .05; var p := Vector3(-s, D, -17.6); var d := Vector3(-1, 0, 0)
	if s >= 12.0 and s < 14.042: var a := (s - 12.0) / 1.3; p = Vector3(-12.0 - 1.3 * sin(a), D, -18.9 + 1.3 * cos(a)); d = Vector3(-cos(a), 0, -sin(a))
	elif s >= 14.042: var q := s - 14.042; p = Vector3(-13.3, lerpf(D, .02, clampf(q / 4.5, 0, 1)), -18.9 - q); d = Vector3(0, 0, -1)
	return Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.z)), p + Vector3(d.z, 0, -d.x) * off)
static func _dip(c: float, t: float) -> float: return smoothstep(c - .5, c, t) * (1.0 - smoothstep(c + .5, c + 1.6, t))
static func bird_at(t: float) -> Vector3:
	var u := (t - BIRD) * TAU / 13.5; var p := Vector3(-8.4 * cos(u), 6.0 + .6 * sin(u * 1.5), -7.9 + 3.6 * sin(u)); var k := smoothstep(BIRD - 1.0, BIRD + 3.0, t); return Vector3(-15.5, 6.0, -10.5).lerp(p, k)
static func bird_time(t: float) -> float: return t if t > BIRD - 1 and t < OVER + .8 else (BIRD + 4 + (t - Show.MIDNIGHT - 3) if t > Show.MIDNIGHT + 3 and t < Show.FADE else -1.0)      # -1 when it is not flying
func _bar(i: int, a: Vector3, b: Vector3, up: Vector3) -> void:
	var d := b - a; var ln := d.length(); var x := d / maxf(ln, .001); var y := (up - x * up.dot(x)).normalized(); beams.set_instance_transform(i, Transform3D(Basis(x * (ln + B), y * B, x.cross(y) * B), (a + b) * .5))
func _frame(t: float) -> void:
	var P := corners(t)
	for k in 2:
		for i in 4: _bar(k * 4 + i, P[k * 4 + i], P[k * 4 + (i + 1) % 4], Vector3.BACK)
	for i in 4: _bar(8 + i, P[i], P[4 + i], Vector3.UP if i in [0, 1] else Vector3.RIGHT)
func tint(t: float) -> Color:
	var K := [[START, Color(.85, .55, .30)], [FOLD - 2, Color(.08, .30, 1)], [LIZ, Color(.30, .95, .16)], [TELA, Color(.05, .85, .50)], [TELA + 9, Color(.52, .14, 1)], [KING, Color(1, .10, .16)], [SLOTH + 1, Color(1, .72, .16)], [LOW, Color(.05, .75, .70)], [CLIMB, Color(.62, .16, .95)], [BIRD + 1, Color(.90, .16, .80)], [BIRD + 9, Color(1, .16, .14)]]; var c: Color = K[0][1]
	for k: Array in K: c = c.lerp(k[1], smoothstep(k[0], (k[0] as float) + 1.8, t))
	return c
func neon_col(t: float) -> Color:
	var K := [[START, Color(.55, .60, 1)], [LIZ + 1, Color(.25, 1, .30)], [TELA, Color(1, .18, .75)], [TELA + 9, Color(.75, .20, 1)], [KING, Color(1, .22, .08)], [SLOTH + 1, Color(1, .12, .30)], [LOW, Color(.10, 1, .60)], [CLIMB + 2, Color(1, .80, .30)], [BIRD + 2, Color(1, .55, .95)], [BIRD + 9, Color(1, .10, .10)]]; var c: Color = K[0][1]
	for k: Array in K: c = c.lerp(k[1], smoothstep(k[0], (k[0] as float) + 1.0, t))
	return c
func _put(n: String, i: int, p: Vector3, yaw: float, cd := Color(0, 0, 0, .3), pitch := 0.0) -> void:
	if note_spots: spots[n + str(i)] = p
	var m: MultiMesh = cast[n]; m.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch), p)); m.set_instance_custom_data(i, cd)
func _go(n: String, i: int, s: float, out: bool, moving: float, off: float, cd: Color, dy := 0.0) -> void:      # someone on the route: facing along it while walking (cheated to the house on the stage), the house when standing
	if s > 26.5: _hide(n, i); return
	var x := path(s, off); var yaw := x.basis.get_euler().y; var st := 1.0 - smoothstep(10.0, 12.0, s)
	if out: yaw += .27 * st
	else: yaw += PI - .27 * st
	_put(n, i, x.origin + Vector3(0, dy, 0), lerp_angle(PI + .25 * sin(show_.x * .8 + i * 1.7), yaw, moving), cd)
func _hide(n: String, i: int) -> void: (cast[n] as MultiMesh).set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .001), Vector3(0, -9, 0)))
func _wire(i: int, p: Vector3, show: bool) -> void: wires.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(1, maxf(24.0 - p.y, .01), 1)) if show else Basis.from_scale(Vector3.ONE * .001), Vector3(p.x, (24.0 + p.y) * .5, p.z)))
const PILE := [Vector3(-1.15, 0, .35), Vector3(-.40, 0, .42), Vector3(.40, 0, .42), Vector3(1.15, 0, .35), Vector3(-1.55, 0, -.15), Vector3(1.55, 0, -.15), Vector3(-.72, .52, .05), Vector3(0, .56, .10), Vector3(.72, .52, .05), Vector3(-.40, .98, -.18), Vector3(.40, .98, -.18), Vector3(2.2, 0, .3)]
func _lizards(t: float) -> void:
	var D := Arena.DECK + .05; var FIN := BIRD - 6.0
	for i in NL:
		var h := fposmod(i * .618 + .2, 1.0); var hs := 3.0 - (i - 5.5) * 1.12; var off := .05 - .42 * (i % 2); var out := false; var s := maxf(hs, 27.0 - 3.0 * (t - (LIZ - 4.5 + (11 - i) * .42))); var mv := smoothstep(hs, hs + .7, s)
		var pile: Vector3 = PILE[i] + Vector3(-3.6, D, -17.85); pile.z = maxf(pile.z, -18.3); var high := float(pile.y > D + .2); var k := smoothstep(LIZ + 7.4 + (i % 6) * .15 + high * .8, LIZ + 8.8 + (i % 6) * .15 + high, t) * (1.0 - smoothstep(TELA - 3.6, TELA - 2.4, t))
		var lv := TELA - 2.3 + i * .10
		if t > lv: s = hs + 3.0 * (t - lv); mv = smoothstep(0, .4, t - lv); out = true
		if t > FIN: var spot := 8.6 - 1.47 * i; s = maxf(spot, 24.0 - 3.2 * (t - FIN - (11 - i) * .42)); mv = smoothstep(spot, spot + .7, s); out = false; off = -.28
		var cr := lerpf(.55 + .35 * sin(t * 1.7 + i * 1.9) * (1.0 - mv), [1.0, .8, .45][int(clampf((pile.y - D) * 2.0, 0, 2))], k); var arms := .5 + .5 * sin(t * 1.9 + i * .9) * (1.0 - k); var g := maxf(mv * .7, .85 * (1.0 - k))
		if t > FIN and mv < .5: cr = .22 + .16 * sin(t * 3.4 + i * .55); arms = .5 + .5 * sin(t * 1.7 - i * .55)      # the line: arms go up in a wave
		if s > 24.0 and t > FIN: _hide("lizard", i)
		elif k > .001: var p := Vector3(-s, D, -17.6 + off).lerp(pile, k); p.y += sin(k * PI) * .25 * high; _put("lizard", i, p, PI + sin(t * .8 + i) * .25 * (1.0 - k), Color(cr, g, arms, h))
		else: _go("lizard", i, s, out, mv, off, Color(cr, g, arms, h))
	var z := lerpf(11.5, -11.5, clampf((t - SLOTH - 1.0) / 25.0, 0, 1)); var f := t > SLOTH and t < OVER                      # six more prowl through the crowd
	for i in NF:
		if f: _put("lizard", NL + i, Vector3(LANE2 + (.34 if i % 2 else -.34) + sin(t * 1.3 + i * 2) * .10, .02, z + i * .92), sin(t * 1.1 + i * 1.7) * .5, Color(.55 + .30 * sin(t * 1.6 + i), .8, .5 + .5 * sin(t * 1.4 + i * 2), fposmod(i * .37, 1.0)))
		else: _hide("lizard", NL + i)
	var o := smoothstep(SLOTH - 2, SLOTH + .5, t) * (1.0 - smoothstep(OVER - .5, OVER + .8, t)); lane2 = Vector4(LANE2, z - 1.0, z + 5.5, o)
static func beast_s(t: float) -> float: var a := t - TELA; return -6.5 + .75 * clampf(a - .6, 0, 6.6) + 1.9 * maxf(a - 9.0 - .4 * (1.0 - exp(-maxf(a - 9.0, 0))), 0.0)      # walks in with its rider, stops while she takes off, leaves
static func herd_z(t: float) -> float: return lerpf(13.0, -12.2, clampf((t - TELA + 3.0) / 30.0, 0, 1))
func _lift(up: float) -> float: return Arena.DECK + .05 - 1.95 * (1.0 - up)
func _cast(t: float) -> void:
	var D := Arena.DECK + .05; var bu := smoothstep(START + 1, START + 5, t) * (1.0 - smoothstep(FOLD - 2.5, FOLD + .5, t)); bed.visible = bu > .001; bed.position = Vector3(LIFT.x, _lift(bu), LIFT.z)
	var wl := 1.0 - smoothstep(KING + 10.0, KING + 12.2, t); var su := smoothstep(SLOTH + .6, SLOTH + 3.4, t); var hole := 1.0 if (bu > .001 and bu < .999) or (t > KING + 9.8 and t < SLOTH + 3.4) else 0.0; pit.visible = hole > 0; pit.scale = Vector3(3.5, 1, 1.38) if t < LIZ else Vector3(1.3, 1, 1.25); pit.position = Vector3(LIFT.x + (.42 if t < LIZ else 0.0), D + .012, LIFT.z)
	if t > LIZ + 8.2 and t < TELA - 2.6: _put("maroon", 0, Vector3(-3.6, D + 1.62 + .1 * sin(t * 2.0), -18.0), PI, Color(.5 + .5 * sin(t * 1.6), .1, 0, .37))
	else: _hide("maroon", 0)
	# Forbin and Rutherford lead the lizards on; Forbin comes back later and is lifted onto the beam
	var fs := maxf(-5.2, 27.0 - 3.0 * (t - LIZ + 5.3)); var rs := maxf(-6.7, 27.0 - 3.0 * (t - LIZ + 5.9)); var lf := TELA - 1.0; var fo := t > lf and t < SLOTH
	if fo: fs = -5.2 + 3.0 * (t - lf); rs = -6.7 + 3.0 * (t - lf)
	var rm := smoothstep(0, .4, t - lf) if fo else smoothstep(-6.7, -6.0, rs)
	if t < SLOTH: _go("rutherford", 0, rs, fo, rm, .15, Color(0, rm * .9, 0, .15))
	else: _hide("rutherford", 0)
	var rise := smoothstep(LOW + .3, LOW + 4.6, t); var fp := Vector3.ZERO
	if t < SLOTH: var fm := smoothstep(0, .4, t - lf) if fo else smoothstep(-5.2, -4.5, fs); _go("forbin", 0, fs, fo, fm, .15, Color(0, fm * .9, 0, .82))
	else:
		fs = maxf(3.4, 21.0 - 2.7 * (t - SLOTH - 3.6)); var fm := smoothstep(3.4, 4.1, fs); var tp := top(t); fp = path(fs, .30).origin.lerp(Vector3(tp.x + 2.4, tp.y + B * .5, ZF), rise); fp.y += sin(rise * PI) * 1.0; var cd := Color(smoothstep(BIRD - 1, BIRD, t) * (.6 + .4 * sin(t * 2.2)), fm * .9 + sin(rise * PI) * .3, 0, .82)
		if rise > .001: _put("forbin", 0, fp, PI + .30 * sin(t * .5), cd)
		else: _go("forbin", 0, fs if fs < 20.9 else 99.0, false, fm, .30, cd)
	_wire(0, fp + Vector3(-.14, 1.0, 0), rise > .001 and t < OVER); _wire(1, fp + Vector3(.14, 1.0, 0), rise > .001 and t < OVER)
	# the big beast with Tela on its back; she takes off from it and flies by one hand
	var a := t - TELA; var bs := beast_s(t); beast.visible = a > .2 and bs < 26.0; beast.transform = path(bs); var seat := path(beast_s(minf(t, TELA + 8.6))).origin + Vector3(.25, .98, 0)
	for i in 2:
		if beast.visible: var hx := path(bs + [1.42, -1.62][i], .16); _put("handler", 6 + i, hx.origin, hx.basis.get_euler().y, Color(.75, .55 if a < 7.0 or a > 9.0 else .1, 0, [.2, .6][i]))
		else: _hide("handler", 6 + i)
	var fly := smoothstep(8.6, 12.0, a); var env := smoothstep(10.0, 13.0, a); var hang := smoothstep(7.8, 8.8, a); var c := Vector3(4.0 + 1.5 * sin((a - 8.6) * .8) * env, 6.2 + .6 * sin(a * .9) * env, -17.05 + .28 * cos(a * .8) * env); var q := seat.lerp(c, fly); q.y = lerpf(q.y, 17.5, smoothstep(17.0, 20.2, a) * smoothstep(17.0, 20.2, a))
	if a > .2 and a < 20.2:
		var X := Transform3D(Basis(Vector3.UP, PI + .15 * sin(a * 1.3) * (1.0 - hang) + maxf(a - 9.0, 0) * 1.25) * Basis(Vector3.RIGHT, -.42 * env), q); (cast.tela as MultiMesh).set_instance_transform(0, X); (cast.tela as MultiMesh).set_instance_custom_data(0, Color(hang, 0, 1.0 - smoothstep(8.4, 9.6, a), .61)); var hd := X * Vector3(.225, 1.99, 0); _wire(2, hd, a > 6.5); _wire(3, hd + Vector3(.03, 0, 0), a > 6.5)
	else: _hide("tela", 0); _wire(2, q, false); _wire(3, q, false)
	# Wilson shows in the smoke after the blackout, stays at his end of the stage, then leaves
	var ws := lerpf(7.4, 5.4, smoothstep(KING + 1.5, KING + 6, t)) + 2.0 * maxf(t - LOW + 6.0, 0); var wm := smoothstep(0, .5, t - LOW + 6.0)
	if t > KING + .2 and t < LOW + 4: _go("wilson", 0, ws, true, wm, -.33, Color((1.0 - wm) * (.5 + .5 * sin(t * 1.1)), wm * .8 + .35 * smoothstep(KING + 6, KING + 5, t) * (1.0 - wm), 0, .27))
	else: _hide("wilson", 0)
	# Errand Wolfe sprints on, plays to the jets, and goes down on the lift that brings the Sloth up
	var es := maxf(-LIFT.x, 20.0 - 4.4 * (t - KING - 2.6)); var em := smoothstep(-1.0, -.2, es)
	if t > KING + 2.6 and wl > .001: _go("wolfe", 0, es, false, em, lerpf(LIFT.z + 17.6, .33, smoothstep(-.6, 1.5, es)), Color((1.0 - em) * (.5 + .5 * sin(t * 2.6)), .95 * em + .4 * (1.0 - em) * wl, 0, .44), _lift(wl) - D)
	else: _hide("wolfe", 0)
	if t > SLOTH + .6 and t < OVER: _put("sloth", 0, Vector3(LIFT.x - .15 * maxf(t - SLOTH - 4.5, 0), _lift(su), lerpf(LIFT.z, -17.28, smoothstep(SLOTH + 4.5, SLOTH + 9, t))), PI - .95 * smoothstep(SLOTH + 3, SLOTH + 6, t), Color(.35 + .35 * sin(t * .45), .30 * su, 0, .5))     # 15 cm a second, and it never stops
	else: _hide("sloth", 0)
	# three beasts up the floor, two people under each, then the banner
	var bz := herd_z(t); var ba := t > TELA - 3 and t < OVER; flag.visible = ba
	for i in 3:
		var z := bz + i * 1.75; calves[i].visible = ba; calves[i].transform = Transform3D(Basis(Vector3.UP, sin(t * .7 + i * 2.0) * .16).scaled(Vector3.ONE * [1.0, .88, 1.06][i]), Vector3(LANE + [-.10, .14, -.04][i], .03 * absf(sin(t * 2.1 + i)), z))
		for k in 2:
			if ba: _put("handler", i * 2 + k, Vector3(LANE + [-.10, .14, -.04][i], 0, z + [-.20, .38][k]), 0.0, Color(.72 if k == 0 else 0.0, .85, 0, .1 + .13 * (i * 2 + k)))
			else: _hide("handler", i * 2 + k)
	flag.position = Vector3(LANE + .30, 0, bz + 4.75); lane = Vector4(LANE, bz - 1.5, bz + 5.1, smoothstep(TELA - 6, TELA - 3, t) * (1.0 - smoothstep(OVER - .5, OVER + .8, t)))
const JETS := 72
func _jets(t: float) -> void:                                         # two tall white jets at the front of the stage
	for i in JETS:
		var life := 1.5; var st := life / (JETS / 2.0); var j := i / 2; var born := floorf((t - j * st) / life) * life + j * st; var age := t - born; var b := born - KING; var c := born - BIRD - 9.0; var ok := (b > 2.0 and b < 4.2) or (b > 5.4 and b < 6.6) or (b > 7.8 and b < 9.4) or (c > 0 and c < 2.2) or (c > 3.4 and c < 4.6)
		if not ok: smoke.set_instance_transform(44 + i, Transform3D(Basis.from_scale(Vector3.ONE * .001), Vector3(0, -9, 0))); continue
		var h := fposmod(sin(born * 91.7 + i) * 43758.5, 1.0); var u := 1.0 - exp(-age * 2.6)
		smoke.set_instance_transform(44 + i, Transform3D(Basis.from_scale(Vector3.ONE * (.13 + u * .50 + age * .12)), Vector3([-2.6, 2.9][i % 2] + (h - .5) * u * .8, Arena.DECK + .2 + 5.2 * u, -17.12))); smoke.set_instance_custom_data(44 + i, Color((1.0 - age / life) * .85, 0, 0, h))
func _smoke(t: float) -> void:
	for i in 44:
		var born := floorf((t - i * .1) / 4.4) * 4.4 + i * .1; var age := t - born; var ok := (born > FOLD - 1 and born < FOLD + 5) or (born > LIZ - 1 and born < LIZ + 5) or (born > TELA - 1.5 and born < TELA + 2) or (born > KING - 2 and born < SLOTH) or (born > CLIMB and born < SHUT); var s := -1.0 if i % 2 else 1.0; var h := fposmod(sin(born * 12.9) * 43758.5, 1.0)
		if not ok or age < 0.0: smoke.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .001), Vector3(0, -9, 0))); continue
		smoke.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (.5 + age * .62)), Vector3(s * (9.9 - age * (.5 + h)), Arena.DECK + .5 + age * (.25 + .35 * h), -18.2 - h * 3.0 - age * .3))); smoke.set_instance_custom_data(i, Color((1.0 - age / 4.4) * .30 * smoothstep(0, .5, age), 0, 0, h))
func apply(t: float, out: float) -> float:                           # returns how far the room has gone over to Gamehendge
	on_ = t > START - .2 and t < OVER + .8 and out > .02; var ny := t > Show.MIDNIGHT + 3 and t < Show.FADE; visible = on_ or ny; bird.visible = (on_ and t > BIRD - 1) or ny
	if bird.visible:
		var bt := bird_time(t); var p := bird_at(bt); var d := (bird_at(bt + .15) - bird_at(bt - .15)).normalized(); var d2 := (bird_at(bt + .55) - bird_at(bt + .25)).normalized(); var roll := clampf(Vector2(d.x, d.z).angle_to(Vector2(d2.x, d2.z)) * 2.2, -.5, .5); bird.transform = Transform3D((Basis.looking_at(d, Vector3.UP) * Basis(Vector3.RIGHT, .20) * Basis(Vector3.BACK, -roll)).scaled(Vector3.ONE * 1.12), p)
	for n: Node3D in get_children(): if n != bird and not on_: n.visible = false
	if not on_: lane.w = 0; lane2.w = 0; _lanes(); return 0.0
	for n: Node3D in get_children(): if n is MultiMeshInstance3D: n.visible = true
	show_.x = t; ramp.visible = true; pit.visible = false; _frame(t); neon.set_shader_parameter("neon", neon_col(t)); neon.set_shader_parameter("power", smoothstep(FOLD - 3.0, FOLD - .5, t) * (1.0 - .75 * dip(t)) * (1.0 - smoothstep(OVER - 1.5, OVER - .3, t)))
	_lizards(t); _cast(t); _smoke(t); _jets(t); _lanes(); for k: int in mats: (mats[k] as ShaderMaterial).set_shader_parameter("glow", [0.0, .95, .62, .8, .7][k] * out * (1.0 - .85 * dip(t)))
	return smoothstep(START - 1, START + 1, t) * (1.0 - smoothstep(OVER - 1, OVER, t))
func _lanes() -> void: RenderingServer.global_shader_parameter_set("lane_a", lane); RenderingServer.global_shader_parameter_set("lane_b", lane2)
static func clear(p: Vector3) -> Vector3:                             # the player steps out of the parade's way too
	for l: Vector4 in [lane, lane2]:
		if l.w > .3 and p.z > l.y - .6 and p.z < l.z + .6 and absf(p.x - l.x) < 1.35: p.x = l.x + (1.35 if p.x >= l.x else -1.35)
	return p
