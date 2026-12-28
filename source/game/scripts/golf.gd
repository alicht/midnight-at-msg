class_name Golf extends Node3D
## December 31, 2012: Garden Party. Golf carts race laps around the band through "Kung" and "Chalk Dust Torture".
## From stills (Bk_2XdJmwCQ, b149UHeocZ4, ERjz42GxaNk, 2BZ5sBeLVBE, YPi86ysnQKs) and phish.net: green carts with cream roofs; Fishman's donut hood and fringed lime roof; turf stage with a raised turf
## track behind the band and ramps at the ends; bamboo, topiary cones, ferns, grass boxes; golf-dressed dancers and riders on the roofs; round balloons; purple and green light.
## Estimated: six carts, speeds, exact track line and planting. Not built: the band hitting golf balls, the singers, the round light trusses.
const START := 132.0; const UP := 134.0; const CHASE := 142.0; const DROP := 153.0; const OVER := 173.0
const X := 11.3; const ZF := -18.35; const ZB := -27.7; const R := 2.0; const GAP := 9.6; const N := 6; const SLOW := 1.7; const FAST := 4.4
var carts: Array[Node3D] = []; var mats: Array[ShaderMaterial] = []; var people: MultiMesh; var riders: Array = []; var kids: Array = []; var rng := RandomNumberGenerator.new(); var LEN := 0.0; var on_ := false; var wedges: Node3D
static func deck(z: float) -> float: return lerpf(Arena.DECK + .06, Arena.DECK + 1.47, smoothstep(-20.4, -25.7, z))
func track(d: float) -> Vector3:                                     # rounded rectangle, starting at the front left corner, driving left to right past the crowd
	var w := 2 * (X - R); var h := ZF - ZB - 2 * R; var q := PI * R / 2; d = fposmod(d, 2 * (w + h) + 4 * q); var p := Vector2.ZERO
	var seg := [w, q, h, q, w, q, h, q]; var k := 0
	while d > seg[k] and k < 7: d -= seg[k]; k += 1
	var a := d / R
	match k:
		0: p = Vector2(-X + R + d, ZF)
		1: p = Vector2(X - R + sin(a) * R, ZF - R + cos(a) * R)
		2: p = Vector2(X, ZF - R - d)
		3: p = Vector2(X - R + cos(a) * R, ZB + R - sin(a) * R)
		4: p = Vector2(X - R - d, ZB)
		5: p = Vector2(-X + R - sin(a) * R, ZB + R - cos(a) * R)
		6: p = Vector2(-X, ZB + R + d)
		7: p = Vector2(-X + R - cos(a) * R, ZF - R + sin(a) * R)
	return Vector3(p.x, deck(p.y), p.y)
static func gone(t: float) -> float: var D := 6.0; var u := clampf((t - CHASE) / D, 0, 1); return SLOW * (t - START) + (FAST - SLOW) * (D * (u * u * u - u * u * u * u / 2) + maxf(t - CHASE - D, 0))
func _mi(m: Mesh, mat: Material, into: Node = self) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = m; n.material_override = mat; into.add_child(n); return n
func build(sh: Show) -> void:
	wedges = sh.arena.wedges; rng.seed = 2012; LEN = 2 * (2 * (X - R) + ZF - ZB - 2 * R) + TAU * R; var s: Node = (load("res://models/cart.glb") as PackedScene).instantiate(); var mesh := (s.find_child("cart", true, false) as MeshInstance3D).mesh; s.free()
	for k in 2: var m := ShaderMaterial.new(); m.shader = load("res://shaders/cart.gdshader"); m.set_shader_parameter("donut", k == 1); mats.append(m)
	for i in N: carts.append(_mi(mesh, mats[1 if i == 2 else 0]))
	_fringe(carts[2]); _ground(); _plants(); _cast(); _party(sh)
func _fringe(c: Node3D) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var P := [Vector2(-.61, -.75), Vector2(.61, -.75), Vector2(.61, .98), Vector2(-.61, .98)]; var yy := func(p: Vector2) -> float: return 1.825 - .055 * pow(p.x / .6, 2) - .05 * pow((p.y - .12) / .85, 2)
	for i in 4:
		for j in 8:
			var a: Vector2 = P[i].lerp(P[(i + 1) % 4], j / 8.0); var b: Vector2 = P[i].lerp(P[(i + 1) % 4], (j + 1) / 8.0); var o := Vector2(P[(i + 1) % 4].y - P[i].y, P[i].x - P[(i + 1) % 4].x).normalized(); var n := Vector3(o.x, 0, o.y); a += o * .012; b += o * .012
			for q: Array in [[a, 0, 0], [b, 1, 0], [b, 1, 1], [a, 0, 0], [b, 1, 1], [a, 0, 1]]: st.set_normal(n); st.set_uv(Vector2((i * 8 + j + q[1]) * .22, q[2])); st.add_vertex(Vector3(q[0].x, yy.call(q[0]) - q[2] * .17, q[0].y))
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/fringe.gdshader"); _mi(st.commit(), m, c)
func _ground() -> void:
	var g := Arena.Geo.new(); var turf := Color(.035, .20, .030); var skirt := Color(.045, .045, .05); var M := 144; var w := .88; var line := Color(.95, .95, .88)
	var y := Arena.DECK + .055; g.quad(Vector3(-10.7, y, -17.02), Vector3(10.7, y, -17.02), Vector3(10.7, y, -26.9), Vector3(-10.7, y, -26.9), turf)
	for i in M:
		var a := track(LEN * i / M); var b := track(LEN * (i + 1) / M); var da := (track(LEN * i / M + .05) - track(LEN * i / M - .05)); var db := (track(LEN * (i + 1) / M + .05) - track(LEN * (i + 1) / M - .05)); da.y = 0; db.y = 0; var na := Vector3.UP.cross(da).normalized() * w; var nb := Vector3.UP.cross(db).normalized() * w
		g.quad(a + na, b + nb, b - nb, a - na, turf)
		for s: float in [-1, 1]: g.quad(a + na * s, b + nb * s, Vector3(b.x + nb.x * s, 0, b.z + nb.z * s), Vector3(a.x + na.x * s, 0, a.z + na.z * s), skirt); g.quad(a + na * s + Vector3(0, .012, 0), b + nb * s + Vector3(0, .012, 0), b + nb * s * .965 + Vector3(0, .012, 0), a + na * s * .965 + Vector3(0, .012, 0), line)
	for q in g.n.size(): if absf(g.n[q].y) > .6: g.n[q] = g.n[q] * signf(g.n[q].y)
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/turf.gdshader"); add_child(g.node(m))
func _leaf(st: SurfaceTool, o: Vector3, d: Vector3, side: Vector3, w: float, c: Color) -> void:      # one folded leaf
	var n := d.cross(side).normalized(); var m := o + d * .45
	for q: Array in [[o, m + side * w, o + d], [o, o + d, m - side * w]]:
		for p: Vector3 in q: st.set_normal((n + side * (.5 if q[1] == m + side * w else -.5)).normalized()); st.set_color(c * (1.0 if p != o else .6)); st.add_vertex(p)
func _v(r := 1.0) -> Vector3: return Vector3(rng.randf_range(-r, r), rng.randf_range(-r, r), rng.randf_range(-r, r))
func _plants() -> void:
	var D := Arena.DECK + .05; var B := Arena.DECK + 1.44; var kinds := {}; var lm := ShaderMaterial.new(); lm.shader = load("res://shaders/leaf.gdshader")
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var wood := Color(.30, .36, .14)                                     # bamboo-like tree, 4.6 m
	for a in 3: var an := a * TAU / 3; var u := Vector3(cos(an), 0, sin(an)) * .022; _leaf(st, Vector3.ZERO - u, Vector3(0, 4.6, 0), u.normalized(), .02, wood)
	for i in 64:
		var h := .7 + i * .060; var an := i * 2.4; var L := 1.35 * (1.0 - h / 5.6) * rng.randf_range(.8, 1.15); var d := Vector3(cos(an), .75, sin(an)).normalized(); var o := Vector3(0, h, 0); _leaf(st, o, d * L, d.cross(Vector3.UP).normalized(), .008, wood)
		for j in 11: var p := o + d * L * (.20 + j * .078); var sd := d.cross(Vector3.UP).normalized() * (1 if j % 2 else -1); var dd := (d * .7 + sd * .8 + Vector3(0, -.25, 0) + _v(.25)).normalized() * .30; _leaf(st, p, dd, dd.cross(Vector3.UP).normalized(), .046, Color(.62, .78, .38) * rng.randf_range(.7, 1.3))
	kinds.tree = [st.commit(), [Vector3(-8.7, B, -29.35), Vector3(-5.2, B, -29.4), Vector3(-3.4, B, -29.35), Vector3(4.4, B, -29.4), Vector3(8.3, B, -29.35), Vector3(-9.4, D, -25.2), Vector3(9.6, D, -23.6)]]
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)                                                                              # fern
	for i in 17:
		var an := i * 2.4; var out := Vector3(cos(an), 0, sin(an)); var sd := out.cross(Vector3.UP); var lift := rng.randf_range(.55, 1.15); var prev := Vector3(0, .1, 0)
		for j in 9: var u := (j + 1) / 9.0; var p := out * .62 * u + Vector3(0, .1 + lift * u - 1.0 * u * u * .85, 0); _leaf(st, prev, (p - prev) * 1.2, sd, .006, wood); for q: float in [-1, 1]: _leaf(st, p, (sd * q + out * .55).normalized() * .20 * (1.05 - u * .75), Vector3.UP.cross(sd * q).normalized(), .028, Color(.05, .24, .04) * rng.randf_range(.75, 1.35)); prev = p
	kinds.fern = [st.commit(), [Vector3(-9.9, D, -19.7), Vector3(-2.45, D, -19.62), Vector3(3.3, D, -19.62), Vector3(8.3, D, -19.62), Vector3(4.3, D, -20.6), Vector3(8.1, D, -21.0), Vector3(4.6, D, -23.6), Vector3(-10.0, D, -22.4), Vector3(-4.3, D, -23.0)]]
	for k: Array in [["cone", 420], ["bush", 330]]:
		st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i: int in k[1]:
			var u: float = (i + .5) / k[1]; var an := i * 2.39996; var p: Vector3; var n: Vector3
			if k[0] == "cone": var h := 1.0 - sqrt(1.0 - u * .985); p = Vector3(cos(an) * .27 * (1 - h), .16 + h * 1.0, sin(an) * .27 * (1 - h)); n = Vector3(cos(an), .3, sin(an)).normalized()
			else: var c: float = 1.0 - u * 1.5; var r := sqrt(maxf(1 - c * c, 0)); n = Vector3(cos(an) * r, c, sin(an) * r); p = n * .30 + Vector3(0, .32, 0)
			var t := (n * .5 + _v(.9)).normalized(); _leaf(st, p, t * .115, t.cross(n).normalized(), .045, Color(.045, .20, .035) * rng.randf_range(.6, 1.4))
			var q := n.cross(Vector3.UP).normalized() * .07; _leaf(st, p - n * .03 - q * .9, q * 1.9, n.cross(q).normalized(), .07, Color(.015, .075, .015))
		kinds[k[0]] = [st.commit(), [Vector3(-5.3, D, -19.62), Vector3(-.4, D, -19.62), Vector3(5.1, D, -19.62), Vector3(-4.4, D, -20.9), Vector3(3.35, D, -21.2), Vector3(9.7, D, -19.62)] if k[0] == "cone" else [Vector3(-9.4, D, -19.62), Vector3(-4.5, D, -19.62), Vector3(-1.4, D, -19.62), Vector3(1.65, D, -19.62), Vector3(4.2, D, -19.62), Vector3(7.5, D, -19.62), Vector3(-4.0, D, -21.6), Vector3(7.9, D, -20.2), Vector3(3.4, D, -20.4), Vector3(-9.8, D, -21.2)]]
	st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)                                                                              # box of long grass
	for i in 150: var o := Vector3(rng.randf_range(-.20, .20), .12, rng.randf_range(-.10, .10)); _leaf(st, o, Vector3(rng.randf_range(-.03, .03), rng.randf_range(.16, .27), rng.randf_range(-.03, .03)), Vector3(cos(i * 2.4), 0, sin(i * 2.4)), .009, Color(.10, .36, .04) * rng.randf_range(.8, 1.3))
	for q: Array in [[Vector3(-.21, .13, .11), Vector3(.42, 0, 0)], [Vector3(-.21, .13, -.11), Vector3(.42, 0, 0)], [Vector3(-.21, .13, -.11), Vector3(0, 0, .22)], [Vector3(.21, .13, -.11), Vector3(0, 0, .22)]]:
		var n: Vector3 = q[1].cross(Vector3.UP).normalized() * signf((q[0] + q[1] * .5).dot(q[1].cross(Vector3.UP))); for p: Vector3 in [q[0], q[0] + q[1], q[0] + q[1] - Vector3(0, .13, 0), q[0], q[0] + q[1] - Vector3(0, .13, 0), q[0] - Vector3(0, .13, 0)]: st.set_normal(n); st.set_color(Color(.55, .55, .50)); st.add_vertex(p)
	var gm := st.commit(); kinds.grass = [gm, [Vector3(-2.6, D + 1.45, -24.4), Vector3(-1.1, D + 1.38, -24.4), Vector3(1.0, D + 1.42, -24.4), Vector3(2.15, D + 1.42, -24.4), Vector3(3.3, D + 1.28, -24.4), Vector3(-5.6, D + 1.05, -22.5)]]
	for k: String in kinds:
		var P: Array = kinds[k][1]; var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.use_colors = true; m.mesh = kinds[k][0]; m.instance_count = P.size()
		for i in P.size(): m.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU if k != "grass" else 0.0).scaled(Vector3.ONE * rng.randf_range(.88, 1.1)), P[i])); m.set_instance_custom_data(i, Color(rng.randf(), 0, 0, rng.randf())); m.set_instance_color(i, Color.WHITE)
		var n := MultiMeshInstance3D.new(); n.multimesh = m; n.material_override = lm; add_child(n)
func _cast() -> void:                                                # pose in custom red: 0 dance, .25 driver, .5 passenger waving, .75 hanging on
	for i in N:
		riders.append([i, Vector3(-.27, -.17, .30), .25]); if i != 2: riders.append([i, Vector3(.27, -.17, .32), .5])
		if i in [0, 3, 4]: riders.append([i, Vector3(.0, .76, 1.0), .75])
		if i in [1, 4]: riders.append([i, Vector3(0, 1.88, .1), 0.0])
	var L := []; for x: float in [-7.4, -6.3, -1.9, -.7, .6, 2.6, 5.7, 7.0, 9.4]: L.append(Vector3(x, Arena.DECK + 1.46, -29.1))
	var s: Node = (load("res://models/crowd.glb") as PackedScene).instantiate(); people = MultiMesh.new(); people.transform_format = MultiMesh.TRANSFORM_3D; people.use_custom_data = true; people.mesh = (s.find_child("golfer", true, false) as MeshInstance3D).mesh; people.instance_count = riders.size() + L.size(); s.free()
	for i in people.instance_count: people.set_instance_custom_data(i, Color(riders[i][2] if i < riders.size() else 0.0, 0, 0, fposmod(i * .618 + .13, 1.0)))
	for i in L.size(): people.set_instance_transform(riders.size() + i, Transform3D(Basis(Vector3.UP, PI), L[i]))
	var n := MultiMeshInstance3D.new(); n.multimesh = people; n.custom_aabb = AABB(Vector3(-14, 0, -32), Vector3(28, 10, 18)); var m := ShaderMaterial.new(); m.shader = load("res://shaders/dancer.gdshader"); m.set_shader_parameter("golf", true); n.material_override = m; add_child(n)
func _party(sh: Show) -> void:                                       # big round balloons and paper, as at that midnight
	var f: Shader = load("res://shaders/falling.gdshader"); var b := ShaderMaterial.new(); b.shader = f; b.set_shader_parameter("release", DROP); b.set_shader_parameter("speed", 2.3); b.set_shader_parameter("spread", 7.0); var sp := SphereMesh.new(); sp.radius = .36; sp.height = .76; sp.radial_segments = 18; sp.rings = 10; var m := sh._mm(sp, 190, b); kids.append(sh.get_child(sh.get_child_count() - 1)); var P := [Color(.95, .75, .03), Color(.50, .85, .05), Color(.03, .30, .80), Color(.92, .06, .22), Color(.98, .33, .03), Color(.35, .75, .95)]
	for i in 190: m.set_instance_transform(i, Transform3D(Basis(), Vector3(rng.randf_range(-13, 13), rng.randf_range(16, 21), rng.randf_range(-20, 26)))); m.set_instance_color(i, P[rng.randi() % 6]); m.set_instance_custom_data(i, sh._r())
	var c := ShaderMaterial.new(); c.shader = f; c.set_shader_parameter("confetti", true); c.set_shader_parameter("speed", 1.3); c.set_shader_parameter("release", DROP); c.set_shader_parameter("spread", 9.0); var q := QuadMesh.new(); q.size = Vector2(.07, .05); m = sh._mm(q, 1600, c); kids.append(sh.get_child(sh.get_child_count() - 1))
	for i in 1600: m.set_instance_transform(i, Transform3D(Basis.from_euler(_v(3)), Vector3(rng.randf_range(-14, 14), rng.randf_range(14, 20), rng.randf_range(-27, 22)))); m.set_instance_color(i, [Color(.95, .95, .95), Color(.95, .35, .55), Color(.95, .80, .2)][i % 3]); m.set_instance_custom_data(i, sh._r())
func pose(i: int, t: float) -> Transform3D:
	var d := gone(t) - i * GAP; var a := track(d + .80); var b := track(d - .80); var f := (a - b).normalized(); var side := f.cross(Vector3.UP).normalized(); var y0 := track(d + 1.6) - a; var y1 := b - track(d - 1.6); var turn := Vector2(y1.x, y1.z).angle_to(Vector2(y0.x, y0.z)); var bs := Basis(side, side.cross(f), -f)
	return Transform3D(bs * Basis(Vector3(0, 0, 1), turn * .05 + sin(t * 7.0 + i) * .006) , (a + b) * .5 + Vector3(0, absf(sin(t * 9.0 + i * 2)) * .008, 0))
func apply(t: float, out: float) -> float:                           # returns how far the garden party look has taken over
	on_ = t > START - .5 and t < OVER + 1.5 and out > .02; visible = on_; wedges.visible = not on_; for k in kids: k.visible = on_ and t > DROP - 1
	if not on_: return 0.0
	for m in mats: m.set_shader_parameter("dist", gone(t))
	for i in N: carts[i].transform = pose(i, t)
	for i in riders.size(): var r: Array = riders[i]; people.set_instance_transform(i, carts[r[0]].transform * Transform3D(Basis(), r[1]))
	return smoothstep(START - 1, UP, t) * (1.0 - smoothstep(OVER - 1, OVER + 1, t))
