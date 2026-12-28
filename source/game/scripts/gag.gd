class_name Gag extends Node3D
## Base for the later productions. Each one owns a slot of the show, builds its own people and props, and is a pure function of show time.
var LONG := 36.0; var START := 0.0; var OVER := 0.0; var show_: Show; var crowd: Crowd; var cast := {}; var parts := {}; var wires: MultiMesh; var smoke: MultiMesh; var note_spots := false; var spots := {}; var glb: Node
var year := ""; var title := ""; var line := ""
var hides_band := false; var hides_gear := false; var clears_front := true; var see_from := Vector3(0.6, 0, -11.5); var see_at := Vector3(0, 6, -19); var nw := 0; var ns := 0
func setup(s: Show, c: Crowd) -> void: show_ = s; crowd = c; visible = false      # built later by Show.raise_()
func build() -> void: pass
func at(_t: float) -> void: pass                                       # t counts from START
func tint(_t: float) -> Color: return Color(.5, .6, 1)
func power(_t: float) -> float: return .8
func room(_t: float) -> float: return .4
func hazy(_t: float) -> float: return .8
func focus(_t: float) -> Vector4: return Vector4.ZERO                    # where a white light hangs and how strong, for shows whose colours are dark
func shift(_i: int, _t: float) -> Vector3: return Vector3.ZERO           # moves a band member off their mark
func away(_i: int, _t: float) -> bool: return false                      # a band member is elsewhere
func hole() -> Vector4: return Vector4.ZERO                              # floor kept clear of people: centre x, z, half sizes
func apply(t: float, out: float) -> float:
	visible = t > START - .1 and t < OVER + .1 and out > .02
	if not visible: gone(); return 0.0
	nw = 0; ns = 0; at(t - START)
	if wires: 
		for i in range(nw, wires.instance_count): wires.set_instance_transform(i, NIL)
	if smoke:
		for i in range(ns, smoke.instance_count): smoke.set_instance_transform(i, NIL)
	return smoothstep(START, START + 1.0, t) * (1.0 - smoothstep(OVER - 1.0, OVER, t))
func gone() -> void: pass
const NIL := Transform3D(Vector3(.001, 0, 0), Vector3(0, .001, 0), Vector3(0, 0, .001), Vector3(0, -9, 0))
static func k(a: float, b: float, t: float) -> float: return smoothstep(a, b, t)
static func rnd(i: float) -> float: return fposmod(sin(i * 12.9898 + 4.1) * 43758.5453, 1.0)
static func keys(K: Array, t: float, soft := 1.5) -> Color:               # colour cues: [[time, colour], ...]
	var c: Color = K[0][1]
	for q: Array in K: c = c.lerp(q[1], smoothstep(q[0], (q[0] as float) + soft, t))
	return c
func models(n: String) -> void: glb = (load("res://models/%s.glb" % n) as PackedScene).instantiate()
func M(n: String) -> Mesh: return (glb.find_child(n, true, false) as MeshInstance3D).mesh
func sh(n: String, P := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n)
	for q: String in P: m.set_shader_parameter(q, P[q])
	return m
func mi(m: Mesh, mat: Material, into: Node = self) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = m; n.material_override = mat; n.extra_cull_margin = 3.0; into.add_child(n); return n
func mm(mesh: Mesh, n: int, mat: Material, into: Node = self) -> MultiMesh:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.use_colors = true; m.mesh = mesh; m.instance_count = n
	for i in n: m.set_instance_color(i, Color.WHITE); m.set_instance_transform(i, NIL); m.set_instance_custom_data(i, Color(0, 0, 0, rnd(i)))
	var x := MultiMeshInstance3D.new(); x.multimesh = m; x.material_override = mat; x.custom_aabb = AABB(Vector3(-62, -5, -62), Vector3(124, 45, 124)); into.add_child(x); return m
const PLAY := {bandTrey = 1, bandT = 1, spaceT = 1, green = 1, bandMike = 2, bandM = 2, spaceM = 2, bandFish = 3, bandF = 3, bandPage = 4, bandP = 4}      # who plays what (play.gdshaderinc)
func people(n: String, count: int, role := 11, P := {}) -> void: P["role"] = role; P["play"] = PLAY.get(n, 0); P["sings"] = n.begins_with("choir") or n.begins_with("barber"); cast[n] = mm(M(n), count, sh("dancer", P))
## arms: 0 down, .5 straight out, 1 overhead. march: 0..1, or 2 for the full dance. kick: + right leg, - left leg (1 = level with the hip, 1.4 = high)
func put(n: String, i: int, p: Vector3, yaw := PI, arms := 0.0, march := 0.0, kick := 0.0, pitch := 0.0, size := 1.0, roll := 0.0) -> void: place(n, i, Transform3D((Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch) * Basis(Vector3.BACK, roll)).scaled(Vector3.ONE * size), p), arms, march, kick)
func place(n: String, i: int, x: Transform3D, arms := 0.0, march := 0.0, kick := 0.0) -> void:
	if note_spots: spots[n + str(i)] = x.origin
	(cast[n] as MultiMesh).set_instance_transform(i, x); (cast[n] as MultiMesh).set_instance_custom_data(i, Color(arms, march, kick, rnd(i * 1.7 + n.length() * 3.1)))
func hide_(n: String, i: int) -> void: (cast[n] as MultiMesh).set_instance_transform(i, NIL)
func rig_wires(n: int, col := Color(.10, .10, .11), w := .014) -> void: var bx := BoxMesh.new(); bx.size = Vector3(w, 1, w); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = col; wires = mm(bx, n, m)
func wire(a: Vector3, b := Vector3.INF) -> void:                         # from a up to b, or straight up to the roof
	if b == Vector3.INF: b = Vector3(a.x, 24.0, a.z)
	var d := b - a; var l := d.length(); var y := d / maxf(l, .01); var x := y.cross(Vector3.FORWARD if absf(y.z) < .9 else Vector3.RIGHT).normalized(); wires.set_instance_transform(nw, Transform3D(Basis(x, y * l, x.cross(y)), (a + b) * .5)); nw += 1
func rig_smoke(n: int) -> void: var q := QuadMesh.new(); q.size = Vector2(2, 2); smoke = mm(q, n, sh("puff"))
func puff(p: Vector3, size: float, alpha: float, seed := 0.0) -> void:
	if ns < smoke.instance_count: smoke.set_instance_transform(ns, Transform3D(Basis.from_scale(Vector3.ONE * size), p)); smoke.set_instance_custom_data(ns, Color(alpha, 0, 0, seed)); ns += 1
func confetti(n: int, when: float, cols: Array, box := AABB(Vector3(-14, 15, -24), Vector3(28, 6, 52)), spread := 9.0, size := Vector2(.075, .05)) -> void:
	var q := QuadMesh.new(); q.size = size; _fall(q, n, when, cols, box, {confetti = true, speed = 1.25, spread = spread})
func balloons(mesh: Mesh, n: int, when: float, cols: Array, box := AABB(Vector3(-14, 16, -14), Vector3(28, 5, 42)), speed := 1.9) -> void: _fall(mesh, n, when, cols, box, {speed = speed, spread = 6.0})
func _fall(mesh: Mesh, n: int, when: float, cols: Array, box: AABB, P: Dictionary) -> void:
	P["release"] = START + when; var m := mm(mesh, n, sh("falling", P))
	for i in n:
		var r := func(j: int) -> float: return rnd(i * 7.13 + j * 31.7 + when)
		m.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(r.call(1) * TAU, r.call(2) * TAU, 0)), box.position + box.size * Vector3(r.call(3), r.call(4), r.call(5)))); m.set_instance_color(i, cols[i % cols.size()]); m.set_instance_custom_data(i, Color(r.call(6), r.call(7), r.call(8), r.call(9)))
func fountain(at_: Array, on: float, off: float, speed := 8.0, hue := Color(1, .72, .36), spread := .22, each := 90) -> void:      # stage sparks from fixed nozzles
	var q := QuadMesh.new(); q.size = Vector2(1, 1); var m := mm(q, at_.size() * each, sh("fountain", {on = START + on, off = START + off, speed = speed, hue = hue, spread = spread}))
	for i in m.instance_count: m.set_instance_transform(i, Transform3D(Basis(), at_[i % at_.size()] as Vector3)); m.set_instance_custom_data(i, Color(rnd(i * 3.1), rnd(i * 5.7 + 2), rnd(i * 7.9 + 4), rnd(i * 1.3 + 9)))
static func fly(a: Vector3, b: Vector3, u: float) -> Vector3: return a.lerp(b, smoothstep(0.0, 1.0, u))
