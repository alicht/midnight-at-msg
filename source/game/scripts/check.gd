class_name Check extends CanvasLayer
## "Test my computer": plays four heavy shows by itself for about three minutes, times every frame, and ends with a short report to copy. Nothing is sent anywhere.
## Part 1: picture level locked at "high" (what browsers start on), opening plus four shows and the changes between them. Part 2: one frozen moment, with one thing at a time left out, behind a cover. Part 3: automatic picture level, as a visitor gets it.
const SHOWS := [["2010", 8.0], ["2017", 10.0], ["April 2022", 4.0], ["2025", 7.0]]; const PLAY := 16.0; const LAB := 3.2; const SETTLE := .8; const AUTO := 12.0
var main: Node; var on := false; var stopped := false; var parts: Array[Dictionary] = []; var cur := {}; var last := 0; var away := 0; var lost := 0; var drops: Array[String] = []; var was := 0; var began := 0.0; var lab: Array = []; var pace := .4 if OS.has_environment("CHECK") else 1.0
var bar := PanelContainer.new(); var label := Label.new(); var cover := ColorRect.new(); var block := Control.new(); var web: JavaScriptObject; var sheet := PanelContainer.new(); var words := TextEdit.new()
func setup(m: Node) -> void:
	main = m; layer = 20; web = JavaScriptBridge.get_interface("window") if OS.has_feature("web") else null
	add_child(block); block.set_anchors_preset(Control.PRESET_FULL_RECT); block.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(cover); cover.set_anchors_preset(Control.PRESET_FULL_RECT); cover.color = Color(.02, .025, .04); cover.visible = false
	bar.add_theme_stylebox_override("panel", Hud.box(Color(.03, .04, .07, .90), 12)); add_child(bar); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); bar.add_child(h); label.add_theme_font_size_override("font_size", 19); h.add_child(label); h.add_child(Hud.button("Stop the test", 17, false, stop)); bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 14); bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(sheet); sheet.add_theme_stylebox_override("panel", Hud.box(Color(.05, .065, .10, 1.0), 20)); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); sheet.add_child(v); words.custom_minimum_size = Vector2(980, 480); words.editable = false; words.add_theme_font_size_override("font_size", 16); v.add_child(words)
	var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 12); v.add_child(r); r.add_child(Hud.button("Copy the report", 20, true, func() -> void: DisplayServer.clipboard_set(words.text))); r.add_child(Hud.button("Close", 20, false, func() -> void: sheet.visible = false; visible = false)); sheet.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE); sheet.grow_horizontal = Control.GROW_DIRECTION_BOTH; sheet.grow_vertical = Control.GROW_DIRECTION_BOTH
	visible = false; sheet.visible = false
func stop() -> void: stopped = true; main.tour.skip = true
func _input(e: InputEvent) -> void:                                    # hands off while it measures; Esc ends it
	if not on or not e is InputEventKey: return
	if e.pressed and (e as InputEventKey).physical_keycode == KEY_ESCAPE: stop()
	get_viewport().set_input_as_handled()
func _process(_dt: float) -> void:
	if not on: return
	var t := Time.get_ticks_usec(); var d := (t - last) / 1000.0; last = t
	if web: var a := int(web.gardenAway); if a != away: away = a; lost += 1; return        # the window was hidden: a browser stops drawing then
	if not cur.is_empty(): cur.ms.append(d); cur.at.append(main.show_.T - cur.zero)
	if main.hud.level != was:
		if main.hud.auto: drops.append("%s to %s after %d s" % [Hud.LEVELS[was][0], Hud.LEVELS[main.hud.level][0], roundi(_now() - began)])
		was = main.hud.level
func _now() -> float: return Time.get_ticks_msec() / 1000.0
func part(n: String, zero := 0.0) -> void: cur = {name = n, ms = PackedFloat32Array(), at = PackedFloat32Array(), zero = zero}; parts.append(cur)
func quiet(q: bool) -> void:                                           # the walk-through must not take the clicks (the opening skips on any click)
	for n: Node in [main.tour, main.hud]: n.set_process_input(not q); n.set_process_unhandled_input(not q); n.set_process_unhandled_key_input(not q)
	main.tour.small.modulate.a = 0.0 if q else 1.0
func hold(t: float) -> void:
	var e := _now() + t * pace
	while _now() < e and not stopped: await get_tree().process_frame
func say(n: int, s: String) -> void: label.text = "Testing your computer, step %d of 7: %s.  Nothing to do, just keep this window in front." % [n, s]
func place(year: String) -> int:
	for q in main.tour.stops.size(): if main.tour.stops[q].year == year: return q
	return 0
func scene(year: String, into: float, call_go := true) -> Dictionary:  # through the black card into a show, at a chosen second
	var T: Tour = main.tour; var i := place(year); if OS.has_environment("CHECK"): print("CHECK to ", year, " ", _now())
	T.into = into; if call_go: T.now = -1; T.go(i)
	while T.now != i and not stopped: await get_tree().process_frame
	while T.busy: await get_tree().process_frame
	return T.stops[i]
func run() -> void:
	var H: Hud = main.hud; var T: Tour = main.tour; var S: Show = main.show_; var keep := [H.level, H.auto]; parts.clear(); drops.clear(); lab.clear(); lost = 0; stopped = false; visible = true; sheet.visible = false; bar.visible = true; block.visible = true; if web: away = int(web.gardenAway)
	H.auto = false; H.set_level(1); was = 1; cur = {}; last = Time.get_ticks_usec(); on = true; quiet(true); T.guided = true; var film: bool = not S.lazy; if film: say(1, "the opening"); part("Opening"); T.opened = false      # the browser version opens on the page
	else: T.into = SHOWS[0][1]; cur = {}
	if film: T.begin(); T.order.erase(place("2010")); T.order.push_front(place("2010"))
	else: T.begin(false, "2010")
	var limit := _now() + 25.0
	while T.opening and not stopped:
		if _now() > limit: T.skip = true
		await get_tree().process_frame
	for i in SHOWS.size():
		if stopped: break
		say(i + 2, "the %s show" % SHOWS[i][0]); part("Change to " + SHOWS[i][0]); var s := await scene(SHOWS[i][0], SHOWS[i][1], i > 0); if stopped: break
		part("Show " + SHOWS[i][0], s.a); await hold(PLAY)
	if not stopped: await _lab(H, S)
	if not stopped:
		say(7, "letting the picture quality adjust itself"); cur = {}; await scene("2010", 8.0); H.set_level(1); was = 1; H.auto = true; began = _now(); part("Automatic, 2010"); await hold(AUTO); cur = {}; if not stopped: await scene("2017", 10.0); part("Automatic, 2017"); await hold(AUTO); parts[-1].level = Hud.LEVELS[H.level][0]
	on = false; cur = {}; while T.opening or T.busy: await get_tree().process_frame
	quiet(false)
	H.set_level(keep[0]); H.auto = keep[1]; S.running = true; cover.visible = false; bar.visible = false; block.visible = false; H.title()
	if stopped: visible = false; return
	var r := report(); print(r); if web: web.gardenReport(r); visible = false
	else: words.text = r; sheet.visible = true; block.visible = true
func _lab(H: Hud, S: Show) -> void:                                    # which part of the picture costs what
	if OS.has_environment("CHECK"): print("CHECK lab")
	say(6, "trying the picture in different ways"); cur = {}; H.set_level(0); await scene("2010", 20.0); S.running = false; cover.visible = true
	var B := S.arena.find_children("*", "MultiMeshInstance3D", true, false).filter(func(n: Node) -> bool: return n.material_override == S.arena.beam_mat); var v := get_viewport(); var env: Environment = main.env
	var P: Array = main.crowd.get_children().filter(func(n: Node) -> bool: return n is Node3D and n.visible)      # one by one: show.gd switches the crowd itself back on every frame
	var W := [["Everything, best picture", func() -> void: pass, func() -> void: pass],
		["Simpler people", func() -> void: main.crowd.quality(2), func() -> void: pass],
		["People hidden", func() -> void: for n in P: n.visible = false, func() -> void: for n in P: n.visible = true],
		["No light beams", func() -> void: for n in B: n.visible = false, func() -> void: for n in B: n.visible = true],
		["No glow or lens effects", func() -> void: env.glow_enabled = false; main.look.level(0, false); main.look.layer.visible = false, func() -> void: pass],
		["Half-size picture", func() -> void: v.scaling_3d_scale *= .5, func() -> void: pass],
		["Everything again", func() -> void: pass, func() -> void: pass]]
	for w: Array in W:
		if stopped: break
		w[1].call(); await hold(SETTLE); part("Test " + w[0]); lab.append(cur); await hold(LAB); cur = {}; w[2].call(); H.set_level(0)
	S.running = true; cover.visible = false; H.set_level(1)
static func sums(p: Dictionary) -> Dictionary:                         # average, slowest 1%, stutters
	var m: PackedFloat32Array = p.ms.duplicate(); var n := m.size(); if n < 3: return {n = n, fps = 0.0, low = 0.0, mid = 0.0, worst = 0.0, bad = []}
	var tot := 0.0; for d in m: tot += d
	m.sort(); var mid := m[n / 2]; var k := maxi(1, n / 100); var lo := 0.0; for i in k: lo += m[n - 1 - i]
	var bad := []; for i in n: if p.ms[i] > maxf(50.0, mid * 2.5): bad.append([p.ms[i], p.at[i]])
	bad.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); return {n = n, fps = n * 1000.0 / tot, low = 1000.0 * k / lo, mid = mid, worst = m[n - 1], bad = bad}
func report() -> String:
	var o := PackedStringArray(); var slow := INF; var hitch := 0; var tab := PackedStringArray()
	for p in parts:
		if p.name.begins_with("Test"): continue
		var q := sums(p); if p.name.begins_with("Show"): slow = minf(slow, q.fps)
		if not p.name.begins_with("Auto"): hitch += q.bad.size()
		var b := PackedStringArray(); for x: Array in q.bad.slice(0, 4): b.append("%d ms%s" % [roundi(x[0]), " at %.1f s" % x[1] if p.name.begins_with("Show") else ""])
		tab.append("%-22s %5.1f fps | slowest 1%%: %5.1f fps | longest frame %4d ms | stutters %d%s%s" % [p.name, q.fps, q.low, roundi(q.worst), q.bad.size(), " (" + ", ".join(b) + ")" if b.size() else "", " | few frames, rough" if q.n < 100 else ""])
	o.append("PHISH – MIDNIGHT AT THE GARDEN, computer test"); o.append("RESULT: %s Slowest show %.0f frames a second, %d stutters." % ["Smooth." if slow >= 50 and hitch <= 3 else "Smooth, with some stutters." if slow >= 50 else "Watchable, but not smooth." if slow >= 28 else "Too slow.", slow, hitch]); o.append("")
	if web: o.append(str(web.gardenInfo()))
	else: o.append("%s, %s, screen %s at %.0f Hz" % [OS.get_name(), RenderingServer.get_video_adapter_name(), DisplayServer.window_get_size(), DisplayServer.screen_get_refresh_rate()])
	o.append("3D picture on level high: %.0f%% of a %s view" % [get_viewport().scaling_3d_scale * 100, Vector2i(get_viewport().get_visible_rect().size * get_viewport().get_final_transform().get_scale())]); o.append(""); o.append("LOCKED ON HIGH, THEN AUTOMATIC"); o.append_array(tab)
	o.append("Quality changes: " + ("none" if drops.is_empty() else "; ".join(drops))); o.append(""); o.append("ONE FROZEN MOMENT, BEST PICTURE, ONE THING LEFT OUT")
	var base := 0.0; if lab.size() == 7: base = (sums(lab[0]).mid + sums(lab[6]).mid) / 2.0
	for p: Dictionary in lab: var q := sums(p); o.append("%-28s %6.1f ms a frame%s" % [p.name.trim_prefix("Test "), q.mid, "  (%+.1f)" % (q.mid - base) if p != lab[0] and p != lab[6] else ""])
	o.append("If all of these are alike, the screen's own speed is the limit, not the computer.")
	if lost: o.append("The window was hidden %d times during the test, so please run it again." % lost)
	o.append("Not measured: memory and graphics card time, which the web version does not report reliably."); return "\n".join(o)
