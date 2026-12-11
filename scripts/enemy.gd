extends CharacterBody2D
class_name ShadowSlime
## Schatten-Schleim. Läuft auf den Spieler zu, wenn er nah ist, und greift an.
## Stirbt -> gibt EXP + Schatten-Münzen. Gehört zur Gruppe "attackable".

signal died

const SPEED := 62.0
const AGGRO_RANGE := 260.0
const ATTACK_RANGE := 46.0
const ATTACK_COOLDOWN := 1.0

var max_hp := 30
var hp := 30
var damage := 6
var exp_reward := 10

var _attack_timer := 0.0
var _player: Node2D = null
var _flash_timer := 0.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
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
	if dist < AGGRO_RANGE and dist > ATTACK_RANGE:
		velocity = to_player.normalized() * SPEED
		sprite.flip_h = to_player.x < 0
	elif dist <= ATTACK_RANGE:
		velocity = Vector2.ZERO
		if _attack_timer <= 0.0:
			_attack_timer = ATTACK_COOLDOWN
			if _player.has_method("take_damage"):
				_player.take_damage(damage, self)
	else:
		velocity = Vector2.ZERO
	move_and_slide()

func take_damage(amount: int, from_node) -> void:
	hp -= amount
	sprite.modulate = Color(2.0, 0.7, 0.7)
	_flash_timer = 0.12
	if hp <= 0:
		_die(from_node)

func _die(from_node) -> void:
	if from_node and from_node.has_method("gain_exp"):
		from_node.gain_exp(exp_reward)
	if from_node and from_node.has_method("add_coins"):
		from_node.add_coins(randi_range(1, 3))
	died.emit()
	queue_free()
