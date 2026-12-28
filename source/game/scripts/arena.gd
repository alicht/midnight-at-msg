class_name Arena extends Node3D
## Madison Square Garden as it stood in 2010 (no Chase Bridges). Metres. Stage at -Z, audience faces it.
## Documented: 404 ft roof span, 48 radial cables. Other sizes are estimates, see docs/REFERENCES.md.
const R_OUT := 60.0
const TIER1 := {t0 = 0.02, t1 = 0.40, y0 = 1.3, y1 = 9.0, rows = 19, aisles = 24}
const TIER2 := {t0 = 0.45, t1 = 0.80, y0 = 12.0, y1 = 22.0, rows = 19, aisles = 36}
const TRUSS_X := 13.0
var wedges: Arena; var back: Arena      # floor monitors; band gear
const TRUSS_Y := 17.6
const DECK := 1.8
var rng := RandomNumberGenerator.new()
var surf := ShaderMaterial.new()
var boxes: Array = []      # [Transform3D, Color]
var glows: Array = []      # emissive boxes
var beams: Array = []      # [origin, dir, length, radius, Color]
var gear: Array = []       # stage boxes, really lit
var cyls: Array = []
var umbrellas: Array[Node3D] = []
var beam_mat: ShaderMaterial
var cone: ArrayMesh
var flare_mat: ShaderMaterial

static func rim(a: float, t: float) -> Vector2:
	var c := cos(a); var s := sin(a)
	var r := pow(pow(absf(c) / 15.5, 5.0) + pow(absf(s) / 32.5, 5.0), -0.2)
	r = lerpf(r, R_OUT, t); return Vector2(c * r, s * r)
static func ceil_y(r: float) -> float: return 21.0 + 9.5 * pow(r / R_OUT, 2.2)   # cable-hung dish, low in the middle: the dip is fitted to nine rib lines in a photo, docs/REFERENCES.md

func build() -> void:
	rng.seed = 2010; surf.shader = load("res://shaders/surface.gdshader")
	_bowl(); _ceiling(); _banners(); _boards(); _flight_truss(); _rig(); _stage(); _foh()
	_flush()

# ---- mesh helpers
class Geo:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var c := PackedColorArray()
	func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color) -> void:
		var nn := (b - a).cross(e - a).normalized()
		for p: Vector3 in [a, b, d, a, d, e]: v.append(p); n.append(nn); c.append(col)
	func node(mat: Material) -> MeshInstance3D:
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[0] = v; arr[1] = n; arr[3] = c
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = mat; return mi
func p3(a: float, t: float, y: float) -> Vector3: var q := rim(a, t); return Vector3(q.x, y, q.y)
func ring(g: Geo, t0: float, y0: float, t1: float, y1: float, col: Color, seg := 144) -> void:
	for i in seg:
		var a := TAU * i / seg; var b := TAU * (i + 1) / seg
		g.quad(p3(a, t0, y0), p3(b, t0, y0), p3(b, t1, y1), p3(a, t1, y1), col)
func bar(a: Vector3, b: Vector3, w: float, col: Color, into: Array = boxes, h := -1.0) -> void:
	var d := b - a; var l := d.length(); var z := d / l; var up := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
	var x := up.cross(z).normalized(); var y := z.cross(x)
	into.append([Transform3D(Basis(x * w, y * (w if h < 0 else h), z * l), (a + b) * 0.5), col])
func box(c: Vector3, s: Vector3, col: Color, into: Array = boxes, yaw := 0.0, pitch := 0.0) -> void:
	into.append([Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0)) * Basis.from_scale(s), c), col])
func cyl(c: Vector3, r: float, h: float, col: Color, b := Basis()) -> void:
	cyls.append([Transform3D(b * Basis.from_scale(Vector3(r, h, r)), c), col])
func truss(a: Vector3, b: Vector3, w: float, col := Color(0.16, 0.17, 0.18)) -> void:
	var z := (b - a).normalized(); var x := Vector3.UP.cross(z); x = x.normalized() if x.length() > 0.1 else Vector3.RIGHT
	var y := z.cross(x); var h := w * 0.5; var n := maxi(1, roundi((b - a).length() / w))
	var k: Array = [x * h + y * h, -x * h + y * h, -x * h - y * h, x * h - y * h]
	for i in 4: bar(a + k[i], b + k[i], 0.05, col)
	for j in n:
		var p := a.lerp(b, float(j) / n); var q := a.lerp(b, float(j + 1) / n)
		for i in 4: bar(p + k[i], q + k[(i + 1) % 4], 0.028, col)
func mm(mesh: Mesh, list: Array, mat: Material, custom := false) -> MultiMeshInstance3D:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = not custom; m.use_custom_data = custom
	m.mesh = mesh; m.instance_count = list.size()
	for i in list.size():
		m.set_instance_transform(i, list[i][0])
		if custom: m.set_instance_custom_data(i, list[i][1])
		else: m.set_instance_color(i, list[i][1])
	var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.material_override = mat; add_child(mi); return mi
func std(rough := 0.7, emit := false) -> StandardMaterial3D:
	var s := StandardMaterial3D.new(); s.vertex_color_use_as_albedo = true; s.vertex_color_is_srgb = true; s.roughness = rough
	if emit: s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.disable_fog = true
	return s
func stage_mat(rough: float) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/stage.gdshader"); m.set_shader_parameter("rough", rough); return m
func _flush() -> void:
	var cube := BoxMesh.new(); var c := CylinderMesh.new(); c.top_radius = 1; c.bottom_radius = 1; c.height = 1; c.radial_segments = 24; c.rings = 0
	mm(cube, boxes, surf); mm(cube, gear, stage_mat(.5)); mm(cube, glows, std(1, true)); mm(c, cyls, stage_mat(.3))
	cone = _cone(); var bm := ShaderMaterial.new(); bm.shader = load("res://shaders/beam.gdshader")
	var fl := []; var bl := []
	for b: Array in beams:
		var y: Vector3 = -(b[1] as Vector3).normalized(); var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
		bl.append([Transform3D(Basis(x * b[3], y * b[2], x.cross(y) * b[3]), b[0]), b[4]])
		fl.append([Transform3D(Basis.from_scale(Vector3.ONE * 0.95), b[0]), b[4]])
	mm(cone, bl, bm, true).custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 45, 120))
	beam_mat = bm
	var fm := ShaderMaterial.new(); fm.shader = load("res://shaders/flare.gdshader"); var q := QuadMesh.new(); q.size = Vector2(2, 2); flare_mat = fm; mm(q, fl, fm, true)
func _cone() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 28:
		for j in 6:
			var f := func(u: int, w: int) -> void:
				var a := TAU * u / 28.0; var t := pow(w / 6.0, 1.6); var r := 0.05 + 0.95 * t
				st.set_normal(Vector3(cos(a), 0, sin(a))); st.add_vertex(Vector3(cos(a) * r, -t, sin(a) * r))
			for k: Array in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j], [i + 1, j + 1], [i, j + 1]]: f.call(k[0], k[1])
	return st.commit()

# ---- building
static func in_aisle(a: float, t: float, n: int) -> bool:
	var u := a / TAU * n; return absf(u - roundf(u)) / n * TAU * rim(a, t).length() < 0.62
func _bowl() -> void:
	var g := Geo.new(); var con := Color(0.30, 0.31, 0.33); var seat := Color(0.10, 0.25, 0.27); var dark := Color(0.07, 0.075, 0.085); var cream := Color(0.66, 0.61, 0.50)
	g.quad(Vector3(-62, 0, -62), Vector3(62, 0, -62), Vector3(62, 0, 62), Vector3(-62, 0, 62), Color(0.10, 0.10, 0.105))
	ring(g, 0.0, 0.0, 0.0, 1.25, Color(0.13, 0.13, 0.14)); ring(g, 0.0, 1.25, 0.02, 1.3, con)
	for T: Dictionary in [TIER1, TIER2]:
		var dt: float = (T.t1 - T.t0) / T.rows; var dy: float = (T.y1 - T.y0) / T.rows
		for r: int in T.rows:
			var t: float = T.t0 + dt * r; var y: float = T.y0 + dy * r
			ring(g, t, y, t + dt, y, con); ring(g, t + dt, y, t + dt, y + dy, con * 0.8)
			for i in 288:
				var a := TAU * i / 288; var b := TAU * (i + 1) / 288
				if in_aisle((a + b) * 0.5, t, T.aisles): continue
				var tb := t + dt * 0.72; var tc := t + dt * 0.30
				g.quad(p3(a, tb, y + 0.42), p3(b, tb, y + 0.42), p3(b, tb + dt * 0.12, y + 0.88), p3(a, tb + dt * 0.12, y + 0.88), seat)
				g.quad(p3(a, tc, y + 0.45), p3(b, tc, y + 0.45), p3(b, tb, y + 0.42), p3(a, tb, y + 0.42), seat * 0.8)
	# concourse wall with lit portals between tiers
	ring(g, 0.40, 9.0, 0.45, 9.0, con); ring(g, 0.45, 9.0, 0.45, 11.0, dark); ring(g, 0.445, 11.0, 0.445, 12.1, Color(0.36, 0.23, 0.16)); ring(g, 0.445, 11.0, 0.45, 11.0, con)
	for i in 24:
		var a := TAU * (i + 0.5) / 24; var q := p3(a, 0.447, 9.95); var yaw := atan2(q.x, q.z)
		box(q, Vector3(1.9, 1.9, 0.06), Color(0.95, 0.72, 0.42) * 0.55, glows, yaw); box(q + Vector3(0, 1.25, 0) - Vector3(q.x, 0, q.z).normalized() * 0.35, Vector3(0.6, 0.22, 0.05), Color(1, 0.08, 0.05), glows, yaw)
	# upper balconies, ledges and the cream wall under the roof
	ring(g, 0.80, 22.0, 0.86, 22.0, con); ring(g, 0.86, 22.0, 0.86, 23.6, dark); ring(g, 0.83, 23.6, 0.83, 24.2, Color(0.36, 0.23, 0.16)); ring(g, 0.83, 23.6, 0.93, 23.6, dark); ring(g, 0.83, 24.2, 0.93, 24.2, con)
	ring(g, 0.96, 24.2, 0.96, 34.0, Color(.035, .03, .03)); ring(g, 0.93, 24.2, 0.96, 24.2, dark)
	add_child(g.node(surf))
func _ceiling() -> void:                                             # 48 broad, smooth peach panels, one per roof cable, with one slim dark rib between each: photo from behind the band, 1 January 2016
	var g := Geo.new(); var peach := Color(0.60, 0.435, 0.365); var blk := Color(0.045, 0.04, 0.04); var rs := [5.4, 8.0, 11.0, 15.5, 20.5, 26.0, 31.5, 37.0, 42.5, 48.0, 51.5, 54.5]; var lamps := []
	var at := func(a: float, r: float, dy: float) -> Vector3: return Vector3(cos(a) * r, ceil_y(r) + dy, sin(a) * r)
	var N := 48; var w := TAU / N
	for i in N:
		var a := w * i; var f := .95 + .05 * sin(i * 12.9)
		for k in rs.size() - 1:
			var r0: float = rs[k]; var r1: float = rs[k + 1]; var e0 := minf(.30 / (r0 * w), .16) * w; var e1 := minf(.30 / (r1 * w), .16) * w; var c := peach * f * (1.0 if k < 10 else 1.2); var side := Color(.43, .295, .245) * f      # a broad board with folded, darker edges running down to the rib
			g.quad(at.call(a + e0, r0, .16), at.call(a + w - e0, r0, .16), at.call(a + w - e1, r1, .16), at.call(a + e1, r1, .16), c)
			g.quad(at.call(a, r0, -.26), at.call(a + e0, r0, .16), at.call(a + e1, r1, .16), at.call(a, r1, -.26), side); g.quad(at.call(a + w - e0, r0, .16), at.call(a + w, r0, -.26), at.call(a + w, r1, -.26), at.call(a + w - e1, r1, .16), side * .8)
			if k == rs.size() - 2: g.quad(at.call(a, r1, -.26), at.call(a + e1, r1, .16), at.call(a + e1, r1 + .05, .75), at.call(a, r1 + .05, .75), side); g.quad(at.call(a + e1, r1, .16), at.call(a + w - e1, r1, .16), at.call(a + w - e1, r1 + .05, .75), at.call(a + e1, r1 + .05, .75), side); g.quad(at.call(a + w - e1, r1, .16), at.call(a + w, r1, -.26), at.call(a + w, r1 + .05, .75), at.call(a + w - e1, r1 + .05, .75), side)      # the free outer edge, hanging clear of the wall
			bar(at.call(a, r0, -.27), at.call(a, r1, -.27), .085, Color(.07, .045, .04), boxes, .07)
		for r: float in [13.0, 23.5]:                                # pairs of dark vents set in the panels
			for e: float in [-.21, .21]: box(at.call(a + w * (.5 + e), r, -.05), Vector3(r * w * .26, .06, .62), Color(.035, .03, .03), boxes, -a - w * (.5 + e) + PI / 2)
	for i in N * 4:                                                # small white lamps, four to a panel, on one ring 31 m out: measured from a photo, docs/REFERENCES.md
		var a := w * (int(i / 4) + .26 + .16 * (i % 4)); var p: Vector3 = at.call(a, 31.0, -.10); cyls.append([Transform3D(Basis.from_scale(Vector3(.10, .22, .10)), p + Vector3(0, .12, 0)), Color(.05, .05, .055)]); lamps.append([Transform3D(Basis.from_scale(Vector3(.13, .05, .13)), p), Color(5.0, 4.2, 3.0)])
	for i in 28:                                                   # a few black fixtures and speakers, hung in the open
		var a := rng.randf() * TAU; var r: float = [20.5, 27.5, 35.0, 42.0][i % 4] + rng.randf_range(-.8, .8); var p: Vector3 = at.call(a, r, -1.1); box(p, Vector3(rng.randf_range(.5, .9), rng.randf_range(.4, .6), rng.randf_range(.5, .9)), Color(.05, .05, .055), boxes, -a, rng.randf_range(-.4, .4)); bar(p, p + Vector3(0, 1.0, 0), .05, Color(.10, .10, .10))
	for i in 12:                                                   # arena speaker clusters and hoists
		var a := TAU * (i + .25) / 12; var p: Vector3 = at.call(a, 27.5, -1.6)
		for k in 3: box(p + Vector3(0, -.62 * k, 0), Vector3(1.0, .56, .8), Color(.045, .045, .05), boxes, -a + PI / 2, -.12 * k - .1)
		bar(p, p + Vector3(0, 1.8, 0), .06, Color(.12, .12, .12))
	for z in range(-26, -8, 3):                                    # stage rigging steel, chains and motors
		truss(Vector3(-13, 19.9, z), Vector3(13, 19.9, z), .5, Color(.13, .13, .14))
		for x in range(-12, 13, 4): var q := Vector3(x, 20.1, z); bar(q, Vector3(x, ceil_y(Vector2(x, z).length()), z), .025, Color(.25, .25, .25)); box(q + Vector3(0, -.9, 0), Vector3(.3, .5, .3), Color(.06, .06, .065)); bar(q, q + Vector3(0, -3.0, 0), .02, Color(.25, .25, .25))
	var cy := CylinderMesh.new(); cy.top_radius = 1; cy.bottom_radius = 1; cy.height = 1; cy.radial_segments = 10; cy.rings = 0; var lm := ShaderMaterial.new(); lm.shader = load("res://shaders/lamp.gdshader"); mm(cy, lamps, lm)
	for i in 64:                                                   # dark drum above the scoreboard
		var a := TAU * i / 64; var b := TAU * (i + 1) / 64; var o := Vector3(0, 3.5, 0)
		var p: Vector3 = at.call(a, 5.4, -0.3); var q: Vector3 = at.call(b, 5.4, -0.3); g.quad(p, q, q + o, p + o, blk); g.quad(p + o, q + o, Vector3(0, 27, 0), Vector3(0, 27, 0.01), blk)
	var roof := surf.duplicate() as ShaderMaterial; roof.set_shader_parameter("roof", true); add_child(g.node(roof))
func _hang(st: SurfaceTool, c: Vector3, w: float, h: float, uv: Rect2) -> void:      # one banner on its pipe, top centre at c, facing the middle of the room
	var inn := -Vector3(c.x, 0, c.z).normalized(); var x := Vector3.UP.cross(inn).normalized(); var id := rng.randf(); bar(c - x * (w * .5 + .08), c + x * (w * .5 + .08), .055, Color(.30, .30, .32))
	for e: float in [-.42, .42]: var q := c + x * w * e; bar(q, Vector3(q.x, ceil_y(Vector2(q.x, q.z).length()) - .1, q.z), .018, Color(.22, .22, .22))
	for f: float in [1.0, -1.0]:                                     # lettered on both sides
		for j in 5:
			for k: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
				var u := k.x; var v := (j + k.y) / 5.0; st.set_uv(uv.position + uv.size * Vector2(u, v)); st.set_normal(inn * f); st.set_color(Color(1.0 - v, id, u if f > 0 else 1.0 - u)); st.add_vertex(c + x * f * (u - .5) * w + Vector3(0, -v * h, 0) + inn * f * .012)
func _banners() -> void:                                             # the rafters as of late 2026. Two curved rows under the outer edge of the roof, Rangers over the end facing the stage, Knicks over the stage end: a photo from behind the band on 1 January 2016 shows it. What is proven and what is not: docs/REFERENCES.md
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var R := []; var K := []
	for n in [100, 101, 102]: R.append(n)                             # Harry Styles 30 and 15, Billy Joel 150, then the sweaters and titles
	for n in 29: R.append(n)
	R.append(103)                                                  # Phish 13, in the corner over sections 120 and 101
	for n in 24: K.append(29 + n)
	for g: Array in [[R, PI * .5 - .05], [K, PI * 1.5]]:                 # left to right as seen from the floor, each row centred on its end
		var L := 0.0; var s := 0.0; var a: float = g[1]
		for n: int in g[0]: L += 5.0 if n > 99 else 2.4
		var v := func(b: float) -> float: return p3(b, .78, 0).distance_to(p3(b + .001, .78, 0)) / .001
		for i in 200: a -= L / 400.0 / v.call(a)
		for n: int in g[0]:
			var w := 5.0 if n > 99 else 2.4
			for i in 8: a += w / 16.0 / v.call(a)
			var q := p3(a, .78, 0); q.y = ceil_y(Vector2(q.x, q.z).length()) - .75
			if n > 99: _hang(st, q, 4.5, 2.25, Rect2((n - 100) * .25 + .0006, .875 + .0002, .25 - .0012, .0625 - .0004))
			else: _hang(st, q, 2.0, 3.5, Rect2((n % 8) / 8.0 + .0006, (n / 8) * 448.0 / 4096.0 + .0002, .125 - .0012, 448.0 / 4096.0 - .0004))
			for i in 8: a += w / 16.0 / v.call(a)
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/banner.gdshader"); m.set_shader_parameter("art", load("res://textures/banners.png")); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; mi.extra_cull_margin = 1.0; add_child(mi)
var old_board := Node3D.new(); var new_board := Node3D.new()
func era(late: bool) -> void: old_board.visible = not late; new_board.visible = late      # the big board arrived with the 2013 rebuild
func _keep_apart(into: Node3D, was: Array) -> void:                    # what was just built becomes its own node, so it can be hidden
	var cube := BoxMesh.new(); add_child(into)
	if boxes.size() > 0: mm(cube, boxes, surf).reparent(into, false)
	if glows.size() > 0: mm(cube, glows, std(1, true)).reparent(into, false)
	boxes = was[0]; glows = was[1]
func _boards() -> void:
	var was := [boxes, glows]; boxes = []; glows = []; _scoreboard(); _keep_apart(old_board, was)
	was = [boxes, glows]; boxes = []; glows = []; _covered(); _keep_apart(new_board, was); era(false)
func _covered() -> void:                                             # 2013 on: hoisted and wrapped in grey cloth for concerts, as in the photo from behind the band, 1 January 2016. Size estimated from that and a Knicks photo
	var g := Geo.new(); var X := 7.7; var Z := 5.6; var y0 := 15.7; var y1 := 20.7; var pts: Array[Vector3] = []
	for e: Array in [[Vector3(-X, 0, Z), Vector3(X, 0, Z)], [Vector3(X, 0, Z), Vector3(X, 0, -Z)], [Vector3(X, 0, -Z), Vector3(-X, 0, -Z)], [Vector3(-X, 0, -Z), Vector3(-X, 0, Z)]]:
		var n := roundi((e[1] - e[0]).length() / .35); var out: Vector3 = ((e[1] - e[0]) as Vector3).normalized().cross(Vector3.UP) * -1.0
		for i in n: pts.append((e[0] as Vector3).lerp(e[1], float(i) / n) + out * (.05 * sin(i * 2.1) + .04 * sin(i * .73)))
	for i in pts.size():
		var a := pts[i]; var b := pts[(i + 1) % pts.size()]; var f := .92 + .16 * fposmod(sin(i * 12.99) * 437.5, 1.0); var ya := y0 + .06 * sin(i * .9); var yb := y0 + .06 * sin((i + 1) * .9)
		g.quad(Vector3(a.x, ya, a.z), Vector3(b.x, yb, b.z), Vector3(b.x, y1, b.z), Vector3(a.x, y1, a.z), Color(.20, .20, .21) * f)
	g.quad(Vector3(-X, y1, Z), Vector3(X, y1, Z), Vector3(X, y1, -Z), Vector3(-X, y1, -Z), Color(.05, .05, .055)); g.quad(Vector3(-X, y0 + .1, -Z), Vector3(X, y0 + .1, -Z), Vector3(X, y0 + .1, Z), Vector3(-X, y0 + .1, Z), Color(.12, .125, .14)); new_board.add_child(g.node(surf))
	var fr := Color(.24, .25, .27)                                     # the frame you see from the floor
	for i in 9: var x := lerpf(-X + .3, X - .3, i / 8.0); bar(Vector3(x, y0 + .02, -Z + .1), Vector3(x, y0 + .02, Z - .1), .10, fr)
	for i in 7: var z := lerpf(-Z + .3, Z - .3, i / 6.0); bar(Vector3(-X + .1, y0 - .05, z), Vector3(X - .1, y0 - .05, z), .13, fr)
	for i in 8: for j in 6: if (i * 5 + j * 3) % 4 == 0: box(Vector3(lerpf(-X + 1.2, X - 1.2, i / 7.0), y0 - .12, lerpf(-Z + 1.1, Z - 1.1, j / 5.0)), Vector3(.7, .22, .5), Color(.30, .29, .27))
	for q: Array in [[-1, 0, 6.6, 3.2], [1, 0, 6.6, 3.2], [0, -1, 5.0, 4.6], [0, 1, 5.0, 4.6]]:
		var d := Vector3(q[0], 0, q[1]); var yaw := atan2(d.x, d.z); var w: float = 5.6 if q[0] == 0 else 4.4; var c := d * (3.4 if q[0] == 0 else 4.2)
		box(c + Vector3(0, 15.35, 0), Vector3(w + .3, .75, .25), Color(.05, .05, .055), boxes, yaw); box(c + d * .14 + Vector3(0, 15.35, 0), Vector3(w, .5, .03), Color(.20, .05, .26), glows, yaw)
	for x: float in [-5.5, 5.5]:
		for z: float in [-3.6, 3.6]: bar(Vector3(x, y1, z), Vector3(x, ceil_y(6.5) + .2, z), .06, Color(.12, .12, .12))
func _scoreboard() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)             # lettered ring above the scoreboard
	for i in 96:
		var a := TAU * i / 96; var b := TAU * (i + 1) / 96
		for k: Array in [[a, 0], [b, 0], [b, 1], [a, 0], [b, 1], [a, 1]]: var d := Vector3(sin(k[0]), 0, cos(k[0])); st.set_uv(Vector2(k[0] / TAU * 2.0, 1.0 - k[1])); st.set_normal(d); st.set_color(Color.WHITE); st.add_vertex(d * (5.75 + .25 * k[1]) + Vector3(0, 20.35 + 1.05 * k[1], 0))
	var r := ShaderMaterial.new(); r.shader = load("res://shaders/banner.gdshader"); r.set_shader_parameter("art", load("res://textures/ring.png")); r.set_shader_parameter("glow", .9); var ri := MeshInstance3D.new(); ri.mesh = st.commit(); ri.material_override = r; old_board.add_child(ri)
	for i in 48: var a := TAU * i / 48; var b := TAU * (i + 1) / 48; for y: Array in [[20.32, 5.75], [21.43, 6.0]]: bar(Vector3(sin(a) * y[1], y[0], cos(a) * y[1]), Vector3(sin(b) * y[1], y[0], cos(b) * y[1]), .10, Color(.05, .05, .06))
	var blk := Color(0.15, 0.15, 0.165)
	for i in 8:
		var a := TAU * (i + 0.5) / 8; var d := Vector3(sin(a), 0, cos(a)); var big := i % 2 == 0
		var w := 4.0 if big else 3.3
		box(d * 4.55 + Vector3(0, 18.0, 0), Vector3(w, 4.6, 0.35), blk, boxes, a); box(d * 4.75 + Vector3(0, 18.4, 0), Vector3(w - 0.35, 2.9, 0.05), Color(0.02, 0.035, 0.09), glows, a)
		box(d * 4.76 + Vector3(0, 16.35, 0), Vector3(w - 0.35, 0.65, 0.05), Color(0.16, 0.03, 0.24), glows, a)
		var e := Vector3(sin(a + PI / 8), 0, cos(a + PI / 8)); var f := Vector3(sin(a - PI / 8), 0, cos(a - PI / 8))
		bar(f * 4.7 + Vector3(0, 15.4, 0), e * 4.7 + Vector3(0, 15.4, 0), 0.16, blk); bar(f * 2.6 + Vector3(0, 15.4, 0), e * 2.6 + Vector3(0, 15.4, 0), 0.10, blk)
		bar(e * 4.7 + Vector3(0, 15.4, 0), e * 2.6 + Vector3(0, 15.4, 0), 0.08, blk); bar(e * 4.7 + Vector3(0, 15.4, 0), e * 4.7 + Vector3(0, 20.3, 0), 0.14, blk); bar(e * 2.6 + Vector3(0, 15.4, 0), d * 4.7 + Vector3(0, 15.4, 0), 0.06, blk)
		box(d * 2.9 + Vector3(0, 15.55, 0), Vector3(0.16, 0.5, 0.16), Color(0.75, 0.68, 0.5) * 0.7, glows); bar(d * 3.2 + Vector3(0, 20, 0), d * 3.2 + Vector3(0, 26, 0), 0.05, blk)
	cyl(Vector3(0, 20.2, 0), 4.6, 0.2, blk)
func _flight_truss() -> void:
	truss(Vector3(TRUSS_X, TRUSS_Y + 0.35, 37), Vector3(TRUSS_X, TRUSS_Y + 0.35, -27), 0.6, Color(0.30, 0.31, 0.33))
	for z in range(-25, 38, 8): 
		for s: float in [-0.25, 0.25]: bar(Vector3(TRUSS_X + s, TRUSS_Y + 0.6, z), Vector3(TRUSS_X + s, ceil_y(Vector2(TRUSS_X, z).length()), z), 0.03, Color(0.2, 0.2, 0.2))
func mover(p: Vector3, d: Vector3, l: float, r: float, c: Color) -> void:
	d = d.normalized(); bar(p - d * 0.42, p - d * 0.04, 0.30, Color(0.06, 0.06, 0.07)); box(p - d * 0.25 + Vector3(0, 0.32, 0), Vector3(0.36, 0.14, 0.36), Color(0.05, 0.05, 0.05))
	c.a = rng.randf(); beams.append([p, d, l, r, c])
func _rig() -> void:
	var W := Color(1, 1, 1); var cool := Color(0.55, 0.80, 1.0)
	# two arched trusses with staggered curved rows of moving heads inside, as in the wide frames
	for A: Array in [[-15.5, 10.4, 14.6, 4.0, 16], [-21.0, 9.8, 13.4, 3.6, 14]]:
		var pts: Array[Vector3] = []
		for i in 13: var u := i / 6.0 - 1.0; pts.append(Vector3(u * A[1], A[2] + A[3] * (1.0 - pow(absf(u), 1.7)) - 1.2, A[0]))
		for i in 12: truss(pts[i], pts[i + 1], 0.45)
		for i in [2, 6, 10]: bar(pts[i], Vector3(pts[i].x, 24.0, pts[i].z), 0.04, Color(0.15, 0.15, 0.15))
		for i: int in A[4]:
			var u: float = lerpf(-0.97, 0.97, i / (A[4] - 1.0)); var p := Vector3(u * A[1], A[2] + A[3] * (1.0 - pow(absf(u), 1.7)) - 1.75, A[0])
			mover(p, Vector3(-u * 0.5, -1, 0.35 if i % 2 else 0.9), 15, 1.25, W if i % 3 else cool)
	for B: Array in [[-24.0, 9.0, 10.3, 1.0, 13], [-22.5, 8.0, 10.9, 1.2, 11], [-19.0, 6.5, 12.6, 1.0, 7]]:
		var prev := Vector3.ZERO
		for i: int in B[4]:
			var u: float = lerpf(-1, 1, i / (B[4] - 1.0)); var p := Vector3(u * B[1], B[2] + B[3] * u * u, B[0] + u * u * 1.5)
			if i > 0: truss(prev + Vector3(0, 0.6, 0), p + Vector3(0, 0.6, 0), 0.28)
			if i % 3 == 0: bar(p + Vector3(0, 0.6, 0), Vector3(p.x, 17.0, p.z), 0.03, Color(0.12, 0.12, 0.12))
			prev = p; mover(p, Vector3(u * 0.35, -1, 0.75 + 0.5 * (i % 2)), 13, 1.05, W)
	for i in 10: mover(Vector3(-9 + i * 2.0, DECK + 0.55, -30.6), Vector3((i - 4.5) * 0.09, 1, 0.45), 14, 1.1, cool)
	# PA: main J arrays, side arrays, sub blocks
	for s: float in [-1.0, 1.0]:
		for H: Array in [[Vector3(s * 11.3, 15.6, -14.5), 15, 0.0, 1.25], [Vector3(s * 17.5, 16.0, -18.0), 11, s * 0.95, 1.05]]:
			var p: Vector3 = H[0]; var pit := 0.0; truss(p + Vector3(-0.7, 0.6, 0), p + Vector3(0.7, 0.6, 0), 0.3); bar(p + Vector3(0, 0.6, 0), Vector3(p.x, 24.5, p.z), 0.04, Color(0.15, 0.15, 0.15))
			for k: int in H[1]:
				box(p, Vector3(H[3], 0.42, 0.75), Color(0.075, 0.075, 0.08), boxes, H[2], pit); box(p + Basis.from_euler(Vector3(pit, H[2], 0)) * Vector3(0, 0, 0.38), Vector3(H[3] * 0.94, 0.36, 0.02), Color(0.13, 0.13, 0.14), boxes, H[2], pit)
				pit += 0.012 + 0.0045 * k; p += Basis.from_euler(Vector3(pit, H[2], 0)) * Vector3(0, -0.45, 0)
		for k in 5: box(Vector3(s * (5.2 + k * 1.25), 0.62, -16.4), Vector3(1.15, 1.2, 0.9), Color(0.07, 0.07, 0.075), gear)
func _stage() -> void:
	var top := Color(0.17, 0.175, 0.185); var blk := Color(0.035, 0.035, 0.04); var wood := Color(0.42, 0.22, 0.10); var chrome := Color(0.75, 0.75, 0.78)
	box(Vector3(0, DECK * 0.5, -23.4), Vector3(21.5, DECK, 12.8), blk, gear); box(Vector3(0, DECK + 0.02, -23.4), Vector3(21.5, 0.05, 12.8), top, gear)
	box(Vector3(0, DECK + 0.7, -28.4), Vector3(19, 1.4, 2.8), blk, gear); box(Vector3(0, DECK + 1.42, -28.4), Vector3(19, 0.05, 2.8), top, gear)
	box(Vector3(0, DECK + 1.44, -26.99), Vector3(19, 0.05, 0.05), Color(0.8, 0.8, 0.8), gear)
	for i in 11: bar(Vector3(-9.5 + i * 1.9, DECK + 1.4, -29.75), Vector3(-9.5 + i * 1.9, DECK + 2.5, -29.75), 0.045, blk, gear)
	for y: float in [1.95, 2.5]: bar(Vector3(-9.5, DECK + y, -29.75), Vector3(9.5, DECK + y, -29.75), 0.045, blk, gear)
	box(Vector3(12.8, DECK * 0.5, -19.7), Vector3(4.0, DECK, 6.0), blk, gear); box(Vector3(12.8, DECK + 0.02, -19.7), Vector3(4.0, 0.05, 6.0), top, gear)   # landing wing (estimated)
	for z: float in [25.2, 31.4]: box(Vector3(TRUSS_X, 1.0, z), Vector3(2.8, 2.0, 0.08), Color(0.03, 0.03, 0.035))
	box(Vector3(TRUSS_X - 1.4, 1.0, 28.3), Vector3(0.08, 2.0, 6.2), Color(0.03, 0.03, 0.035))
	for s: float in [-1, 1]:
		for i in 5: box(Vector3(s * (9.7 + 0.32 * i), DECK + 1.26 - i * 0.28, -28.4), Vector3(0.34, 0.05, 1.3), top, gear)
		for i in 6: box(Vector3(s * (10.95 + 0.3 * i), DECK - 0.15 - i * 0.28, -25), Vector3(0.32, 0.05, 1.4), top, gear)
	for i in 28: box(Vector3(-13.9 + i * 1.03, 0.6, -15.2), Vector3(0.98, 1.15, 0.06), Color(0.32, 0.33, 0.35), gear)       # barricade
	# backline, house left to right: Page, Trey, Mike, Fishman
	back = Arena.new(); add_child(back); back._backline(blk, wood, chrome); var D := DECK + 0.04
	wedges = Arena.new(); wedges.surf.shader = surf.shader; add_child(wedges)      # floor monitors: their own node, cleared for the 2012 cart track
	for x: float in [-7.4, -3.2, -1.7, 0.9, 2.4, 6.6]: piece("wedge", wedges, Vector3(x, D, -17.35), 0.0)
	for q: Array in [[-9.3, -18.6], [3.9, -18.5], [-9.2, -25.6], [9.2, -25.6]]: _umbrella(Vector3(q[0], D, q[1]))
func _backline(blk: Color, wood: Color, chrome: Color) -> void:
	var D := DECK + 0.04
	box(Vector3(-6.9, D + 0.01, -21.2), Vector3(4.4, 0.02, 4.0), Color(0.35, 0.07, 0.06), gear); box(Vector3(6.0, D + 0.01, -22.0), Vector3(3.6, 0.02, 3.2), Color(0.28, 0.08, 0.10), gear)
	piece("rig", self, Vector3(-7.0, D + .02, -21.6), PI - .9)
	for x: float in [-9.0, -8.0]: piece("leslie", self, Vector3(x, D, -24.3), PI + .12)
	for x: float in [-3.05, -2.2]: piece("amp", self, Vector3(x, D, -24.4), PI, Color(.50, .29, .15))      # wooden cabinets
	box(Vector3(-1.1, D + 0.7, -24.4), Vector3(0.62, 1.35, 0.6), blk, gear)
	for x: float in [1.0, 2.15]:
		box(Vector3(x, D + 0.72, -24.4), Vector3(1.05, 1.4, 0.7), Color(0.06, 0.06, 0.065), gear)
		for j in 4: cyl(Vector3(x - 0.24 + 0.48 * (j % 2), D + 0.4 + 0.6 * (j / 2), -24.04), 0.2, 0.03, Color(0.14, 0.14, 0.15), Basis(Vector3.RIGHT, PI / 2))
	box(Vector3(3.3, D + 0.65, -24.4), Vector3(0.65, 1.25, 0.65), Color(0.10, 0.10, 0.11), gear)
	drumkit(self, Vector3(6.1, D + .02, -22.72))
	piece("dress", self, Vector3(0, D, -21), 0.0)
	for x: float in []:
		var b := Vector3(x - .62, D, -19.85); var m := Vector3(x - .03, D + 1.55, -20.19)
		cyl(b + Vector3(0, .02, 0), 0.15, 0.04, blk); cyl(b + Vector3(0, .70, 0), 0.011, 1.40, chrome); bar(b + Vector3(-.12, 1.36, .07), m, 0.014, chrome, gear); bar(m, m + Vector3(.015, .012, -.085), 0.034, Color(0.10, 0.10, 0.11), gear)
	var cube := BoxMesh.new(); var c := CylinderMesh.new(); c.top_radius = 1; c.bottom_radius = 1; c.height = 1; c.radial_segments = 24; c.rings = 0; mm(cube, gear, stage_mat(.5)); mm(c, cyls, stage_mat(.3))
static var kitbag: Node
static func piece(n: String, into: Node, p: Vector3, yaw := 0.0, tone := Color.WHITE, k := {}) -> MeshInstance3D:      # one instrument from kitbag.glb; tone colours only the parts made to take it
	if kitbag == null: kitbag = (load("res://models/kitbag.glb") as PackedScene).instantiate()
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/prop.gdshader"); m.set_shader_parameter("mats", true); m.set_shader_parameter("shine", k.get("shine", .5)); m.set_shader_parameter("tone", tone)
	var x := MeshInstance3D.new(); x.mesh = (kitbag.find_child(n, true, false) as MeshInstance3D).mesh; x.material_override = m; x.position = p; x.rotation.y = yaw; into.add_child(x); return x
static func drumkit(into: Node, p: Vector3, yaw := PI) -> void: piece("drums", into, p, yaw, Color(.10, .46, .24), {shine = 1.1}); piece("kit", into, p, yaw)      # green shells, from the 2010 frames; the drummer sits .28 m behind p
func _umbrella(p: Vector3) -> void:
	var g := Geo.new()
	for i in 8:
		var col := Color(0.80, 0.05, 0.05) if i % 2 else Color(0.92, 0.91, 0.88)
		for j in 3:
			var P := func(k: int, u: float) -> Vector3: var a := TAU * k / 8.0; return Vector3(cos(a) * u * 1.35, 2.75 - 0.62 * pow(u, 1.5), sin(a) * u * 1.35)
			g.quad(P.call(i, j / 3.0 + .001), P.call(i, (j + 1) / 3.0), P.call(i + 1, (j + 1) / 3.0), P.call(i + 1, j / 3.0 + .001), col)
		var a := TAU * i / 8.0; var b := TAU * (i + 1) / 8.0
		g.quad(Vector3(cos(a) * 1.35, 2.13, sin(a) * 1.35), Vector3(cos(b) * 1.35, 2.13, sin(b) * 1.35), Vector3(cos(b) * 1.35, 1.95, sin(b) * 1.35), Vector3(cos(a) * 1.35, 1.95, sin(a) * 1.35), col)
	var m := std(0.8); m.cull_mode = BaseMaterial3D.CULL_DISABLED; var mi := g.node(m); mi.position = p; add_child(mi); umbrellas.append(mi); var po := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = .022; cm.bottom_radius = .022; cm.height = 2.75; po.mesh = cm; po.position = Vector3(0, 1.38, 0); mi.add_child(po)
func _foh() -> void:                                                # mix position: conventional spot, not confirmed from 2010 frames
	box(Vector3(0, .15, 18), Vector3(7, .3, 4.4), Color(0.06, 0.06, 0.065)); 
	for x: float in [-2.1, 0.0, 2.1]:
		box(Vector3(x, .85, 16.9), Vector3(1.9, .18, .9), Color(0.09, 0.09, 0.10), boxes, 0, 0.18); box(Vector3(x, 1.12, 16.45), Vector3(.62, .38, .03), Color(0.10, 0.22, 0.32), glows)
		for k in 14: box(Vector3(x - .8 + k * .12, 0.97, 17.0), Vector3(.025, .02, .05), [Color(0.1, 0.8, 0.3), Color(0.9, 0.3, 0.1), Color(0.2, 0.4, 1)][k % 3] * 0.7, glows)
	for x: float in [-3.0, 3.0]: box(Vector3(x, 1.0, 19.4), Vector3(.7, 1.5, .8), Color(0.05, 0.05, 0.05))
	for s: float in [-3.6, 3.6]: bar(Vector3(s, 1.05, 15.7), Vector3(s, 1.05, 20.3), .05, Color(0.3, 0.3, 0.32))
	for z: float in [15.7, 20.3]: bar(Vector3(-3.6, 1.05, z), Vector3(3.6, 1.05, z), .05, Color(0.3, 0.3, 0.32))
