class_name CityGame
## All rules of Village to Megacity. No drawing and no input here, so tests can play it.
## Homes, food and work must keep in step, equal buildings join, and every street has a character.

signal achievement(id: String)
signal built(at: int)
signal joined(at: int, level: int)
signal raised(at: int)
signal star_taken(at: int, coins: float)
signal fair_began
signal grew(era: int)
signal founded(n: int)

const SAVE_VERSION := 1
const HOME := 0
const FOOD := 1
const WORK := 2
var cfg: Dictionary
var wallet := BTWallet.new()
var plans: BTLevels
var stats := BTStats.new()
var achievements: BTAchievements
## One entry for each lot: empty, or {k: kind, l: level}.
var lots: Array = []
## The character of each row's street. "" is the old path, and "?" waits for a choice.
var streets: Array = [""]
var era := 0
var marks := {}
var cities := 0
var bought: Array = [0, 0, 0]
## The building where a neighbour asks for something, or -1.
var star := -1
var fair := 0.0
## 0 to 1, a day and a night.
var day := 0.3
var _star_wait := 12.0
var _star_left := 0.0
var _fair_wait := 60.0

func _init() -> void:
	cfg = JSON.parse_string(FileAccess.get_file_as_string("res://configurations/game.json"))
	plans = BTLevels.new(cfg.plans)
	achievements = BTAchievements.new(cfg.achievements)
	achievements.unlocked.connect(func(id: String) -> void: achievement.emit(id))
	_empty()
	wallet.add("coins", 40)

func _empty() -> void:
	lots = []
	lots.resize(int(cfg.cols) * int(cfg.rows))
	lots.fill({})
	streets = ["", "green"]
	lots[1] = {"k": HOME, "l": 1}
	lots[2] = {"k": FOOD, "l": 1}
	star = -1

func rows() -> int:
	@warning_ignore("integer_division")
	return lots.size() / int(cfg.cols)

func row_of(i: int) -> int:
	@warning_ignore("integer_division")
	return i / int(cfg.cols)

func start_level() -> int:
	return 1 + plans.level("yard")

func value(k: int, l: int, row := -1) -> float:
	var v := pow(float(cfg.value), l - 1)
	if row >= 0 and row < streets.size() and cfg.streets.has(streets[row]):
		var s: Dictionary = cfg.streets[streets[row]]
		if int(s.kind) == k:
			v *= 1.0 + float(s.add)
	return v

func total(k: int) -> float:
	var s := 0.0
	for i in lots.size():
		if not lots[i].is_empty() and lots[i].k == k:
			s += value(k, lots[i].l, row_of(i))
	return s

func people() -> float:
	return floorf(total(HOME) * 4.0)

## The part of the city that holds the others back.
func need() -> int:
	var n := 0
	for k in 3:
		if total(k) < total(n):
			n = k
	return n

func night() -> float:
	return clampf(sin((day - 0.25) * TAU) * -1.6 + 0.1, 0.0, 1.0)

func bonus() -> float:
	return (1.0 + 0.2 * plans.level("trade")) * (1.0 + float(cfg.mark_bonus) * marks.size()) * (1.0 + float(cfg.city_bonus) * cities)

func base_income() -> float:
	var a := total(0)
	var b := total(1)
	var c := total(2)
	var least := minf(a, minf(b, c))
	return (least * float(cfg.pace) + (a + b + c) * float(cfg.rest)) * bonus()

func income() -> float:
	return base_income() * (2.0 if fair > 0.0 else 1.0) * (1.0 + 0.1 * plans.level("lamps") * night())

func price(k: int) -> float:
	var p: Dictionary = cfg.price
	return float(p.base) * pow(float(p.step), start_level() - 1) * pow(float(p.growth), bought[k]) * (1.0 - 0.04 * plans.level("crew"))

func free_lot(k := -1) -> int:
	var any := -1
	for i in lots.size():
		if lots[i].is_empty():
			if k >= 0 and cfg.streets.has(streets[row_of(i)]) and int(cfg.streets[streets[row_of(i)]].kind) == k:
				return i
			if any < 0:
				any = i
	return any

func _lowest(k: int) -> int:
	var b := -1
	for i in lots.size():
		if not lots[i].is_empty() and lots[i].k == k and (b < 0 or lots[i].l < lots[b].l):
			b = i
	return b

func can_buy(k: int) -> bool:
	return wallet.get_amount("coins") >= price(k) and (free_lot() >= 0 or _lowest(k) >= 0)

## Builds on a free lot. In a full city the lowest building of this kind gets one level better.
func buy(k: int, at := -1) -> int:
	if not can_buy(k):
		return -1
	var i := at if at >= 0 and lots[at].is_empty() else free_lot(k)
	wallet.spend({"coins": price(k)})
	bought[k] += 1
	stats.add("built")
	if i >= 0:
		lots[i] = {"k": k, "l": start_level()}
		built.emit(i)
	else:
		i = _lowest(k)
		lots[i].l += 1
		raised.emit(i)
	_look()
	return i

func can_join(a: int, b: int) -> bool:
	return a != b and a >= 0 and b >= 0 and not lots[a].is_empty() and not lots[b].is_empty() and lots[a].k == lots[b].k and lots[a].l == lots[b].l

## Drops the building of one lot on another: joins equal ones, or changes places.
func drop(a: int, b: int) -> bool:
	if a == b or a < 0 or b < 0 or a >= lots.size() or b >= lots.size() or lots[a].is_empty():
		return false
	if can_join(a, b):
		lots[b] = {"k": lots[b].k, "l": lots[b].l + 1}
		lots[a] = {}
		if star == a:
			star = b
		stats.add("merges")
		stats.raise_to("level", lots[b].l)
		wallet.add("coins", income())
		joined.emit(b, lots[b].l)
		_look()
		return true
	var x: Dictionary = lots[b]
	lots[b] = lots[a]
	lots[a] = x
	star = -1
	return true

func find_pair() -> Array:
	var best := []
	for a in lots.size():
		for b in range(a + 1, lots.size()):
			if can_join(a, b) and (best.is_empty() or lots[a].l < lots[best[0]].l):
				# The new one should stand in the street that suits it.
				best = [a, b] if value(lots[b].k, 1, row_of(b)) >= value(lots[a].k, 1, row_of(a)) else [b, a]
	return best

func plan(id: String) -> bool:
	if not plans.buy(id, wallet):
		return false
	stats.add("plans")
	if id == "yard":
		for i in lots.size():
			if not lots[i].is_empty() and lots[i].l < start_level():
				lots[i].l = start_level()
				raised.emit(i)
		for k in 3:
			bought[k] = int(bought[k] * 0.55)
	_look()
	return true

func mark_open(i: int) -> bool:
	return i <= era

func build_mark(i: int) -> bool:
	var m: Dictionary = cfg.marks[i]
	if marks.has(m.id) or not mark_open(i) or not wallet.spend({"coins": float(m.cost)}):
		return false
	marks[m.id] = true
	stats.add("marks")
	achievements.check(stats)
	return true

func can_grow() -> bool:
	return era + 1 < cfg.eras.size() and people() >= float(cfg.eras[era + 1].people)

## The next era brings a new row, and its street gets a character for ever.
func grow(street: String) -> bool:
	if not can_grow() or not cfg.streets.has(street):
		return false
	era += 1
	streets.append(street)
	for i in int(cfg.cols):
		lots.append({})
	stats.raise_to("era", era)
	grew.emit(era)
	achievements.check(stats)
	return true

func city_goal() -> float:
	return float(cfg.next_city) * pow(float(cfg.city_growth), cities)

func can_found() -> bool:
	return era == cfg.eras.size() - 1 and people() >= city_goal()

func found() -> bool:
	if not can_found():
		return false
	cities += 1
	stats.add("cities")
	era = 0
	marks = {}
	bought = [0, 0, 0]
	plans.levels = {}
	wallet.clear("coins")
	wallet.add("coins", 200)
	_empty()
	founded.emit(cities)
	achievements.check(stats)
	return true

func take_star(at: int) -> float:
	if star < 0 or at != star:
		return 0.0
	var v := maxf(income(), 1.0) * 12.0
	wallet.add("coins", v)
	stats.add("stars")
	star = -1
	star_taken.emit(at, v)
	achievements.check(stats)
	return v

func wave() -> float:
	var v := maxf(income(), 1.0) * 1.5
	wallet.add("coins", v)
	stats.add("rides")
	return v

func tick(delta: float) -> void:
	day = fposmod(day + delta / 110.0, 1.0)
	wallet.add("coins", income() * delta)
	if star >= 0:
		_star_left -= delta
		if _star_left <= 0.0 or lots[star].is_empty():
			star = -1
			_star_wait = float(cfg.star_every)
	else:
		_star_wait -= delta
		if _star_wait <= 0.0:
			_star_wait = float(cfg.star_every)
			_star_left = float(cfg.star_time)
			var full := range(lots.size()).filter(func(i: int) -> bool: return not lots[i].is_empty())
			if not full.is_empty():
				star = full[randi() % full.size()]
	if fair > 0.0:
		fair -= delta
	elif era > 0:
		_fair_wait -= delta
		if _fair_wait <= 0.0:
			_fair_wait = float(cfg.fair_every)
			fair = float(cfg.fair_time)
			fair_began.emit()

func _look() -> void:
	stats.raise_to("people", people())
	achievements.check(stats)

## One step of a steady player, for the tests.
func help() -> String:
	if star >= 0 and _star_left < float(cfg.star_time) - 4.0:
		take_star(star)
		return "star"
	var p := find_pair()
	if not p.is_empty():
		drop(p[0], p[1])
		return "join"
	for i in cfg.marks.size():
		if mark_open(i) and not marks.has(cfg.marks[i].id) and wallet.get_amount("coins") >= float(cfg.marks[i].cost) and build_mark(i):
			return "mark"
	for id in plans.defs:
		if not plans.is_maxed(id) and plans.next_cost(id) <= wallet.get_amount("coins") * (0.9 if id == "yard" else 0.35) and plan(id):
			return "plan"
	var k := need()
	# Save for the master builders when they are near.
	if plans.next_cost("yard") < income() * 25.0 and free_lot() < 0:
		return ""
	if can_buy(k):
		buy(k)
		return "build"
	return ""

## The street that helps the weakest part of the city.
func best_street() -> String:
	for s in cfg.streets:
		if int(cfg.streets[s].kind) == need():
			return s
	return "market"

func apply_offline(seconds: float) -> float:
	var v := base_income() * seconds * 0.5
	wallet.add("coins", v)
	return v

func to_dict() -> Dictionary:
	return {"wallet": wallet.to_dict(), "plans": plans.to_dict(), "stats": stats.values, "done": achievements.done, "lots": lots, "streets": streets, "era": era, "marks": marks, "cities": cities, "bought": bought, "day": day}

func from_dict(d: Dictionary) -> void:
	wallet.from_dict(d.get("wallet", {}))
	plans.from_dict(d.get("plans", {}))
	for k in d.get("stats", {}):
		stats.values[k] = maxf(float(d.stats[k]), 0.0)
	achievements.from_dict(d.get("done", {}))
	era = clampi(int(d.get("era", 0)), 0, cfg.eras.size() - 1)
	cities = clampi(int(d.get("cities", 0)), 0, 300)
	day = fposmod(float(d.get("day", 0.3)), 1.0)
	marks = {}
	for m in cfg.marks:
		if d.get("marks", {}).get(m.id, false):
			marks[m.id] = true
	var b: Array = d.get("bought", [])
	for i in mini(b.size(), 3):
		bought[i] = clampi(int(b[i]), 0, 5000)
	streets = ["", "green"]
	var s: Array = d.get("streets", [])
	for i in range(1, int(cfg.rows) + era):
		var one: String = str(s[i]) if i < s.size() else "market"
		if not cfg.streets.has(one):
			one = "market"
		if i < streets.size():
			streets[i] = one
		else:
			streets.append(one)
	lots = []
	var l: Array = d.get("lots", [])
	for i in streets.size() * int(cfg.cols):
		var e: Variant = l[i] if i < l.size() else {}
		lots.append({"k": clampi(int(e.get("k", 0)), 0, 2), "l": clampi(int(e.get("l", 1)), 1, 300)} if e is Dictionary and not e.is_empty() else {})
