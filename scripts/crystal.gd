extends StaticBody2D
class_name ShadowCrystal
## Schatten-Kristall. Kann zerschlagen werden -> Loot (Schatten-Münzen).
## Gehört zur Gruppe "attackable". Respawn nach 30 Sekunden (Boss-Timer
## in Version 1.0 noch vereinfacht: der Kristall kommt nach 30 s wieder).

signal smashed

const RESPAWN_TIME := 30.0

var max_hp := 50
var hp := 50
var _respawn_timer := 0.0
var _flash_timer := 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	add_to_group("attackable")

func _process(delta: float) -> void:
	if _flash_timer > 0.0:
		_flash_timer -= delta
		if _flash_timer <= 0.0:
			sprite.modulate = Color.WHITE
	if _respawn_timer > 0.0:
		_respawn_timer -= delta
		if _respawn_timer <= 0.0:
			_respawn()

func take_damage(amount: int, from_node) -> void:
	if _respawn_timer > 0.0:
		return
	hp -= amount
	sprite.modulate = Color(2.0, 1.6, 2.0)
	_flash_timer = 0.12
	# Schadenszahl über dem Kristall anzeigen
	var main = get_tree().current_scene
	if main and main.has_method("spawn_damage_number"):
		main.spawn_damage_number(amount, global_position)
	# Kristall wackelt beim Treffer
	sprite.rotation = randf_range(-0.08, 0.08)
	if hp <= 0:
		_smash(from_node)

func _smash(from_node) -> void:
	smashed.emit()
	if from_node and from_node.has_method("add_coins"):
		from_node.add_coins(randi_range(5, 10))
	if from_node and from_node.has_method("gain_exp"):
		from_node.gain_exp(25)
	# Kristall verschwindet, kommt nach 30 s wieder
	sprite.visible = false
	collision.set_deferred("disabled", true)
	remove_from_group("attackable")
	hp = max_hp
	_respawn_timer = RESPAWN_TIME

func _respawn() -> void:
	sprite.visible = true
	sprite.rotation = 0.0
	collision.set_deferred("disabled", false)
	add_to_group("attackable")
