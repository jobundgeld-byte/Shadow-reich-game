extends CharacterBody2D
class_name ShadowPlayer
## Schatten-Krieger (Spieler). Laufen, Kämpfen, Level, EXP, Schatten-Münzen.
## Steuerung: Tastatur (WASD/Pfeile) ODER virtueller Joystick (Touch).
## Angriff: Button (rechts) oder Auto-Angriff. Keine Metin2-Assets, alles neu.

signal hp_changed(current: int, maximum: int)
signal exp_changed(current: int, needed: int)
signal level_changed(new_level: int)
signal coins_changed(amount: int)
signal inventory_changed(inventory: Dictionary)
signal died

const SPEED := 220.0
const ATTACK_RANGE := 78.0
const ATTACK_COOLDOWN := 0.45

var max_hp := 100
var hp := 100
var level := 1
var exp := 0
var exp_needed := 100
var coins := 0
var attack_damage := 12
var auto_attack := false
var inventory := {}

var _attack_timer := 0.0
var _facing := Vector2.RIGHT
var _joystick_dir := Vector2.ZERO

@onready var sprite: Sprite2D = $Sprite2D
@onready var hit_flash: Timer = $HitFlash

func _ready() -> void:
	add_to_group("player")
	hp_changed.emit(hp, max_hp)
	exp_changed.emit(exp, exp_needed)
	coins_changed.emit(coins)

func set_joystick_dir(dir: Vector2) -> void:
	_joystick_dir = dir

func _physics_process(delta: float) -> void:
	# --- Bewegung: Tastatur hat Vorrang, sonst Joystick ---
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir.length() < 0.1:
		input_dir = _joystick_dir
	velocity = input_dir * SPEED
	if input_dir.length() > 0.1:
		_facing = input_dir.normalized()
		# Sprite spiegeln, wenn nach links gelaufen wird
		sprite.flip_h = _facing.x < 0
	move_and_slide()
	# --- Angriff ---
	_attack_timer -= delta
	if auto_attack and _attack_timer <= 0.0:
		try_attack()
	# HP-Regeneration (langsam, damit das Dorf sicher ist)
	if hp < max_hp:
		hp = mini(max_hp, hp + int(2.0 * delta) + 0)
		if int(2.0 * delta) > 0:
			hp_changed.emit(hp, max_hp)

func try_attack() -> void:
	if _attack_timer > 0.0:
		return
	_attack_timer = ATTACK_COOLDOWN
	var target := _nearest_attackable()
	if target:
		target.take_damage(attack_damage, self)
		# kleiner Rückstoß-Feedback: Sprite kurz blitzen lassen
		sprite.modulate = Color(1.6, 1.6, 1.6)
		hit_flash.start()

func _nearest_attackable() -> Node2D:
	var best: Node2D = null
	var best_dist := ATTACK_RANGE
	for node in get_tree().get_nodes_in_group("attackable"):
		if not is_instance_valid(node):
			continue
		var d := global_position.distance_to(node.global_position)
		if d < best_dist:
			best_dist = d
			best = node
	return best

func take_damage(amount: int, _from) -> void:
	hp = maxi(0, hp - amount)
	hp_changed.emit(hp, max_hp)
	sprite.modulate = Color(1.8, 0.5, 0.5)
	hit_flash.start()
	if hp <= 0:
		died.emit()
		# Respawn im Dorf mit halbem HP (kein harter Tod in Version 1.0)
		hp = max_hp / 2
		global_position = Vector2(640, 600)
		hp_changed.emit(hp, max_hp)

func gain_exp(amount: int) -> void:
	exp += amount
	while exp >= exp_needed:
		exp -= exp_needed
		level += 1
		exp_needed = 100 + (level - 1) * 50
		max_hp += 15
		hp = max_hp
		attack_damage += 3
		level_changed.emit(level)
		hp_changed.emit(hp, max_hp)
	exp_changed.emit(exp, exp_needed)

func add_coins(amount: int) -> void:
	coins += amount
	coins_changed.emit(coins)

func add_item(item_id: String, amount: int) -> void:
	inventory[item_id] = int(inventory.get(item_id, 0)) + amount
	inventory_changed.emit(inventory)

func item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))

func use_potion() -> bool:
	if item_count("potion") <= 0:
		return false
	if hp >= max_hp:
		return false
	inventory["potion"] = item_count("potion") - 1
	hp = mini(max_hp, hp + 30)
	hp_changed.emit(hp, max_hp)
	inventory_changed.emit(inventory)
	return true

func _on_hit_flash_timeout() -> void:
	sprite.modulate = Color.WHITE
