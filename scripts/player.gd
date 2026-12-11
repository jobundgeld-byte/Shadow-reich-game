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

const BASE_SPEED := 220.0
const BASE_ATTACK_RANGE := 78.0
const BASE_ATTACK_COOLDOWN := 0.45

## PvP-Balance: Skill-Schaden gegen Spieler = 50% vom PvM-Schaden.
const PVP_DAMAGE_MULT := 0.5
## Krieger-Schild: 60% weniger Schaden (nicht unverwundbar — sonst broken im PvP).
const SHIELD_REDUCTION := 0.6
## Klinge-Tempo: +60% Angriffstempo (nicht 2x — sonst zu viel Burst im PvP).
const HASTE_SPEED_MULT := 1.6

var max_hp := 100
var hp := 100
var level := 1
var exp := 0
var exp_needed := 100
var coins := 0
var attack_damage := 12
var auto_attack := false
var inventory := {}
# Klasse (Schatten-Krieger / Schatten-Klinge / Blut-Magier / Geist-Heiler)
var class_id := "krieger"
var speed := BASE_SPEED
var attack_range := BASE_ATTACK_RANGE
var attack_cooldown := BASE_ATTACK_COOLDOWN
# Skill (Klassen-Fähigkeit): Cooldown + aktive Effekte
var skill_cooldown := 0.0
var _skill_timer := 0.0
var _skill2_timer := 0.0
var _shield_timer := 0.0
var _haste_timer := 0.0
var _heal_timer := 0.0  # Heil-Kreis (Heiler Skill 2): heilt über Zeit
# Mount (Reiter-Quest ab Lvl 20): Schatten-Wolf, +30% Tempo
var has_mount := false
const MOUNT_SPEED_MULT := 1.3
var _mount_sprite: Sprite2D
# Gesamt-Schaden (für Waffen-Quest "Scharfe Klinge")
var total_damage_dealt := 0

var _attack_timer := 0.0
var _facing := Vector2.RIGHT
var _joystick_dir := Vector2.ZERO

@onready var sprite: Sprite2D = $Sprite2D
@onready var hit_flash: Timer = $HitFlash

# Ausrüstung + Boni (Metin2-Konzept, eigene Namen/Werte).
# Slots: weapon (Waffe), armor (Rüstung), amulet (Amulett).
# Jedes Item: {name, bonuses: [{id, value}, ...]}. Boni: Monster/Duell/Boss/Krit/Tempo/Leben/EXP/Münzen.
var equipment := {}
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("player")
	_rng.randomize()
	_load_equipment()
	_load_mount()
	_apply_equipment_stats()
	hp_changed.emit(hp, max_hp)
	exp_changed.emit(exp, exp_needed)
	coins_changed.emit(coins)

## Alle Boni aller ausgerüsteten Items (flache Liste für Bonuses.total/calc_damage)
func get_all_bonuses() -> Array:
	var all: Array = []
	for slot in equipment.keys():
		var item: Dictionary = equipment[slot]
		for b in item.get("bonuses", []):
			all.append(b)
	return all

func equip(slot: String, item: Dictionary) -> void:
	equipment[slot] = item
	_apply_equipment_stats()
	_save_equipment()

## Leben-Bonus (max_hp) aus der Ausrüstung anwenden (ohne HP zu überfüllen)
## + Waffen-Schaden (dmg) aus dem Katalog + Rüstungs-HP (hp) aus dem Katalog
func _apply_equipment_stats() -> void:
	var bonus_hp: int = Bonuses.total(get_all_bonuses(), "max_hp")
	var base_max: int = int(GameClasses.get_def(class_id)["max_hp"]) + (level - 1) * 15
	# Rüstungs-HP aus dem Katalog (z.B. Schatten-Stahl +40 HP)
	var armor_hp: int = 0
	if equipment.has("armor"):
		armor_hp = int(equipment["armor"].get("hp", 0))
		# Upgrade-Bonus: +5 HP pro Upgrade-Stufe (+9 = +45 HP)
		armor_hp += int(equipment["armor"].get("upgrade", 0)) * 5
	max_hp = base_max + bonus_hp + armor_hp
	hp = mini(hp, max_hp)
	# Waffen-Schaden aus dem Katalog (z.B. Schatten-Großschwert +15 Schaden)
	var base_dmg: int = int(GameClasses.get_def(class_id)["damage"]) + (level - 1) * 3
	var weapon_dmg: int = 0
	if equipment.has("weapon"):
		weapon_dmg = int(equipment["weapon"].get("dmg", 0))
		# Upgrade-Bonus: +2 Schaden pro Upgrade-Stufe (+9 = +18 Schaden)
		weapon_dmg += int(equipment["weapon"].get("upgrade", 0)) * 2
	attack_damage = base_dmg + weapon_dmg
	hp_changed.emit(hp, max_hp)

func _save_equipment() -> void:
	var file := FileAccess.open("user://equipment.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(equipment))
		file.close()

func _load_equipment() -> void:
	if not FileAccess.file_exists("user://equipment.json"):
		# Start-Ausrüstung: Schatten-Schwert mit 1 zufälligem PvM-Bonus
		equipment = {"weapon": {"name": "Schatten-Schwert", "bonuses": [Bonuses.random_bonus(_rng, false)]}}
		_save_equipment()
		return
	var file := FileAccess.open("user://equipment.json", FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		equipment = parsed

## Bonus neu würfeln (Metin2 "Bonus ändern", eigene Umsetzung). Kostet Münzen (prüft main.gd).
func reroll_bonus(slot: String, index: int) -> bool:
	if not equipment.has(slot):
		return false
	var item: Dictionary = equipment[slot]
	var bonuses: Array = item.get("bonuses", [])
	if index < 0 or index >= bonuses.size():
		return false
	var is_pvp: bool = slot == "amulet"
	bonuses[index] = Bonuses.random_bonus(_rng, is_pvp)
	item["bonuses"] = bonuses
	equipment[slot] = item
	_apply_equipment_stats()
	_save_equipment()
	return true

func set_joystick_dir(dir: Vector2) -> void:
	_joystick_dir = dir

## Klasse setzen (Stats aus GameClasses.DEFS). Wird beim Start + bei Klassenwahl aufgerufen.
func set_class(p_class_id: String) -> void:
	class_id = p_class_id
	var def: Dictionary = GameClasses.get_def(p_class_id)
	max_hp = int(def["max_hp"])
	hp = max_hp
	attack_damage = int(def["damage"])
	speed = float(def["speed"])
	attack_range = float(def["attack_range"])
	attack_cooldown = float(def["attack_cooldown"])
	skill_cooldown = 0.0
	_skill_timer = 0.0
	_skill2_timer = 0.0
	_heal_timer = 0.0
	# Ausrüstung neu anwenden (Waffen-Schaden + Rüstungs-HP aus dem Katalog)
	_apply_equipment_stats()
	hp = max_hp
	hp_changed.emit(hp, max_hp)

## Klassen-Skill benutzen. Gibt false zurück, wenn der Skill noch abkühlt.
## Balance (PvM + PvP): Alles skaliert mit Level/Angriff, kein hartes Unverwundbar,
## PvP-Schaden = 50% (PVP_DAMAGE_MULT).
func use_skill() -> bool:
	if _skill_timer > 0.0:
		return false
	var def: Dictionary = GameClasses.get_def(class_id)
	_skill_timer = float(def["skill_cooldown"])
	match class_id:
		"krieger":
			# Schatten-Schild: 5 s lang 60% weniger Schaden (nicht unverwundbar)
			_shield_timer = 5.0
		"klinge":
			# Blitz-Angriff: 4 s lang +60% Angriffstempo
			_haste_timer = 4.0
		"magier":
			# Schatten-Blitz: Schaden skaliert mit Level + Angriff, Boni (Duell/Monster) wirken
			# PvM: 20 + Level*3 + Angriff. PvP (gegen Spieler): 50% davon + Duell-Bonus.
			var base_dmg: int = 20 + level * 3 + attack_damage
			for node in get_tree().get_nodes_in_group("attackable"):
				# Rivalen (Spieler) nicht hier treffen — die bekommen PvP-Schaden im Spieler-Loop
				if node.is_in_group("player"):
					continue
				if is_instance_valid(node) and global_position.distance_to(node.global_position) <= 220.0:
					var is_boss: bool = node is ShadowEnemy and node.scale.x > 2.0
					var res: Array = Bonuses.calc_damage(base_dmg, get_all_bonuses(), false, is_boss, _rng)
					node.take_damage(int(res[0]), self)
			for other in get_tree().get_nodes_in_group("player"):
				if other != self and is_instance_valid(other) and global_position.distance_to(other.global_position) <= 220.0:
					var res2: Array = Bonuses.calc_damage(base_dmg, get_all_bonuses(), true, false, _rng)
					other.take_damage(int(round(float(res2[0]) * PVP_DAMAGE_MULT)), self)
		"heiler":
			# Geist-Heilung: skaliert mit Level + Max-HP
			# Level 1 (100 Max-HP): 30+5+25 = 60. Level 10 (145 Max-HP): 30+50+36 = 116.
			var heal: int = 30 + level * 5 + max_hp / 4
			hp = mini(max_hp, hp + heal)
			hp_changed.emit(hp, max_hp)
	return true

func skill_ready() -> bool:
	return _skill_timer <= 0.0

func skill_cooldown_left() -> float:
	return _skill_timer

## 2. Skill (Spezial-Attacke, ab Level 5). Gibt false zurück, wenn gesperrt oder abkühlend.
func skill2_ready() -> bool:
	return level >= int(GameClasses.get_def(class_id).get("skill2_min_level", 5)) and _skill2_timer <= 0.0

func skill2_cooldown_left() -> float:
	return _skill2_timer

func use_skill2() -> bool:
	var def: Dictionary = GameClasses.get_def(class_id)
	if level < int(def.get("skill2_min_level", 5)):
		return false
	if _skill2_timer > 0.0:
		return false
	_skill2_timer = float(def["skill2_cooldown"])
	match class_id:
		"krieger":
			# Schatten-Schlag: AoE um den Spieler (200 px), Schaden skaliert
			var base_dmg: int = 15 + level * 4 + attack_damage
			for node in get_tree().get_nodes_in_group("attackable"):
				if node.is_in_group("player"):
					continue
				if is_instance_valid(node) and global_position.distance_to(node.global_position) <= 200.0:
					var is_boss: bool = node is ShadowEnemy and node.scale.x > 2.0
					var res: Array = Bonuses.calc_damage(base_dmg, get_all_bonuses(), false, is_boss, _rng)
					node.take_damage(int(res[0]), self)
					total_damage_dealt += int(res[0])
			for other in get_tree().get_nodes_in_group("player"):
				if other != self and is_instance_valid(other) and global_position.distance_to(other.global_position) <= 200.0:
					var res2: Array = Bonuses.calc_damage(base_dmg, get_all_bonuses(), true, false, _rng)
					other.take_damage(int(round(float(res2[0]) * PVP_DAMAGE_MULT)), self)
					total_damage_dealt += int(res2[0])
		"klinge":
			# Doppel-Klinge: trifft das nächste Ziel 2x (2x Schaden)
			var target := _nearest_attackable()
			if target:
				var is_pvp: bool = target.is_in_group("player")
				var is_boss: bool = target is ShadowEnemy and target.scale.x > 2.0
				var res: Array = Bonuses.calc_damage(attack_damage, get_all_bonuses(), is_pvp, is_boss, _rng)
				var dmg: int = int(res[0])
				if is_pvp:
					dmg = int(round(float(dmg) * PVP_DAMAGE_MULT))
				target.take_damage(dmg, self)
				target.take_damage(dmg, self)
				total_damage_dealt += dmg * 2
		"magier":
			# Schatten-Feuer: Fern-Angriff auf 1 Ziel (300 px), großer Schaden
			var target2 := _nearest_attackable_in_range(300.0)
			if target2:
				var is_pvp2: bool = target2.is_in_group("player")
				var is_boss2: bool = target2 is ShadowEnemy and target2.scale.x > 2.0
				var base2: int = 30 + level * 5 + attack_damage
				var res3: Array = Bonuses.calc_damage(base2, get_all_bonuses(), is_pvp2, is_boss2, _rng)
				var dmg2: int = int(res3[0])
				if is_pvp2:
					dmg2 = int(round(float(dmg2) * PVP_DAMAGE_MULT))
				target2.take_damage(dmg2, self)
				total_damage_dealt += dmg2
		"heiler":
			# Heil-Kreis: heilt 5 s lang (+20 HP/s)
			_heal_timer = 5.0
	return true

## Nächstes angreifbares Ziel in Reichweite (für Schatten-Feuer)
func _nearest_attackable_in_range(max_dist: float) -> Node2D:
	var best: Node2D = null
	var best_dist := max_dist
	for node in get_tree().get_nodes_in_group("attackable"):
		if is_instance_valid(node):
			var d: float = global_position.distance_to(node.global_position)
			if d < best_dist:
				best_dist = d
				best = node
	return best

## Mount setzen (Reiter-Quest Belohnung): +30% Tempo + Wolf-Sprite hinter dem Spieler
func set_mount(value: bool) -> void:
	has_mount = value
	if value and _mount_sprite == null:
		_mount_sprite = Sprite2D.new()
		_mount_sprite.texture = load("res://assets/sprites/wolf.png")
		_mount_sprite.scale = Vector2(0.7, 0.7)
		_mount_sprite.position = Vector2(-40, 20)
		_mount_sprite.z_index = -1
		add_child(_mount_sprite)
	_save_mount()

func _save_mount() -> void:
	var file := FileAccess.open("user://mount.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"has_mount": has_mount}))
		file.close()

func _load_mount() -> void:
	if FileAccess.file_exists("user://mount.json"):
		var file := FileAccess.open("user://mount.json", FileAccess.READ)
		if file:
			var parsed = JSON.parse_string(file.get_as_text())
			file.close()
			if parsed is Dictionary and bool(parsed.get("has_mount", false)):
				set_mount(true)

func _physics_process(delta: float) -> void:
	# Skill-Timer runterzählen (Schild, Tempo, Cooldown, Skill 2, Heil-Kreis)
	if _skill_timer > 0.0:
		_skill_timer -= delta
	if _skill2_timer > 0.0:
		_skill2_timer -= delta
	if _shield_timer > 0.0:
		_shield_timer -= delta
	if _haste_timer > 0.0:
		_haste_timer -= delta
	if _heal_timer > 0.0:
		_heal_timer -= delta
		hp = mini(max_hp, hp + int(20.0 * delta))
		hp_changed.emit(hp, max_hp)
	# --- Bewegung: Tastatur hat Vorrang, sonst Joystick ---
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir.length() < 0.1:
		input_dir = _joystick_dir
	# Mount: +30% Tempo
	var move_speed: float = speed * (MOUNT_SPEED_MULT if has_mount else 1.0)
	velocity = input_dir * move_speed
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
	# Klinge-Skill (Blitz-Angriff): +60% Tempo = Cooldown / 1.6
	_attack_timer = attack_cooldown * (1.0 / HASTE_SPEED_MULT if _haste_timer > 0.0 else 1.0)
	var target := _nearest_attackable()
	if target:
		# Arena-Regel: Im Shop (sichere Zone) ist kein Kampf erlaubt
		var main = get_tree().current_scene
		if main and main.has_method("is_in_shop_zone"):
			if main.is_in_shop_zone(global_position) or main.is_in_shop_zone(target.global_position):
				return
		# Boni (Monster/Duell/Boss/Krit) auf den Schaden anwenden
		var is_pvp: bool = target.is_in_group("player")
		var is_boss: bool = target is ShadowEnemy and target.scale.x > 2.0
		var result: Array = Bonuses.calc_damage(attack_damage, get_all_bonuses(), is_pvp, is_boss, _rng)
		var dmg: int = result[0]
		var is_crit: bool = result[1]
		target.take_damage(dmg, self)
		total_damage_dealt += dmg
		if is_crit:
			# Krit-Treffer: goldene Schadenszahl (über Main, falls vorhanden)
			if main and main.has_method("show_crit"):
				main.show_crit(target.global_position)
		# kleiner Rückstoß-Feedback: Sprite kurz blitzen lassen
		sprite.modulate = Color(1.6, 1.6, 1.6)
		hit_flash.start()

func _nearest_attackable() -> Node2D:
	var best: Node2D = null
	var best_dist := attack_range
	for node in get_tree().get_nodes_in_group("attackable"):
		if not is_instance_valid(node):
			continue
		var d := global_position.distance_to(node.global_position)
		if d < best_dist:
			best_dist = d
			best = node
	return best

func take_damage(amount: int, _from) -> void:
	# PvP-Abwehr: Schaden von Spielern (echte Spieler + Rivalen) wird durch Duell-Abwehr reduziert
	if _from and _from is Node2D and _from.is_in_group("player"):
		var def: int = Bonuses.total(get_all_bonuses(), "duel_def")
		amount = int(round(float(amount) * (1.0 - float(def) / 100.0)))
	# Krieger-Skill (Schatten-Schild): 60% weniger Schaden (nicht unverwundbar)
	if _shield_timer > 0.0:
		amount = int(round(float(amount) * (1.0 - SHIELD_REDUCTION)))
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

const MAX_LEVEL := 100

func gain_exp(amount: int) -> void:
	# EXP-Bonus aus der Ausrüstung
	var exp_bonus: int = Bonuses.total(get_all_bonuses(), "exp")
	amount = int(round(float(amount) * (1.0 + float(exp_bonus) / 100.0)))
	exp += amount
	# Level-Cap 100 (das Spiel geht bis Level 100)
	while exp >= exp_needed and level < MAX_LEVEL:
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
	# Münz-Bonus aus der Ausrüstung (nur bei Gewinnen, nicht beim Ausgeben)
	if amount > 0:
		var coin_bonus: int = Bonuses.total(get_all_bonuses(), "coins")
		amount = int(round(float(amount) * (1.0 + float(coin_bonus) / 100.0)))
	coins += amount
	coins_changed.emit(coins)

func add_item(item_id: String, amount: int) -> void:
	inventory[item_id] = int(inventory.get(item_id, 0)) + amount
	inventory_changed.emit(inventory)

func item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))

func use_potion() -> bool:
	# Starker Heiltrank (+60 HP) zuerst, sonst normaler Heiltrank (+30 HP)
	var strong: int = item_count("strong_potion")
	var normal: int = item_count("potion")
	if strong <= 0 and normal <= 0:
		return false
	if hp >= max_hp:
		return false
	if strong > 0:
		inventory["strong_potion"] = strong - 1
		hp = mini(max_hp, hp + 60)
	else:
		inventory["potion"] = normal - 1
		hp = mini(max_hp, hp + 30)
	hp_changed.emit(hp, max_hp)
	inventory_changed.emit(inventory)
	return true

func _on_hit_flash_timeout() -> void:
	sprite.modulate = Color.WHITE
