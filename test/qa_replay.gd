extends SceneTree
## QA: plays seeded, scripted runs through the real game logic and prints a state trace.
## Two builds that behave identically print identical traces, so comparing the trace before and
## after an optimization proves gameplay did not change.
##   godot --headless --path . -s res://test/qa_replay.gd > trace.txt

const Ball := preload("res://scripts/ball.gd")
const DT := 1.0 / 60.0
const SEEDS := [1, 2, 3]
const FRAMES := 60 * 120


func _initialize() -> void:
	for s in SEEDS:
		_play(s)
	quit()


func _play(seed: int) -> void:
	var game: Node2D = load("res://scenes/main.gd").new()
	game.persist_tuning = false
	root.add_child(game)
	game.tuning.reset()
	game.rng.seed = seed
	# Exercise as much as possible: everything spawns often and the CPU has upgrades too.
	game.tuning.set_value("pu_interval", 2.0)
	game.tuning.set_value("gem_interval", 4.0)
	game.tuning.set_value("pu_ramp_after", 20.0)
	game.start_run()
	for id in ["flame", "slime", "venom", "magnet", "turret", "wingman", "factory", "overcharge", "power", "long"]:
		game.run.add(id)
	for id in ["slime", "turret", "wingman", "flame"]:
		game.run.cpu_add(id)
	game.run.relics.assign(["hive", "sync", "virulent", "splitter", "momentum", "mill"])
	game.start_round()
	var input_rng := RandomNumberGenerator.new()
	input_rng.seed = seed * 7919
	var dir: float = 0.0
	for frame in FRAMES:
		if frame % 20 == 0:
			dir = float(input_rng.randi_range(-1, 1))
		game.simulate(DT, dir)
		match game.state:
			game.State.UPGRADE:
				game.pick_upgrade(0)
			game.State.MAP:
				game.map_anim = 0.0
				game._screen_confirm()
			game.State.SHOP:
				game.shop_choose(game.shop_offers.size())
			game.State.RUN_OVER, game.State.TITLE:
				game.start_run()
		if frame % 60 == 0:
			print(_snapshot(seed, frame, game))
	print(_snapshot(seed, FRAMES, game))
	game.free()


func _snapshot(seed: int, frame: int, g: Node2D) -> String:
	var balls: Array = []
	for b in g.balls:
		balls.append("%.3f,%.3f,%.3f,%.3f,%d%d%d%d" % [b.pos.x, b.pos.y, b.vel.x, b.vel.y, b.last_touch, int(b.flame), int(b.slime), int(b.venom)])
	return "s%d f%d st%d lv%d sc%s g%s pad%.3f,%.3f p%.2f,%.2f pu%d gem%d dr%d un%d gen%d pa%d eff%s|%s rt%.2f gems%d shards%d best%d | %s" % [
		seed, frame, g.state, g.run.level, g.scores, g.run.games, g.paddle_cy[0], g.paddle_cy[1],
		g.poison[0], g.poison[1], g.powerups.size(), g.gems.size(), g.drones.size(), g.units.size(),
		g.generators.size(), g.poison_areas.size(), g.effects[0].keys(), g.effects[1].keys(),
		g.round_time, g.run.gems, g.run.shards, g.run.best_cleared, ";".join(balls)]
