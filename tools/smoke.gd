extends Node

# Headless smoke test: opens every screen and drives the HUD through its states.


func _f(n := 1) -> void:
	for i in n:
		await get_tree().process_frame


func _ready() -> void:
	Game.save_enabled = false
	_go.call_deferred()


func _go() -> void:
	var tree := get_tree()
	var dummy := Node.new()
	tree.root.add_child(dummy)
	tree.current_scene = dummy
	get_parent().remove_child(self)
	tree.root.add_child(self)
	for path in ["res://scenes/main_menu.tscn", "res://scenes/level_select.tscn", "res://scenes/coop_menu.tscn", "res://scenes/credits.tscn", "res://scenes/ending.tscn"]:
		Game.change_scene(path)
		await _f(90)
		print("[smoke] scene ok: ", path, " -> ", tree.current_scene.name if tree.current_scene else "null")
	for coop in [false, true]:
		for idx in ([0, 13, 15] if not coop else [0, 5]):
			Game.coop = coop
			Game.current_level = idx
			Game.change_scene("res://scenes/level.tscn")
			await _f(60)
			var lvl := tree.current_scene as Level
			var hud := lvl.hud
			hud.toast("Smoke test toast")
			hud.flash(Color(1, 1, 1, 0.3))
			lvl._play_fx("burst", Vector3(5, 3, 0), Color(1, 0.5, 0.5), "shard")
			lvl._play_fx("burst", Vector3(5, 3, 0), Color(0.5, 1, 0.5), "splash")
			lvl._play_fx("burst", Vector3(5, 3, 0), Color(0.5, 1, 1), "big")
			lvl._play_fx("burst", Vector3(5, 3, 0), Color(0.8, 0.7, 0.6, 0.5), "dust")
			lvl._play_fx("ring", Vector3(5, 3, 0), Color(0.5, 1, 1), 3.0)
			hud.refresh()
			await _f(30)
			hud.toggle_pause()
			await _f(20)
			hud.toggle_pause()
			await _f(20)
			hud.show_win(2, int(lvl.data.par) + 1)
			await _f(60)
			print("[smoke] level ok: %s %d %s, children=%d" % ["coop" if coop else "single", idx + 1, lvl.data.name, lvl.get_child_count()])
			tree.paused = false
	Game.change_scene("res://scenes/main_menu.tscn")
	await _f(80)
	print("[smoke] done")
	tree.quit()
