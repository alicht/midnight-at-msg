class_name Truck extends Gag
## December 31, 2013: the second set, all originals, from the top of a replica JEMP truck in the middle of the floor. Stills: docs/GAGS.md #8. Seen: cream cab, grey body with its top torn off, four players in a line along the bed, hockey-stick mic stands, milk crate, light bar, keyboard-shaped cake.
## Truck markings were not readable in any still, so there are none. Estimated: dimensions, wheels, rust, timing.
const C := Vector3(-.6, 0, 1.5); const CAKE := 24.0; var gear := {}; var body: MeshInstance3D; var cake: MeshInstance3D
func _init() -> void: LONG = 32.0; year = "2013"; title = "The JEMP truck"; line = "For the band's 30th year, a whole set of originals from the back of an old truck in the middle of the floor. The mic stands are hockey sticks."; hides_band = true; hides_gear = true; clears_front = false; see_from = Vector3(1.6, 0, 6.0); see_at = Vector3(-.5, 2.9, 1.2)
func build() -> void:
	models("y2013"); var p := sh("prop", {shine = .6, key = 1.45, glow = .07}); body = mi(M("truck"), p); body.position = C; var sticks := M("stick"); var crate := M("crate"); cake = mi(M("cake"), p); gear.stick = mm(sticks, 4, p); gear.crate = mm(crate, 1, p); var g := glb; models("crowd"); for n: String in ["bandPage", "bandTrey", "bandMike", "bandFish"]: people(n, 1, 0)
	var g2 := glb; models("kitbag"); var pg := sh("prop", {shine = .6, key = 1.45, glow = .07, mats = true}); for n: String in ["keys", "drums", "kit", "amp"]: gear[n] = mm(M(n), 2, pg)
	gear.keys.set_instance_color(0, Color(.5, .52, .56)); gear.drums.set_instance_color(0, Color(.60, .36, .18)); for i in 2: gear.amp.set_instance_color(i, Color(.34, .24, .16))
	g.free(); g2.free(); glb.free()
func tint(t: float) -> Color: return keys([[0, Color(.12, .30, 1)], [8, Color(.25, .55, 1)], [14, Color(1, .72, .2)], [20, Color(.75, .25, 1)], [CAKE, Color(1, .9, .75)]], t)
func power(_t: float) -> float: return .95
func room(_t: float) -> float: return .62
func hazy(_t: float) -> float: return .45                                # fewer raised arms in front of the players
func focus(_t: float) -> Vector4: return Vector4(C.x + .3, 8.0, C.z + 1.6, .95)
func hole() -> Vector4: return Vector4(C.x + .65, C.z, 6.1, 1.9)
func at(t: float) -> void:
	var D := C + Vector3(0, 2.07, 0); var P := [Vector3(-3.2, 0, -.35), Vector3(-1.1, 0, .1), Vector3(.6, 0, .1), Vector3(2.35, -.40, -.45)]; var B := Basis(); var u := Basis(Vector3.UP, PI)
	for i in 4:
		var n: String = ["bandPage", "bandTrey", "bandMike", "bandFish"][i]; put(n, 0, D + P[i], PI + (.12 * sin(t * .5 + i) if i in [1, 2] else 0.0), 0, 0, 0, .05 * sin(t * 4.4 + i) if i in [1, 2] else 0.0)
		gear.stick.set_instance_transform(i, Transform3D(B, D + P[i] + Vector3(.0 if i in [1, 2] else .42, .40 if i == 3 else 0.0, .62)))
	gear.keys.set_instance_transform(0, Transform3D(u, D + Vector3(-3.2, 0, .20))); gear.crate.set_instance_transform(0, Transform3D(B, D + Vector3(-3.9, 0, -.55))); for n: String in ["drums", "kit"]: gear[n].set_instance_transform(0, Transform3D(u, D + Vector3(2.35, 0, -.17)))
	gear.amp.set_instance_transform(0, Transform3D(u, D + Vector3(-1.5, 0, -.80))); gear.amp.set_instance_transform(1, Transform3D(u, D + Vector3(.45, 0, -.80)))
	cake.visible = t > CAKE - 4; cake.position = D + Vector3(lerpf(-5.5, -.25, k(CAKE - 4, CAKE, t)), 0, .92); cake.position.y += .02
