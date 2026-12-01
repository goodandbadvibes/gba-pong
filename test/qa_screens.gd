extends SceneTree
## QA: renders every screen from a fixed seed and saves PNGs, so two builds can be compared pixel
## for pixel. Needs a real window (no --headless):
##   SHOT_DIR=<folder> godot --path . -s res://test/qa_screens.gd --resolution 240x160

const Ball := preload("res://scripts/ball.gd")

var game: Node2D
var frame: int = 0
var step: int = -1
var out: String
var shots: Array = ["title", "map", "upgrade", "revive", "shop", "serve", "round_busy", "round_end", "pause", "relics", "debug_menu", "debug_menu_touch", "run_over"]


func _initialize() -> void:
	out = OS.get_environment("SHOT_DIR")
	game = load("res://scenes/main.tscn").instantiate()
	game.persist_tuning = false
	root.add_child(game)


func _process(_d: float) -> bool:
	frame += 1
	# Each shot: set up, let 3 frames draw, capture.
	if frame % 4 == 1:
		step += 1
		if step >= shots.size():
			return true
		_setup(shots[step])
	elif frame % 4 == 0:
		root.get_texture().get_image().save_png(out.path_join("%02d_%s.png" % [step, shots[step]]))
	return false


func _setup(name: String) -> void:
	game.tuning.reset()
	game.tuning.set_value("powerups", 0.0)
	game.tuning.set_value("gem_interval", 999.0)
	game.tuning.set_value("shake", 0.0)
	game.rng.seed = 42
	game.blink = 0.0
	game.particles.clear()
	game.popups.clear()
	game.menu_open = false
	game.paused = false
	game.pause_view = "main"
	game.touch_seen = false
	game.run.best_cleared = 6
	game.run.gems = 37
	match name:
		"title":
			game.state = game.State.TITLE
		"map":
			game.start_run()
			game.run.level = 4
			game.run.foe = {"name": "VOLT VIPER", "color": Color(120 / 255.0, 200 / 255.0, 248 / 255.0)}
			game.run.stacks = {"flame": 2, "magnet": 1, "turret": 1, "venom": 1}
			game.run.cpu_stacks = {"slime": 1, "wingman": 1}
			game.run.relics.assign(["hive", "splitter", "momentum"])
			game.run.shop_pending = true
			game._enter_map(false)
		"upgrade":
			game.revive_pick = false
			game.offers.assign(["flame", "venom", "factory"])
			game.offer_index = 1
			game.state = game.State.UPGRADE
		"revive":
			game.revive_pick = true
			game.state = game.State.UPGRADE
		"shop":
			game.open_shop()
			game.shop_offers.assign(["splitter", "momentum", "plating"])
			game.shop_index = 1
		"serve":
			game.start_round()
			game.serve_dir = 1
			game.serve_timer = 0.55
		"round_busy":
			game.start_round()
			game.spawn_drone(0, false)
			game.spawn_drone(1, false)
			game.spawn_unit(0, false)
			game.spawn_unit(1, false)
			game.spawn_generator(0, false, 3)
			game.add_poison(1, 99.0)
			game.poison[0] = 5.0
			game._add_effect(0, "boost", 4.0, 0)
			game._add_effect(1, "slime", 4.0, 0)
			game.spawn_powerup(2, Vector2(110, 60))
			game.spawn_gem(Vector2(130, 100))
			game.particles.clear()
			game.popups.clear()
			var a := Ball.new()
			a.pos = Vector2(80, 70); a.vel = Vector2(100, 20); a.last_touch = 0; a.flame = true
			a.trail.assign([Vector2(76, 69), Vector2(72, 68), Vector2(68, 67)])
			var b := Ball.new()
			b.pos = Vector2(150, 110); b.vel = Vector2(-90, 10); b.last_touch = 1; b.venom = true
			game.balls.assign([a, b])
			game.scores.assign([2, 1])
			game.run.games.assign([1, 0])
			game.state = game.State.PLAY
			game.round_time = 12.0
		"round_end":
			game.state = game.State.ROUND_END
			game.round_won = true
			game.transition = 1.0
		"pause":
			game.state = game.State.PLAY
			game.set_paused(true)
			game.pause_index = 2
		"relics":
			game.state = game.State.PLAY
			game.paused = true
			game.pause_view = "relics"
		"debug_menu":
			game.state = game.State.PLAY
			game.menu_open = true
			game.menu_index = 30
		"debug_menu_touch":
			game.menu_open = true
			game.touch_seen = true
			game.menu_index = 3
		"run_over":
			game.state = game.State.RUN_OVER
			game.run_result = {"rounds": 6, "bosses": 5, "shards": 3, "tithe": 2, "total": 16, "new_best": true}
	# Nothing moves between setup and capture, so the shot is exactly this state.
	game.set_process(false)
	game.queue_redraw()
