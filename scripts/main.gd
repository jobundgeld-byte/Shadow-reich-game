extends Node2D
## Shadow-Reich: Brudis Welt - Schritt 1: Schatten-Dorf + Laufen + Kämpfen.
## Baut das Dorf (Boden, Häuser, Bäume), spawnt Spieler, Schleime und
## einen Schatten-Kristall. Kamera folgt dem Spieler. UI: HP/EXP/Münzen,
## Joystick links, Angriff + Auto-Angriff rechts, Ideen-Button oben rechts.

const MAP_SIZE := Vector2(1600, 1200)
const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const CRYSTAL_SCENE := preload("res://scenes/crystal.tscn")

const HOUSE_TEX := preload("res://assets/sprites/house.png")
const TREE_TEX := preload("res://assets/sprites/tree.png")
const GROUND_TEX := preload("res://assets/sprites/ground.png")

var player: ShadowPlayer
var _toast_timer := 0.0

@onready var _ui: CanvasLayer = $UI
@onready var _hp_bar: ProgressBar = $UI/TopLeft/HPBar
@onready var _exp_bar: ProgressBar = $UI/TopLeft/EXPBar
@onready var _level_label: Label = $UI/TopLeft/LevelLabel
@onready var _coins_label: Label = $UI/TopLeft/CoinsLabel
@onready var _toast: Label = $UI/Toast
@onready var _joystick: VirtualJoystick = $UI/Joystick
@onready var _attack_button: Button = $UI/AttackButton
@onready var _auto_button: Button = $UI/AutoButton
@onready var _ideas_button: Button = $UI/IdeasButton

func _ready() -> void:
	_build_ground()
	_build_decoration()
	_spawn_player()
	_spawn_enemies()
	_spawn_crystal()
	_setup_camera()
	_connect_ui()
	_show_toast("Willkommen im Schatten-Dorf, Bruda!")

func _build_ground() -> void:
	var ground := Sprite2D.new()
	ground.texture = GROUND_TEX
	ground.position = MAP_SIZE / 2.0
	ground.z_index = -10
	add_child(ground)
	# Unsichtbare Map-Grenzen (damit niemand rausläuft)
	var bounds := StaticBody2D.new()
	bounds.name = "MapBounds"
	for rect in [
		Rect2(0, -20, MAP_SIZE.x, 20),                 # oben
		Rect2(0, MAP_SIZE.y, MAP_SIZE.x, 20),          # unten
		Rect2(-20, 0, 20, MAP_SIZE.y),                 # links
		Rect2(MAP_SIZE.x, 0, 20, MAP_SIZE.y),          # rechts
	]:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = rect.get_center()
		bounds.add_child(shape)
	add_child(bounds)

func _add_obstacle(tex: Texture2D, pos: Vector2, radius: float, scale_factor: float = 1.0) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.scale = Vector2.ONE * scale_factor
	body.add_child(sprite)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	shape.position = Vector2(0, 30 * scale_factor)
	body.add_child(shape)
	add_child(body)

func _build_decoration() -> void:
	# 3 Häuser im Dorf (oben links, oben rechts, unten)
	_add_obstacle(HOUSE_TEX, Vector2(420, 260), 52.0)
	_add_obstacle(HOUSE_TEX, Vector2(880, 240), 52.0)
	_add_obstacle(HOUSE_TEX, Vector2(860, 920), 52.0)
	# Bäume rund ums Dorf + im Kristall-Wald (Osten)
	var tree_positions := [
		Vector2(180, 200), Vector2(300, 140), Vector2(1050, 150),
		Vector2(1240, 260), Vector2(1500, 380), Vector2(1480, 820),
		Vector2(1200, 980), Vector2(260, 900), Vector2(140, 560),
		Vector2(1340, 1080), Vector2(520, 1080),
	]
	for pos in tree_positions:
		_add_obstacle(TREE_TEX, pos, 26.0, 0.9)

func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	player.position = Vector2(640, 600)
	add_child(player)
	player.hp_changed.connect(_on_hp_changed)
	player.exp_changed.connect(_on_exp_changed)
	player.level_changed.connect(_on_level_changed)
	player.coins_changed.connect(_on_coins_changed)
	player.died.connect(func() -> void: _show_toast("Du bist gefallen! Respawn im Dorf."))

func _spawn_enemies() -> void:
	var spots := [
		Vector2(1150, 420), Vector2(1300, 520), Vector2(1180, 760),
		Vector2(1380, 880), Vector2(1050, 900),
	]
	for pos in spots:
		var slime = ENEMY_SCENE.instantiate()
		slime.position = pos
		add_child(slime)

func _spawn_crystal() -> void:
	var crystal = CRYSTAL_SCENE.instantiate()
	crystal.position = Vector2(1420, 600)
	add_child(crystal)
	crystal.smashed.connect(func() -> void: _show_toast("Schatten-Kristall zerschlagen! Loot erhalten."))

func _setup_camera() -> void:
	var cam := Camera2D.new()
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 8.0
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(MAP_SIZE.x)
	cam.limit_bottom = int(MAP_SIZE.y)
	player.add_child(cam)
	cam.make_current()

func _connect_ui() -> void:
	_joystick.direction_changed.connect(func(dir: Vector2) -> void: player.set_joystick_dir(dir))
	_attack_button.pressed.connect(func() -> void: player.try_attack())
	_auto_button.pressed.connect(_toggle_auto_attack)
	_ideas_button.pressed.connect(func() -> void: _show_toast("Ideen-Formular kommt in Schritt 3!"))

func _toggle_auto_attack() -> void:
	player.auto_attack = not player.auto_attack
	_auto_button.text = "AUTO: AN" if player.auto_attack else "AUTO: AUS"
	_show_toast("Auto-Angriff " + ("AN" if player.auto_attack else "AUS"))

func _on_hp_changed(current: int, maximum: int) -> void:
	_hp_bar.max_value = maximum
	_hp_bar.value = current

func _on_exp_changed(current: int, needed: int) -> void:
	_exp_bar.max_value = needed
	_exp_bar.value = current

func _on_level_changed(new_level: int) -> void:
	_level_label.text = "Level " + str(new_level)
	_show_toast("Level aufgestiegen! Level " + str(new_level))

func _on_coins_changed(amount: int) -> void:
	_coins_label.text = "Schatten-Münzen: " + str(amount)

func _show_toast(text: String) -> void:
	_toast.text = text
	_toast.visible = true
	_toast_timer = 3.0

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast.visible = false
