extends CharacterBody2D
class_name ShadowEnemy
## Gegner (Schatten-Schleim ODER Schatten-Wolf). Läuft auf den Spieler zu,
## wenn er nah ist, und greift an. Stirbt -> EXP + Schatten-Münzen + Drop.
## Werte sind @export, damit Schleim und Wolf dieselbe Logik nutzen.
## Gehört zur Gruppe "attackable".

signal died

@export var speed := 62.0
@export var aggro_range := 260.0
@export var attack_range := 46.0
@export var attack_cooldown := 1.0
@export var max_hp := 30
@export var damage := 6
@export var exp_reward := 10
@export var coins_min := 1
@export var coins_max := 3
## Drop-Chancen (0.0 - 1.0): was der Gegner beim Tod fallen lässt
@export var drop_shard_chance := 0.35
@export var drop_potion_chance := 0.20
@export var drop_ore_chance := 0.10
## Schatten-Herz: besonderer Boss-Drop (Quest-Item für die Questreihe)
@export var drop_heart_chance := 0.0

var hp := 30

var _attack_timer := 0.0
var _player: Node2D = null
var _flash_timer := 0.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	hp = max_hp
	add_to_group("attackable")
	_player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	_attack_timer -= delta
	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			sprite.modulate = Color.WHITE
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
		return
	var to_player := _player.global_position - global_position
	var dist := to_player.length()
	if dist < aggro_range and dist > attack_range:
		velocity = to_player.normalized() * speed
		sprite.flip_h = to_player.x < 0
	elif dist <= attack_range:
		velocity = Vector2.ZERO
		if _attack_timer <= 0.0:
			_attack_timer = attack_cooldown
			if _player.has_method("take_damage"):
				_player.take_damage(damage, self)
	else:
		velocity = Vector2.ZERO
	move_and_slide()

func take_damage(amount: int, from_node) -> void:
	hp -= amount
	sprite.modulate = Color(2.0, 0.7, 0.7)
	_flash_timer = 0.12
	# Schadenszahl über dem Gegner anzeigen
	var main = get_tree().current_scene
	if main and main.has_method("spawn_damage_number"):
		main.spawn_damage_number(amount, global_position)
	if hp <= 0:
		_die(from_node)

func _die(from_node) -> void:
	if from_node and from_node.has_method("gain_exp"):
		from_node.gain_exp(exp_reward)
	if from_node and from_node.has_method("add_coins"):
		from_node.add_coins(randi_range(coins_min, coins_max))
	# Drops: Main-Szene erzeugt die Items an dieser Position
	var main = get_tree().current_scene
	if main and main.has_method("spawn_drop"):
		if randf() < drop_shard_chance:
			main.spawn_drop("shard", global_position)
		if randf() < drop_potion_chance:
			main.spawn_drop("potion", global_position + Vector2(24, 8))
		if randf() < drop_ore_chance:
			main.spawn_drop("ore", global_position + Vector2(-24, 8))
		if randf() < drop_heart_chance:
			main.spawn_drop("heart", global_position + Vector2(0, -20))
	died.emit()
	queue_free()
