class_name UiKit
extends RefCounted

const CYAN := Color(0.35, 0.95, 1.0)
const GOLD := Color(1.0, 0.8, 0.4)
const INK := Color(0.03, 0.03, 0.07)


# Dark glass card with a coloured accent edge on one side.
static func glass(col: Color, bg_a := 0.86, radius := 14, accent := "top", accent_w := 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.035, 0.035, 0.08, bg_a)
	sb.border_color = Color(col, 0.32)
	sb.set_border_width_all(1)
	match accent:
		"top":
			sb.border_width_top = accent_w
		"left":
			sb.border_width_left = accent_w
		"bottom":
			sb.border_width_bottom = accent_w
	sb.border_blend = false
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 5)
	sb.anti_aliasing = true
	sb.set_content_margin_all(18)
	return sb


static func label(text: String, size: int, color: Color, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	if font:
		l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# Small rounded tag, for things like "PAR 3" or "DARK".
static func chip(text: String, col: Color, size := 14) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col, 0.16)
	sb.border_color = Color(col, 0.7)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(20)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	sb.anti_aliasing = true
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := label(text, size, col.lightened(0.35), Game.font_title)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 0)
	p.add_child(l)
	return p


# Keyboard key drawn as a little keycap.
static func keycap(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.85, 0.92, 1.0, 0.12)
	sb.border_color = Color(0.85, 0.92, 1.0, 0.55)
	sb.set_border_width_all(1)
	sb.border_width_bottom = 3
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	sb.anti_aliasing = true
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := label(text, 14, Color(1, 1, 1, 0.92), Game.font_title)
	l.add_theme_constant_override("outline_size", 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


# Keycaps followed by what they do, laid out in a row.
static func key_row(pairs: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in pairs.size():
		var pair: Array = pairs[i]
		if i > 0:
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(16, 0)
			gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(gap)
		for k in (pair[0] as Array):
			row.add_child(keycap(str(k)))
		var l := label(str(pair[1]), 16, Color(0.85, 0.9, 1.0, 0.8), Game.font_body)
		row.add_child(l)
	return row


# Thin glowing horizontal line.
static func divider(col: Color, width := 0.0) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color(col, 0.55)
	r.custom_minimum_size = Vector2(width, 2)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func overlay_material(grain: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/overlay.gdshader")
	m.set_shader_parameter("grain", grain)
	return m


# Full-screen vignette and film grain; reads nothing from the screen.
static func overlay() -> ColorRect:
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = overlay_material(0.035 if Game.high_quality() else 0.0)
	r.resized.connect(func() -> void:
		if r.size.y > 0.0:
			(r.material as ShaderMaterial).set_shader_parameter("aspect", r.size.x / r.size.y))
	return r


# A diamond echo slot for the HUD: filled with the echo colour, or an empty outline.
class Pip:
	extends Control
	var col := Color.WHITE
	var filled := false
	var pulse := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(22, 22)

	func _process(delta: float) -> void:
		if pulse > 0.0:
			pulse = maxf(0.0, pulse - delta * 1.8)
			queue_redraw()

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.42 * (1.0 + pulse * 0.35)
		var pts := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
		if filled:
			var halo := PackedVector2Array()
			for p in pts:
				halo.append(c + (p - c) * 1.55)
			draw_colored_polygon(halo, Color(col, 0.18 + pulse * 0.3))
			draw_colored_polygon(pts, col)
			var inner := PackedVector2Array()
			for p in pts:
				inner.append(c + (p - c) * 0.45 + Vector2(0, -r * 0.12))
			draw_colored_polygon(inner, col.lightened(0.55))
		else:
			draw_colored_polygon(pts, Color(1, 1, 1, 0.06))
			var line := pts.duplicate()
			line.append(pts[0])
			draw_polyline(line, Color(0.6, 0.9, 1.0, 0.5), 1.5, true)
