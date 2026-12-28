class_name Sphere extends Gag
## December 31, 1997, the udder ball: a white projection sphere around the scoreboard, not a cow. Still: docs/GAGS.md #2 (oiSbIXSpQ0k), a big pale violet translucent bowl under the scoreboard with projector beams rising from the floor. Written accounts: covered the scoreboard; fried eggs, udder balls, olives; balloons at midnight.
## Estimated: radius (6.4 m), projector places, what the pictures looked like and how they moved. No still of the pictures was found.
const MID := 21.0; const C := Vector3(0, 18.1, 0); const AT := [Vector3(-9.5, 0, -9), Vector3(9.5, 0, -9), Vector3(-9.5, 0, 10), Vector3(9.5, 0, 10)]; var sm: ShaderMaterial; var ball: MeshInstance3D; var beams: Array[MeshInstance3D] = []; var bm: Array[ShaderMaterial] = []
func _init() -> void: LONG = 32.0; year = "1997"; title = "The udder ball"; line = "A huge white sphere hides the scoreboard, and strange pictures crawl over it: fried eggs, udder balls, olives. Look straight up."; see_from = Vector3(-1.0, 0, 8.6); see_at = Vector3(0, 13.6, -1.5)
func build() -> void:
	models("y1997"); sm = sh("udder", {t0 = START}); ball = mi(M("sphere"), sm); ball.position = C; mi(M("hoop"), sh("prop", {shine = .4}), ball); var pr := sh("prop", {shine = .5})
	for i in 4:
		var p: Vector3 = AT[i]; var b := mi(M("projector"), pr); b.position = p; b.rotation.y = atan2(p.x, p.z); var a := p + Vector3(0, 1.5, 0); var z := C + Vector3(0, -3.2, 0); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var d := (z - a).normalized(); var x := d.cross(Vector3.UP).normalized(); var y := x.cross(d); var l := (z - a).length() - 2.4
		for q in 28: for e: Array in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: var an := TAU * (q + (e[0] as int)) / 28; var r := .12 if e[1] == 0 else 2.9; st.set_uv(Vector2(float(q + e[0]) / 28, e[1])); st.set_normal(x * cos(an) + y * sin(an)); st.add_vertex(a + d * l * float(e[1]) + (x * cos(an) + y * sin(an)) * r)
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/throw.gdshader"); bm.append(m); beams.append(mi(st.commit(), m))
	var s := SphereMesh.new(); s.radius = .32; s.height = .66; s.radial_segments = 20; s.rings = 10; balloons(s, 260, MID, [Color(.95, .95, .95), Color(.95, .3, .3), Color(.98, .8, .2), Color(.3, .5, .95), Color(.3, .8, .4), Color(.95, .5, .75)]); glb.free(); confetti(1400, MID, [Color(.95, .95, .95), Color(1, .8, .3), Color(1, .5, .7)])
func hole() -> Vector4: return Vector4.ZERO
func tint(t: float) -> Color: return keys([[0, Color(.22, .18, .9)], [MID, Color(1, .85, .7)], [26, Color(.7, .2, 1)]], t)
func power(t: float) -> float: return .34 + .5 * k(MID, MID + .5, t)
func room(t: float) -> float: return .16 + .5 * k(MID, MID + 1.5, t)
func at(t: float) -> void:
	ball.rotation.x = .02 * sin(t * .5); ball.position.y = C.y + .06 * sin(t * .7)
	for i in 4: bm[i].set_shader_parameter("amt", (.10 + .03 * sin(t * 9.0 + i * 2)) * k(1.0 + i * .3, 3.0 + i * .3, t)); bm[i].set_shader_parameter("hue", [Color(.85, .8, 1), Color(1, .9, .8), Color(.8, .9, 1), Color(1, .85, .95)][i])
