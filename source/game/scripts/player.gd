class_name Player extends Node3D
## Drag to look, up/down or W/S walk, left/right turn, A/D sidestep, Shift hurry. The mouse stays free for the buttons. Bounds are analytic, so no physics cost.
var cam := Camera3D.new(); var yaw := 0.0; var pitch := 0.12; var vel := Vector3.ZERO; var bob := 0.0; var active := true; var zone := 0; static var hole := Vector4.ZERO; var tyaw := 0.0; var tpitch := 0.12
const TURN := .0019; const DRAG := .0026; const FOV := 56.0      # up and down, about 87 degrees across. 72 (104 across) stretched the room and made the roof look vast
func _ready() -> void: cam.fov = FOV; cam.near = .08; cam.far = 220; cam.position.y = 1.68; add_child(cam)
func _unhandled_input(e: InputEvent) -> void:
	if not active: return
	if e is InputEventMouseButton and e.pressed:
		var f: float = maxf(e.factor, .15) * .055                       # wheel or two-finger scroll looks around; only a real click grabs the mouse
		match e.button_index:
			MOUSE_BUTTON_WHEEL_UP: tpitch += f
			MOUSE_BUTTON_WHEEL_DOWN: tpitch -= f
			MOUSE_BUTTON_WHEEL_LEFT: tyaw += f
			MOUSE_BUTTON_WHEEL_RIGHT: tyaw -= f
	elif e is InputEventPanGesture: tyaw -= e.delta.x * .045; tpitch -= e.delta.y * .045
	elif e is InputEventMouseMotion and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and e.button_mask & MOUSE_BUTTON_MASK_LEFT: tyaw += e.screen_relative.x * DRAG; tpitch += e.screen_relative.y * DRAG      # take hold of the picture and pull it, as in street maps
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: tyaw -= e.screen_relative.x * TURN; tpitch -= e.screen_relative.y * TURN   # screen pixels, so window size does not change the speed
	elif e.is_action_pressed("ui_cancel"): Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	tpitch = clampf(tpitch, -1.35, 1.5)
func face(y: float, p := .12) -> void: yaw = y; tyaw = y; pitch = p; tpitch = p
func key(a: Key, b: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
func allowed(p: Vector3) -> Vector3:
	if zone == 0:
		p.y = 0.0
	if zone == 1: return Vector3(clampf(p.x, -10.3, 10.3), Arena.DECK + .05, clampf(p.z, -26.4, -17.2))     # on the stage
	if zone > 1: return position                                        # seats and catwalk: stand and look
	if hole.z > 0.0 and absf(p.x - hole.x) < hole.z and absf(p.z - hole.y) < hole.w:      # walk round what stands on the floor
		if hole.w - absf(p.z - hole.y) < hole.z - absf(p.x - hole.x): p.z = hole.y + hole.w * (1.0 if p.z > hole.y else -1.0)
		else: p.x = hole.x + hole.z * (1.0 if p.x > hole.x else -1.0)
	p.z = clampf(p.z, -14.6, 31.0); p.x = clampf(p.x, -14.7, 14.7); var h := Vector2(p.x / 14.9, p.z / 31.9); var l := pow(pow(absf(h.x), 5) + pow(absf(h.y), 5), .2)
	if l > 1.0: p.x /= l; p.z /= l
	if p.x > 11.3 and p.z > 24.9:
		if p.x - 11.3 < p.z - 24.9: p.x = 11.3
		else: p.z = 24.9
	if absf(p.x) < 3.95 and p.z > 15.35 and p.z < 20.65:         # keep out of the mix position
		var dx := 3.95 - absf(p.x); var dz := minf(p.z - 15.35, 20.65 - p.z)
		if dx < dz: p.x = signf(p.x) * 3.95
		else: p.z = 15.35 if p.z < 18 else 20.65
	var hg := Vector2(p.x, p.z - Hourglass.Z)                      # and off the round stage
	if hg.length() < 4.2: hg = (hg if hg.length() > .01 else Vector2(1, 0)).normalized() * 4.2; p.x = hg.x; p.z = Hourglass.Z + hg.y
	return p
func _process(dt: float) -> void:
	if not active: return
	tyaw += (key(KEY_LEFT, KEY_LEFT) - key(KEY_RIGHT, KEY_RIGHT)) * 1.5 * dt
	var ease := 1.0 - exp(-22.0 * dt); yaw += (tyaw - yaw) * ease; pitch += (tpitch - pitch) * ease
	var w := Vector3(key(KEY_D, KEY_D) - key(KEY_A, KEY_A), 0, key(KEY_S, KEY_DOWN) - key(KEY_W, KEY_UP)).limit_length()
	vel = vel.lerp(Basis(Vector3.UP, yaw) * w * (4.6 if Input.is_key_pressed(KEY_SHIFT) else 2.3), 1.0 - exp(-9 * dt)); var y0 := position.y; position = allowed(Gamehendge.clear(position + vel * dt) if zone == 0 else position + vel * dt)
	bob += vel.length() * dt * 4.2; cam.position.y = 1.68 + sin(bob) * .022 * minf(vel.length(), 1); cam.rotation = Vector3(pitch, yaw, 0)
	RenderingServer.global_shader_parameter_set("player_pos", global_position)
