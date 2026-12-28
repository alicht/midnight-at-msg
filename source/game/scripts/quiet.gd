class_name Quiet extends Gag
## The empty building with the house lights up: nothing playing, so the room itself and the banners can be looked at.
func _init() -> void: LONG = 40.0; year = "The Garden"; title = "Before doors"; line = "Nobody here yet. Look up: the Rangers' banners hang over the far end, the Knicks' over the stage."; see_from = Vector3(-2.0, 0, 9.0); see_at = Vector3(9, 13, -9); hides_band = true; clears_front = false
func at(_t: float) -> void: crowd.visible = false; show_.arena.beam_mat.set_shader_parameter("gain", 0.0)
func tint(_t: float) -> Color: return Color(1, .93, .82)
func power(_t: float) -> float: return .012
func room(_t: float) -> float: return 5.0
func hazy(_t: float) -> float: return .12
