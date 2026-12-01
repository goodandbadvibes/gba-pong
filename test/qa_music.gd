extends SceneTree
## QA: renders every music loop and jingle and prints a hash of each, plus build timings.
## Identical hashes before and after an optimization prove the audio is bit-identical.
##   godot --headless --path . -s res://test/qa_music.gd

const Music := preload("res://scripts/music.gd")
const Tuning := preload("res://scripts/tuning.gd")


func _initialize() -> void:
	var music: Node = Music.new()
	music.tuning = Tuning.new()
	root.add_child(music)
	var total_us: int = 0
	var cases: Array = []
	for level in range(0, 9):
		for games in [0, 2]:
			cases.append([level, "game", games])
	cases.append([0, "map", 0])
	cases.append([0, "shop", 0])
	for c in cases:
		music.current_key = ""
		music.wanted_key = ""
		music._job = {}
		var t: int = Time.get_ticks_usec()
		var wav: AudioStreamWAV = music.render_now(c[0], c[1], c[2])
		total_us += Time.get_ticks_usec() - t
		print("%s|%d|%d %s %d" % [c[1], c[0], c[2], wav.data.hex_encode().sha256_text().left(16), wav.data.size()])
	for win in [true, false]:
		print("jingle %s %s" % [win, music.jingle(win).data.hex_encode().sha256_text().left(16)])
	print("render time total %d ms" % (total_us / 1000))
	music.free()
	quit()
