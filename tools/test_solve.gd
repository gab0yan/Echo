extends Node

var level: Level
var st := []
var _token := 0
var log_lines: Array[String] = []


func _ready() -> void:
	Game.save_enabled = false
	var mode := OS.get_environment("ECHO_SET")
	var only := OS.get_environment("ECHO_ONLY")
	var neg := mode.ends_with("neg")
	var coop := mode.begins_with("coop")
	var n := Levels.coop_count() if coop else Levels.count()
	for idx in n:
		if only != "" and str(idx + 1) != only:
			continue
		var lives := negatives(idx, coop) if neg else solutions(idx, coop)
		if lives.is_empty():
			continue
		if neg and coop:
			for v in lives:
				await _run(idx, coop, v)
		else:
			await _run(idx, coop, lives)
	for l in log_lines:
		print(l)
	get_tree().quit()


func P(i: int) -> Player:
	return level.players[i]


func still(i: int) -> bool:
	return P(i).is_on_floor() and absf(P(i).velocity.x) < 0.2


func solutions(idx: int, coop: bool) -> Array:
	if coop:
		return _coop_solutions(idx)
	match idx:
		0:
			return [[[["jr", 6.0], ["jr", 10.9], ["jr", 18.0], ["jn"], ["rt", 23.0], ["jr", 25.3], ["win"]]]]
		1:
			return [[[["rt", 9.3], ["q"]]], [[["jr", 11.0], ["jr", 19.0], ["win"]]]]
		2:
			return [
				[[["rt", 9.4], ["q"]]],
				[[["rt", 7.5], ["wait_echo", 0], ["jr", 8.0], ["jn"], ["rt", 13.3], ["q"]]],
				[[["rt", 7.5], ["wait_echo", 0], ["jr", 8.0], ["jn"], ["jr", 11.8], ["win"]]],
			]
		3:
			return [[[["rt", 7.4], ["q"]]], [[["jr", 4.9], ["rt", 17.4], ["q"]]], [[["jr", 4.9], ["jr", 14.9], ["win"]]]]
		4:
			return [[[["lt", 2.6], ["q"]]], [[["jr", 7.6], ["die"]]], [[["jr", 7.6], ["jn"], ["die"]]], [[["jr", 7.6], ["jn"], ["jn"], ["win"]]]]
		5:
			return [
				[[["lt", 2.6], ["q"]]],
				[[["rt", 9.0], ["lift_down", 0], ["hop", 10.8], ["lift_up", 0], ["rt", 19.4], ["q"]]],
				[[["rt", 9.0], ["lift_down", 0], ["hop", 10.8], ["lift_up", 0], ["rt", 17.6], ["wait_echo", 1], ["jr", 17.9], ["jn"], ["win"]]],
			]
		6:
			return [
				[[["rt", 9.4], ["q"]]],
				[[["rt", 7.5], ["wait_echo", 0], ["jr", 8.0], ["jn"], ["rt", 12.4], ["q"]]],
				[[["rt", 7.5], ["wait_echo", 0], ["jr", 8.0], ["jn"], ["wait_echo", 1], ["jn"], ["jn"], ["win"]]],
			]
		7:
			return [
				[[["rt", 5.3], ["q"]]],
				[[["jr", 12.6], ["die"]]],
				[[["jr", 12.6], ["jn"], ["rt", 25.4], ["q"]]],
				[[["jr", 12.6], ["jn"], ["rt", 23.5], ["wait_echo", 2], ["jr", 24.2], ["jn"], ["win"]]],
			]
		8:
			return [[[["lt", 1.6], ["q"]]], [[["rt", 11.0], ["jn"], ["climb", 8.7, 1.0], ["win"]]]]
		9:
			return [[[["rt", 10.4], ["wait_y", 8.8], ["rt", 16.3], ["q"]]], [[["win"]]]]
		10:
			return [[[["die"]]], [[["rt", 15.3], ["q"]]], [[["rt", 13.6], ["jr", 13.6], ["win"]]]]
		11:
			return [[[["lt_y", 6.0], ["rt", 6.3], ["q"]]], [[["lt_y", 6.0], ["rt", 5.2], ["q"]]], [[["win"]]]]
		12:
			var ride := [["rt", 3.3], ["lift_down", 0], ["hop", 4.9], ["lift_up", 0]]
			return [
				[ride + [["rt", 20.4], ["q"]]],
				[ride + [["rt", 19.0], ["wait_echo", 0], ["jr", 19.2], ["jn"], ["rt", 25.2], ["jr", 25.6], ["die"]]],
				[ride + [["rt", 19.0], ["wait_echo", 0], ["jr", 19.2], ["jn"], ["rt", 25.2], ["jr", 25.6], ["jn"], ["win"]]],
			]
		13:
			return [
				[[["rt", 6.3], ["q"]]],
				[[["lt_y", 6.0], ["rt", 18.3], ["q"]]],
				[[["jr", 4.8], ["jr", 25.6], ["die"]]],
				[[["jr", 4.8], ["jr", 25.6], ["jn"], ["win"]]],
			]
		14:
			return [[[["die"]]], [[["lt", 1.6], ["q"]]], [[["cling_r"], ["climb", 9.6, 1.0], ["win"]]]]
		15:
			return [[[["rt", 8.4], ["wait_y", 9.0], ["lt", 4.7], ["q"]]], [[["die"]]], [[["lt", 1.6], ["q"]]], [[["win"]]]]
	return []


func _coop_solutions(idx: int) -> Array:
	match idx:
		0:
			return [[
				[["rt", 7.3], ["until", func() -> bool: return P(1).position.x > 13.0 and still(1)], ["jr", 11.2], ["wait_floor"], ["rt", 17.3],
					["until", func() -> bool: return P(1).position.x > 23.0 and still(1)], ["jr", 21.2], ["wait_floor"], ["rt", 31.3]],
				[["rt", 9.0], ["until", func() -> bool: return level.channels.a], ["rt", 13.3],
					["until", func() -> bool: return P(0).position.x > 17.0 and still(0)], ["jr", 15.2], ["wait_floor"], ["rt", 23.3],
					["until", func() -> bool: return P(0).position.x > 30.0], ["rt", 29.3]],
			]]
		1:
			return [
				[
					[["lt", 2.7], ["until", func() -> bool: return P(1).position.x < 3.9 and still(1)], ["q"]],
					[["until", func() -> bool: return P(0).position.x < 3.0], ["lt", 3.7], ["w", 10], ["q"]],
				],
				[[["w", 20], ["q"]], [["rt", 18.3], ["q"]]],
				[
					[["until", func() -> bool: return P(1).position.x > 20.0], ["jr", 16.8], ["rt", 26.3]],
					[["jr", 16.8], ["rt", 28.3]],
				],
			]
		2:
			return [
				[
					[["jr", 4.6], ["die"]],
					[["until", func() -> bool: return P(0).dead], ["w", 10], ["q"]],
				],
				[
					[["jr", 4.6], ["jn"], ["wait_floor"], ["jr", 15.0], ["wait_floor"], ["rt", 18.5], ["until", func() -> bool: return level.channels.a],
						["lift_down", 0], ["hop", -17.3], ["lift_up", 0], ["jn"], ["wait_floor"], ["hold", 0.0],
						["until", func() -> bool: return P(1).position.x > 30.5], ["rt", 30.3]],
					[["until", func() -> bool: return P(0).position.x > 12.0 and P(0).is_on_floor()], ["jr", 4.6], ["jn"], ["wait_floor"],
						["until", func() -> bool: return P(0).position.x > 18.4 and still(0)], ["rt", 15.2], ["hop", 16.8], ["jn"], ["jn"], ["wait_floor"],
						["rt", 24.3], ["until", func() -> bool: return P(0).position.x > 21.2 and P(0).is_on_floor()], ["rt", 32.3]],
				],
			]
		3:
			return [
				[[["lt", 2.7], ["q"]], [["lt", 18.7], ["q"]]],
				[[["rt", 11.4], ["q"]], [["rt", 28.4], ["q"]]],
				[
					[["rt", 9.5], ["wait_echo", 2], ["jr", 10.0], ["jn"], ["rt", 14.3]],
					[["rt", 26.5], ["wait_echo", 3], ["jr", 27.0], ["jn"], ["rt", 31.3]],
				],
			]
		4:
			return [
				[[["lt", 1.7], ["q"]], [["until", func() -> bool: return not P(0).visible], ["jr", 6.8], ["die"]]],
				[[["lt", 2.7], ["until", func() -> bool: return P(1).position.x > 24.3], ["q"]], [["jr", 6.8], ["jn"], ["rt", 25.4], ["q"]]],
				[
					[["until", func() -> bool: return P(1).position.x > 15.5], ["jr", 6.8], ["jn"], ["until", func() -> bool: return P(1).position.x > 28.0],
						["rt", 24.0], ["jr", 24.6], ["jn"], ["rt", 30.3]],
					[["jr", 6.8], ["jn"], ["rt", 24.0], ["wait_echo", 3], ["jr", 24.6], ["jn"], ["rt", 32.3]],
				],
			]
		5:
			return [
				[
					[["lt", 2.7], ["until", func() -> bool: return P(1).position.x < 3.9 and still(1)], ["q"]],
					[["until", func() -> bool: return P(0).position.x < 3.0], ["lt", 3.7], ["w", 10], ["q"]],
				],
				[
					[["jl", 5.2], ["wait_floor"], ["hold", 0.0], ["q"]],
					[["until", func() -> bool: return P(0).position.x < 2.0], ["lt", 4.6], ["w", 10], ["q"]],
				],
				[
					[["rt", 8.4], ["lift_down", 0], ["hop", 10.4], ["lift_up", 0], ["until", func() -> bool: return P(1).position.x > 18.4 and still(1)],
						["jr", 17.2], ["jn"], ["rt", 20.3]],
					[["rt", 9.4], ["lift_down", 0], ["hop", 11.5], ["lift_up", 0], ["rt", 18.3], ["until", func() -> bool: return P(0).position.y > 8.8],
						["lt", 16.7]],
				],
			]
	return []


func negatives(idx: int, coop: bool) -> Array:
	if coop:
		# Every co-op solution with one setup life removed must not reach the beacons.
		var sol := _coop_solutions(idx)
		if sol.size() < 2:
			return []
		var variants := []
		for skip in sol.size() - 1:
			var v := sol.duplicate()
			v.remove_at(skip)
			variants.append(v)
		return variants
	match idx:
		1:
			return [[[["jr", 11.0], ["jr", 19.0], ["win"]]]]
		2:
			return [[[["rt", 9.4], ["q"]]], [[["rt", 7.5], ["wait_echo", 0], ["jr", 8.0], ["jn"], ["jr", 11.8], ["win"]]]]
		3:
			return [[[["jr", 4.9], ["win"]]], [[["rt", 7.4], ["q"]]], [[["jr", 4.9], ["jr", 14.9], ["win"]]]]
		4:
			return [[[["lt", 2.6], ["q"]]], [[["jr", 7.6], ["die"]]], [[["jr", 7.6], ["jn"], ["win"]]]]
		5:
			return [[[["lt", 2.6], ["q"]]], [[["rt", 9.0], ["lift_down", 0], ["hop", 10.8], ["lift_up", 0], ["win"]]]]
		6:
			return [[[["rt", 9.4], ["q"]]], [[["rt", 7.5], ["wait_echo", 0], ["jr", 8.0], ["jn"], ["jn"], ["jn"], ["win"]]]]
		7:
			return [[[["jr", 12.6], ["win"]]]]
		8:
			return [[[["rt", 11.0], ["jn"], ["climb", 8.7, 1.0], ["win"]]]]
		9:
			return [[[["win"]]]]
		10:
			return [[[["die"]]], [[["rt", 13.6], ["jr", 13.6], ["win"]]]]
		11:
			return [[[["lt_y", 6.0], ["rt", 6.3], ["q"]]], [[["win"]]]]
		12:
			var ride := [["rt", 3.3], ["lift_down", 0], ["hop", 4.9], ["lift_up", 0]]
			return [[ride + [["rt", 20.4], ["q"]]], [ride + [["rt", 19.0], ["wait_echo", 0], ["jr", 19.2], ["jn"], ["rt", 25.2], ["jr", 25.6], ["win"]]]]
		13:
			return [[[["rt", 6.3], ["q"]]], [[["jr", 4.8], ["jr", 25.6], ["die"]]], [[["jr", 4.8], ["jr", 25.6], ["jn"], ["win"]]]]
		14:
			return [[[["die"]]], [[["cling_r"], ["climb", 9.6, 1.0], ["win"]]]]
		15:
			return [[[["rt", 8.4], ["wait_y", 9.0], ["lt", 4.7], ["q"]]], [[["die"]]], [[["win"]]]]
	return []


func _f(n := 1) -> void:
	for i in n:
		await get_tree().physics_frame


func _hold(i: int, d: float) -> void:
	st[i].axis = d


func _feed() -> void:
	for i in level.players.size():
		var s: Dictionary = st[i]
		P(i).feed(s.axis, s.jump, s.jn, s.en, 0)


func _wait_floor(i: int, tok: int) -> void:
	await _f(3)
	var n := 0
	while tok == _token and not P(i).is_on_floor() and n < 240 and not P(i).dead:
		await _f()
		n += 1


func _jump(i: int, tok: int) -> void:
	await _wait_floor(i, tok)
	st[i].jump = true
	st[i].jn += 1
	await _f(20)
	st[i].jump = false


func _do(i: int, cmd: Array, tok: int) -> void:
	var p := P(i)
	match cmd[0]:
		"rt", "lt":
			var d := 1.0 if cmd[0] == "rt" else -1.0
			_hold(i, d)
			var n := 0
			while tok == _token and (p.position.x - cmd[1]) * d < 0.0 and n < 1500:
				await _f()
				n += 1
			_hold(i, 0.0)
			await _f(25)
		"jr", "jl":
			var d := 1.0 if cmd[0] == "jr" else -1.0
			_hold(i, d)
			var n := 0
			while tok == _token and (p.position.x - cmd[1]) * d < 0.0 and n < 1200:
				await _f()
				n += 1
			await _jump(i, tok)
		"jn":
			_hold(i, 1.0)
			await _jump(i, tok)
		"hop":
			var tgt: float = absf(cmd[1])
			var d := 1.0 if cmd[1] > 0 else -1.0
			_hold(i, d)
			st[i].jump = true
			st[i].jn += 1
			var n := 0
			while tok == _token and (p.position.x - tgt) * d < 0.0 and n < 120:
				await _f()
				n += 1
			_hold(i, 0.0)
			await _f(10)
			st[i].jump = false
			await _wait_floor(i, tok)
		"q":
			await _wait_floor(i, tok)
			st[i].en += 1
			await _f(3)
		"until":
			var c: Callable = cmd[1]
			var n := 0
			while tok == _token and not c.call() and n < 2000:
				await _f()
				n += 1
		"w":
			await _f(cmd[1])
		"wait_floor":
			await _wait_floor(i, tok)
		"hold":
			_hold(i, cmd[1])
		"die", "win":
			_hold(i, 1.0)
		"wait_echo":
			var n := 0
			while tok == _token and (level.echoes.size() <= cmd[1] or not level.echoes[cmd[1]].solid) and n < 1500:
				await _f()
				n += 1
		"wait_y":
			var n := 0
			while tok == _token and p.position.y < cmd[1] and n < 1200:
				await _f()
				n += 1
		"lt_y":
			_hold(i, -1.0)
			var n := 0
			while tok == _token and p.position.y < cmd[1] and n < 1200:
				await _f()
				n += 1
			await _f(10)
			_hold(i, 0.0)
		"cling_r":
			_hold(i, 1.0)
			var n := 0
			while tok == _token and not p.clinging and n < 900 and not p.dead:
				await _f()
				n += 1
		"climb":
			var n := 0
			while tok == _token and p.position.y < cmd[1] and n < 1500 and not p.dead:
				if p.clinging:
					var wd := p.wall_dir
					st[i].jump = true
					st[i].jn += 1
					await _f(6)
					st[i].jump = false
					_hold(i, -wd)
				else:
					await _f()
				n += 1
			_hold(i, cmd[2])
			await _wait_floor(i, tok)
		"lift_down":
			var n := 0
			while tok == _token and level.lifts[cmd[1]].t > 0.02 and n < 900:
				await _f()
				n += 1
		"lift_up":
			var n := 0
			while tok == _token and level.lifts[cmd[1]].t < 0.98 and n < 900:
				await _f()
				n += 1


func _runner(i: int, cmds: Array, tok: int) -> void:
	for c in cmds:
		if tok != _token:
			return
		await _do(i, c, tok)


func _physics_process(_d: float) -> void:
	if level and is_instance_valid(level) and level.players.size() > 0 and st.size() == level.players.size():
		_feed()


func _run(idx: int, coop: bool, lives: Array) -> void:
	Game.coop = coop
	Game.current_level = idx
	level = load("res://scenes/level.tscn").instantiate()
	add_child(level)
	st = []
	for i in level.players.size():
		level.players[i].input_mode = "remote"
		st.append({"axis": 0.0, "jump": false, "jn": 0, "en": 0})
	await _f(10)
	var trace := []
	for life in lives:
		_token += 1
		var tok := _token
		var start: int = level.lives_used
		for i in life.size():
			_runner(i, life[i], tok)
		var n := 0
		while level.lives_used == start and not level.finished and n < 3000:
			await _f()
			n += 1
			if OS.get_environment("ECHO_TRACE") != "" and n % 30 == 0 and start == level.lives_used and lives.find(life) == lives.size() - 1:
				var info := []
				for p in level.players:
					info.append("(%.2f,%.2f%s)" % [p.position.x, p.position.y, " cl" if p.clinging else ""])
				var es := []
				for e in level.echoes:
					es.append("%.2f/%s" % [e.feet.x, "S" if e.solid else "-"])
				print("  t=%d %s echoes %s" % [n, " ".join(info), es])
		_token += 1
		for i in st.size():
			_hold(i, 0.0)
			st[i].jump = false
		var pos := []
		for p in level.players:
			pos.append("(%.1f,%.1f)" % [p.position.x, p.position.y])
		trace.append("life%d %s e=%d%s" % [start + 1, " ".join(pos), level.echoes.size(), " TIMEOUT" if n >= 3000 else ""])
		if level.finished:
			break
		await _f(5)
	var lv: Dictionary = Levels.get_coop(idx) if coop else Levels.get_level(idx)
	var tag := "%s%d %-16s" % ["C" if coop else "L", idx + 1, lv.name]
	var verdict := "PASS" if level.finished else "FAIL"
	var par_ok := "" if not level.finished else ("  par ok" if level.lives_used + 1 == int(lv.par) else "  PAR MISMATCH %d vs %d" % [level.lives_used + 1, lv.par])
	log_lines.append("%s %s lives=%d%s | %s" % [tag, verdict, level.lives_used + 1, par_ok, " | ".join(trace)])
	level.queue_free()
	await _f(3)
