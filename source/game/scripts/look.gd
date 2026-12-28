class_name Look extends Node
## The picture as a camera would take it: contact darkness in the 3D view, then grading, lens and grain over it (below the words on screen).
var contact := ShaderMaterial.new(); var film := ShaderMaterial.new(); var quad := MeshInstance3D.new(); var layer := CanvasLayer.new()
func setup(cam: Camera3D) -> void:
	contact.shader = load("res://shaders/contact.gdshader"); contact.render_priority = -128; var q := QuadMesh.new(); q.size = Vector2(1, 1); quad.mesh = q; quad.material_override = contact
	quad.extra_cull_margin = 16000.0; quad.position = Vector3(0, 0, -1); quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; quad.sorting_offset = 10000.0; cam.add_child(quad)
	film.shader = load("res://shaders/film.gdshader"); layer.layer = 0; add_child(layer); var r := ColorRect.new(); r.material = film; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(r); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func aim(dist: float, open: float) -> void:                              # the lens: metres to what should be sharp, how much the rest softens
	contact.set_shader_parameter("sharp_at", maxf(dist, .4)); contact.set_shader_parameter("open", open); contact.set_shader_parameter("lens", taps if open > 0.0 else 0)
var taps := 26
func level(ao: int, full: bool) -> void:                                # ao: samples a pixel, 0 = none
	quad.visible = ao > 0 and not OS.has_environment("NO_AO"); layer.visible = not OS.has_environment("NO_FILM"); contact.set_shader_parameter("taps", maxi(ao, 1)); taps = 0 if ao < 6 else 14 if ao < 9 else 22 if ao < 14 else 36; contact.set_shader_parameter("lens", taps); film.set_shader_parameter("fringe", full)
