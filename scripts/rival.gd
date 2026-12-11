class_name ShadowRival
extends CharacterBody2D
## Rivalen-Spieler in der Schatten-Arena (PvP).
## Ein "anderer Spieler" (NPC), der jederzeit feindlich sein kann — außer im Shop.
## Ist in den Gruppen "player" UND "attackable":
## - "player": Der Spieler-Angriff rechnet PvP (50% + Duell-Bonus), Duell-Abwehr greift.
## - "attackable": Der Spieler kann ihn angreifen (ANGRIFF-Button / Auto-Angriff).
## Im Shop (sichere Zone) darf niemand kämpfen — weder Rivalen noch der Spieler.

@export var max_hp := 120
@export var damage := 12
@export var speed := 130.0
@export var aggro_range := 320.0
@export var attack_range := 60.0
@export var attack_cooldown := 0.9
@export var coins_min := 5
@export var coins_max := 12
@export var class_id := "krieger"
@export var rival_name := "Rivale"

var hp := 120
var _attack_timer := 0.0
var _target: Node2D = null
var _rng := RandomNumberGenerator.new()
@onready var sprite: Sprite2D = $Sprite2D

signal died(rival)

func _ready() -> void:
	add_to_group("player")
	add_to_group("attackable")
	hp = max_hp
	_rng.randomize()
	# Farbe je Klasse (eigene Tönung, damit man Rivalen erkennt)
	match class_id:
		"krieger":
			sprite.modulate = Color(1.0, 0.5, 0.5)  # rot
		"klinge":
			sprite.modulate = Color(0.6, 1.0, 0.6)  # grün
		"magier":
			sprite.modulate = Color(0.7, 0.6, 1.0)  # violett
		_:
			sprite.modulate = Color(1.0, 1.0, 1.0)

func _physics_process(delta: float) -> void:
	_attack_timer = maxf(0.0, _attack_timer - delta)
	if _target == null or not is_instance_valid(_target):
		_find_target()
	if _target == null:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var main = get_tree().current_scene
	# Im Shop (sichere Zone): kein Kampf, Rivalen jagen nicht in den Shop
	if main and main.has_method("is_in_shop_zone"):
		if main.is_in_shop_zone(global_position) or main.is_in_shop_zone(_target.global_position):
			velocity = Vector2.ZERO
			move_and_slide()
			return
	var dist: float = global_position.distance_to(_target.global_position)
	if dist > aggro_range:
		_target = null
		velocity = Vector2.ZERO
	elif dist > attack_range:
		var dir: Vector2 = (_target.global_position - global_position).normalized()
		velocity = dir * speed
	else:
		velocity = Vector2.ZERO
		if _attack_timer <= 0.0 and _target.has_method("take_damage"):
			_attack_timer = attack_cooldown
			_target.take_damage(damage, self)
	move_and_slide()

func _find_target() -> void:
	# Ziel: der echte Spieler (erster Node in Gruppe "player", der kein Rival ist)
	for node in get_tree().get_nodes_in_group("player"):
		if node is ShadowPlayer:
			_target = node
			return

func take_damage(amount: int, _from) -> void:
	# Der Angreifer hat PvP-Schaden (50% + Duell-Bonus) schon berechnet.
	hp = maxi(0, hp - amount)
	if hp <= 0:
		_die()

func _die() -> void:
	died.emit(self)
	# Drop: Münzen + zufällig ein Item (Splitter/Trank/Erz)
	var main = get_tree().current_scene
	if main and main.has_method("on_rival_died"):
		main.on_rival_died(self, global_position)
	queue_free()
