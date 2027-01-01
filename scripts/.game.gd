
extends Node2D

const LANE_Y := 420.0
const PLANT_X := 245.0
const ZOMBIE_START_X := 1210.0
const PEA_SPEED := 560.0
const ZOMBIE_BASE_SPEED := 30.0
const PEA_DAMAGE := 20.0
const ZOMBIE_HP := 100.0
const RARE_HP := 200.0
const RARE_SPEED_MULT := 1.15
const TARGET_KILLS := 12

enum Mode { MENU, GAME, GAME_OVER, WIN }
enum ShotType { NORMAL, BUTTER, FIRE }

var mode := Mode.MENU
var planted := false
var selected_plant := false
var plant_hp := 100.0
var zombies: Array[Dictionary] = []
var peas: Array[Dictionary] = []
var spawn_timer := 2.0
var elapsed := 0.0
var kills := 0
var last_spawn_interval := 5.0
var attack_timer := 0.0
var shot_clock := 0.0
var adventure_button: Rect2
var plant_button: Rect2
var restart_button: Rect2

func _ready() -> void:
	randomize()
	queue_redraw()

func _process(delta: float) -> void:
	if mode == Mode.GAME:
		elapsed += delta
		if kills < TARGET_KILLS:
			spawn_timer -= delta
			if spawn_timer <= 0.0:
				_spawn_zombie()
				last_spawn_interval = maxf(1.25, 5.0 - elapsed * 0.045)
				spawn_timer = last_spawn_interval

		_update_entities(delta)

		if plant_hp <= 0.0:
			mode = Mode.GAME_OVER
		elif kills >= TARGET_KILLS and zombies.is_empty():
			mode = Mode.WIN

	queue_redraw()

func _physics_process(delta: float) -> void:
	if mode != Mode.GAME or not planted:
		shot_clock = 0.0
		return

	shot_clock += delta
	if shot_clock >= 1.45:
		shot_clock = 0.0
		_spawn_pea()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_BACK:
			mode = Mode.MENU
			_reset_level()
			get_viewport().set_input_as_handled()

	if event is InputEventScreenTouch and event.pressed:
		_handle_click(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_click(event.position)

func _handle_click(pos: Vector2) -> void:
	if mode == Mode.MENU:
		if adventure_button.has_point(pos):
			_start_level()
	elif mode == Mode.GAME:
		if plant_button.has_point(pos):
			selected_plant = true
		elif selected_plant and Rect2(80, 300, 1120, 230).has_point(pos):
			if not planted:
				planted = true
				selected_plant = false
	elif mode == Mode.GAME_OVER or mode == Mode.WIN:
		if restart_button.has_point(pos):
			_start_level()

func _start_level() -> void:
	_reset_level()
	mode = Mode.GAME

func _reset_level() -> void:
	planted = false
	selected_plant = false
	plant_hp = 100.0
	zombies.clear()
	peas.clear()
	spawn_timer = 2.0
	elapsed = 0.0
	kills = 0
	last_spawn_interval = 5.0
	attack_timer = 0.0
	shot_clock = 0.0

func _spawn_zombie() -> void:
	var rare := randf() < 0.15
	zombies.append({
		"x": ZOMBIE_START_X,
		"hp": RARE_HP if rare else ZOMBIE_HP,
		"max_hp": RARE_HP if rare else ZOMBIE_HP,
		"speed": ZOMBIE_BASE_SPEED * RARE_SPEED_MULT if rare else ZOMBIE_BASE_SPEED,
		"rare": rare,
		"stun": 0.0
	})

func _update_entities(delta: float) -> void:
	for z in zombies:
		if z.stun > 0.0:
			z.stun = maxf(0.0, z.stun - delta)
		elif planted and z.x <= PLANT_X + 55.0:
			attack_timer += delta
			if attack_timer >= 1.0:
				plant_hp -= 10.0
				attack_timer = 0.0
		else:
			z.x -= z.speed * delta

	for p in peas:
		p.x += PEA_SPEED * delta
		for z in zombies:
			if not p.hit and absf(p.x - z.x) < 34.0:
				p.hit = true
				z.hp -= PEA_DAMAGE
				if p.kind == ShotType.BUTTER:
					z.stun = maxf(z.stun, 1.5)
				break

	peas = peas.filter(func(p): return p.x < 1320.0 and not p.hit)

	var survivors: Array[Dictionary] = []
	for z in zombies:
		if z.hp <= 0.0:
			kills += 1
		else:
			survivors.append(z)
	zombies = survivors

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color("#17251b"))
	if mode == Mode.MENU:
		_draw_menu()
	elif mode == Mode.GAME:
		_draw_game()
	elif mode == Mode.GAME_OVER:
		_draw_game()
		_draw_overlay("ЗОМБИ ПРОРВАЛИСЬ", "Нажми, чтобы начать заново")
	elif mode == Mode.WIN:
		_draw_game()
		_draw_overlay("УРОВЕНЬ ПРОЙДЕН", "Нажми, чтобы сыграть ещё раз")

func _draw_menu() -> void:
	draw_rect(Rect2(0, 440, 1280, 280), Color("#477b36"))
	draw_rect(Rect2(790, 170, 360, 300), Color("#b6a17a"))
	draw_polygon(PackedVector2Array([Vector2(755,180), Vector2(970,55), Vector2(1185,180)]), PackedColorArray([Color("#594039")]))
	draw_rect(Rect2(930, 300, 90, 170), Color("#62452f"))
	draw_rect(Rect2(830, 240, 75, 75), Color("#8dc5d2"))
	draw_rect(Rect2(1040, 240, 75, 75), Color("#8dc5d2"))
	_draw_text("CATACLYSM", Vector2(640, 130), 64, Color("#e6e1c8"), true)
	_draw_text("НЕОФИЦИАЛЬНАЯ МОДИФИКАЦИЯ", Vector2(640, 175), 20, Color("#e3c78c"), true)
	adventure_button = Rect2(460, 515, 360, 82)
	_draw_button(adventure_button, "ПРИКЛЮЧЕНИЯ")
	_draw_text("CATACLYSM не является продуктом EA или PopCap.", Vector2(640, 665), 17, Color("#d4d0bd"), true)

func _draw_game() -> void:
	draw_rect(Rect2(0, 285, 1280, 280), Color("#6b9b43"))
	draw_rect(Rect2(0, 285, 1280, 8), Color("#a9c86b"))
	for x in range(0, 1280, 100):
		draw_line(Vector2(x, 285), Vector2(x, 565), Color("#5d893b"), 2)

	_draw_text("CATACLYSM • УРОВЕНЬ 1-1", Vector2(640, 65), 34, Color.WHITE, true)
	_draw_text("Уничтожено: %d / %d" % [kills, TARGET_KILLS], Vector2(110, 110), 22, Color.WHITE)
	_draw_text("Здоровье Горохострела: %d" % int(plant_hp), Vector2(640, 200), 20, Color.WHITE, true)

	if planted:
		_draw_peashooter(Vector2(PLANT_X, LANE_Y))

	if selected_plant:
		draw_rect(Rect2(75, 300, 1130, 230), Color("#ffffff", 0.08), false, 3.0)

	for z in zombies:
		_draw_zombie(z)

	for p in peas:
		var c := Color("#9bd64d")
		if p.kind == ShotType.BUTTER:
			c = Color("#f0d66a")
		elif p.kind == ShotType.FIRE:
			c = Color("#ff7138")
		draw_circle(Vector2(p.x, LANE_Y - 8), 10, c)

	plant_button = Rect2(470, 600, 340, 72)
	_draw_button(plant_button, "ГОРОХОСТРЕЛ")
	_draw_text("Обычный 48% • Масло 17% • Огненный 35%", Vector2(640, 695), 17, Color.WHITE, true)

func _draw_peashooter(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 10, pos.y - 5, 20, 58), Color("#3c8c3c"))
	draw_circle(pos + Vector2(0, -25), 34, Color("#4eb34a"))
	draw_circle(pos + Vector2(27, -28), 15, Color("#2f7c38"))
	draw_circle(pos + Vector2(34, -28), 6, Color("#162a18"))
	draw_circle(pos + Vector2(-10, -34), 5, Color.WHITE)
	draw_circle(pos + Vector2(10, -34), 5, Color.WHITE)

func _draw_zombie(z: Dictionary) -> void:
	var x: float = z.x
	draw_rect(Rect2(x - 18, LANE_Y - 4, 36, 70), Color("#5b7652"))
	draw_circle(Vector2(x, LANE_Y - 37), 29, Color("#829879"))
	draw_rect(Rect2(x - 25, LANE_Y - 68, 50, 13), Color("#594b3c"))
	var eye_color := Color("#a51e20") if z.rare else Color.WHITE
	draw_circle(Vector2(x - 10, LANE_Y - 42), 4, eye_color)
	draw_circle(Vector2(x + 10, LANE_Y - 42), 4, eye_color)
	if z.rare:
		draw_rect(Rect2(x - 26, LANE_Y - 83, 52, 6), Color("#3b1c1c"))
		draw_rect(Rect2(x - 26, LANE_Y - 83, 52.0 * z.hp / z.max_hp, 6), Color("#d23b36"))

func _draw_overlay(title: String, subtitle: String) -> void:
	draw_rect(Rect2(250, 230, 780, 250), Color("#101710", 0.92))
	_draw_text(title, Vector2(640, 320), 42, Color("#f1dca5"), true)
	_draw_text(subtitle, Vector2(640, 385), 23, Color.WHITE, true)
	restart_button = Rect2(460, 415, 360, 55)
	_draw_button(restart_button, "ПОВТОРИТЬ")

func _draw_button(rect: Rect2, label: String) -> void:
	draw_rect(rect, Color("#5c2e25"))
	draw_rect(rect.grow(-5), Color("#c18b42"))
	draw_rect(rect.grow(-10), Color("#345d2d"))
	_draw_text(label, rect.get_center() + Vector2(0, 10), 28, Color("#fff0c8"), true)

func _draw_text(value: String, pos: Vector2, size: int, color: Color, centered := false) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(font, pos - Vector2(width / 2.0 if centered else 0.0, 0), value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _spawn_pea() -> void:
	var roll := randf()
	var kind := ShotType.NORMAL
	if roll < 0.17:
		kind = ShotType.BUTTER
	elif roll < 0.52:
		kind = ShotType.FIRE
	peas.append({"x": PLANT_X + 42.0, "kind": kind, "hit": false})
