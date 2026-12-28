extends SceneTree
## One small pack per show, fetched by the web page while the visitor watches.   godot --headless --path game --script res://../tools/packs.gd -- OUT_FOLDER
func _init() -> void:
	var out: String = OS.get_cmdline_user_args()[0]; var P: Dictionary = load("res://scripts/show.gd").get_script_constant_map().PARTS
	for y: String in P: for n: String in P[y]:
		var imp := "res://models/%s.glb.import" % n; var c := ConfigFile.new(); c.load(imp); var scn: String = c.get_value("remap", "path")
		var k := PCKPacker.new(); k.pck_start(out + "/p_%s.bin" % n); k.add_file(imp, imp); k.add_file(scn, scn); k.flush()
	quit()
