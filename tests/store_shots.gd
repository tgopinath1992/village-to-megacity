extends Node
## Real gameplay pictures for the website and stores. Needs a window:
## BT_GALLERY=out_folder godot --path . res://tests/store_shots.tscn
const POPUPS := [4]
var main: BTShell

func _ready() -> void:
	var out := OS.get_environment("BT_GALLERY")
	seed(8)
	for s in [["desktop", Vector2i(1600, 1000)], ["phone", Vector2i(720, 1480)]]:
		DisplayServer.window_set_size(s[1])
		for i in 6:
			if main:
				main.queue_free()
				await get_tree().process_frame
			main = load("res://scenes/main.tscn").instantiate()
			add_child(main)
			await get_tree().process_frame
			await scene(i)
			if "achievements" in main.game:
				main._tick(0.001)
			if not (i in POPUPS):
				main._queue.clear()
				main.close_popup()
			for c in main.hud.get_children():
				if c.get_meta("toast", false):
					c.free()
			await get_tree().create_timer(0.5).timeout
			RenderingServer.force_draw(false)
			get_viewport().get_texture().get_image().save_png("%s/screen-%s%s.png" % [out, s[0], "" if i == 0 else "-%d" % (i + 1)])
	get_tree().quit()

func scene(i: int) -> void:
	var g: CityGame = main.game
	main.auto = false
	g.era = [0, 2, 4, 3, 1, 0][i]
	g.streets = ["", "green", "market", "craft", "green", "market"].slice(0, 2 + g.era)
	g.day = [0.35, 0.4, 0.3, 0.97, 0.45, 0.35][i]
	if i < 5:
		g.lots = []
		for n in g.streets.size() * 5:
			var l: int = clampi([1, 3, 5, 4, 3][i] + (n * 7 % 5) - 2 + (1 if n > 9 else 0), 1, 8)
			g.lots.append({"k": n * 2 % 3, "l": l} if (n * 5 + i) % 9 != 0 else {})
		for m in g.cfg.marks.slice(0, [0, 2, 5, 4, 1][i]):
			g.marks[m.id] = true
		g.plans.levels = {"yard": [0, 1, 3, 2, 1][i], "trade": i * 3, "crew": i, "lamps": i}
		g.stats.values.merge({"built": 60, "merges": 44, "stars": 9, "level": [3, 6, 9, 8, 5][i], "people": g.people(), "era": g.era, "marks": g.marks.size(), "rides": 4}, true)
		g.wallet.add("coins", [85.0, 14200.0, 5.1e7, 2.2e6, 800.0][i])
		g.star = 7 if i in [0, 1, 2] else -1
		g._star_left = 99.0
	if i == 2:
		g.fair = 12.0
	main.view._rows = float(g.rows())
	main.view._cars = []
	main.view._clock = 9.0
	main.view.has_turned = i != 5
	main.view.yaw = [0.45, 0.6, -0.5, 0.5, 0.3, 0.45][i]
	main._update()
	main.open_tab(["build", "build", "marks", "streets", "city", "build"][i])
	await get_tree().create_timer(2.2 if i == 2 else 0.6).timeout
	if i == 4:
		g.lots[3] = {"k": 0, "l": 9}
		main._ask_street()
