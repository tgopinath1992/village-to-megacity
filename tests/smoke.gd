extends Node
## Opens the real game without a screen and uses every tab and pop-up.
func _ready() -> void:
	var main: BTShell = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	main.game.wallet.add("coins", 4e5)
	for i in 4000:
		if i % 4 == 0:
			play(main)
		main._process(0.1)
		if i % 5 == 0:
			main.view._process(0.1)
			main.air._process(0.1)
		if i % 7 == 0:
			main.close_popup()
	main._queue.clear()
	main.close_popup()
	print("     ", main.game.stats.values, " goals ", main.goals.number)
	var ok: bool = main.game.stats.value("era") > 1 and main.game.stats.value("merges") > 20 and main.goals.number > 1
	main.air._gift = {}
	main.air.bring_gift()
	ok = ok and main.air.touch(main.air.gift_place())
	main.set_speed(4)
	main.set_speed(1)
	# By hand: build, drag two equal buildings together, help a neighbour, wave, open a street.
	var g: CityGame = main.game
	g._empty()
	g.era = 0
	g.star = -1
	g.lots.fill({})
	g.lots[0] = {"k": 0, "l": 2}
	g.lots[6] = {"k": 0, "l": 2}
	main.view._rows = 2.0
	main.view._cars = []
	main.view._process(0.01)
	main.view._cars = []
	main.view.press(main.view.spot(main.view.lot_at(0) + Vector3(0, 0.3, 0)))
	main.view.move(main.view.spot(main.view.lot_at(6) + Vector3(0, 0.3, 0)))
	main.view._process(0.01)
	main.view.release(main.view.spot(main.view.lot_at(6) + Vector3(0, 0.3, 0)))
	ok = ok and g.lots[6].l == 3 and g.lots[0].is_empty()
	g.wallet.add("coins", 1e30)
	main.view._cars = []
	tap(main, main.view.spot(main.view.lot_at(3)))
	ok = ok and not g.lots[3].is_empty()
	g.star = 6
	tap(main, main.view.star_place())
	ok = ok and g.star == -1
	main.view._process(0.1)
	var rides: float = g.stats.value("rides")
	main.view._cars = [main.view._cars[0]]
	main.view._cars[0].x = 1.0
	main.view._cars[0].row = 1
	tap(main, main.view.spot(main.view.car_place(main.view._cars[0]) + Vector3(0, 0.25, 0)))
	ok = ok and g.stats.value("rides") == rides + 1
	# Dragging the ground turns the city and moves nothing.
	var yaw: float = main.view.yaw
	var was := str(g.lots)
	main.view.press(Vector2(8, main.view.size.y * 0.5))
	main.view.move(Vector2(60, main.view.size.y * 0.5))
	main.view.move(Vector2(160, main.view.size.y * 0.5))
	main.view.release(Vector2(160, main.view.size.y * 0.5))
	ok = ok and absf(main.view.yaw - yaw) > 0.1 and str(g.lots) == was
	for k in 3:
		main._buy[k].pressed.emit()
	main._key(KEY_Q)
	main._key(KEY_SPACE)
	g.lots[6].l = 9
	main._update()
	ok = ok and main._grow.visible
	main._grow.pressed.emit()
	ok = ok and main._overlay != null
	main.close_popup()
	ok = ok and g.grow("market")
	g.fair = 5.0
	g.day = 0.75
	for i in 10:
		main.view._process(0.1)
		await get_tree().process_frame
	g.era = 4
	while g.streets.size() < 6:
		g.streets.append("craft")
		for i in 5:
			g.lots.append({"k": i % 3, "l": i + 3})
	g.lots[6].l = 40
	main._update()
	main._ask_city()
	ok = ok and main._overlay != null
	main.close_popup()
	for t in main.tabs:
		main.open_tab(t)
		main._update()
		main.view._process(0.1)
		await get_tree().process_frame
		ok = ok and main.list.get_child_count() > 0
	ok = ok and g.found()
	main._came_back(4000.0)
	main.ask_reset()
	await get_tree().process_frame
	main.close_popup()
	BT.settings.set_value("high_contrast", true)
	BT.settings.set_value("large_text", true)
	BT.settings.set_value("reduced_motion", true)
	await get_tree().process_frame
	await get_tree().process_frame
	main.view._process(0.1)
	main.open_tab("more")
	ok = ok and main.list.get_child_count() > 4
	print("SMOKE ", "ok" if ok else "FAILED")
	get_tree().quit(0 if ok else 1)

func tap(main: BTShell, at: Vector2) -> void:
	main.view.press(at)
	main.view.release(at)

## A steady player: one small step at a time, only things a player can do.
func play(main: BTShell) -> void:
	main.game.help()
	if main.game.can_found():
		main.game.found()
	elif main.game.can_grow():
		main.game.grow(main.game.best_street())
	if main.goals.is_done():
		main.take_goal()
