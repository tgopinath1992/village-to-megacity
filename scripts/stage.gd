class_name CityStage
extends BTStage3D
## The city in 3D: rows of lots with a street in front of each, vehicles and walkers, day and
## night, and the landmarks behind. Drag a building to move it, drag anywhere else to turn.

signal dropped(a: int, b: int)
signal star_pressed(at: int)
signal lot_pressed(at: int)
signal waved(at: Vector3)

const CELL := 1.9
const DEEP := 2.7
const ROAD := [Color("c79a62"), Color("b9a68c"), Color("a99c8d"), Color("646a78"), Color("4c5466")]
const PLATE := [Color("8cc653"), Color("9fce62"), Color("c9c3a4"), Color("c9c8c0"), Color("cfd3d8")]
const TRAFFIC := [["cart", "cat", "bicycle", "rabbit"], ["bicycle", "cat", "rickshaw", "bear", "cart", "fox"], ["rickshaw", "car", "bear", "bicycle", "van", "rabbit"], ["car", "bus", "van", "bear", "rickshaw", "fox"], ["tram", "pod", "bus", "car", "pod", "bear"]]
const WALK := ["cat", "bear", "rabbit", "fox"]
const SPEED := {"cart": 0.55, "cat": 0.5, "bear": 0.52, "rabbit": 0.55, "fox": 0.5, "bicycle": 1.0, "rickshaw": 1.2, "car": 1.6, "bus": 1.1, "van": 1.3, "tram": 1.3, "pod": 1.9}
const BIG := {"home5": 0.95, "home6": 0.95, "food6": 0.95, "work5": 0.98, "work6": 1.05, "home4": 1.0, "work1": 1.15, "food1": 1.0}
var game: CityGame
var _rows := 2.0
var _take := -1
var _at := Vector3.ZERO
var _lifted := false
var _pop := {}
var _cars: Array = []
var _built_for := ""
var _night := 0.0
var _grow := 0.0

func _ready() -> void:
	super()
	models("res://assets/models.bin")
	idle_turn = 0.0
	idle_swing = 0.3
	yaw = 0.42
	pitch = 0.66
	pitch_min = 0.22
	turn_hint_at = 0.2
	_rows = game.rows()

func half_wide() -> float:
	return float(game.cfg.cols) * CELL * 0.5

## The middle of a lot on the ground. Row 0 is the one at the back.
func lot_at(i: int) -> Vector3:
	var c := int(game.cfg.cols)
	return Vector3((i % c - (c - 1) * 0.5) * CELL, 0, lane(game.row_of(i)) - 1.45)

## The middle of the street of this row.
func lane(row: int) -> float:
	return (row - (_rows - 1.0) * 0.5) * DEEP + 0.85

func lot_under(at: Vector2) -> int:
	# The ground counts, and so does everything that stands on a lot.
	var best := -1
	var near := INF
	for i in game.lots.size():
		var p := lot_at(i)
		for h in [0.1, 0.7, 1.3]:
			var d := spot(p + Vector3(0, h, 0)).distance_to(at) / maxf(scale_at(p), 1.0)
			if d < 0.75 and d + h * 0.1 < near:
				near = d + h * 0.1
				best = i
	return best

func pop(i: int, strong := 1.0) -> void:
	_pop[i] = strong

func on_built(i: int) -> void:
	pop(i)
	burst(lot_at(i), Color("e9d2a4"), 10)

func on_joined(i: int, level: int) -> void:
	pop(i, 1.4)
	burst(lot_at(i) + Vector3(0, 0.8, 0), Color("ffe27a"), 18, 2.6)
	say(lot_at(i) + Vector3(0, 1.9, 0), BT.t("say.merge", {"n": level}), Color("fff0a0"), 27)

func celebrate() -> void:
	_grow = 1.0
	for i in 6:
		burst(Vector3(randf_range(-4, 4), randf_range(2, 4), randf_range(-3, 3)), [Color("ff7a7a"), Color("ffe27a"), Color("7ad1ff"), Color("9cf09c")][i % 4], 22, 4.0)

func art_of(k: int, l: int) -> String:
	return "%s%d" % [game.cfg.kinds[k], clampi(l, 1, 6)]

func _slope(at: Vector3, turn_to: float, grow: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, turn_to) * Basis.from_scale(grow), at)

## Ground, streets and everything round the city. Built again when the city grows.
func _land() -> void:
	clear_still()
	var n := game.rows()
	var w := half_wide() + 0.5
	var back := lane(0) - 2.6
	var front := lane(n - 1) + 0.9
	var mid := (back + front) * 0.5 - 1.3
	var deep := front - back + 2.6
	var far := maxf(w, deep * 0.5) + 6.5
	var era := game.era
	# An island in a wide sea.
	still_t("disc", Transform3D(Basis.from_scale(Vector3(far * 9, 0.4, far * 9)), Vector3(0, -0.95, mid)), Color("4aa3cf"))
	still_t("disc", Transform3D(Basis.from_scale(Vector3(far + 0.7, 0.8, far + 0.7)), Vector3(0, -0.42, mid)), Color("f0dca6"))
	still_t("disc", Transform3D(Basis.from_scale(Vector3(far, 0.8, far)), Vector3(0, -0.1, mid)), Color("86c456") if era < 4 else Color("9cc46a"))
	slab(Vector3(0, 0, (back + front) * 0.5), Vector3(w * 2, 0.4, front - back), PLATE[era])
	for r in n:
		var z := lane(r)
		var tier := clampi(era - (1 if r == 0 and era < 4 else 0), 0, 4)
		var long := w * 2 if tier < 2 else w * 2 + 0.01
		slab(Vector3(0, 0.03, z), Vector3(long, 0.3, 1.02), ROAD[tier].darkened(0.22))
		slab(Vector3(0, 0.05, z), Vector3(long, 0.3, 0.88), ROAD[tier])
		if tier == 1 or tier == 2:
			for i in int(w * 2 / 0.42):
				for j in 2:
					slab(Vector3(-w + 0.24 + i * 0.42 + j * 0.2 - 0.1, 0.06, z - 0.2 + j * 0.42), Vector3(0.34, 0.1, 0.34), ROAD[tier].lightened(0.08 + 0.06 * sin(i * 3.7 + j * 2.0)))
		elif tier > 2:
			for i in int(w * 2 / 0.9):
				still("dash", Vector3(-w + 0.5 + i * 0.9, 0.06, z), 0, 1, Color(1, 1, 1))
			if tier == 4:
				for k in [-0.3, -0.12, 0.12, 0.3]:
					slab(Vector3(0, 0.075, z + k), Vector3(w * 2, 0.1, 0.03), Color("aab6cc"))
		match game.streets[r]:
			"green":
				for i in 9:
					still("bush" if i % 2 else "flower", Vector3(-w + 0.55 + i * (w * 2 - 1.1) / 8.0, 0, z - 0.58), i, 0.42)
			"craft":
				for i in 18:
					slab(Vector3(-w + 0.3 + i * (w * 2 - 0.6) / 17.0, 0.065, z - 0.49), Vector3(0.28, 0.1, 0.07), Color("f2b134") if i % 2 else Color("3a3a40"))
		if game.plans.level("lamps") > 0:
			for i in 4:
				still("lamp", Vector3(-w + 0.35 + i * (w * 2 - 0.7) / 3.0, 0, z + 0.56), 0, 0.62)
	var x := -4
	for m in game.cfg.marks:
		if game.marks.has(m.id):
			if m.id != "wheel":
				still(m.id, Vector3(x * 1.12, 0, back - 1.35), 0, {"banyan": 0.95, "clock": 0.85, "stadium": 0.85, "tower": 0.9}[m.id])
		x += 2
	# The land round the city: fields and trees first, later houses and high towers.
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 7
	for i in 64:
		var a := i * 2.39996
		var d := far * sqrt(rnd.randf_range(0.3, 0.9))
		var p := Vector3(cos(a) * d, -0.1, sin(a) * d + mid)
		if absf(p.x) < w + 0.9 and p.z > back - 2.9 and p.z < front + 0.9:
			continue
		var s := rnd.randf_range(0.75, 1.15)
		if era >= 2 and i % 3 == 0:
			var houses: Array = ["home2", "home3", "food4", "home2"] if era < 4 else ["block1", "block2", "block3", "home5"]
			still(houses[i % 4], p, atan2(p.x, p.z - mid), s * (0.9 if era < 4 else 0.85))
		else:
			still(["tree", "pine", "fruit", "round", "bush", "rock", "tree", "grass", "flower"][i % 9], p, a, s)
	for i in 5:
		var a := 0.6 + i * 1.256
		still("hill", Vector3(cos(a) * far * 0.9, -0.2, sin(a) * far * 0.9 + mid), a, 1.5 + (i % 3) * 0.5)
	for i in 6:
		var a := i * 1.047 + 0.3
		still("rock", Vector3(cos(a) * (far + 1.2), -0.75, sin(a) * (far + 1.2) + mid), a, 1.0)
	keep()

func _road_users(real: float, t: float) -> void:
	var want := game.rows() * (2 if game.rows() > 3 else 3)
	var end := half_wide() + 1.1
	for c in _cars:
		c.x += c.v * c.d * real * (1.0 if BT.motion() else 0.0)
		c.hop = maxf(c.hop - real * 2.2, 0.0)
	_cars = _cars.filter(func(c: Dictionary) -> bool: return absf(c.x) < end and c.row < game.rows())
	while _cars.size() < want:
		var count := []
		count.resize(game.rows())
		count.fill(0)
		for c in _cars:
			count[c.row] += 1
		var row: int = count.find(count.min())
		var fresh := _cars.size() < want - 1
		var kinds: Array = TRAFFIC[clampi(game.era - (1 if row == 0 and game.era < 4 else 0), 0, 4)]
		var who: String = kinds[randi() % kinds.size()]
		var d := 1.0 if randf() < 0.5 else -1.0
		_cars.append({"row": row, "x": randf_range(-end, end) * 0.9 if fresh else -end * d * 0.99, "d": d, "v": SPEED[who] * randf_range(0.85, 1.2), "who": who, "hop": 0.0, "s": randf() * TAU})
	for c in _cars:
		var p := car_place(c)
		var edge: float = clampf((end - absf(c.x)) * 2.0, 0.05, 1.0)
		var wheel: float = c.x / 0.14 * c.d
		if c.who in WALK:
			put(c.who, p + Vector3(0, absf(sin(t * 7.0 + c.s)) * 0.03 + sin(c.hop * PI) * 0.5, 0), PI * 0.5 * c.d, 0.44 * edge, Color(t * 7.0 + c.s, 1, 0, 0))
		else:
			put(c.who, p + Vector3(0, (0.06 * sin(t * 3.0 + c.s) + 0.06 if c.who == "pod" else 0.0) + sin(c.hop * PI) * 0.5, 0), PI * 0.5 * c.d, (0.62 if c.who in ["bus", "tram"] else 0.68) * edge, Color(wheel if c.who != "cart" and c.who != "bicycle" else t * 6.0 + c.s, 1, 0, 0))

func car_place(c: Dictionary) -> Vector3:
	return Vector3(c.x, 0.06, lane(c.row) + 0.21 * c.d)

func _scene(real: float) -> void:
	var calm := 1.0 if BT.motion() else 0.0
	var t := _clock * calm
	var old := _rows
	_rows = lerpf(_rows, float(game.rows()), minf(real * 2.5, 1.0))
	if absf(_rows - game.rows()) < 0.01:
		_rows = game.rows()
	_grow = maxf(_grow - real * 0.8, 0.0)
	var key := "%s %s %s %d %.2f" % [game.streets, game.marks.keys(), game.era, mini(game.plans.level("lamps"), 1), _rows]
	if key != _built_for or old != _rows:
		_built_for = key
		_land()
	fit = Vector2(half_wide() * 2 + 1.0, _rows * DEEP * 0.9 + 4.9)
	target = Vector3(0, 0.6, -0.7)
	lift = -0.045
	# Day, evening and night.
	_night = game.night()
	var dusk := clampf(1.0 - absf(_night - 0.5) * 2.0, 0.0, 1.0)
	light(Vector3(-52 + 16 * _night, rad_to_deg(yaw) * 0.35 + 38, 0), Color("fff0d4").lerp(Color("ff9a5a"), dusk).lerp(Color("8fb0ff"), maxf(_night - 0.5, 0) * 2), lerpf(0.72, 0.26, _night), Color("c2d6f0").lerp(Color("7088c8"), _night), lerpf(0.42, 0.34, _night))
	air(Color("3f8fdc").lerp(Color("101c48"), _night), Color("cfeaff").lerp(Color("ffb27a"), dusk).lerp(Color("2c3c78"), maxf(_night - 0.5, 0) * 2), Color("7fb0c8").lerp(Color("1c2c58"), _night), 0.7 - 0.4 * _night, _night)
	toy.set_shader_parameter("night", _night)
	_road_users(real, t)
	for i in _pop.keys():
		_pop[i] -= real * 2.6
		if _pop[i] <= 0.0:
			_pop.erase(i)
	for i in game.lots.size():
		_lot(i, t)
	if game.marks.has("wheel"):
		put("wheel", Vector3(0, 0, lane(0) - 3.95), 0, 0.95)
	# In the air.
	put("balloon", Vector3(cos(t * 0.05 - 1.2) * 11.0, 4.2 + sin(t * 0.7) * 0.25, sin(t * 0.05 - 1.2) * 11.0 - 1.0), t * 0.2, 1.2)
	if game.era > 2:
		var a := t * 0.16
		var p := Vector3(cos(a) * 12.0, 7.0, sin(a) * 12.0)
		if not hides(p):
			put_t("plane", Transform3D(Basis(Vector3.UP, -a) * Basis(Vector3.BACK, -0.25), p))
	for i in 7:
		var a := t * 0.012 + i * 0.9
		var p := Vector3(cos(a) * (13.0 + i % 3), 5.2 + (i % 3) * 0.9, sin(a) * (13.0 + i % 3))
		if not hides(p):
			put("cloud", p, -a, 1.7 + 0.3 * (i % 3), Color(0, 0, 0.12 * (1.0 - _night), 0))
	for r in game.rows():
		if game.streets[r] == "market":
			for i in 15:
				var x := -half_wide() - 0.2 + i * (half_wide() * 2 + 0.4) / 14.0
				put("flag", Vector3(x, 1.0 - 0.16 * sin(fmod(i, 7.0) / 7.0 * PI), lane(r) - 0.5), 0, 0.8, Color(i, 0, 0.1, 0), [Color("e8503c"), Color("ffd35a"), Color("3fa9e8"), Color("fff4dc")][i % 4])
	if game.fair > 0.0 and BT.motion() and randf() < real * 1.8:
		burst(Vector3(randf_range(-5, 5), randf_range(3, 5), randf_range(-5, 1)), Color.from_hsv(randf(), 0.6, 1.0), 22, 3.0, 3.0)
	if game.star >= 0:
		var p := lot_at(game.star) + Vector3(0, tall_of(game.star) + 0.45 + 0.1 * sin(t * 4.0), 0)
		put("star", p, t * 2.0, 0.62, Color(0, 0, 0.35, 0))
	if _take >= 0 and _lifted and not game.lots[_take].is_empty():
		var e: Dictionary = game.lots[_take]
		put(art_of(e.k, e.l), _at + Vector3(0, 0.45 + 0.05 * sin(t * 6.0), 0), 0.06 * sin(t * 7.0), 1.06)
		var b := lot_near(_at)
		if b >= 0:
			put_t("slab", Transform3D(Basis.from_scale(Vector3(CELL * 0.9, 0.05, 1.5)), lot_at(b) + Vector3(0, 0.06, 0)), Color(0, 0, 0.3, 0), Color("ffe680") if game.can_join(_take, b) else Color("ffffff"))

func lot_near(p: Vector3) -> int:
	for i in game.lots.size():
		var q := lot_at(i)
		if absf(q.x - p.x) < CELL * 0.5 and absf(q.z - p.z) < DEEP * 0.5:
			return i
	return -1

func tall_of(i: int) -> float:
	var e: Dictionary = game.lots[i]
	return 0.3 if e.is_empty() else [1.3, 1.25, 1.6, 2.3, 2.6, 3.0][clampi(e.l, 1, 6) - 1] * [1.0, 0.88, 0.86][e.k]

func _lot(i: int, t: float) -> void:
	var p := lot_at(i)
	var e: Dictionary = game.lots[i]
	if e.is_empty():
		put_t("slab", Transform3D(Basis.from_scale(Vector3(CELL * 0.84, 0.05, 1.4)), p + Vector3(0, 0.03, 0)), Color(0, 0, 0, 0), Color("b98d5a") if game.era < 2 else Color("b5ae98"))
		if i == game.free_lot():
			put("crane", p, 0.3, 0.72)
		return
	var z: float = _pop.get(i, 0.0)
	var q := 0.24 * sin(z * PI * 2.0) * z if BT.motion() else 0.0
	var st := Vector3(1.0 + q, 1.0 - q, 1.0 + q) * float(BIG.get(art_of(e.k, e.l), 1.02))
	if game.fair > 0.0:
		st.y *= 1.0 + 0.04 * sin(t * 9.0 + i)
	var tint := Color.WHITE
	if e.l > 6:
		tint = Color.WHITE.lerp(Color.from_hsv(fmod(0.09 * (e.l - 6) + 0.05, 1.0), 0.35, 1.0), 0.5)
	var hide := i == _take and _lifted
	if not hide:
		var glow := 0.25 + 0.1 * sin(t * 8.0) if _take >= 0 and _lifted and game.can_join(_take, i) else 0.0
		put_t(art_of(e.k, e.l), _slope(p, 0.0, st), Color(i, 0, glow, 0), tint)
		if (e.k == 2 and e.l in [2, 4]) or (e.k == 1 and e.l == 4) or (e.k == 0 and e.l == 2):
			var c := p + (Vector3(0.3, 1.5, -0.1) if e.k == 2 and e.l == 2 else (Vector3(-0.09, 1.85, -0.25) if e.k == 2 else (Vector3(-0.34, 1.4, -0.14) if e.k == 1 else Vector3(0.36, 1.25, -0.16))))
			for j in 4:
				var u := fmod(t * 0.4 + j * 0.25 + i * 0.13, 1.0)
				put("puff", c + Vector3(u * 0.25 + sin(u * 5.0 + i) * 0.06, u * 0.8, 0), u * 3.0, (0.18 + 0.5 * u) * minf((1.0 - u) * 3.0, 1.0) * calm_one(), Color(0, 0, 0.1, 0))

func calm_one() -> float:
	return 1.0 if BT.motion() else 0.0

func _over() -> void:
	var order := range(game.lots.size())
	for i: int in order:
		var e: Dictionary = game.lots[i]
		if e.is_empty() or (i == _take and _lifted):
			continue
		var w := lot_at(i) + Vector3(0.62, 0.12, 0.62)
		var k := scale_at(w)
		var p := spot(w)
		var r := clampf(k * 0.17, 9.0, 21.0)
		over.draw_circle(p, r, Color.WHITE)
		over.draw_circle(p, r * 0.8, [Color("2f78c4"), Color("3d9140"), Color("b8641c")][e.k])
		var s := int(r * 1.3)
		var tw := font.get_string_size(str(e.l), HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
		over.draw_string(font, p + Vector2(-tw * 0.5, s * 0.34), str(e.l), HORIZONTAL_ALIGNMENT_LEFT, -1, s, Color.WHITE)
	if _grow > 0.0:
		over.draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 0.9, _grow * _grow * 0.6))

func star_place() -> Vector2:
	return spot(lot_at(game.star) + Vector3(0, tall_of(game.star) + 0.45, 0))

func _grab(at: Vector2) -> bool:
	var i := lot_under(at)
	if i < 0 or game.lots[i].is_empty() or i == game.star or _car_at(at) >= 0:
		return false
	_take = i
	_lifted = false
	return true

func _carry(at: Vector2) -> void:
	_lifted = true
	_at = ground(at, 0.4)
	_at.y = 0.0
	_at = _at.clamp(Vector3(-7, 0, -12), Vector3(7, 0, 12))

func _let_go(at: Vector2) -> void:
	var a := _take
	_take = -1
	if _lifted:
		_carry(at)
		var b := lot_near(_at)
		_lifted = false
		if b >= 0:
			dropped.emit(a, b)
	else:
		pop(a, 0.8)

func _car_at(at: Vector2) -> int:
	for i in _cars.size():
		var p := car_place(_cars[i]) + Vector3(0, 0.25, 0)
		if spot(p).distance_to(at) < maxf(scale_at(p) * 0.36, 16.0):
			return i
	return -1

func _tap(at: Vector2) -> void:
	if game.star >= 0 and (at.distance_to(star_place()) < 50.0 or lot_under(at) == game.star):
		star_pressed.emit(game.star)
		return
	var c := _car_at(at)
	if c >= 0 and _cars[c].hop <= 0.0:
		_cars[c].hop = 1.0
		waved.emit(car_place(_cars[c]))
		return
	var i := lot_under(at)
	if i >= 0 and game.lots[i].is_empty():
		lot_pressed.emit(i)
