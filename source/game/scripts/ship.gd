class_name Ship extends Node3D
## December 31, 2017: "Soul Planet". The stage becomes a sailing ship and the audience, wearing light-up wristbands, becomes the sea.
## From stills (qQLBGSUY37Q, eeEpA_DvkY0, Ql0jAv1tJEM, rZA5DqI3jU0): square mainsail with a high arched foot held by two corners, small topsail, truss yards and hanging truss mast,
## big fans blowing the sail, skull flag, red-suited crew on ropes and aloft, a wheeled cannon each side firing smoke and paper. No wooden hull appears in any still, so none is built.
## Estimated: all sizes, crew count (8), cannon details, timing, lowering in from the roof. The flag is the real design (Phish's logo, see NOTICE.md).
const G := 376.0 + Show.LATER; const DARK := G; const IN := G + 3.0; const SET := G + 9.0; const FULL := G + 15.0; const FIRE := [G + 25.0, G + 37.0, G + 51.0]
const YARD := 13.0; const TOPY := 16.3; const MZ := -16.55; const SZ := -17.15; const GUN := Vector3(9.75, 1.84, -18.0)
var rig: Arena; var main: ShaderMaterial; var tops: ShaderMaterial; var crew: ShaderMaterial; var aloft: Node3D; var puffs: MultiMesh; var bursts: Array[ShaderMaterial] = []; var flash: MultiMesh; var guns: Array[Node3D] = []; var bands: MultiMeshInstance3D; var rng := RandomNumberGenerator.new()
var hide_: Array[Node3D] = []
func _cloth(nx: int, ny: int, mat: Material, into: Node3D, at: Vector3) -> void:
	var a := []; a.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array()
	for j in ny + 1: for i in nx + 1: v.append(Vector3(i, -j, 0) * .1); u.append(Vector2(float(i) / nx, float(j) / ny))
	for j in ny: for i in nx: var k := j * (nx + 1) + i; ix.append_array([k, k + 1, k + nx + 1, k + 1, k + nx + 2, k + nx + 1])
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var n := MeshInstance3D.new(); n.mesh = m; n.material_override = mat; n.custom_aabb = AABB(Vector3(-10, -12, -5), Vector3(20, 14, 10)); n.position = at; into.add_child(n)
func _flush(k: Arena) -> void:                                       # turns a kit's boxes and cylinders into two draw calls
	var b := BoxMesh.new(); b.size = Vector3.ONE; var c := CylinderMesh.new(); c.top_radius = 1; c.bottom_radius = 1; c.height = 1; c.radial_segments = 20; c.rings = 1
	for q: Array in [[b, k.boxes], [c, k.cyls]]:
		if not (q[1] as Array).is_empty(): k.mm(q[0], q[1], k.surf).custom_aabb = AABB(Vector3(-20, -10, -30), Vector3(40, 40, 40))
func _kit() -> Arena: var k := Arena.new(); k.surf.shader = load("res://shaders/surface.gdshader"); return k
func build(a: Arena, sh: Show, c: Crowd) -> void:
	rng.seed = 2017; rig = _kit(); add_child(rig); var rope := Color(.62, .50, .32); var steel := Color(.20, .21, .22); var dk := Arena.DECK
	rig.truss(Vector3(-7.4, YARD + .25, MZ), Vector3(7.4, YARD + .25, MZ), .42, steel); rig.truss(Vector3(-6.0, TOPY + .2, MZ), Vector3(6.0, TOPY + .2, MZ), .34, steel); rig.truss(Vector3(0, 7.9, MZ + .55), Vector3(0, TOPY + .4, MZ + .55), .42, steel)
	for x: float in [-7.0, 0.0, 7.0]: rig.bar(Vector3(x, YARD + .4, MZ), Vector3(x * .8, 26, MZ), .04, Color(.13, .13, .13))
	for s: float in [-1, 1]:
		for q: Array in [[Vector3(0, 7.9, MZ + .55), Vector3(s * 8.7, dk, -17.6)], [Vector3(0, 7.9, MZ + .55), Vector3(s * 4.6, dk, -17.2)], [Vector3(s * 7.4, YARD, MZ), Vector3(s * 9.9, dk, -20.5)], [Vector3(s * 6.0, TOPY, MZ), Vector3(s * 7.3, YARD, MZ)], [Vector3(s * 8.1, 4.45, SZ), Vector3(s * 8.85, dk + 1.25, -16.95)], [Vector3(s * 8.1, 4.45, SZ), Vector3(s * 8.2, dk + .05, -20.0)]]: rig.bar(q[0], q[1], .035, rope)
	var fan := MultiMesh.new(); fan.transform_format = MultiMesh.TRANSFORM_3D; fan.use_custom_data = true; var fq := QuadMesh.new(); fq.size = Vector2(.92, .92); fan.mesh = fq; var F := []
	for x: float in [-5.6, -4.1, -2.6, -1.3, 1.3, 2.6, 4.1, 5.6]:
		F.append(Vector3(x, YARD - 1.0, MZ + .30)); rig.bar(Vector3(x, YARD + .1, MZ + .1), Vector3(x, YARD - .95, MZ + .42), .05, steel); rig.cyl(Vector3(x, YARD - 1.0, MZ + .42), .10, .22, Color(.12, .12, .13), Basis(Vector3.RIGHT, PI / 2))
		if absf(x) > 2 and absf(x) < 5: F.append(Vector3(x, YARD + 1.0, MZ + .30)); rig.bar(Vector3(x, YARD + .4, MZ + .1), Vector3(x, YARD + .95, MZ + .42), .05, steel)
	fan.instance_count = F.size(); for i in F.size(): fan.set_instance_transform(i, Transform3D(Basis(Vector3.RIGHT, -.10), F[i])); fan.set_instance_custom_data(i, Color(0, 0, 0, rng.randf()))
	var fn := MultiMeshInstance3D.new(); fn.multimesh = fan; var fm := ShaderMaterial.new(); fm.shader = load("res://shaders/fan.gdshader"); fn.material_override = fm; rig.add_child(fn)
	_flush(rig); main = ShaderMaterial.new(); main.shader = load("res://shaders/sail.gdshader"); tops = main.duplicate(); _cloth(56, 40, main, rig, Vector3(0, YARD, SZ))
	for k: Array in [["top_w", 5.4], ["foot_w", 6.3], ["height", 2.75], ["arch", .55], ["belly", .95], ["seed", 7.0]]: tops.set_shader_parameter(k[0], k[1])
	_cloth(40, 14, tops, rig, Vector3(0, TOPY, SZ + .1)); var flm := ShaderMaterial.new(); flm.shader = load("res://shaders/flag.gdshader"); flm.set_shader_parameter("art", load("res://textures/flag_2017.png")); var fl := Node3D.new(); fl.position = Vector3(.35, YARD - .75, MZ + 1.0); fl.rotation.y = -.18; rig.add_child(fl); _cloth(26, 14, flm, fl, Vector3.ZERO)
	_crew(); _guns(sh, a); _bands(c)
func _crew() -> void:
	var s: Node = (load("res://models/crowd.glb") as PackedScene).instantiate(); var mesh := (s.find_child("sailor", true, false) as MeshInstance3D).mesh; crew = ShaderMaterial.new(); crew.shader = load("res://shaders/dancer.gdshader"); crew.set_shader_parameter("amount", .0); crew.set_shader_parameter("crew", true); var D := Arena.DECK + .05
	for q: Array in [[Vector3(-9.35, D, -16.75), .75], [Vector3(9.35, D, -16.75), -.75], [Vector3(-1.0, D, -17.35), PI + .5], [Vector3(-10.35, D, -18.9), 2.5], [Vector3(-9.0, D, -19.0), -2.5], [Vector3(10.35, D, -18.9), -2.5], [Vector3(9.0, D, -19.0), 2.5], [Vector3(.55, YARD + .5, MZ + .1), PI]]:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.mesh = mesh; m.instance_count = 1; m.set_instance_transform(0, Transform3D()); m.set_instance_custom_data(0, Color(0, 0, 0, rng.randf())); var n := MultiMeshInstance3D.new(); n.multimesh = m; n.material_override = crew; n.position = q[0]; n.rotation.y = q[1]; n.extra_cull_margin = 1.0
		if q[0].y > 5: rig.add_child(n); aloft = n
		else: add_child(n); hide_.append(n)
	s.free()
func _lathe(k: Arena.Geo, P: Array, seg := 28) -> void:              # [distance along barrel, radius, color]
	for i in P.size() - 1:
		for j in seg:
			var a := TAU * j / seg; var b := TAU * (j + 1) / seg; var A := Vector3(cos(a), sin(a), 0); var B := Vector3(cos(b), sin(b), 0); var z := Vector3(0, 0, 1); k.quad(A * P[i][1] - z * P[i][0], B * P[i][1] - z * P[i][0], B * P[i + 1][1] - z * P[i + 1][0], A * P[i + 1][1] - z * P[i + 1][0], P[i][2])
func _guns(sh: Show, a: Arena) -> void:
	var iron := Color(.13, .12, .115); var brass := Color(.62, .44, .16); var wood := Color(.36, .19, .08); var red_ := Color(.42, .07, .05)
	for s: float in [-1, 1]:
		var g := Node3D.new(); g.position = Vector3(s * GUN.x, GUN.y, GUN.z); g.rotation.y = PI + s * .42; add_child(g); guns.append(g); hide_.append(g); var geo := Arena.Geo.new()
		_lathe(geo, [[-.62, .02, brass], [-.60, .09, brass], [-.50, .10, brass], [-.46, .05, iron], [-.42, .24, iron], [-.36, .31, iron], [-.30, .32, brass], [-.24, .32, iron], [.25, .29, brass], [.32, .285, iron], [.95, .245, brass], [1.02, .24, iron], [1.45, .225, brass], [1.50, .27, iron], [1.62, .30, brass], [1.68, .285, iron], [1.68, .19, Color(.01, .01, .01)], [1.1, .18, Color(.005, .005, .005)], [1.1, .0, Color(.005, .005, .005)]])
		var bn := geo.node(_kit_mat()); var piv := Node3D.new(); piv.position = Vector3(0, .98, 0); piv.rotation.x = .72; piv.add_child(bn); g.add_child(piv); g.set_meta("piv", piv)
		var k := _kit(); g.add_child(k)
		for w: float in [-1, 1]:
			k.box(Vector3(w * .37, .74, .25), Vector3(.09, .30, 1.5), wood, k.boxes, 0, -.28); var hub := Vector3(w * .56, .62, .05); k.cyl(hub, .11, .24, brass, Basis(Vector3.BACK, PI / 2))
			for i in 20:
				var t := TAU * i / 20.0; var t2 := TAU * (i + 1) / 20.0; k.bar(hub + Vector3(0, sin(t), cos(t)) * .57, hub + Vector3(0, sin(t2), cos(t2)) * .57, .085, red_); k.bar(hub + Vector3(0, sin(t), cos(t)) * .618, hub + Vector3(0, sin(t2), cos(t2)) * .618, .07, iron, k.boxes, .02)
				if i % 2 == 0: k.bar(hub, hub + Vector3(0, sin(t), cos(t)) * .56, .05, wood)
		k.cyl(Vector3(0, .62, .05), .05, 1.15, iron, Basis(Vector3.BACK, PI / 2)); k.bar(Vector3(0, .55, .8), Vector3(0, .06, 1.7), .16, wood); _flush(k)
	var pm := ShaderMaterial.new(); pm.shader = load("res://shaders/puff.gdshader"); var q := QuadMesh.new(); q.size = Vector2(2, 2); puffs = sh._mm(q, 96, pm); hide_.append(sh.get_child(sh.get_child_count() - 1)); flash = sh._mm(q, 2, a.flare_mat); hide_.append(sh.get_child(sh.get_child_count() - 1))
	var paper := QuadMesh.new(); paper.size = Vector2(.05, .16)
	for f: float in FIRE:
		var bm := ShaderMaterial.new(); bm.shader = load("res://shaders/burst.gdshader"); bm.set_shader_parameter("fire", f); bursts.append(bm); var m := sh._mm(paper, 1100, bm); hide_.append(sh.get_child(sh.get_child_count() - 1))
		for i in 1100:
			var g := guns[i % 2]; var mz := muzzle(g); m.set_instance_transform(i, Transform3D(Basis(Quaternion(Vector3.UP, mz[1])), mz[0])); m.set_instance_color(i, [Color(.12, .20, .75), Color(.85, .88, .92), Color(.10, .45, .70), Color(.55, .60, .68)][rng.randi() % 4]); m.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), rng.randf()))
func _kit_mat() -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/surface.gdshader"); return m
func muzzle(g: Node3D) -> Array: var t := g.transform * Transform3D(Basis(Vector3.RIGHT, .72), Vector3(0, .98, 0)); return [t * Vector3(0, 0, -1.75), (t.basis * Vector3(0, 0, -1)).normalized()]
func _bands(c: Crowd) -> void:
	var L := []
	for n: Array in c.nodes:
		var far: bool = n[1] == 0.0 and n[2] == 30.0 or n[1] == 34.0     # each fan appears once in these two sets
		if not far: continue
		var mm: MultiMesh = n[0].multimesh
		for i in mm.instance_count: var t := mm.get_instance_transform(i); L.append([n[0].position + t * Vector3([-.24, .24][i % 2], [1.92, 1.80, 1.30][i % 3], -.22), mm.get_instance_custom_data(i).a])
	var q := QuadMesh.new(); q.size = Vector2(2, 2); var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.mesh = q; m.instance_count = L.size()
	for i in L.size(): m.set_instance_transform(i, Transform3D(Basis(), L[i][0])); m.set_instance_custom_data(i, Color(0, 0, 0, L[i][1]))
	bands = MultiMeshInstance3D.new(); bands.multimesh = m; bands.custom_aabb = AABB(Vector3(-62, -5, -62), Vector3(124, 45, 124)); var w := ShaderMaterial.new(); w.shader = load("res://shaders/wrist.gdshader"); bands.material_override = w; add_child(bands); print("wristbands ", L.size())
func apply(t: float, out: float) -> float:                           # returns how far the ship look has taken over, 0..1
	var k := smoothstep(DARK + 1, IN + 1, t); var on := t > DARK + 1.5 and out > .02; RenderingServer.global_shader_parameter_set("ship", k * out * (1.0 - .55 * smoothstep(Show.COUNT, Show.COUNT + 2.5, t)) * (1.0 - .8 * smoothstep(FIRE[2] - .1, FIRE[2] + .6, t))); bands.visible = on; rig.visible = on
	for n in hide_: n.visible = on
	if not on: return 0.0
	var land := smoothstep(IN - 2.5, SET - 1, t); rig.position = Vector3(0, (1.0 - land) * 10.0, 0); var sway := smoothstep(SET, FULL + 4, t); rig.rotation = Vector3(0, 0, sin(t * .62) * .014 * sway); rig.position.x = sin(t * .62) * .12 * sway
	main.set_shader_parameter("drop", .04 + .96 * smoothstep(SET, FULL, t)); tops.set_shader_parameter("drop", .06 + .94 * smoothstep(SET + 2, FULL + 1, t))
	var moon := smoothstep(FIRE[0] - 3, FIRE[0] - .5, t) * (1.0 - smoothstep(FIRE[1] + 5, FIRE[1] + 9, t)); var party := smoothstep(FIRE[2] - .1, FIRE[2] + .6, t)
	for m: ShaderMaterial in [main, tops]: m.set_shader_parameter("moon", moon); m.set_shader_parameter("party", party)
	for i in 2:
		var kick := 0.0; var fl := 0.0
		for f: float in FIRE: var age := t - f; if age > 0: kick += exp(-age * 2.2) * minf(age * 14, 1); fl += exp(-age * 9)
		var g := guns[i]; var back := g.transform.basis * Vector3(0, 0, 1); g.position = Vector3((-1.0 if i == 0 else 1.0) * GUN.x, GUN.y, GUN.z) + Vector3(back.x, 0, back.z) * kick * .45; (g.get_meta("piv") as Node3D).rotation.x = .72 + kick * .06; var mz := muzzle(g)
		flash.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (.01 + 3.2 * minf(fl, 1))), mz[0])); flash.set_instance_custom_data(i, Color(1, .8, .5) * minf(fl, 1) * 2.0)
		for j in 48:
			var n := i * 48 + j; var h := fposmod(sin(n * 12.9898) * 43758.5, 1.0); var h2 := fposmod(sin(n * 78.233) * 12543.1, 1.0); var age := -1.0
			for f: float in FIRE: if t > f + h * .5: age = t - f - h * .5
			if age < 0 or age > 7: puffs.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * .001), Vector3(0, -4, 0))); continue
			var d: Vector3 = mz[1] + Vector3(h - .5, h2 - .4, fposmod(h * 7.7, 1.0) - .5) * .75; var r := 1.0 - exp(-age * 2.6); puffs.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3.ONE * (.18 + r * (.65 + h2 * .6) + age * .22)), mz[0] + d * r * (1.0 + 2.4 * h2) + Vector3(sin(age + h * 9) * .1, age * .16, age * .10))); puffs.set_instance_custom_data(n, Color(pow(1.0 - age / 7, 1.4) * .62, 0, 0, h))
	return k * (1.0 - party)
