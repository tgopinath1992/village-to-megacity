extends BTTest

func _lot(k: int, l: int) -> Dictionary:
	return {"k": k, "l": l}

func test_join_and_move() -> void:
	var g := CityGame.new()
	g.lots.fill({})
	g.lots[0] = _lot(0, 1)
	g.lots[1] = _lot(0, 1)
	g.lots[2] = _lot(1, 1)
	ok(not g.can_join(0, 2), "a home and a field stay apart")
	ok(g.drop(0, 1), "joins")
	eq(g.lots[1], _lot(0, 2))
	ok(g.lots[0].is_empty(), "one lot is free again")
	ok(g.drop(1, 2), "changes places")
	eq(g.lots[2], _lot(0, 2))
	eq(g.lots[1], _lot(1, 1))
	ok(g.drop(2, 9) and g.lots[2].is_empty(), "moves to a free lot")
	ok(not g.drop(0, 1), "nothing to move")

func test_balance() -> void:
	var g := CityGame.new()
	g.lots.fill({})
	g.lots[0] = _lot(0, 4)
	eq(g.need(), 1)
	var a := g.base_income()
	g.lots[1] = _lot(1, 3)
	g.lots[2] = _lot(2, 3)
	ok(g.base_income() > a * 2.5, "three in step earn much more")

func test_streets() -> void:
	var g := CityGame.new()
	near(g.value(0, 1, 1), 1.6, 0.001, "a home in the garden street")
	near(g.value(1, 1, 1), 1.0, 0.001, "food there is as usual")
	ok(not g.grow("market"), "too few people")
	g.lots[5] = _lot(0, 8)
	ok(not g.grow("none"), "only real streets")
	ok(g.can_grow() and g.grow("market"), "a town")
	eq(g.rows(), 3)
	near(g.value(1, 1, 2), 1.6, 0.001, "food in the market street")
	eq(g.lots.size(), 15)

func test_buy_when_full() -> void:
	var g := CityGame.new()
	g.wallet.add("coins", 1e6)
	for i in g.lots.size():
		g.lots[i] = _lot(i % 3, i + 1)
	var i := g.buy(1)
	eq(i, 1, "the lowest food place")
	eq(g.lots[1].l, 3)

func test_plans_raise_old_buildings() -> void:
	var g := CityGame.new()
	g.wallet.add("coins", 1e6)
	ok(g.plan("yard"), "bought")
	for l in g.lots:
		ok(l.is_empty() or l.l >= 2, "raised")
	g.buy(2)
	ok(g.lots.any(func(l: Dictionary) -> bool: return not l.is_empty() and l.k == 2 and l.l == 2), "starts higher")

func test_next_city() -> void:
	var g := CityGame.new()
	ok(not g.found(), "not yet")
	g.era = 4
	for i in 5:
		if g.streets.size() < 6:
			g.streets.append("green")
	g.lots[0] = _lot(0, 20)
	ok(g.found(), "a new city")
	eq(g.cities, 1)
	eq(g.rows(), 2)
	near(g.bonus(), 2.0, 0.001)

func test_save() -> void:
	var g := CityGame.new()
	g.wallet.add("coins", 1e4)
	for i in 6:
		g.buy(i % 3)
	g.lots[5] = _lot(0, 8)
	g.grow("craft")
	g.build_mark(0)
	var h := CityGame.new()
	h.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	eq(h.to_dict(), g.to_dict())
	h.from_dict({"era": 99, "lots": ["x", {"k": 9, "l": -2}], "streets": ["", "bad"], "bought": [-4], "plans": {"no": 2}})
	ok(h.era == 4 and h.lots.size() == h.streets.size() * 5 and h.streets[1] == "market" and h.lots[1].l == 1 and h.bought[0] == 0, "broken save is cleaned")

func test_texts() -> void:
	var t: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://localization/en.json"))
	var g := CityGame.new()
	for e in g.cfg.eras:
		ok(t.has("era." + e.id) and t.has("mark." + e.mark), e.id)
	for p in g.cfg.plans:
		ok(t.has("plan." + p.id) and t.has("plan.%s.info" % p.id), p.id)
	for a in g.cfg.achievements:
		ok(t.has("ach." + a.id), a.id)

func test_neighbour_and_offline() -> void:
	var g := CityGame.new()
	g.star = 1
	ok(g.take_star(1) > 0.0 and g.star == -1, "thanks")
	near(g.take_star(1), 0.0, 0.001)
	ok(g.apply_offline(3600) > 0.0, "worked")
