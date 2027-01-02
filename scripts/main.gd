extends BTShell
## Screen and controls of Village to Megacity.

const PLAN_ART := {"yard": "crane", "trade": "food5", "crew": "work2", "lamps": "clock"}
const STREET_ART := {"market": "food2", "green": "banyan", "craft": "work2", "": "home1"}
var game: CityGame
var view: CityStage
var _money: PanelContainer
var _coins: Label
var _rate: Label
var _where: PanelContainer
var _name: Label
var _next: Label
var _hint: Label
var _row: HBoxContainer
var _buy: Array = []
var _grow: Button
var _hand := 0.0

func _ready() -> void:
	tabs = ["build", "streets", "marks", "city", "more"]
	tab_icons = {"build": "buildings/crane.webp", "streets": "life/rickshaw.webp", "marks": "buildings/wheel.webp", "city": "buildings/home4.webp", "more": "buildings/banyan.webp"}
	save_name = "village_to_megacity"
	save_version = CityGame.SAVE_VERSION
	stage_share = 0.65
	lively = true
	gift_icon = "life/balloon.webp"
	goal_defs = [{"stat": "built", "step": 6, "growth": 1.3}, {"stat": "merges", "step": 5, "growth": 1.3}, {"stat": "stars", "step": 2, "growth": 1.15}, {"stat": "rides", "step": 3, "growth": 1.1}, {"stat": "marks", "step": 1}]
	colors.merge({"paper": Color("f2e6c6"), "card": Color("fffaf0"), "ink": Color("2c2a1c"), "soft": Color("6b6248"), "line": Color("d9c89a"), "accent": Color("b4641a"), "good": Color("2f7d3a"), "night": Color("1f2a1a")}, true)
	for s in ["place", "merge", "bell", "build", "buy", "good", "no"]:
		BT.audio.register(s, "res://audio/%s.wav" % s)
	BT.audio.register("air", "res://audio/air.wav")
	start()
	BT.audio.music("air")

func _new_game() -> void:
	game = CityGame.new()
	game.achievement.connect(func(id: String) -> void:
		BT.audio.play("good")
		toast(BT.t("ach." + id)))
	game.built.connect(func(i: int) -> void: view.on_built(i))
	game.raised.connect(func(i: int) -> void:
		view.pop(i)
		view.burst(view.lot_at(i) + Vector3(0, 0.8, 0), Color("fff0a0"), 8))
	game.joined.connect(func(i: int, l: int) -> void:
		view.on_joined(i, l)
		BT.audio.play("merge", 0.9 + 0.03 * mini(l, 12), 0.5)
		BT.haptics.pulse(15))
	game.star_taken.connect(func(i: int, v: float) -> void:
		var p := view.lot_at(i) + Vector3(0, view.tall_of(i) + 0.4, 0)
		view.say(p, "+" + BTNumber.short(v), Color("ffe27a"), 32)
		view.burst(p, Color("ffe27a"), 14)
		fly_coins(view.spot(p), 7)
		BT.audio.play("bell", 1.1, 0.6))
	game.fair_began.connect(func() -> void:
		toast(BT.t("hint.fair"))
		BT.audio.play("bell", 0.8, 0.7))
	game.grew.connect(_on_grew)
	game.founded.connect(func(_n: int) -> void:
		view.celebrate()
		BT.audio.play("good", 0.8)
		store()
		open_tab.call_deferred(tab))

func _on_grew(era: int) -> void:
	view.celebrate()
	BT.audio.play("good", 0.85)
	BT.audio.play("build")
	BT.haptics.pulse(60)
	store()
	var e: String = BT.t("era." + game.cfg.eras[era].id)
	view.say(Vector3(0, 2.5, 0), BT.t("up.title", {"e": e}), Color("fff0a0"), 40)
	if tab != "more":
		open_tab.call_deferred(tab)

func _load_game(d: Dictionary) -> void:
	game.from_dict(d)

func _save_game() -> Dictionary:
	return game.to_dict()

func _make_stage() -> Control:
	view = CityStage.new()
	view.game = game
	view.font = heading
	view.dropped.connect(func(a: int, b: int) -> void:
		_hand = 5.0
		if game.drop(a, b):
			view.pop(b)
			BT.audio.play("place"))
	view.star_pressed.connect(func(i: int) -> void: game.take_star(i))
	view.lot_pressed.connect(func(i: int) -> void: _build(game.need(), i))
	view.waved.connect(func(p: Vector3) -> void:
		var v := game.wave()
		view.say(p + Vector3(0, 0.9, 0), BT.t("say.ride") + " +" + BTNumber.short(v), Color.WHITE, 26)
		BT.audio.play("bell", randf_range(1.2, 1.5), 0.4))
	return view

func _build(k: int, at := -1) -> void:
	_hand = 3.0
	if game.buy(k, at) >= 0:
		BT.audio.play("build", randf_range(0.95, 1.1), 0.6)
		BT.haptics.pulse(12)
	else:
		BT.audio.play("no", 1.0, 0.4)

func _worth() -> float:
	return game.income()

func _auto() -> void:
	_hand -= 0.35
	if view._take >= 0 or _hand > 0.0:
		return
	match game.help():
		"build": BT.audio.play("place", randf_range(0.95, 1.1), 0.35)
		"mark":
			view.celebrate()
			BT.audio.play("good")

func _big() -> Callable:
	if game.can_found():
		return func() -> void: game.found()
	if game.can_grow():
		return func() -> void: game.grow(game.best_street())
	return Callable()

func _ask_street() -> void:
	if not game.can_grow() or _overlay:
		return
	var e: Dictionary = game.cfg.eras[game.era + 1]
	var b := []
	for s in game.cfg.streets:
		b.append([BT.t("street." + s), {"market": "accent", "green": "good", "craft": "soft"}[s], func() -> void: game.grow(s)])
	popup(load("res://assets/buildings/%s.webp" % e.mark), BT.t("up.title", {"e": BT.t("era." + e.id)}), BT.t("street.ask"), BT.t("street.ask.info", {"k": BT.t("kind.%d" % game.need())}), b, 190.0)

func _ask_city() -> void:
	if game.can_found() and _overlay == null:
		popup(load("res://assets/buildings/home1.webp"), "", BT.t("city.found"), BT.t("city.ask") + " " + BT.t("city.found.info", {"n": roundi(float(game.cfg.city_bonus) * 100)}), [[BT.t("city.found"), "good", func() -> void: game.found()], [BT.t("ui.cancel"), "line", null]])

func _make_hud() -> void:
	_money = dark_panel()
	hud.add_child(_money)
	var h := HBoxContainer.new()
	_money.add_child(h)
	h.add_child(BTUI.icon(load("res://addons/bt_engine/art/coin.webp"), 46))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -10)
	h.add_child(v)
	_coins = title("0", 36, Color("ffe08a"))
	v.add_child(_coins)
	_rate = BTUI.label("", 20, Color("e6e2c8"))
	v.add_child(_rate)
	_where = dark_panel()
	hud.add_child(_where)
	var w := VBoxContainer.new()
	w.add_theme_constant_override("separation", -6)
	_where.add_child(w)
	_name = title("", 27, Color.WHITE)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.add_child(_name)
	_next = BTUI.label("", 20, Color("e6e2c8"))
	_next.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.add_child(_next)
	_hint = title("", 25, Color("fff2b8"))
	_hint.add_theme_color_override("font_outline_color", col("night"))
	_hint.add_theme_constant_override("outline_size", 12)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(_hint)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 10)
	hud.add_child(_row)
	_buy = []
	for k in 3:
		var b := BTUI.button("", [Color("2f6fb4"), Color("37803a"), Color("a8591a")][k], Color.WHITE, 23)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 96)
		b.add_theme_constant_override("icon_max_width", 72)
		b.add_theme_constant_override("h_separation", 6)
		b.pressed.connect(func() -> void:
			_build(k)
			bounce(b))
		_row.add_child(b)
		_buy.append(b)
	_grow = BTUI.button("", Color("f2b134"), Color("2c2a1c"), 28)
	_grow.pressed.connect(func() -> void:
		if game.can_found():
			_ask_city()
		else:
			_ask_street())
	hud.add_child(_grow)

func _layout_hud(inset: float) -> void:
	_money.position = Vector2(14, 14 + inset)
	_where.position = Vector2(hud.size.x - _where.size.x - 14, 14 + inset)
	_hint.position = Vector2(20, 110 + inset)
	_hint.size = Vector2(hud.size.x - 40, 40)
	var wide := minf(hud.size.x - 24, 760)
	_row.size = Vector2(wide, 96)
	_row.position = Vector2((hud.size.x - wide) * 0.5, hud.size.y - 26 - 106)
	_grow.size = Vector2(330, 80)
	_grow.position = Vector2((hud.size.x - 330) * 0.5, hud.size.y * 0.5)
	air.purse = Vector2(46, 50 + inset)

func _tick(delta: float) -> void:
	game.tick(delta)

func _hint_now() -> String:
	if game.fair > 0.0:
		return BT.t("hint.fair")
	if game.can_grow():
		return BT.t("hint.street")
	if game.stats.value("built") < 3:
		return BT.t("hint.build")
	if game.stats.value("merges") < 3 and not game.find_pair().is_empty():
		return BT.t("hint.merge")
	if game.era < 2:
		return BT.t("hint.full") if game.free_lot() < 0 else BT.t("hint.need", {"k": BT.t("need.%d" % game.need())})
	return ""

func _update() -> void:
	_coins.text = BTNumber.short(floorf(game.wallet.get_amount("coins")))
	_rate.text = "+%s" % BTNumber.short(game.income())
	_money.reset_size()
	_name.text = BT.t("era." + game.cfg.eras[game.era].id) + (" %d" % (game.cities + 1) if game.cities else "")
	var last: bool = game.era == game.cfg.eras.size() - 1
	_next.text = BT.t("hud.people", {"n": BTNumber.short(game.people())}) + " / " + BTNumber.short(game.city_goal() if last else float(game.cfg.eras[game.era + 1].people))
	_where.reset_size()
	_where.position.x = hud.size.x - _where.size.x - 14
	_hint.text = _hint_now()
	var full := game.free_lot() < 0
	for k in 3:
		var b: Button = _buy[k]
		b.icon = _pic(view.art_of(k, game.start_level()))
		b.text = "%s\n%s" % [BT.t("btn.better") if full else BT.t("kind.%d" % k), BTNumber.short(game.price(k))]
		b.accessibility_name = BT.t("kind.%d" % k) + " " + BTNumber.short(game.price(k))
		b.disabled = not game.can_buy(k)
		b.modulate = Color(1, 1, 1, 0.85) if b.disabled else Color.WHITE
		var d := StyleBoxFlat.new()
		d = BTUI.box([Color("3d5670"), Color("445c40"), Color("70543c")][k], 16, 12)
		b.add_theme_stylebox_override("disabled", d)
		b.add_theme_color_override("font_disabled_color", Color("f0ead8"))
	_grow.visible = game.can_grow() or game.can_found()
	_grow.text = BT.t("btn.city") if game.can_found() else BT.t("btn.street")
	if _grow.visible and BT.motion():
		_grow.pivot_offset = _grow.size * 0.5
		_grow.scale = Vector2.ONE * (1.0 + 0.05 * sin(Time.get_ticks_msec() * 0.006))
	air.kind = "petals" if game.fair > 0.0 else ("leaves" if game.night() < 0.3 else "motes")
	air.color = Color("ff9ab8") if game.fair > 0.0 else (Color("9ccf5a") if game.night() < 0.3 else Color("fff0a0"))
	air.rays = 0.04 * (1.0 - game.night())
	badge("build", game.plans.defs.keys().any(func(id: String) -> bool: return not game.plans.is_maxed(id) and game.wallet.get_amount("coins") >= game.plans.next_cost(id)))
	badge("streets", game.can_grow())
	badge("marks", range(game.cfg.marks.size()).any(func(i: int) -> bool: return game.mark_open(i) and not game.marks.has(game.cfg.marks[i].id) and game.wallet.get_amount("coins") >= float(game.cfg.marks[i].cost)))
	badge("city", game.can_found())

func _fill_tab(id: String) -> void:
	match id:
		"build": _tab_build()
		"streets": _tab_streets()
		"marks": _tab_marks()
		"city": _tab_city()
		"more": _tab_more()

func _pic(name_: String) -> Texture2D:
	return load("res://assets/buildings/%s.webp" % name_)

func _tab_build() -> void:
	for id: String in game.plans.defs:
		var h := card()
		h.add_child(BTUI.icon(_pic(PLAN_ART[id]), 88))
		var w := words(h, "")
		var b := side_button(h, "", col("accent"), func() -> void: pass, load("res://addons/bt_engine/art/coin.webp"))
		b.pressed.connect(func() -> void:
			if game.plan(id):
				BT.audio.play("buy")
				bounce(b))
		live.append(func() -> void:
			var n := game.plans.level(id)
			var full := game.plans.is_maxed(id)
			w[0].text = "%s · %s" % [BT.t("plan." + id), BT.t("ui.level", {"n": n})]
			w[1].text = BT.t("plan.%s.info" % id, {"n": {"yard": n + 2, "trade": n * 20, "crew": n * 4, "lamps": n * 10}[id]})
			b.text = BT.t("ui.max") if full else BTNumber.short(game.plans.next_cost(id))
			b.disabled = full or game.wallet.get_amount("coins") < game.plans.next_cost(id))

func _tab_streets() -> void:
	list.add_child(BTUI.label(BT.t("street.help"), 22, col("soft"), true))
	for r in int(game.cfg.rows) + game.cfg.eras.size() - 1:
		var h := card()
		if r < game.rows():
			var s: String = game.streets[r]
			h.add_child(BTUI.icon(_pic(STREET_ART[s]), 84))
			words(h, BT.t("street.row", {"n": r + 1}) + (": " + BT.t("street." + s) if s != "" else ""), BT.t("street.%s.info" % s, {"n": roundi(float(game.cfg.streets[s].add) * 100)}) if s != "" else BT.t("street.none"))
		else:
			var e: Dictionary = game.cfg.eras[r - int(game.cfg.rows) + 1]
			var i := BTUI.icon(_pic("crane"), 84)
			i.modulate = Color(1, 1, 1, 0.5)
			h.add_child(i)
			words(h, BT.t("street.wait", {"e": BT.t("era." + e.id)}), BT.t("street.wait.info", {"n": BTNumber.short(float(e.people))}))
			if r == game.rows():
				var b := side_button(h, BT.t("street.build"), col("good"), _ask_street)
				live.append(func() -> void: b.visible = game.can_grow())

func _tab_marks() -> void:
	for i in game.cfg.marks.size():
		var m: Dictionary = game.cfg.marks[i]
		var h := card()
		var pic := BTUI.icon(_pic(m.id), 104)
		h.add_child(pic)
		var n := roundi(float(game.cfg.mark_bonus) * 100)
		var w := words(h, BT.t("mark." + m.id), "")
		var b := side_button(h, BTNumber.short(float(m.cost)), col("accent"), func() -> void:
			if game.build_mark(i):
				view.celebrate()
				BT.audio.play("good")
				open_tab.call_deferred(tab), load("res://addons/bt_engine/art/coin.webp"))
		live.append(func() -> void:
			var got := game.marks.has(m.id)
			w[1].text = BT.t("mark.done" if got else ("mark.info" if game.mark_open(i) else "mark.wait"), {"n": n})
			pic.modulate = Color.WHITE if got or game.mark_open(i) else Color(0, 0, 0, 0.5)
			b.visible = game.mark_open(i) and not got
			b.disabled = game.wallet.get_amount("coins") < float(m.cost))

func _tab_city() -> void:
	var h := card()
	var v := VBoxContainer.new()
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(v)
	var t := title("", 26, col("ink"), true)
	v.add_child(t)
	v.add_child(BTUI.label(BT.t("city.why"), 22, col("soft"), true))
	for k in 3:
		var l := BTUI.label("", 22, col("ink"))
		v.add_child(l)
		var p := ProgressBar.new()
		p.show_percentage = false
		p.max_value = 1.0
		p.step = 0.0
		p.custom_minimum_size.y = 16
		p.add_theme_stylebox_override("background", BTUI.box(col("line"), 8, 0))
		p.add_theme_stylebox_override("fill", BTUI.box([Color("2f78c4"), Color("3d9140"), Color("b8641c")][k], 8, 0))
		v.add_child(p)
		live.append(func() -> void:
			l.text = BT.t("kind.%d" % k) + "  " + BTNumber.short(game.total(k))
			p.value = game.total(k) / maxf(maxf(game.total(0), maxf(game.total(1), game.total(2))), 0.01))
	live.append(func() -> void: t.text = BT.t("city.now", {"n": BTNumber.short(game.income())}))
	var c := card()
	c.add_child(BTUI.icon(_pic("home1"), 92))
	var w := words(c, BT.t("city.found"), BT.t("city.found.info", {"n": roundi(float(game.cfg.city_bonus) * 100)}) + "\n" + BT.t("city.found.need", {"n": BTNumber.short(game.city_goal())}))
	var b := side_button(c, BT.t("btn.city"), col("good"), _ask_city)
	live.append(func() -> void:
		b.visible = game.can_found()
		w[0].text = BT.t("city.found"))
	list.add_child(BTUI.label(BT.t("city.count", {"n": game.cities}) + "   ·   " + BT.t("city.best", {"n": maxi(int(game.stats.value("level")), 1)}), 22, col("soft"), true))

func _tab_more() -> void:
	list.add_child(title("%s  %d/%d" % [BT.t("more.achievements"), game.achievements.count(), game.cfg.achievements.size()], 26, col("ink")))
	var flow := HFlowContainer.new()
	flow.mouse_filter = MOUSE_FILTER_PASS
	list.add_child(flow)
	for a in game.cfg.achievements:
		var got := game.achievements.done.has(a.id)
		var p := PanelContainer.new()
		p.mouse_filter = MOUSE_FILTER_PASS
		p.add_theme_stylebox_override("panel", BTUI.box(col("good") if got else Color(col("line"), 0.6), 22, 12))
		p.add_child(BTUI.label(BT.t("ach." + a.id), 20, Color.WHITE if got else col("soft")))
		flow.add_child(p)
	fill_settings()

func _came_back(seconds: float) -> void:
	var v := game.apply_offline(seconds)
	if v > 0.0:
		later(popup.bind(_pic("home3"), "", BT.t("offline.title"), BT.t("offline.info", {"t": BTNumber.duration(seconds), "n": BTNumber.short(v)})))

func _key(code: Key) -> void:
	match code:
		KEY_Q: _build(0)
		KEY_W: _build(1)
		KEY_E: _build(2)
		KEY_SPACE:
			var p := game.find_pair()
			if not p.is_empty():
				game.drop(p[0], p[1])
