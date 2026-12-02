extends Node

# Scripted solutions, one array of commands per life. Run headless:
#   godot --headless --fixed-fps 60 --path . res://tools/test_run.tscn
# ECHO_ONLY=<n> runs one level, ECHO_NEG=1 runs the shortcut checks (they must FAIL),
# ECHO_REC=<dir> saves the winning lives for the trailer, ECHO_TRACE=1 prints positions.
# "until" takes a GDScript expression over p (player), L (level) and t (tick).

const SOL := {
	0: [[["jr", 5.2], ["jr", 10.0], ["jn"], ["jr", 15.5], ["jr", 24.3], ["jr", 28.2], ["win"]]],
	1: [[["rt", 9.3], ["q"]], [["jr", 20.3], ["win"]]],
	2: [
		[["rt", 8.3], ["q"]],
		[["rt", 6.5], ["wait_echo", 0], ["jr", 7.2], ["jn"], ["rt", 18.3], ["q"]],
		[["rt", 6.5], ["wait_echo", 0], ["jr", 7.2], ["jn"], ["rt", 17.0], ["wait_echo", 1], ["jr", 17.4], ["jn"], ["win"]],
	],
	3: [
		[["rt", 11.3], ["w", 70], ["lt", 6.8], ["w", 50], ["lt", 3.8], ["q"]],
		[["rt", 22.0], ["jr", 22.2], ["win"]],
	],
	4: [
		[["jr", 7.6], ["die"]],
		[["jr", 7.6], ["floor"], ["hop", 14.3], ["floor"], ["q"]],
		[["jr", 7.6], ["floor"], ["hop", 14.3], ["floor"], ["jn"], ["die"]],
		[["jr", 7.6], ["floor"], ["hop", 14.3], ["floor"], ["jn"], ["floor"], ["jn"], ["win"]],
	],
	5: [
		[["rt", 9.3], ["q"]],
		[["lt", 3.6], ["lift_down", 0], ["hopl", 2.2], ["lift_up", 0], ["hop", 5.3], ["q"]],
		[["rt", 19.3], ["q"]],
		[["rt", 18.0], ["wait_echo", 1], ["jr", 18.4], ["jn"], ["win"]],
	],
	6: [
		[["rt", 6.3], ["q"]],
		[["rt", 5.0], ["wait_echo", 0], ["hop", 6.4], ["jn"], ["jr", 10.6], ["rt", 14.3], ["q"]],
		[["rt", 5.0], ["wait_echo", 0], ["hop", 6.4], ["jn"], ["jr", 10.6], ["rt", 13.0], ["wait_echo", 1], ["jr", 13.4], ["jn"], ["rt", 22.3], ["q"]],
		[["rt", 5.0], ["wait_echo", 0], ["hop", 6.4], ["jn"], ["jr", 10.6], ["rt", 13.0], ["wait_echo", 1], ["jr", 13.4], ["jn"], ["rt", 21.0], ["wait_echo", 2], ["jr", 21.4], ["jn"], ["win"]],
	],
	7: [
		[["rt", 9.3], ["w", 150], ["lt", 2.8], ["q"]],
		[["jr", 16.6], ["die"]],
		[["jr", 16.6], ["floor"], ["jn"], ["rt", 30.3], ["q"]],
		[["jr", 16.6], ["floor"], ["jn"], ["rt", 29.0], ["wait_echo", 2], ["jr", 29.4], ["jn"], ["win"]],
	],
	8: [
		[["rt", 4.3], ["q"]],
		[["rt", 7.8], ["jn"], ["climb", 8.2, 1], ["rt", 17.3], ["q"]],
		[["rt", 7.8], ["jn"], ["climb", 8.2, 1], ["rt", 16.0], ["wait_echo", 1], ["jr", 16.4], ["jn"], ["win"]],
	],
	9: [
		[["lt", 3.2], ["until", "p.position.y > 9.8"], ["hold", 1], ["until", "p.position.x > 6.2"], ["hold", 0], ["floor"], ["q"]],
		[["jr", 11.3], ["until", "p.position.x > 14.5"], ["hold", 0], ["until", "p.position.y > 5.0"], ["hold", 1], ["floor"], ["rt", 23.3], ["q"]],
		[["jr", 11.3], ["until", "p.position.x > 14.5"], ["hold", 0], ["until", "p.position.y > 5.0"], ["hold", 1], ["floor"], ["rt", 22.0], ["wait_echo", 1], ["jr", 22.4], ["jn"], ["win"]],
	],
	10: [
		[["rt", 4.3], ["q"]],
		[["die"]],
		[["die"]],
		[["win"]],
	],
	11: [
		[["hold", -1], ["until", "p.position.y > 8.0"], ["hold", 0]],
		[["hold", -1], ["until", "p.position.y > 8.0"], ["hold", 0], ["floor"], ["jn"], ["floor"], ["hop", 9.8], ["q"]],
		[["jr", 17.3], ["win"]],
	],
	12: [
		[["rt", 4.3], ["q"]],
		[["rt", 5.3], ["until", "L.lifts[0].t < 0.02 and L.lifts[0].wait > 0.0"], ["hop", 7.0], ["lift_up", 0], ["jn"], ["die"]],
		[["rt", 5.3], ["until", "L.lifts[0].t < 0.02 and L.lifts[0].wait > 0.0"], ["hop", 7.0], ["lift_up", 0], ["jn"], ["floor"], ["jn"], ["rt", 29.3], ["q"]],
		[["rt", 5.3], ["until", "L.lifts[0].t < 0.02 and L.lifts[0].wait > 0.0"], ["hop", 7.0], ["lift_up", 0], ["jn"], ["floor"], ["jn"], ["rt", 28.0], ["wait_echo", 2], ["jr", 28.4], ["jn"], ["win"]],
	],
	13: [
		[["rt", 5.3], ["q"]],
		[["jr", 10.6], ["die"]],
		[["jr", 10.6], ["floor"], ["jn"], ["rt", 20.3], ["q"]],
		[["jr", 10.6], ["floor"], ["jn"], ["rt", 22.4], ["until", "L.lifts[0].t < 0.02 and L.lifts[0].wait > 0.0"], ["hop", 24.0], ["lift_up", 0], ["win"]],
	],
	14: [
		[["rt", 4.3], ["q"]],
		[["die"]],
		[["hold", 1], ["until", "p.clinging"], ["climb", 7.9, 1], ["jr", 15.4], ["die"]],
		[["hold", 1], ["until", "p.clinging"], ["climb", 7.9, 1], ["jr", 15.4], ["floor"], ["jn"], ["win"]],
	],
	15: [
		[["hold", -1], ["until", "p.position.y > 9.5"], ["hold", 1], ["until", "p.position.x > 7.2"], ["hold", 0], ["floor"], ["w", 150], ["rt", 10.3], ["q"]],
		[["die"]],
		[["die"], ["until", "p.position.x > 28.0 and p.position.y > 7.5"], ["jn"], ["die"]],
		[["hold", 1], ["until", "p.position.x > 28.0 and p.position.y > 7.5"], ["jn"], ["floor"], ["jn"], ["win"]],
	],
}

const NEG := {
	1: [[["jr", 20.3], ["win"]]],
	2: [[["rt", 8.3], ["q"]], [["rt", 6.5], ["wait_echo", 0], ["jr", 7.2], ["jn"], ["win"]]],
	3: [
		[["rt", 11.3], ["q"]], [["lt", 6.8], ["q"]], [["lt", 3.8], ["q"]],
		[["rt", 22.0], ["jr", 22.2], ["win"]],
	],
	4: [
		[["jr", 7.6], ["die"]],
		[["jr", 7.6], ["floor"], ["hop", 14.3], ["floor"], ["q"]],
		[["jr", 7.6], ["floor"], ["hop", 14.3], ["floor"], ["jn"], ["win"]],
	],
	5: [
		[["rt", 19.3], ["q"]],
		[["rt", 9.3], ["q"]],
		[["lt", 3.6], ["lift_down", 0], ["hopl", 2.2], ["lift_up", 0], ["hop", 5.3], ["q"]],
		[["rt", 18.0], ["jr", 18.4], ["jn"], ["win"]],
	],
	6: [
		[["rt", 5.0], ["hop", 6.4], ["jn"], ["win"]],
	],
	7: [
		[["rt", 9.3], ["q"]],
		[["jr", 16.6], ["die"]],
		[["jr", 16.6], ["floor"], ["jn"], ["rt", 30.3], ["q"]],
		[["jr", 16.6], ["floor"], ["jn"], ["rt", 29.0], ["wait_echo", 2], ["jr", 29.4], ["jn"], ["win"]],
	],
	8: [
		[["rt", 4.6], ["jn"], ["spam", 1, 400], ["rt", 7.8], ["jn"], ["spam", 1, 400], ["win"]],
	],
	9: [
		[["jr", 11.3], ["until", "p.position.x > 14.5"], ["hold", 0], ["until", "p.position.y > 5.0"], ["hold", 1], ["floor"], ["win"]],
	],
	10: [
		[["die"]],
		[["win"]],
	],
	11: [
		[["hold", -1], ["until", "p.position.y > 8.0"], ["hold", 1], ["until", "p.position.x > 9.0"], ["q"]],
		[["jr", 17.3], ["win"]],
	],
	12: [
		[["rt", 5.3], ["until", "L.lifts[0].t < 0.02 and L.lifts[0].wait > 0.0"], ["hop", 7.0], ["lift_up", 0], ["jn"], ["win"]],
	],
	13: [
		[["jr", 10.6], ["die"]],
		[["jr", 10.6], ["floor"], ["jn"], ["rt", 22.4], ["hop", 24.0], ["win"]],
	],
	14: [
		[["die"]],
		[["hold", 1], ["until", "p.clinging"], ["climb", 7.9, 1], ["win"]],
	],
	15: [
		[["hold", -1], ["until", "p.position.y > 9.5"], ["hold", 1], ["until", "p.position.x > 7.2"], ["hold", 0], ["floor"], ["q"]],
		[["die"]],
		[["die"], ["until", "p.position.x > 28.0 and p.position.y > 7.5"], ["jn"], ["die"]],
		[["hold", 1], ["until", "p.position.x > 28.0 and p.position.y > 7.5"], ["jn"], ["floor"], ["jn"], ["win"]],
	],
}

# slower routes a first-time player would take: they must still work (2 stars)
const ALT := {
	3: [
		[["rt", 11.3], ["w", 70], ["lt", 3.8], ["q"]],
		[["lt", 6.8], ["q"]],
		[["rt", 22.0], ["jr", 22.2], ["win"]],
	],
}

var level: Level
var log_lines: Array[String] = []


func _ready() -> void:
	Game.save_enabled = false
	var only := OS.get_environment("ECHO_ONLY")
	var neg := OS.get_environment("ECHO_NEG") != ""
	var table: Dictionary = NEG if neg else (ALT if OS.get_environment("ECHO_ALT") != "" else SOL)
	for idx in table:
		if only != "" and str(idx + 1) != only:
			continue
		await _run(idx, table)
	for l in log_lines:
		print(l)
	get_tree().quit()


func _f(n := 1) -> void:
	for i in n:
		await get_tree().physics_frame


func _hold(d: float) -> void:
	if d > 0.0:
		Input.action_release("move_left")
		Input.action_press("move_right")
	elif d < 0.0:
		Input.action_release("move_right")
		Input.action_press("move_left")
	else:
		Input.action_release("move_left")
		Input.action_release("move_right")


func _release() -> void:
	for a in ["move_left", "move_right", "jump", "echo"]:
		Input.action_release(a)


func _wait_floor() -> void:
	await _f(3)
	var n := 0
	while not level.player.is_on_floor() and n < 240 and not level.player.dead:
		await _f()
		n += 1


func _jump() -> void:
	await _wait_floor()
	Input.action_press("jump")
	await _f(20)
	Input.action_release("jump")


func _check(expr: String) -> bool:
	var e := Expression.new()
	if e.parse(expr, ["p", "L", "t"]) != OK:
		push_error("bad expression: " + expr)
		return true
	return bool(e.execute([level.player, level, level.tick], self))


func _do(cmd: Array) -> void:
	var p := level.player
	match cmd[0]:
		"jr", "jl":
			var d := 1.0 if cmd[0] == "jr" else -1.0
			_hold(d)
			var n := 0
			while (p.position.x - cmd[1]) * d < 0.0 and n < 900:
				await _f()
				n += 1
			await _jump()
		"jn":
			_hold(1.0)
			await _jump()
		"jln":
			_hold(-1.0)
			await _jump()
		"ju":
			_hold(0.0)
			await _jump()
		"rt", "lt":
			var d := 1.0 if cmd[0] == "rt" else -1.0
			_hold(d)
			var n := 0
			while (p.position.x - cmd[1]) * d < 0.0 and n < 900:
				await _f()
				n += 1
			_hold(0.0)
			await _f(25)
		"hold":
			_hold(cmd[1])
		"floor":
			await _wait_floor()
		"until":
			var n := 0
			while not _check(cmd[1]) and n < 1500 and not p.dead:
				await _f()
				n += 1
		"q":
			if not p.clinging:
				await _wait_floor()
			Input.action_press("echo")
			await _f(2)
			Input.action_release("echo")
			await _f(2)
		"win", "winl":
			_hold(1.0 if cmd[0] == "win" else -1.0)
			var n := 0
			while not level.finished and n < 1500 and not p.dead:
				await _f()
				n += 1
		"w":
			await _f(cmd[1])
		"die":
			_hold(1.0)
		"diel":
			_hold(-1.0)
		"cling":
			_hold(cmd[1])
			var n := 0
			while not p.clinging and n < 600 and not p.dead:
				await _f()
				n += 1
		"climb":
			var n := 0
			while p.position.y < cmd[1] and n < 1500 and not p.dead:
				if p.clinging:
					var d := p.wall_dir
					Input.action_press("jump")
					await _f(6)
					Input.action_release("jump")
					_hold(-d)
				else:
					await _f()
				n += 1
				if OS.get_environment("ECHO_TRACE") == "2":
					print("    climb n=%d pos=(%.2f,%.2f) v=(%.2f,%.2f) cling=%s wall=%s lw=%s" % [n, p.position.x, p.position.y, p.velocity.x, p.velocity.y, p.clinging, p.is_on_wall(), p._last_wall])
			_hold(cmd[2])
			await _wait_floor()
		"spam":
			# hug one wall and wall-jump every time you grip it
			_hold(cmd[1])
			var top := p.position.y
			for i in cmd[2]:
				if p.clinging:
					Input.action_press("jump")
					await _f(6)
					Input.action_release("jump")
					_hold(cmd[1])
				else:
					await _f()
				top = maxf(top, p.position.y)
			print("    spam max y %.2f" % top)
		"wait_echo":
			var n := 0
			while not level.echoes[cmd[1]].solid and n < 900:
				await _f()
				n += 1
		"lift_down":
			var n := 0
			while level.lifts[cmd[1]].t > 0.02 and n < 900:
				await _f()
				n += 1
		"lift_up":
			var n := 0
			while level.lifts[cmd[1]].t < 0.98 and n < 900:
				await _f()
				n += 1
		"hop", "hopl":
			var d := 1.0 if cmd[0] == "hop" else -1.0
			_hold(d)
			Input.action_press("jump")
			var n := 0
			while (p.position.x - cmd[1]) * d < 0.0 and n < 120:
				await _f()
				n += 1
			_hold(0.0)
			await _f(10)
			Input.action_release("jump")
			await _wait_floor()
		_:
			push_error("unknown command %s" % cmd[0])


func _run(idx: int, table: Dictionary) -> void:
	Game.current_level = idx
	level = load("res://scenes/level.tscn").instantiate()
	add_child(level)
	await _f(10)
	var trace := []
	var out := OS.get_environment("ECHO_OUT")
	var li := 0
	for life in table[idx]:
		li += 1
		if out != "" and li == table[idx].size():
			_shot_later(out, "%d_mid" % (idx + 1), 150)
		var start: int = level.lives_used
		for cmd in life:
			await _do(cmd)
			if level.finished:
				break
			if OS.get_environment("ECHO_TRACE") != "":
				print("  L%d life%d %s -> t=%d pos=(%.2f, %.2f) floor=%s cling=%s dead=%s" % [idx + 1, li, str(cmd), level.tick, level.player.position.x, level.player.position.y, level.player.is_on_floor(), level.player.clinging, level.player.dead])
		if level.finished:
			break
		var n := 0
		while level.lives_used == start and n < 1200:
			await _f()
			n += 1
		_release()
		var last: Echo = level.echoes[-1] if level.echoes.size() > 0 else null
		trace.append("life%d -> echo at (%.2f, %.2f)%s" % [start + 1, last.frames[-1].x if last else -1.0, last.frames[-1].y if last else -1.0, " died" if last and last.died else ""])
		await _f(5)
	_release()
	if out != "" and level.finished:
		await _f(70)
		get_viewport().get_texture().get_image().save_png("%s/play_%d_win.png" % [out, idx + 1])
	var rec_dir := OS.get_environment("ECHO_REC")
	if rec_dir != "" and level.finished:
		var lives := []
		for h in level.history:
			var flat := []
			for v in (h.f as PackedVector3Array):
				flat.append_array([snappedf(v.x, 0.001), snappedf(v.y, 0.001), v.z])
			lives.append({"f": flat, "a": Array(h.a as PackedByteArray), "died": h.died, "cause": h.cause, "win": h.get("win", false)})
		var fa := FileAccess.open("%s/level_%d.json" % [rec_dir, idx + 1], FileAccess.WRITE)
		fa.store_string(JSON.stringify(lives))
		fa.close()
	var par: int = level.data.par
	log_lines.append("LEVEL %d %s  lives=%d par=%d  player=(%.2f, %.2f)  %s" % [idx + 1, "PASS" if level.finished else "FAIL", level.lives_used + 1, par, level.player.position.x, level.player.position.y, " | ".join(trace)])
	level.queue_free()
	await _f(3)


func _shot_later(out: String, tag: String, frames: int) -> void:
	await _f(frames)
	get_viewport().get_texture().get_image().save_png("%s/play_%s.png" % [out, tag])
