class_name Nets extends Node3D
## The ceiling full of balloons: eleven rings of long nets, each packed tight, under the whole roof in every show. [Asked] 2026-12-28 ("way more packed with balloons").
## Colored bundles in rings under the roof are seen in the 2010 footage (docs/REFERENCES.md); how many and how big is estimated, and denser than the stills show on purpose
const RINGS := [9.6, 12.5, 15.4, 18.3, 21.2, 24.2, 27.3, 30.4, 33.6, 36.8, 40.0]; const LEN := 6.2; const GAP := .2
const COLS := [Color(.86, .05, .05), Color(.98, .40, .04), Color(.98, .82, .08), Color(.16, .68, .14), Color(.10, .28, .90), Color(.52, .16, .74), Color(.94, .94, .92), Color(.95, .30, .58)]
var mat := ShaderMaterial.new(); var count := 0
func build() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 1231; var L := []; var c := 0
	for ri in RINGS.size():
		var r: float = RINGS[ri]; var n := int(TAU * r / (LEN + GAP)); var y := Arena.ceil_y(r) - 1.0 - .22 * (ri % 2)
		for i in n:
			var an := TAU * (i + .5 * (ri % 2)) / n; var tan := Vector3(-sin(an), 0, cos(an)); var rad := Vector3(cos(an), 0, sin(an)); var o := rad * r + Vector3(0, y, 0); var col: Color = COLS[c % COLS.size()]; c += 3 if ri % 2 else 5
			var mix_ := c % 2 == 0; var u := -LEN * .5
			while u < LEN * .5:                                    # a skin of balloons round each net, tight enough that you cannot see in; the hidden top is left out
				var R := 1.22 * pow(1.0 - pow(absf(u) / (LEN * .5 + .12), 4.0), .5); var m := maxi(int(PI * 1.15 * R / 0.37), 2)
				for k in m:
					var q := PI * (-.075 + 1.15 * (k + rng.randf() * .7) / m); var rr := R * rng.randf_range(.86, 1.04); var v := u + rng.randf_range(-.09, .09)
					var p := o + tan * v + rad * cos(q) * rr - Vector3(0, sin(q) * rr * .62 + .02 * (LEN * LEN * .25 - v * v) * .5, 0) - rad * (v * v / (2.0 * r))
					var b: Color = COLS[rng.randi() % COLS.size()] if mix_ else col
					L.append([p, rng.randf_range(.225, .29), b.lerp(Color.WHITE, rng.randf() * .14).darkened(rng.randf() * .14), Color(rng.randf(), rng.randf(), rng.randf(), 1.0 if ri < 7 and rng.randf() < .17 else 0.0)])
				u += 0.37
	var quad := QuadMesh.new(); quad.size = Vector2(2, 2); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = quad; mm.instance_count = L.size(); count = L.size()
	for i in L.size(): mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * L[i][1]), L[i][0])); mm.set_instance_color(i, L[i][2]); mm.set_instance_custom_data(i, L[i][3])
	print("balloons ", count)
	mat.shader = load("res://shaders/net_balloon.gdshader"); var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat; mi.custom_aabb = AABB(Vector3(-46, 0, -46), Vector3(92, 32, 92)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
func drop(at: float) -> void: mat.set_shader_parameter("release", at)
