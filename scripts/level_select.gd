extends MenuBase

const CARD := Vector2(158, 90)
const CHAPTERS := ["NYX-4 SURFACE", "THE DEEP ECHO"]
const MECHANICS := [
	["^", "SPIKES", Color(1.0, 0.4, 0.5)],
	["%", "ACID", Color(0.5, 1.0, 0.4)],
	["G", "GRIP WALLS", Color(0.4, 1.0, 0.65)],
	["~", "VENTS", Color(0.65, 0.85, 1.0)],
	["1", "PORTALS", Color(0.75, 0.55, 1.0)],
	["e", "HEAVY PLATES", Color(1.0, 0.6, 0.25)],
]

var _sel := 0
var _d_tag: Label
var _d_name: Label
var _d_log: Label
var _d_tags: HFlowContainer
var _d_par: Label
var _d_best: Label
var _d_stars: HBoxContainer
var _d_play: Button
var _cards: Array[Button] = []


func _ready() -> void:
	build_backdrop(2, true)
	var left := VBoxContainer.new()
	left.position = Vector2(56, 34)
	left.add_theme_constant_override("separation", 8)
	ui.add_child(left)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	left.add_child(head)
	head.add_child(label("LEVELS", 52, Color(1, 1, 1), Game.font_title))
	var total := UiKit.chip("%d / %d  STARS" % [Game.total_stars(), Levels.count() * 3], UiKit.GOLD, 15)
	total.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(total)
	var chapters := {}
	for i in Levels.count():
		var ch := int(Levels.get_level(i).get("chapter", 1))
		if not chapters.has(ch):
			chapters[ch] = []
		(chapters[ch] as Array).append(i)
	var keys := chapters.keys()
	keys.sort()
	for ch in keys:
		var sec := HBoxContainer.new()
		sec.add_theme_constant_override("separation", 10)
		left.add_child(sec)
		var t := UiKit.label("CHAPTER %d   %s" % [ch, CHAPTERS[ch - 1] if ch <= CHAPTERS.size() else ""], 15, Color(UiKit.CYAN, 0.85), Game.font_title)
		sec.add_child(t)
		var line := UiKit.divider(UiKit.CYAN, 0.0)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.color = Color(UiKit.CYAN, 0.25)
		sec.add_child(line)
		var grid := GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 12)
		left.add_child(grid)
		for i in (chapters[ch] as Array):
			var b := _card(i)
			grid.add_child(b)
			_cards.append(b)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 2)
	left.add_child(gap)
	var back := button(left, "Back", Game.go_menu)
	back.custom_minimum_size = Vector2(170, 46)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_build_details()
	_sel = clampi(Game.unlocked - 1, 0, Levels.count() - 1)
	_show(_sel)
	_cards[_sel].call_deferred("grab_focus")


func _card_style(col: Color, bg_a: float, border_a: float, glow: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.045, 0.09, bg_a)
	sb.border_color = Color(col, border_a)
	sb.set_border_width_all(1)
	sb.border_width_bottom = 3
	sb.set_corner_radius_all(12)
	sb.anti_aliasing = true
	if glow:
		sb.shadow_color = Color(col, 0.3)
		sb.shadow_size = 14
	return sb


func _card(i: int) -> Button:
	var b := Button.new()
	b.custom_minimum_size = CARD
	var locked := i >= Game.unlocked
	var got := Game.stars_of(i)
	var col := UiKit.GOLD if got == 3 else UiKit.CYAN
	b.add_theme_stylebox_override("normal", _card_style(col, 0.78, 0.3, false))
	b.add_theme_stylebox_override("hover", _card_style(col, 0.92, 0.95, true))
	b.add_theme_stylebox_override("focus", _card_style(col, 0.0, 0.95, true))
	b.add_theme_stylebox_override("pressed", _card_style(col, 1.0, 1.0, true))
	b.add_theme_stylebox_override("disabled", _card_style(Color(0.5, 0.5, 0.6), 0.55, 0.18, false))
	b.disabled = locked
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 14)
	m.add_theme_constant_override("margin_top", 8)
	m.add_theme_constant_override("margin_bottom", 10)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(v)
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(top)
	var lv: Dictionary = Levels.get_level(i)
	var n := UiKit.label("%02d" % (i + 1), 32, Color(1, 1, 1) if not locked else Color(0.5, 0.52, 0.62), Game.font_title)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(n)
	if locked:
		var lock := TextureRect.new()
		lock.texture = load("res://assets/icons/locked.png")
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.custom_minimum_size = Vector2(26, 26)
		lock.modulate = Color(0.6, 0.65, 0.8, 0.6)
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(lock)
	elif lv.get("dark", false):
		var d := UiKit.chip("DARK", Color(0.7, 0.6, 1.0), 11)
		d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(d)
	var nm := UiKit.label("Locked" if locked else String(lv.name), 15, Color(0.85, 0.9, 1.0, 0.85) if not locked else Color(0.5, 0.52, 0.62), Game.font_body)
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(nm)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(row)
	if not locked:
		for k in 3:
			var s := StarIcon.new()
			s.custom_minimum_size = Vector2(16, 16)
			s.lit = k < got
			s.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(s)
	b.resized.connect(func() -> void: b.pivot_offset = b.size * 0.5)
	b.focus_entered.connect(func() -> void:
		_show(i)
		Sfx.play("hover", -14.0)
		_pop(b, 1.05))
	b.focus_exited.connect(func() -> void: _pop(b, 1.0))
	b.mouse_entered.connect(func() -> void:
		if not locked:
			b.grab_focus())
	b.pressed.connect(func() -> void:
		Sfx.play("click", -4.0)
		Game.play_level(i))
	return b


func _pop(c: Control, s: float) -> void:
	var t := c.create_tween()
	t.tween_property(c, "scale", Vector2.ONE * s, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _build_details() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit.glass(UiKit.CYAN, 0.84, 18, "top", 3))
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -470
	panel.offset_right = -48
	panel.offset_top = -250
	panel.offset_bottom = 250
	ui.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	_d_tag = UiKit.label("", 15, UiKit.CYAN, Game.font_title)
	box.add_child(_d_tag)
	_d_name = UiKit.label("", 40, Color(1, 1, 1), Game.font_title)
	_d_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_d_name)
	box.add_child(UiKit.divider(UiKit.CYAN, 90.0))
	_d_log = UiKit.label("", 19, Color(0.88, 0.82, 1.0, 0.85), Game.font_body)
	_d_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_d_log.custom_minimum_size = Vector2(0, 76)
	box.add_child(_d_log)
	_d_tags = HFlowContainer.new()
	_d_tags.add_theme_constant_override("h_separation", 6)
	_d_tags.add_theme_constant_override("v_separation", 6)
	box.add_child(_d_tags)
	var fill := Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(fill)
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 22)
	box.add_child(stats)
	_d_par = _stat(stats, "PAR")
	_d_best = _stat(stats, "BEST")
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 2)
	stats.add_child(sv)
	sv.add_child(UiKit.label("STARS", 12, Color(0.7, 0.8, 1.0, 0.6), Game.font_title))
	_d_stars = HBoxContainer.new()
	_d_stars.add_theme_constant_override("separation", 4)
	sv.add_child(_d_stars)
	for k in 3:
		var s := StarIcon.new()
		s.custom_minimum_size = Vector2(24, 24)
		_d_stars.add_child(s)
	_d_play = button(box, "Play", func() -> void: Game.play_level(_sel))
	_d_play.custom_minimum_size = Vector2(0, 54)


func _stat(parent: Container, title: String) -> Label:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	parent.add_child(v)
	v.add_child(UiKit.label(title, 12, Color(0.7, 0.8, 1.0, 0.6), Game.font_title))
	var l := UiKit.label("", 24, Color(1, 1, 1), Game.font_title)
	v.add_child(l)
	return l


func _show(i: int) -> void:
	_sel = i
	var lv: Dictionary = Levels.get_level(i)
	var locked := i >= Game.unlocked
	_d_tag.text = "LEVEL %d   -   CHAPTER %d" % [i + 1, int(lv.get("chapter", 1))]
	_d_name.text = "???" if locked else String(lv.name).to_upper()
	_d_log.text = "Finish the level before it to unlock this one." if locked else String(lv.get("log", ""))
	for c in _d_tags.get_children():
		c.queue_free()
	if not locked:
		for t in _mechanics(lv):
			_d_tags.add_child(UiKit.chip(t[0], t[1], 12))
	_d_par.text = str(int(lv.par))
	var best: Dictionary = Game.best.get(str(i), {})
	_d_best.text = str(int(best.lives)) if best.has("lives") else "-"
	var got := Game.stars_of(i)
	for k in 3:
		(_d_stars.get_child(k) as StarIcon).lit = k < got
	_d_play.disabled = locked
	_d_play.text = "Locked" if locked else ("Play again" if got > 0 else "Play")


func _mechanics(lv: Dictionary) -> Array:
	var text := "".join(PackedStringArray(lv.map))
	var out := []
	for m in MECHANICS:
		var sym: String = m[0]
		var found := text.contains(sym) or (sym == "1" and text.contains("3")) or (sym == "e" and text.contains("f"))
		if found:
			out.append([m[1], m[2]])
	if not (lv.get("lifts", []) as Array).is_empty():
		out.append(["LIFTS", Color(0.85, 0.85, 1.0)])
	if lv.get("dark", false):
		out.append(["DARKNESS", Color(0.7, 0.6, 1.0)])
	if out.is_empty():
		var plates := false
		for ch in "abcd":
			plates = plates or text.contains(ch)
		out.append(["PLATES AND GATES", Color(1.0, 0.75, 0.4)] if plates else ["PITS", Color(1.0, 0.75, 0.4)])
	return out


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		Game.go_menu()
		get_viewport().set_input_as_handled()
