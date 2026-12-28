class_name Crowd extends Node3D
var rng := RandomNumberGenerator.new(); var near: Array[Mesh] = []; var far: Array[Mesh] = []; var mid: Array[Mesh] = []; var tiny: Array[Mesh] = []; var mats: Array[ShaderMaterial] = []; var plain := ShaderMaterial.new(); var count := 0; var phones: Array = []; var nodes: Array = []
const SHIRTS := [Color(.06, .06, .07), Color(.10, .12, .20), Color(.55, .06, .05), Color(.70, .68, .64), Color(.09, .22, .12), Color(.35, .12, .35), Color(.10, .28, .50), Color(.62, .34, .06), Color(.25, .25, .27), Color(.55, .50, .12)]
const KINDS := 12; const LOCKS := ["short02", "long01", "afro01", "ponytail01", "short01", "bob02", "short04", "short03"]   # order of hair_atlas.png
const WEAR := [["tee", "short02"], ["girl", "long01"], ["tee", "afro01"], ["girl", "ponytail01"], ["shirt", "short01"], ["girl", "bob02"], ["jacket", "short02"], ["long", "ponytail01"], ["tee", "short04"], ["tee", "long01"], ["shirt", "short03"], ["long", "short01"]]   # same order as KIND in tools/cast.py
func build() -> void:
	rng.seed = 1231; plain.shader = load("res://shaders/crowd.gdshader"); plain.set_shader_parameter("detail", false)
	for i in KINDS:                                                # cloth, hair, head, beards, clapping, grey
		var w: Array = WEAR[i]; var m := ShaderMaterial.new(); m.shader = load("res://shaders/cast.gdshader"); m.set_shader_parameter("cloth", load("res://textures/cloth_%s.png" % w[0])); m.set_shader_parameter("cloth_n", load("res://textures/cloth_%s_n.png" % w[0])); m.set_shader_parameter("locks", LOCKS.find(w[1]))
		m.set_shader_parameter("face_id", i); m.set_shader_parameter("kind", i); m.set_shader_parameter("beard_ok", not i in [1, 3, 5, 7, 10]); m.set_shader_parameter("clap", i in [2, 7]); m.set_shader_parameter("grey", {8: .45, 10: .15}.get(i, 0.0)); mats.append(m)
	var s: Node = (load("res://models/crowd.glb") as PackedScene).instantiate()
	for i in KINDS:
		for n: Array in [["near", near], ["mid", mid], ["far", far], ["tiny", tiny]]: (n[1] as Array).append((s.find_child(n[0] + str(i), true, false) as MeshInstance3D).mesh)
	s.free(); _seats(); _floor(); _phones()
func quality(q: int) -> void:                                       # 0 full, 1 medium, 2 light: closer detail limits; the house is never thinned, every show was sold out
	var r: float = [1.0, .7, .45][q]
	for n: Array in nodes:
		if n[1] > 0.0: n[0].visibility_range_begin = n[1] * r
		if n[2] > 0.0: n[0].visibility_range_end = n[2] * r
func person(p: Vector3, look: Vector3) -> Array:
	var d := look - p; var c: Color = SHIRTS[rng.randi() % SHIRTS.size()]; c = c.lerp(Color(.3, .29, .28) * rng.randf_range(.2, 1.6), rng.randf_range(.15, .55)); c.a = rng.randf(); var k := rng.randf_range(.89, 1.09)
	return [Transform3D(Basis(Vector3.UP, atan2(-d.x, -d.z) + rng.randf_range(-.25, .25)).scaled(Vector3(k * rng.randf_range(.94, 1.16), k, k * rng.randf_range(.95, 1.18))), p), c]
func mix(list: Array) -> void: for i in range(list.size() - 1, 0, -1): var j := rng.randi() % (i + 1); var tmp: Array = list[i]; list[i] = list[j]; list[j] = tmp   # one order for every level of detail, so trimming thins evenly and nobody vanishes as you walk up
func floor_(f: float) -> void:                                       # how many people stand on the floor
	for n: Array in nodes: if not n[4]: n[0].multimesh.visible_instance_count = int(n[3] * f)
# no margins on the ranges: with them, a block of people between two levels of detail was drawn by neither, and a whole section stood empty
func emit(mesh: Mesh, list: Array, b := 0.0, e := 0.0, mt: ShaderMaterial = null, thin := false) -> void:
	if list.is_empty(): return
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.use_colors = true; m.mesh = mesh; m.instance_count = list.size(); var c := Vector3.ZERO
	for i in list.size(): c += (list[i][0] as Transform3D).origin / list.size()
	for i in list.size(): var t: Transform3D = list[i][0]; t.origin -= c; m.set_instance_transform(i, t); m.set_instance_custom_data(i, list[i][1]); m.set_instance_color(i, Color.WHITE)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.material_override = mt if mt else plain; mi.position = c; mi.visibility_range_begin = b; mi.visibility_range_end = e; mi.extra_cull_margin = 1.0; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); nodes.append([mi, b, e, list.size(), thin])
func _seats() -> void:
	for T: Dictionary in [Arena.TIER1, Arena.TIER2]:
		var L := {}; var dt: float = (T.t1 - T.t0) / T.rows; var dy: float = (T.y1 - T.y0) / T.rows
		for r: int in T.rows:
			var t: float = T.t0 + dt * (r + .35); var a := 0.0
			while a < TAU:
				var q := Arena.rim(a, t); var here := a; a += .53 / q.length() * (1.0 - .25 * absf(sin(2 * a)))
				var i0 := floorf(here / TAU * 288)                       # sold out: somebody at every seat that is drawn, right up to the stairs
				if Arena.in_aisle((i0 + .5) / 288 * TAU, T.t0 + dt * r, T.aisles) and (rng.randf() < .45): continue      # people dance on the stairs too
				var k := Vector2i(mini(int(here / TAU * 32), 31), rng.randi() % 2); if not L.has(k): L[k] = []
				var p := person(Vector3(q.x, T.y0 + dy * r, q.y) , Vector3(0, 0, -20)); L[k].append(p); count += 1
				if rng.randf() < .012: phones.append(p[0])
		for k: Vector2i in L:
			mix(L[k]); var i := (k.x * 5 + k.y * 3) % KINDS; emit(far[i], L[k], 0.0, 21.0, null, true)
			emit(tiny[i], L[k], 21.0, 0.0, null, true)
func _floor() -> void:
	var L := {}; var z := -14.3
	while z < 30.5:
		var tight := smoothstep(-2.0, 14.0, z); var step := lerpf(.54, .62, tight); var x := -14.2      # shoulder to shoulder at the stage, a little looser at the back
		while x < 14.3:
			var p := Vector3(x + rng.randf_range(-.15, .15), 0, z + rng.randf_range(-.17, .17)); x += step
			if (absf(p.x) < 4.3 and p.z > 15 and p.z < 21) or (p.x > 11.2 and p.z > 24.8) or Vector2(p.x, p.z - Hourglass.Z).length() < 4.35 or Vector2(p.x / 14.6, p.z / 31.4).length() > 1.22 or rng.randf() < .025: continue
			var k := Vector3i(int((p.x + 14.6) / 4.9), int((p.z + 15) / 5.1), 0); k.z = (k.x * 7 + k.y * 5 + (rng.randi() % 4) * 3) % KINDS; if not L.has(k): L[k] = []
			var q := person(p, Vector3(0, 0, -20)); L[k].append(q); count += 1
		z += lerpf(.56, .66, tight)
	for k: Vector3i in L: mix(L[k]); emit(near[k.z], L[k], 0.0, 3.4, mats[k.z]); emit(mid[k.z], L[k], 3.4, 6.2, mats[k.z]); emit(far[k.z], L[k], 6.2, 16.0); emit(tiny[k.z], L[k], 16.0, 0.0)
var lit: MultiMeshInstance3D
func _phones() -> void:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; var b := BoxMesh.new(); b.size = Vector3(.06, .11, .012); m.mesh = b; m.instance_count = phones.size()
	for i in phones.size(): m.set_instance_transform(i, phones[i] * Transform3D(Basis(), Vector3(.035, 1.735, -.37)))
	var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.albedo_color = Color(.75, .88, 1); s.disable_fog = true
	var mi := MultiMeshInstance3D.new(); mi.multimesh = m; mi.material_override = s; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); lit = mi
