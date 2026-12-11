extends SceneTree
## Automatisierter Selbst-Check für Shadow-Reich Schritt 1.
## Läuft headless: lädt die Main-Szene, testet Laufen, Kämpfen, EXP,
## Münzen, Kristall-Zerschlagen und Level-Up. Gibt PASS/FAIL aus.
## Start: godot --headless --path . --script res://scripts/test_game.gd

var _failures: Array[String] = []

func _check(cond: bool, label: String) -> void:
	if cond:
		print("  PASS: ", label)
	else:
		_failures.append(label)
		print("  FAIL: ", label)

func _init() -> void:
	print("=== Shadow-Reich Selbst-Check (Schritt 1) ===")
	call_deferred("_run")

func _run() -> void:
	# Sauberer Start: gespeicherte Klasse + Erfolge + Ideen löschen,
	# damit der Test immer mit den Standard-Werten (HP 100) beginnt
	GameClasses.clear()
	Achievements.clear_all()
	Ideas.clear_all()
	# Mount zurücksetzen (sonst startet der Test mit Mount aus dem Vortest)
	DirAccess.remove_absolute("user://mount.json")
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	var main_node: Node = main_scene.instantiate()
	root.add_child(main_node)
	# 2 Frames warten, damit _ready() von Main + Player läuft
	await process_frame
	await process_frame

	var player: ShadowPlayer = get_first_node_in_group("player") as ShadowPlayer
	_check(player != null, "Spieler gespawnt")
	# Quests zurücksetzen (Hauptstory + Nebenquests), damit der Test sauber startet
	main_node._quests.clear_all()
	_check(player.hp == 100, "Spieler HP = 100")
	_check(player.level == 1, "Spieler Level = 1")

	# --- Laufen: Joystick-Richtung setzen, 1 Sekunde Physik simulieren ---
	player.set_joystick_dir(Vector2.RIGHT)
	var start_pos: Vector2 = player.global_position
	for i in range(60):
		await physics_frame
	player.set_joystick_dir(Vector2.ZERO)
	var moved: float = player.global_position.distance_to(start_pos)
	_check(moved > 100.0, "Spieler läuft (Joystick): %.0f px in 1s" % moved)

	# --- Kämpfen: Spieler neben einen Schleim stellen und angreifen ---
	var slime: ShadowEnemy = null
	for node in get_nodes_in_group("attackable"):
		if node is ShadowEnemy and node.max_hp == 30:
			slime = node as ShadowEnemy
			break
	_check(slime != null, "Schleim vorhanden")
	if slime:
		player.global_position = slime.global_position + Vector2(30, 0)
		var slime_hp_before: int = slime.hp
		player._attack_timer = 0.0
		player.try_attack()
		_check(slime.hp < slime_hp_before, "Angriff trifft Schleim (HP %d -> %d)" % [slime_hp_before, slime.hp])
		# Schleim totprügeln
		var exp_before: int = player.exp
		var coins_before: int = player.coins
		var guard := 0
		while is_instance_valid(slime) and guard < 20:
			player._attack_timer = 0.0
			player.try_attack()
			await physics_frame
			guard += 1
		_check(not is_instance_valid(slime), "Schleim stirbt nach Angriffen")
		_check(player.exp > exp_before, "EXP gutgeschrieben (%d -> %d)" % [exp_before, player.exp])
		_check(player.coins > coins_before, "Münzen gutgeschrieben (%d -> %d)" % [coins_before, player.coins])

	# --- Kristall: zerschlagen ---
	var crystal: ShadowCrystal = null
	for node in get_nodes_in_group("attackable"):
		if node is ShadowCrystal:
			crystal = node as ShadowCrystal
			break
	_check(crystal != null, "Schatten-Kristall vorhanden")
	if crystal:
		player.global_position = crystal.global_position + Vector2(30, 0)
		var coins_before2: int = player.coins
		var guard2 := 0
		while crystal.hp > 0 and guard2 < 20:
			player._attack_timer = 0.0
			player.try_attack()
			await physics_frame
			guard2 += 1
		_check(crystal.hp <= 0 or not crystal.is_in_group("attackable"), "Kristall zerschlagen")
		_check(player.coins > coins_before2, "Kristall-Loot: Münzen (%d -> %d)" % [coins_before2, player.coins])

	# --- Level-Up ---
	var level_before: int = player.level
	player.gain_exp(500)
	_check(player.level > level_before, "Level-Up funktioniert (Level %d -> %d)" % [level_before, player.level])
	_check(player.max_hp > 100, "Max-HP steigt mit Level (%d)" % player.max_hp)

	# ===== SCHRITT 2: Kristall-Wald + Wolf + Drops + Inventar =====
	# --- Wolf vorhanden + stärker als Schleim ---
	var wolf: ShadowEnemy = null
	for node in get_nodes_in_group("attackable"):
		if node is ShadowEnemy and node.max_hp == 55:
			wolf = node as ShadowEnemy
			break
	_check(wolf != null, "Schatten-Wolf vorhanden (Kristall-Wald)")
	if wolf:
		_check(wolf.damage == 10, "Wolf-Schaden = 10 (stärker als Schleim)")
		_check(wolf.exp_reward == 22, "Wolf-EXP = 22")
		# Wolf angreifen und töten
		player.global_position = wolf.global_position + Vector2(30, 0)
		var guard3 := 0
		while is_instance_valid(wolf) and guard3 < 25:
			player._attack_timer = 0.0
			player.try_attack()
			await physics_frame
			guard3 += 1
		_check(not is_instance_valid(wolf), "Wolf stirbt nach Angriffen")

	# --- Drop: Item spawnen + einsammeln ---
	_check(main_node != null, "Main-Szene erreichbar für Drops")
	if main_node != null and main_node.has_method("spawn_drop"):
		main_node.spawn_drop("potion", player.global_position + Vector2(10, 0))
		await physics_frame
		await physics_frame
		var potions: int = player.item_count("potion")
		_check(potions >= 1, "Heiltrank-Drop eingesammelt (Anzahl: %d)" % potions)
		# Trank benutzen: HP vorher senken, dann heilen
		player.hp = 50
		var healed: bool = player.use_potion()
		_check(healed, "Heiltrank benutzbar")
		_check(player.hp == 80, "Heiltrank heilt +30 HP (50 -> %d)" % player.hp)
		_check(player.item_count("potion") == potions - 1, "Heiltrank verbraucht (Anzahl: %d)" % player.item_count("potion"))

	# --- Inventar: Splitter + Erz direkt hinzufügen ---
	player.add_item("shard", 3)
	player.add_item("ore", 2)
	_check(player.item_count("shard") == 3, "Schatten-Splitter im Inventar: 3")
	_check(player.item_count("ore") == 2, "Schatten-Erz im Inventar: 2")

	# ===== MINIMAP (Benny: Ja) =====
	var minimap: ShadowMinimap = main_node.get_node("UI/Minimap") as ShadowMinimap
	_check(minimap != null, "Minimap vorhanden (oben rechts)")
	if minimap:
		# Spieler bei (640,600) -> Minimap (200x150): x=80, y=75
		player.global_position = Vector2(640, 600)
		var mm_pos: Vector2 = minimap.map_to_minimap(player.global_position)
		_check(abs(mm_pos.x - 80.0) < 1.0 and abs(mm_pos.y - 75.0) < 1.0, "Spieler-Punkt auf Minimap richtig (%.0f, %.0f)" % [mm_pos.x, mm_pos.y])
		# Kristall bei (1420,600) -> x=177.5, y=75
		var crystal_pos: Vector2 = minimap.map_to_minimap(Vector2(1420, 600))
		_check(abs(crystal_pos.x - 177.5) < 1.0 and abs(crystal_pos.y - 75.0) < 1.0, "Kristall-Punkt auf Minimap richtig (%.0f, %.0f)" % [crystal_pos.x, crystal_pos.y])
		# Minimap-Größe 200x150
		_check(minimap.size.x == 200.0 and minimap.size.y == 150.0, "Minimap-Größe 200x150")

	# ===== SCHADENSZAHLEN (Benny: Ja, gute Idee) =====
	# Direkt spawnen + prüfen, dass die Zahl da ist und sich selbst löscht
	main_node.spawn_damage_number(12, Vector2(700, 600))
	await process_frame
	var dmg_found := false
	for child in main_node.get_children():
		if child is DamageNumber:
			dmg_found = true
			_check(child.text == "-12", "Schadenszahl zeigt '-12' (Text: %s)" % child.text)
			break
	_check(dmg_found, "Schadenszahl gespawnt")
	# 1 Sekunde warten -> Zahl muss sich selbst gelöscht haben
	for i in range(70):
		await physics_frame
	var dmg_gone := true
	for child in main_node.get_children():
		if child is DamageNumber:
			dmg_gone = false
			break
	_check(dmg_gone, "Schadenszahl löscht sich selbst nach 0,8 s")

	# ===== SCHRITT 3: Ideen-Formular + Shop =====
	# --- Ideen: Formular öffnen, Idee speichern, JSON prüfen ---
	Ideas.clear_all()
	_check(Ideas.count() == 0, "Ideen-Liste leer am Anfang")
	var idea: Dictionary = Ideas.save_idea("Brudi", "Neuer Boss", "Ein Schatten-Drache im Wald.", "Neuer Boss")
	_check(idea["title"] == "Neuer Boss", "Idee gespeichert (Titel: %s)" % idea["title"])
	_check(idea["status"] == "Neu", "Ideen-Status = Neu")
	_check(idea["likes"] == 0, "Ideen-Likes = 0")
	_check(Ideas.count() == 1, "Ideen-Anzahl = 1 nach dem Speichern")
	var loaded: Array = Ideas.load_ideas()
	_check(loaded.size() == 1 and loaded[0]["category"] == "Neuer Boss", "Idee aus JSON geladen (Kategorie: Neuer Boss)")
	# --- Shop: Heiltrank kaufen ---
	player.coins = 100
	player.coins_changed.emit(player.coins)
	var potions_before: int = player.item_count("potion")
	# Shop-Kauf direkt über Main aufrufen (wie der Button es tut)
	main_node._buy_item("potion", 10, "Heiltrank")
	_check(player.coins == 90, "Shop: Münzen abgezogen (100 -> %d)" % player.coins)
	_check(player.item_count("potion") == potions_before + 1, "Shop: Heiltrank erhalten (Anzahl: %d)" % player.item_count("potion"))
	# --- Shop: Nicht genug Münzen -> kein Kauf ---
	player.coins = 5
	var sword_dmg_before: int = player.attack_damage
	main_node._buy_item("sword", 50, "Schwert-Upgrade")
	_check(player.coins == 5, "Shop: Kein Kauf ohne genug Münzen (Münzen: %d)" % player.coins)
	_check(player.attack_damage == sword_dmg_before, "Shop: Kein Schaden-Upgrade ohne Kauf")
	# --- Shop: Schwert kaufen mit genug Münzen ---
	player.coins = 100
	main_node._buy_item("sword", 50, "Schwert-Upgrade")
	_check(player.attack_damage == sword_dmg_before + 3, "Shop: Schwert-Upgrade +3 Schaden (%d)" % player.attack_damage)
	_check(player.coins == 50, "Shop: Münzen nach Schwert-Kauf (%d)" % player.coins)
	# --- Ideen-Formular: Panel lässt sich öffnen ---
	_check(main_node._ideas_panel != null, "Ideen-Panel vorhanden")
	main_node._toggle_ideas()
	_check(main_node._ideas_panel.visible, "Ideen-Panel öffnet sich")
	main_node._toggle_ideas()
	_check(not main_node._ideas_panel.visible, "Ideen-Panel schliesst sich")
	_check(main_node._shop_panel != null, "Shop-Panel vorhanden")
	main_node._toggle_shop()
	_check(main_node._shop_panel.visible, "Shop-Panel öffnet sich")

	# ===== VERSION 1.1: Welt-Chat =====
	var chat: ShadowChat = main_node.get_node("UI/ChatPanel") as ShadowChat
	_check(chat != null, "Chat-Panel vorhanden")
	if chat:
		# Willkommens-Nachricht ist da (aus _ready)
		_check(chat.has_text("Willkommen"), "Chat zeigt Willkommens-Nachricht")
		# Eigene Nachricht senden
		chat.add_message("Brudi", "Hallo Welt!", Color(0.75, 0.85, 1.0))
		_check(chat.has_text("Hallo Welt!"), "Chat zeigt eigene Nachricht")
		# /hilfe Befehl
		chat._on_send_text("/hilfe")
		_check(chat.has_text("Befehle"), "Chat /hilfe zeigt Hilfe")
		# Unbekannter Befehl
		chat._on_send_text("/falsch")
		_check(chat.has_text("Unbekannter Befehl"), "Chat meldet unbekannten Befehl")
		# System-Nachricht
		chat.add_system("Boss erscheint in 5 Minuten!")
		_check(chat.has_text("Boss erscheint"), "Chat zeigt System-Nachricht")
	# Chat-Panel lässt sich öffnen/schliessen
	main_node._toggle_chat()
	_check(main_node._chat_panel.visible, "Chat-Panel öffnet sich")
	main_node._toggle_chat()
	_check(not main_node._chat_panel.visible, "Chat-Panel schliesst sich")

	# ===== ERFOLGE + TITEL (Benny: Ja) =====
	Achievements.clear_all()
	var ach := Achievements.new()
	_check(ach.active_title.is_empty(), "Erfolge: Kein Titel am Anfang")
	_check(ach.stats["crystals"] == 0, "Erfolge: Kristall-Zähler = 0")
	# 9 Kristalle -> noch kein Erfolg
	var newly: Array = ach.record("crystals", 9)
	_check(newly.is_empty(), "Erfolge: 9/10 Kristalle = noch kein Erfolg")
	_check(ach.progress(Achievements.DEFS[0]) == 9, "Erfolge: Fortschritt 9/10")
	# 10. Kristall -> Erfolg + Titel
	newly = ach.record("crystals", 1)
	_check(newly.size() == 1 and newly[0]["id"] == "crystal10", "Erfolge: Kristall-Zerstörer freigeschaltet")
	_check(ach.active_title == "Kristall-Zerstörer", "Erfolge: Titel = Kristall-Zerstörer")
	_check(ach.is_unlocked("crystal10"), "Erfolge: crystal10 als freigeschaltet markiert")
	# Nochmal recorden -> kein doppelter Erfolg
	newly = ach.record("crystals", 5)
	_check(newly.is_empty(), "Erfolge: Kein doppelter Erfolg")
	# Level-Erfolg
	newly = ach.set_level(10)
	_check(newly.size() == 1 and newly[0]["id"] == "level10", "Erfolge: Schatten-Held (Level 10) freigeschaltet")
	# Titel wechseln
	ach.equip_title("Wolf-Jäger")
	_check(ach.active_title == "Wolf-Jäger", "Erfolge: Titel wechseln geht")
	# Speichern + neu laden
	ach.save_data()
	var ach2 := Achievements.new()
	_check(ach2.is_unlocked("crystal10"), "Erfolge: Freischaltung bleibt nach Neuladen")
	_check(ach2.active_title == "Wolf-Jäger", "Erfolge: Titel bleibt nach Neuladen")
	# Chat zeigt Titel vor dem Namen
	var chat2: ShadowChat = main_node.get_node("UI/ChatPanel") as ShadowChat
	chat2.player_title = "Kristall-Zerstörer"
	chat2._on_send_text("Test mit Titel")
	_check(chat2.has_text("[Kristall-Zerstörer] Brudi"), "Chat zeigt Titel vor dem Namen")
	# Erfolge-Panel lässt sich öffnen
	_check(main_node._ach_panel != null, "Erfolge-Panel vorhanden")
	main_node._toggle_achievements()
	_check(main_node._ach_panel.visible, "Erfolge-Panel öffnet sich")

	# ===== SCHATTEN-HÖHLE (Benny: Ja, Höhle statt Turm) =====
	_check(not main_node._cave_mode, "Höhle: Am Anfang nicht im Höhlen-Modus")
	_check(main_node._depth_label != null, "Höhle: Tiefen-Label vorhanden")
	# Höhle betreten
	main_node._enter_cave()
	_check(main_node._cave_mode, "Höhle: Höhlen-Modus aktiv")
	_check(main_node._cave_depth == 1, "Höhle: Tiefe = 1")
	_check(main_node._depth_label.visible, "Höhle: Tiefen-Label sichtbar")
	_check(main_node._cave_enemies.size() >= 4, "Höhle: Gegner auf Etage 1 gespawnt (%d)" % main_node._cave_enemies.size())
	# Gegner auf Etage 1 haben normale Werte (Tiefe 1 = kein Multiplikator)
	var cave_enemy = main_node._cave_enemies[0]
	_check(cave_enemy.max_hp >= 30, "Höhle: Gegner-HP auf Tiefe 1 (>= 30, ist %d)" % cave_enemy.max_hp)
	# Etage säubern -> Treppe erscheint
	for e in main_node._cave_enemies.duplicate():
		if is_instance_valid(e):
			e.take_damage(99999, player)
	await process_frame
	await process_frame
	_check(main_node._stairs_sprite != null, "Höhle: Treppe erscheint nach gesäuberter Etage")
	# Eine Etage tiefer
	var depth_before: int = main_node._cave_depth
	main_node._descend()
	_check(main_node._cave_depth == depth_before + 1, "Höhle: Tiefe steigt auf %d" % main_node._cave_depth)
	_check(main_node._cave_enemies.size() >= 4, "Höhle: Neue Gegner auf Tiefe 2 (%d)" % main_node._cave_enemies.size())
	# Tiefe 10: Boss + stärkerer Gegner
	main_node._cave_depth = 9
	main_node._spawn_cave_floor(10)
	var boss_found := false
	for e in main_node._cave_enemies:
		if e.scale.x > 1.5:
			boss_found = true
			_check(e.max_hp > 200, "Höhle: Boss hat viel HP (%d)" % e.max_hp)
			break
	_check(boss_found, "Höhle: Boss auf Tiefe 10 vorhanden")
	# Höhle verlassen -> Dorf zurück
	main_node._leave_cave()
	_check(not main_node._cave_mode, "Höhle: Zurück im Dorf (Modus aus)")
	_check(not main_node._depth_label.visible, "Höhle: Tiefen-Label versteckt")
	_check(main_node._cave_enemies.is_empty(), "Höhle: Keine Höhlen-Gegner mehr")

	# ===== SCHATTEN-BOSS alle 30 Minuten (Benny: Ja) =====
	_check(main_node._boss == null, "Boss: Am Anfang kein Boss")
	_check(not main_node._boss_bar.visible, "Boss: Boss-Balken am Anfang versteckt")
	# Boss direkt spawnen (Test wartet keine 30 Min)
	main_node._spawn_boss()
	_check(main_node._boss != null, "Boss: Schatten-Riese gespawnt")
	_check(main_node._boss.max_hp >= 300, "Boss: Viel HP (%d)" % main_node._boss.max_hp)
	_check(main_node._boss.exp_reward >= 100, "Boss: Viel EXP (%d)" % main_node._boss.exp_reward)
	_check(main_node._boss_bar.visible, "Boss: Boss-Balken sichtbar")
	_check(main_node._boss_bar.max_value == main_node._boss.max_hp, "Boss: Balken-Max = Boss-HP")
	# Boss schaden -> Balken aktualisiert sich (über _process)
	main_node._boss.take_damage(50, player)
	await process_frame
	await process_frame
	_check(main_node._boss_bar.value == main_node._boss.hp, "Boss: Balken zeigt aktuelle HP (%d)" % main_node._boss.hp)
	# Boss besiegen -> Timer zurück, Balken weg
	main_node._boss.take_damage(99999, player)
	await process_frame
	await process_frame
	_check(main_node._boss == null, "Boss: Nach Tod kein Boss mehr")
	_check(not main_node._boss_bar.visible, "Boss: Balken nach Tod versteckt")
	_check(main_node._boss_timer < 1.0, "Boss: Timer zurückgesetzt")

	# ===== BOSS-DROP: Schatten-Herz (Quest-Item) =====
	_check(ShadowItem.display_name("heart") == "Schatten-Herz", "Herz: Item-Name = Schatten-Herz")
	main_node._spawn_boss()
	var boss2 = main_node._boss
	_check(boss2.drop_heart_chance >= 1.0, "Herz: Boss droppt Schatten-Herz garantiert")
	# Herz einsammeln (direkt über add_item, wie beim Aufheben)
	var hearts_before: int = player.item_count("heart")
	player.add_item("heart", 1)
	_check(player.item_count("heart") == hearts_before + 1, "Herz: Im Inventar (%d)" % player.item_count("heart"))
	main_node._boss.take_damage(99999, player)
	await process_frame

	# ===== 4 KLASSEN (Benny: Ja) =====
	GameClasses.clear()
	# Saubere Basis-Stats: Level 1 + Waffe ohne Max-HP/Schaden-Bonus (sonst verfälscht Ausrüstung die Werte)
	player.level = 1
	player.exp = 0
	player.equipment = {"weapon": {"name": "Schatten-Schwert", "bonuses": [{"id": "crit", "value": 5}]}}
	player._apply_equipment_stats()
	_check(GameClasses.load_class_id().is_empty(), "Klassen: Am Anfang keine Klasse gespeichert")
	# Krieger
	main_node._apply_class("krieger")
	_check(player.class_id == "krieger", "Klassen: Krieger gewählt")
	_check(player.max_hp == 120 and player.attack_damage == 14, "Klassen: Krieger-Stats (HP 120, DMG 14)")
	_check(GameClasses.load_class_id() == "krieger", "Klassen: Krieger gespeichert")
	# Klinge (schnell, weniger HP)
	main_node._apply_class("klinge")
	_check(player.max_hp == 90 and player.speed == 260.0, "Klassen: Klinge-Stats (HP 90, Speed 260)")
	_check(player.attack_cooldown == 0.30, "Klassen: Klinge-Cooldown 0.30")
	# Magier (Fernkampf)
	main_node._apply_class("magier")
	_check(player.attack_range == 200.0 and player.attack_damage == 22, "Klassen: Magier-Stats (Range 200, DMG 22)")
	# Heiler
	main_node._apply_class("heiler")
	_check(player.max_hp == 100 and player.attack_damage == 10, "Klassen: Heiler-Stats (HP 100, DMG 10)")
	# Skills (BALANCE: PvM + PvP, alles skaliert, kein hartes Unverwundbar)
	# Für saubere Werte: Level auf 1 + Ausrüstung ohne Max-HP-Bonus zurücksetzen
	player.level = 1
	player.exp = 0
	player.equipment = {"weapon": {"name": "Schatten-Schwert", "bonuses": [{"id": "crit", "value": 5}]}}
	player._apply_equipment_stats()
	# Heiler: Heilung skaliert (Level 1, Max-HP 100): 30+5+25 = 60
	main_node._apply_class("heiler")
	player.hp = 30
	_check(player.use_skill(), "Skill: Heiler-Heilung auslösbar")
	_check(player.hp == 90, "Skill: Heiler heilt skaliert (30 -> %d, erwartet 90)" % player.hp)
	_check(not player.use_skill(), "Skill: Cooldown blockt zweiten Skill")
	# Krieger-Schild: 60% weniger Schaden (NICHT unverwundbar — PvP-Balance)
	main_node._apply_class("krieger")
	_check(player.use_skill(), "Skill: Krieger-Schild auslösbar")
	var hp_before: int = player.hp
	player.take_damage(50, null)
	_check(player.hp == hp_before - 20, "Skill: Schild reduziert Schaden um 60%% (50 -> 20 Schaden, HP %d)" % player.hp)
	# Klinge: +60% Tempo (Cooldown / 1.6)
	main_node._apply_class("klinge")
	_check(player.use_skill(), "Skill: Klinge-Blitz auslösbar")
	player.try_attack()
	_check(player._attack_timer > 0.0 and player._attack_timer <= 0.30 * 0.625 + 0.01, "Skill: Klinge-Tempo verkürzt Cooldown (%.3f)" % player._attack_timer)
	# Magier-Blitz: Schaden skaliert (Level 1, DMG 22): 20+3+22 = 45
	main_node._apply_class("magier")
	var wolf2 = null
	for node in main_node.get_tree().get_nodes_in_group("attackable"):
		if node is ShadowEnemy and node.max_hp == 55:
			wolf2 = node
			break
	if wolf2:
		player.position = wolf2.global_position + Vector2(50, 0)
		var wolf_hp: int = wolf2.hp
		# Erwarteter Schaden: (20 + Level*3 + Angriff) * (1 + Monster-Bonus)
		var base_dmg: int = 20 + player.level * 3 + player.attack_damage
		var mon_bonus: int = Bonuses.total(player.get_all_bonuses(), "monster_dmg")
		var expected_dmg: int = int(round(float(base_dmg) * (1.0 + float(mon_bonus) / 100.0)))
		_check(player.use_skill(), "Skill: Magier-Blitz auslösbar")
		_check(wolf2.hp == wolf_hp - expected_dmg, "Skill: Magier-Blitz skaliert (Wolf HP %d -> %d, erwartet -%d)" % [wolf_hp, wolf2.hp, expected_dmg])
	else:
		_check(false, "Skill: Kein Wolf für Magier-Test gefunden")
	# Skill-Button zeigt Skill-Namen
	_check(main_node._skill_button.text == "Schatten-Blitz", "Klassen: Skill-Button zeigt Skill-Namen")

	# ===== BONUS-SYSTEM PvM/PvP (Metin2-Konzept, eigene Namen) =====
	# Bonus-Definitionen vorhanden
	_check(Bonuses.DEFS.has("monster_dmg"), "Boni: Monster-Bonus definiert (PvM)")
	_check(Bonuses.DEFS.has("duel_dmg"), "Boni: Duell-Bonus definiert (PvP)")
	_check(Bonuses.DEFS.has("duel_def"), "Boni: Duell-Abwehr definiert (PvP)")
	_check(Bonuses.DEFS["monster_dmg"]["kind"] == "pvm", "Boni: Monster-Bonus ist PvM")
	_check(Bonuses.DEFS["duel_dmg"]["kind"] == "pvp", "Boni: Duell-Bonus ist PvP")
	# Start-Ausrüstung: Schatten-Schwert mit 1 Bonus
	_check(player.equipment.has("weapon"), "Boni: Start-Waffe (Schatten-Schwert) vorhanden")
	_check(player.equipment["weapon"].get("bonuses", []).size() >= 1, "Boni: Waffe hat mindestens 1 Bonus")
	# Bonus-Berechnung PvM: 20% Monster-Bonus auf 100 Schaden = 120
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var test_boni: Array = [{"id": "monster_dmg", "value": 20}]
	var res: Array = Bonuses.calc_damage(100, test_boni, false, false, rng)
	_check(int(res[0]) == 120, "Boni: Monster-Bonus +20%% auf 100 = %d (erwartet 120)" % int(res[0]))
	# PvP: 20% Duell-Bonus auf 100 = 120 (vor PvP-Multiplikator)
	res = Bonuses.calc_damage(100, [{"id": "duel_dmg", "value": 20}], true, false, rng)
	_check(int(res[0]) == 120, "Boni: Duell-Bonus +20%% auf 100 = %d (erwartet 120)" % int(res[0]))
	# Boss-Bonus: Monster 20% + Boss 25% auf 100 = 100*1.2*1.25 = 150
	res = Bonuses.calc_damage(100, [{"id": "monster_dmg", "value": 20}, {"id": "boss_dmg", "value": 25}], false, true, rng)
	_check(int(res[0]) == 150, "Boni: Monster+Boss auf 100 = %d (erwartet 150)" % int(res[0]))
	# Krit: 100% Krit-Chance = immer 2x Schaden
	res = Bonuses.calc_damage(100, [{"id": "crit", "value": 100}], false, false, rng)
	_check(int(res[0]) == 200 and bool(res[1]), "Boni: Krit 100%% = 200 Schaden + Krit-Flag")
	# Ausrüstung kaufen (Rüstung) + Bonus ändern
	player.coins = 500
	main_node._buy_equipment("armor", "Schatten-Rüstung", 100, false)
	_check(player.equipment.has("armor"), "Boni: Rüstung gekauft")
	_check(player.equipment["armor"]["bonuses"].size() == 2, "Boni: Rüstung hat 2 Boni")
	_check(player.coins == 400, "Boni: Rüstung kostet 100 Münzen (%d übrig)" % player.coins)
	# Bonus ändern (50 Münzen)
	var old_bonus: Dictionary = player.equipment["armor"]["bonuses"][0]
	main_node._reroll_bonus("armor")
	_check(player.coins == 350, "Boni: Bonus ändern kostet 50 Münzen (%d übrig)" % player.coins)
	_check(player.equipment["armor"]["bonuses"].size() == 2, "Boni: Nach Neu-Würfeln immer noch 2 Boni")
	# Duell-Abwehr: Schaden von Spielern wird reduziert
	# (Schild-Timer zurücksetzen, sonst verfälscht der Krieger-Schild den Test)
	player._shield_timer = 0.0
	player._skill_timer = 0.0
	player.equipment["armor"]["bonuses"] = [{"id": "duel_def", "value": 15}]
	player.hp = 100
	var other := ShadowPlayer.new()
	other.class_id = "krieger"
	main_node.add_child(other)  # in den Baum, damit _ready läuft (Gruppe "player")
	_check(other.is_in_group("player"), "Boni: Test-Gegner ist in Gruppe 'player'")
	_check(Bonuses.total(player.get_all_bonuses(), "duel_def") == 15, "Boni: Duell-Abwehr gesamt = 15 (ist %d)" % Bonuses.total(player.get_all_bonuses(), "duel_def"))
	player.take_damage(100, other)
	_check(player.hp == 15, "Boni: Duell-Abwehr -15%% auf 100 Schaden (HP 100 -> %d, erwartet 15)" % player.hp)
	other.queue_free()
	# Ausrüstungs-Panel lässt sich öffnen
	_check(main_node._equip_panel != null, "Boni: Ausrüstungs-Panel vorhanden")
	main_node._toggle_equipment()
	_check(main_node._equip_panel.visible, "Boni: Ausrüstungs-Panel öffnet sich")

	# ===== SCHATTEN-ARENA: Handelsmap, offenes PvP, außer im Shop =====
	# Shop-Zone: Rechteck um das Handelszelt (Norden, Mitte)
	_check(main_node.is_in_shop_zone(Vector2(800, 190)), "Arena: Shop-Zelt ist in der Shop-Zone")
	_check(main_node.is_in_shop_zone(Vector2(700, 150)), "Arena: Punkt in der Shop-Zone erkannt")
	_check(not main_node.is_in_shop_zone(Vector2(800, 700)), "Arena: Arena-Mitte ist NICHT in der Shop-Zone")
	_check(not main_node.is_in_shop_zone(Vector2(100, 100)), "Arena: Dorf-Ecke ist NICHT in der Shop-Zone")
	# Arena betreten
	main_node._enter_arena()
	_check(main_node._arena_mode, "Arena: Arena-Modus aktiv nach Betreten")
	_check(main_node._rivals.size() == 3, "Arena: 3 Rivalen gespawnt (%d)" % main_node._rivals.size())
	# Rivalen: verschiedene Klassen, in Gruppen "player" + "attackable" (PvP)
	var rival_classes: Array = []
	for r in main_node._rivals:
		rival_classes.append(r.class_id)
		_check(r.is_in_group("player"), "Arena: Rivale ist in Gruppe 'player' (PvP)")
		_check(r.is_in_group("attackable"), "Arena: Rivale ist in Gruppe 'attackable' (angreifbar)")
	_check(rival_classes.has("krieger") and rival_classes.has("magier") and rival_classes.has("klinge"), "Arena: Rivalen sind 3 verschiedene Klassen")
	# PvP-Kampf: Spieler kann Rivalen angreifen (Duell-Bonus + 50% PvP)
	var rival0 = main_node._rivals[0]
	var rival_hp: int = rival0.hp
	player.position = rival0.global_position + Vector2(50, 0)
	player._attack_timer = 0.0  # Cooldown zurücksetzen, sonst greift er nicht an
	player.try_attack()
	_check(rival0.hp < rival_hp, "Arena: Spieler trifft Rivalen im PvP (HP %d -> %d)" % [rival_hp, rival0.hp])
	# Im Shop kein Kampf: Spieler im Shop kann nicht angreifen
	player.position = Vector2(800, 190)
	var rival_hp2: int = rival0.hp
	rival0.global_position = Vector2(800, 250)
	player.try_attack()
	_check(rival0.hp == rival_hp2, "Arena: Im Shop kein Kampf (Rivalen-HP bleibt %d)" % rival0.hp)
	# Rivalen jagen nicht in den Shop (stehen still, wenn Spieler im Shop ist)
	_check(main_node.is_in_shop_zone(player.global_position), "Arena: Spieler steht in der Shop-Zone")
	# Handel: Item verkaufen (Splitter) — erst Bestand leeren, damit der Test exakt ist
	player.inventory["shard"] = 0
	player.add_item("shard", 3)
	var coins_before: int = player.coins
	# Münz-Bonus aus der Ausrüstung beeinflusst den Verkauf — Erwartung mit Bonus rechnen
	var coin_bonus: int = Bonuses.total(player.get_all_bonuses(), "coins")
	var expected_gain: int = int(round(15.0 * (1.0 + float(coin_bonus) / 100.0)))
	main_node._sell_item("shard", 5)
	_check(player.item_count("shard") == 0, "Handel: Splitter verkauft (0 übrig)")
	_check(player.coins == coins_before + expected_gain, "Handel: 3 Splitter = +%d Münzen (%d -> %d, Münz-Bonus %d%%)" % [expected_gain, coins_before, player.coins, coin_bonus])
	# Duell-Trank kaufen
	coins_before = player.coins
	main_node._buy_duel_potion()
	_check(player.coins == coins_before - 15, "Handel: Duell-Trank kostet 15 Münzen")
	_check(player.item_count("potion") >= 1, "Handel: Duell-Trank in der Tasche")
	# Arena verlassen: Rivalen weg, Dorf zurück
	main_node._leave_arena()
	_check(not main_node._arena_mode, "Arena: Arena-Modus aus nach Verlassen")
	_check(main_node._rivals.is_empty(), "Arena: Rivalen entfernt nach Verlassen")

	# ===== QUESTS (Haupt-Questreihe + Tagesquests) =====
	# Quest-Definitionen vorhanden
	_check(Quests.DEFS.has("herz1"), "Quests: Hauptquest 'Das erste Herz' definiert")
	_check(Quests.DEFS.has("herz2"), "Quests: Hauptquest 'Herz-Jäger' definiert")
	_check(Quests.DEFS.has("daily_rival"), "Quests: Tagesquest 'Rivalen-Jäger' definiert")
	_check(Quests.DEFS["herz2"]["needs"] == "herz1", "Quests: Herz-Jäger braucht 'Das erste Herz'")
	# Quest 1: Herz sammeln (Boss-Drop) — Fortschritt per record
	main_node._quests.clear_all()
	_check(not main_node._quests.is_unlocked("herz2"), "Quests: Herz-Jäger gesperrt bis Herz 1 abgeholt")
	var finished: Array = main_node._quests.record("heart", 1)
	_check(finished.has("herz1"), "Quests: 1 Herz = 'Das erste Herz' fertig")
	_check(main_node._quests.is_done("herz1"), "Quests: Herz 1 ist fertig (1/1)")
	# Belohnung abholen (50 Münzen)
	var coins_q: int = player.coins
	var def_q: Dictionary = main_node._quests.claim("herz1")
	_check(not def_q.is_empty(), "Quests: Herz 1 lässt sich abholen")
	_check(main_node._quests.is_claimed("herz1"), "Quests: Herz 1 als abgeholt markiert")
	_check(main_node._quests.is_unlocked("herz2"), "Quests: Herz-Jäger jetzt frei")
	var coin_b: int = Bonuses.total(player.get_all_bonuses(), "coins")
	var expected_q: int = int(round(50.0 * (1.0 + float(coin_b) / 100.0)))
	player.add_coins(int(def_q["reward_coins"]))
	_check(player.coins == coins_q + expected_q, "Quests: Herz 1 gibt +%d Münzen (%d -> %d, Münz-Bonus %d%%)" % [expected_q, coins_q, player.coins, coin_b])
	# Quest 2: 3 Herzen — Fortschritt 2/3, dann 3/3
	main_node._quests.record("heart", 2)
	_check(main_node._quests.progress("herz2") == 2, "Quests: Herz-Jäger Fortschritt 2/3")
	main_node._quests.record("heart", 1)
	_check(main_node._quests.is_done("herz2"), "Quests: Herz-Jäger fertig (3/3)")
	# Belohnung abholen: 200 Münzen + Herz-Amulett (Duell-Bonus +15%)
	coins_q = player.coins
	var coin_b2: int = Bonuses.total(player.get_all_bonuses(), "coins")
	var expected_q2: int = int(round(200.0 * (1.0 + float(coin_b2) / 100.0)))
	main_node._claim_quest("herz2")
	_check(player.coins == coins_q + expected_q2, "Quests: Herz-Jäger gibt +%d Münzen (Münz-Bonus %d%%)" % [expected_q2, coin_b2])
	_check(player.equipment.has("amulet"), "Quests: Herz-Amulett ausgerüstet")
	_check(player.equipment["amulet"]["name"] == "Herz-Amulett", "Quests: Amulett heißt Herz-Amulett")
	_check(Bonuses.total(player.get_all_bonuses(), "duel_dmg") >= 15, "Quests: Herz-Amulett gibt Duell-Bonus +15%")
	# Tagesquest: Rivalen besiegen (5) — Fortschritt über Arena-Event
	main_node._quests.record("rival", 5)
	_check(main_node._quests.is_done("daily_rival"), "Quests: Tagesquest Rivalen-Jäger fertig (5/5)")
	_check(main_node._quests.is_done("arena1") or not main_node._quests.is_unlocked("arena1"), "Quests: Arena-Kämpfer braucht Herz-Jäger (Status ok)")
	# Quest-Panel lässt sich öffnen
	_check(main_node._quest_panel != null, "Quests: Quest-Panel vorhanden")
	main_node._toggle_quests()
	_check(main_node._quest_panel.visible, "Quests: Quest-Panel öffnet sich")

	# ===== WERKBANK & ALCHEMIE =====
	_check(Crafting.RECIPES.has("potion"), "Werkbank: Heiltrank-Rezept definiert")
	_check(Crafting.RECIPES.has("strong_potion"), "Werkbank: Starker-Heiltrank-Rezept definiert")
	_check(Crafting.RECIPES.has("blade"), "Werkbank: Schatten-Klinge-Rezept definiert")
	_check(Crafting.RECIPES.has("stone"), "Werkbank: Schutz-Stein-Rezept definiert")
	# Heiltrank brauen: 3 Splitter -> 1 Heiltrank
	player.inventory["shard"] = 3
	player.inventory["potion"] = 0
	_check(Crafting.can_craft(player.inventory, "potion"), "Werkbank: 3 Splitter reichen für Heiltrank")
	main_node._craft("potion")
	_check(player.item_count("potion") == 1, "Werkbank: Heiltrank hergestellt (1 in der Tasche)")
	_check(player.item_count("shard") == 0, "Werkbank: 3 Splitter verbraucht")
	# Starker Heiltrank: 2 Erz + 1 Splitter -> +60 HP Trank
	player.inventory["ore"] = 2
	player.inventory["shard"] = 1
	main_node._craft("strong_potion")
	_check(player.item_count("strong_potion") == 1, "Werkbank: Starker Heiltrank hergestellt")
	# Starker Heiltrank heilt +60 HP (TRANK-Button nimmt ihn zuerst)
	player.hp = 10
	_check(player.use_potion(), "Werkbank: Starker Heiltrank benutzbar")
	_check(player.hp == 70, "Werkbank: Starker Heiltrank heilt +60 HP (10 -> %d)" % player.hp)
	# Schatten-Klinge schmieden: 5 Erz + 10 Splitter -> Waffe mit 2 Boni
	player.inventory["ore"] = 5
	player.inventory["shard"] = 10
	main_node._craft("blade")
	_check(player.equipment["weapon"]["name"] == "Schatten-Klinge", "Werkbank: Schatten-Klinge geschmiedet")
	_check(player.equipment["weapon"]["bonuses"].size() == 2, "Werkbank: Schatten-Klinge hat 2 Boni")
	# Werkbank-Panel öffnet sich
	main_node._toggle_workbench()
	_check(main_node._workbench_panel.visible, "Werkbank: Panel öffnet sich")

	# ===== SPEZIAL-ATTACKEN (Skill 2, ab Level 5) =====
	_check(GameClasses.get_def("krieger").has("skill2_name"), "Spezial: Krieger hat 2. Skill")
	_check(GameClasses.get_def("krieger")["skill2_min_level"] == 5, "Spezial: 2. Skill ab Level 5")
	# Unter Level 5 gesperrt
	player.level = 1
	_check(not player.skill2_ready(), "Spezial: Unter Level 5 gesperrt")
	# Ab Level 5: Magier Schatten-Feuer trifft Ziel (300 px)
	player.level = 5
	main_node._apply_class("magier")
	var slime3 = main_node.get_tree().get_first_node_in_group("attackable")
	if slime3 and slime3 is ShadowEnemy:
		player.position = slime3.global_position + Vector2(50, 0)
		var s3_hp: int = slime3.hp
		_check(player.use_skill2(), "Spezial: Magier Schatten-Feuer auslösbar (Level 5)")
		_check(slime3.hp < s3_hp, "Spezial: Schatten-Feuer trifft Gegner (HP %d -> %d)" % [s3_hp, slime3.hp])
		_check(not player.use_skill2(), "Spezial: Cooldown blockt zweiten Spezial-Skill")
	# Krieger Schatten-Schlag (AoE)
	player.level = 5
	main_node._apply_class("krieger")
	_check(player.use_skill2(), "Spezial: Krieger Schatten-Schlag auslösbar")
	# Heiler Heil-Kreis (heilt über Zeit)
	main_node._apply_class("heiler")
	player.hp = 10
	_check(player.use_skill2(), "Spezial: Heiler Heil-Kreis auslösbar")
	_check(player._heal_timer > 0.0, "Spezial: Heil-Kreis-Timer läuft")

	# ===== MOUNT (Reiter-Quest, ab Level 20) =====
	_check(not player.has_mount, "Mount: Am Anfang kein Mount")
	player.set_mount(true)
	_check(player.has_mount, "Mount: Schatten-Wolf erhalten")
	_check(player._mount_sprite != null, "Mount: Wolf-Sprite hinter dem Spieler")
	# Mount-Quest: Story 5 braucht Level 20 + Story 4
	_check(Quests.DEFS["story5"]["min_level"] == 20, "Mount: Reiter-Quest ab Level 20")
	_check(Quests.DEFS["story5"]["reward_item"] == "mount", "Mount: Story 5 belohnt mit Mount")

	# ===== HAUPTSTORY (Lvl 1–99) =====
	_check(Quests.DEFS.has("story1") and Quests.DEFS.has("story10"), "Story: 10 Hauptstory-Quests definiert")
	_check(Quests.DEFS["story10"]["min_level"] == 90, "Story: Finale ab Level 90")
	_check(Quests.DEFS["story10"]["reward_coins"] == 500, "Story: Story 10 gibt +500 Münzen (Zwischenquest)")
	_check(Quests.DEFS["story10"]["reward_coins"] == 500, "Story: Finale gibt +500 Münzen")
	# Story-Kette: story2 braucht story1
	_check(Quests.DEFS["story2"]["needs"] == "story1", "Story: Kette story2 braucht story1")
	# Level-Sperre: story10 erst ab Level 90 freigeschaltet
	main_node._quests.clear_all()
	player.level = 1
	_check(not main_node._quests.is_unlocked("story10", player.level), "Story: Finale gesperrt unter Level 90")

	# ===== NEBENQUESTS (kategorisiert) =====
	_check(Quests.DEFS["side_weapon1"]["category"] == "Waffen", "Nebenquests: Waffen-Kategorie")
	_check(Quests.DEFS["side_armor1"]["category"] == "Rüstung", "Nebenquests: Rüstungs-Kategorie")
	_check(Quests.DEFS["side_improve1"]["category"] == "Verbessern", "Nebenquests: Verbessern-Kategorie")
	_check(Quests.DEFS["side_skill1"]["category"] == "Fähigkeiten", "Nebenquests: Fähigkeiten-Kategorie")
	# Nebenquest: Schmieden (craft) — 1x herstellen = fertig
	main_node._quests.clear_all()
	main_node._quests.record("craft", 1)
	_check(main_node._quests.is_done("side_weapon1"), "Nebenquests: Schmieden-Quest fertig nach 1x Herstellen")
	# Nebenquest: Skill benutzen (20x)
	main_node._quests.record("skill_use", 20)
	_check(main_node._quests.is_done("side_skill1"), "Nebenquests: Skill-Meister fertig nach 20x Skill")

	# ===== ITEM-SHOP (Echtgeld) + SCHLÜSSEL =====
	_check(main_node.ITEMSHOP_ITEMS.size() >= 5, "Item-Shop: Mindestens 5 Echtgeld-Items im Katalog")
	# Schlüssel einlösen: 1 Schlüssel -> 1 Item gratis (1000 Münzen)
	player.inventory["shop_key"] = 1
	var coins_is: int = player.coins
	var coin_b3: int = Bonuses.total(player.get_all_bonuses(), "coins")
	var expected_is: int = int(round(1000.0 * (1.0 + float(coin_b3) / 100.0)))
	main_node._redeem_with_key({"id": "coins_small", "name": "1000 Schatten-Münzen", "price": "1,99 €", "desc": "", "reward_coins": 1000, "reward_item": ""})
	_check(player.item_count("shop_key") == 0, "Item-Shop: Schlüssel nach Einlösen verbraucht")
	_check(player.coins == coins_is + expected_is, "Item-Shop: 1000 Münzen gratis mit Schlüssel (+%d)" % expected_is)
	# Item-Shop-Panel öffnet sich
	main_node._toggle_itemshop()
	_check(main_node._itemshop_panel.visible, "Item-Shop: Panel öffnet sich")

	# ===== GILDEN-SYSTEM =====
	# Gilde zurücksetzen (aus Vortest), dann neu gründen
	main_node._guilds.clear_all()
	_check(not main_node._guilds.has_guild(), "Gilde: Am Anfang keine Gilde")
	# Gründen kostet 100 Münzen — erst genug Münzen geben
	player.coins = 150
	player.coins_changed.emit(player.coins)
	main_node._guild_name_input.text = "Schatten-Legion"
	main_node._create_guild()
	_check(main_node._guilds.has_guild(), "Gilde: Gilde gegründet")
	_check(main_node._guilds.guild_name == "Schatten-Legion", "Gilde: Name ist Schatten-Legion")
	_check(player.coins == 50, "Gilde: Gründen kostet 100 Münzen (150 -> %d)" % player.coins)
	_check(main_node._guilds.guild_level == 1, "Gilde: Start-Level 1")
	_check(main_node._guilds.members().size() == 4, "Gilde: 4 Mitglieder (Gründer + 3 NPCs)")
	# Gilden-EXP: Kill = +1, Quest = +10, Boss = +50
	main_node._guild_add_exp(1)
	_check(main_node._guilds.guild_exp == 1, "Gilde: Kill gibt +1 Gilden-EXP")
	main_node._guild_add_exp(99)
	_check(main_node._guilds.guild_level == 2, "Gilde: Level-Up bei 100 EXP (Level %d)" % main_node._guilds.guild_level)
	_check(main_node._guilds.guild_exp == 0, "Gilde: EXP nach Level-Up zurückgesetzt (0)")
	# Gilden-Chat: Nachricht senden + NPC antwortet manchmal
	main_node._guilds.add_chat("Du", "Hallo Gilde!")
	_check(main_node._guilds.chat_lines().size() >= 2, "Gilde: Chat-Nachricht gespeichert")
	var npc_msg: String = main_node._guilds.npc_message()
	_check(":" in npc_msg, "Gilde: NPC-Mitglied schreibt im Chat")
	# Turnier: Nur Sonntag. Heute ist Freitag (11.12.2026) -> nicht verfügbar
	_check(not main_node._guilds.is_sunday(), "Gilde: Heute ist kein Sonntag (11.12.2026 = Freitag)")
	_check(not main_node._guilds.tournament_available(), "Gilde: Turnier heute nicht verfügbar")
	# Turnier-Sieg manuell testen (complete_tournament)
	main_node._guilds.complete_tournament()
	_check(main_node._guilds.tournament_wins == 1, "Gilde: Turnier-Sieg gezählt (1)")
	# Gilden-Panel öffnet sich
	main_node._toggle_guild()
	_check(main_node._guild_panel.visible, "Gilde: Panel öffnet sich")
	_check(main_node._guild_info.text.contains("Schatten-Legion"), "Gilde: Panel zeigt Gilden-Namen")
	# Gilde verlassen
	main_node._leave_guild()
	_check(not main_node._guilds.has_guild(), "Gilde: Nach Verlassen keine Gilde mehr")

	# ===== ADMINISTRATOR (nur Benny) =====
	# Admin zurücksetzen, dann falscher Login -> kein Admin
	main_node._admin.clear_all()
	_check(not main_node._admin.is_admin, "Admin: Am Anfang nicht eingeloggt")
	_check(not main_node._admin.login("Fremder", "FALSCH"), "Admin: Falscher Name/Code wird abgelehnt")
	_check(not main_node._admin.is_admin, "Admin: Nach falschem Login immer noch kein Admin")
	# Richtiger Login: Benny + BRUDI
	_check(main_node._admin.login("Benny", "BRUDI"), "Admin: Login Benny + BRUDI klappt")
	_check(main_node._admin.is_admin, "Admin: Nach Login ist man Admin")
	# Admin-Chat: Bug/Idee an Brudi schreiben, wird gespeichert
	main_node._admin.send_message("Test-Bug: Der Wolf hängt an der Wand fest.")
	_check(main_node._admin.messages().size() >= 2, "Admin: Nachricht + Brudi-Antwort gespeichert")
	var last_msg: Dictionary = main_node._admin.messages()[main_node._admin.messages().size() - 1]
	_check(last_msg.get("from", "") == "Brudi", "Admin: Brudi bestätigt den Erhalt")
	# Admin-Inventar: Alle Items gelistet (mindestens 15)
	_check(Admin.ALL_ITEMS.size() >= 15, "Admin: Alle Items gelistet (%d)" % Admin.ALL_ITEMS.size())
	# Admin gibt sich Items: 10 Splitter
	player.inventory["shard"] = 0
	main_node._admin_give_item({"id": "shard", "name": "Schatten-Splitter", "type": "item", "amount": 10})
	_check(player.item_count("shard") == 10, "Admin: 10 Splitter gegeben (Tasche: %d)" % player.item_count("shard"))
	# Admin gibt sich 1000 Münzen
	var coins_ad: int = player.coins
	main_node._admin_give_item({"id": "coins", "name": "1000 Münzen", "type": "coins", "amount": 1000})
	var coin_b4: int = Bonuses.total(player.get_all_bonuses(), "coins")
	var expected_ad: int = int(round(1000.0 * (1.0 + float(coin_b4) / 100.0)))
	_check(player.coins == coins_ad + expected_ad, "Admin: +1000 Münzen gegeben (+%d)" % expected_ad)
	# Admin gibt sich Level +5
	var lvl_ad: int = player.level
	main_node._admin_give_item({"id": "level", "name": "Level +5", "type": "level", "amount": 5})
	_check(player.level == lvl_ad + 5, "Admin: +5 Level (Level %d -> %d)" % [lvl_ad, player.level])
	# Admin gibt sich Mount
	main_node._admin_give_item({"id": "mount", "name": "Mount", "type": "mount", "amount": 1})
	_check(player.has_mount, "Admin: Mount gegeben")
	# Admin-Panel öffnet sich
	main_node._toggle_admin()
	_check(main_node._admin_panel.visible, "Admin: Panel öffnet sich")
	_check(main_node._admin_status.text.contains("Administrator"), "Admin: Panel zeigt Admin-Status")
	# Ausloggen
	main_node._admin_logout()
	_check(not main_node._admin.is_admin, "Admin: Nach Ausloggen kein Admin mehr")

	# ===== GROSSER KATALOG (55+ Items, wie bei einem großen MMORPG) =====
	_check(EquipmentCatalog.total_count() >= 55, "Katalog: Mindestens 55 Items (%d)" % EquipmentCatalog.total_count())
	_check(EquipmentCatalog.WEAPONS.size() == 20, "Katalog: 20 Waffen (4 Klassen × 5 Stufen)")
	_check(EquipmentCatalog.ARMORS.size() == 10, "Katalog: 10 Rüstungen (Lvl 1–90)")
	_check(EquipmentCatalog.ACCESSORIES.size() == 25, "Katalog: 25 Accessoires (5 Slots × 5 Stufen)")
	_check(EquipmentCatalog.weapons_for_class("krieger").size() == 5, "Katalog: 5 Krieger-Waffen")
	_check(EquipmentCatalog.accessories_for_slot("helmet").size() == 5, "Katalog: 5 Helme")
	# Katalog kaufen: Krieger-Waffe Stufe 2 (Lvl 20, +5 Schaden)
	player.level = 20
	player.coins = 1000
	player.coins_changed.emit(player.coins)
	var w2: Dictionary = EquipmentCatalog.weapons_for_class("krieger")[1]
	_check(w2["name"] == "Schatten-Säbel", "Katalog: Krieger-Stufe-2 ist Schatten-Säbel")
	main_node._buy_catalog_item("weapon", w2)
	_check(player.equipment["weapon"]["name"] == "Schatten-Säbel", "Katalog: Schatten-Säbel ausgerüstet")
	_check(int(player.equipment["weapon"].get("dmg", 0)) == 5, "Katalog: Säbel gibt +5 Schaden")
	_check(player.attack_damage >= 5, "Katalog: Angriffsschaden mit Säbel erhöht (%d)" % player.attack_damage)
	# Katalog kaufen: Rüstung Stufe 3 (Lvl 20, +20 HP)
	var a3: Dictionary = EquipmentCatalog.armors()[2]
	main_node._buy_catalog_item("armor", a3)
	_check(player.equipment["armor"]["name"] == "Schatten-Platte", "Katalog: Schatten-Platte ausgerüstet")
	_check(int(player.equipment["armor"].get("hp", 0)) == 20, "Katalog: Platte gibt +20 HP")
	# Katalog kaufen: Helm (neuer Slot)
	var h1: Dictionary = EquipmentCatalog.accessories_for_slot("helmet")[0]
	main_node._buy_catalog_item("helmet", h1)
	_check(player.equipment.has("helmet"), "Katalog: Helm-Slot neu (Helm ausgerüstet)")
	_check(player.equipment["helmet"]["name"] == "Schatten-Helm", "Katalog: Schatten-Helm ausgerüstet")
	# Katalog: Unter Level gesperrt (Lvl 80 Waffe bei Level 20)
	var w5: Dictionary = EquipmentCatalog.weapons_for_class("krieger")[4]
	var coins_cat: int = player.coins
	main_node._buy_catalog_item("weapon", w5)
	_check(player.equipment["weapon"]["name"] == "Schatten-Säbel", "Katalog: Lvl-80-Waffe bei Level 20 gesperrt")
	_check(player.coins == coins_cat, "Katalog: Gesperrter Kauf kostet nichts")
	# Katalog-Panel öffnet sich
	main_node._toggle_catalog()
	_check(main_node._catalog_panel.visible, "Katalog: Panel öffnet sich")

	# ===== LEVEL 100 + STORY BIS 100 =====
	_check(ShadowPlayer.MAX_LEVEL == 100, "Level: Max-Level ist 100")
	_check(Quests.DEFS.has("story13"), "Story: Finale story13 bis Level 100 definiert")
	_check(Quests.DEFS["story13"]["min_level"] == 100, "Story: Finale ab Level 100")
	_check(Quests.DEFS["story13"]["event"] == "boss", "Story: Finale = 5x Boss besiegen")
	_check(Quests.DEFS["story13"]["reward_item"] == "shop_key", "Story: Finale belohnt mit Schlüssel")
	_check(Quests.DEFS["story13"]["reward_coins"] == 1000, "Story: Finale gibt +1000 Münzen")
	# Level-Cap: Bei Level 100 kein weiteres Level-Up
	player.level = 100
	player.exp = 0
	player.exp_needed = 100 + 99 * 50
	player.gain_exp(99999)
	_check(player.level == 100, "Level: Cap 100 — kein Level-Up über 100 (Level %d)" % player.level)

	# ===== FARM-NEBENQUESTS =====
	_check(Quests.DEFS.has("side_farm1") and Quests.DEFS.has("side_farm6"), "Farmen: 6 Farm-Nebenquests definiert")
	_check(Quests.DEFS["side_farm1"]["category"] == "Farmen", "Farmen: Kategorie Farmen")
	_check(Quests.DEFS["side_farm6"]["target"] == 10, "Farmen: Boss-Jäger = 10x Boss")
	main_node._quests.clear_all()
	main_node._quests.record("shard", 50)
	_check(main_node._quests.is_done("side_farm1"), "Farmen: Splitter-Jäger fertig nach 50 Splittern")

	# ===== ITEM-SHOP ERWEITERT (12 Items) =====
	_check(main_node.ITEMSHOP_ITEMS.size() >= 12, "Item-Shop: Mindestens 12 Echtgeld-Items (%d)" % main_node.ITEMSHOP_ITEMS.size())

	# ===== KRISTALL-WALD (eigene Map) =====
	_check(main_node.FOREST_CRYSTAL_POSITIONS.size() == 5, "Wald: 5 Kristall-Positionen")
	main_node._enter_forest()
	_check(main_node._forest_mode, "Wald: Wald-Modus aktiv nach Betreten")
	_check(main_node._forest_crystals.size() == 5, "Wald: 5 Kristalle im Wald")
	_check(main_node._forest_boss != null and is_instance_valid(main_node._forest_boss), "Wald: Wald-Riese (Boss) gespawnt")
	_check(main_node._forest_boss.scale.x == 2.0, "Wald: Wald-Riese ist groß (Skala 2.0)")
	_check(main_node._forest_boss.drop_heart_chance == 1.0, "Wald: Wald-Riese droppt garantiert ein Herz")
	_check(main_node._forest_merchant_sprite.visible, "Wald: Wald-Händler sichtbar")
	# Wald-Händler: Trank + Splitter kaufen
	player.coins = 100
	player.coins_changed.emit(player.coins)
	var potions_forest: int = player.inventory.get("potion", 0)
	main_node._buy_merchant_item("potion", 10)
	_check(player.inventory.get("potion", 0) == potions_forest + 1, "Wald: Händler verkauft Heiltrank")
	_check(player.coins == 90, "Wald: Heiltrank kostet 10 Münzen (90 übrig)")
	var shards_forest: int = player.inventory.get("shard", 0)
	main_node._buy_merchant_item("shard", 10)
	_check(player.inventory.get("shard", 0) == shards_forest + 1, "Wald: Händler verkauft Splitter")
	# Wald-Händler-Panel öffnet sich
	main_node._toggle_merchant()
	_check(main_node._merchant_panel.visible, "Wald: Händler-Panel öffnet sich")
	main_node._toggle_merchant()
	_check(not main_node._merchant_panel.visible, "Wald: Händler-Panel schließt sich")
	# Wald verlassen: zurück im Dorf
	main_node._leave_forest()
	_check(not main_node._forest_mode, "Wald: Wald-Modus aus nach Verlassen")
	_check(main_node._forest_crystals.is_empty(), "Wald: Kristalle weg nach Verlassen")
	_check(main_node._forest_gate_sprite.visible, "Wald: Wald-Tor wieder sichtbar")

	# ===== UPGRADE +1 BIS +9 =====
	_check(main_node.upgrade_cost(0) == 50, "Upgrade: Kosten +0→+1 = 50 Münzen")
	_check(main_node.upgrade_cost(8) == 450, "Upgrade: Kosten +8→+9 = 450 Münzen")
	_check(main_node.upgrade_chance(0) == 100, "Upgrade: Chance +0→+1 = 100%")
	_check(main_node.upgrade_chance(8) == 40, "Upgrade: Chance +8→+9 = 40%")
	_check(main_node.MAX_UPGRADE == 9, "Upgrade: Max-Stufe ist +9")
	# Waffe +0→+1 (100% Chance, immer Erfolg)
	player.equipment["weapon"] = {"name": "Schatten-Schwert", "bonuses": [{"id": "crit", "value": 5}], "dmg": 0, "upgrade": 0}
	player._apply_equipment_stats()
	var dmg_up: int = player.attack_damage
	player.coins = 500
	player.coins_changed.emit(player.coins)
	main_node._upgrade_item("weapon", false)
	_check(int(player.equipment["weapon"].get("upgrade", 0)) == 1, "Upgrade: Waffe ist jetzt +1")
	_check(player.attack_damage == dmg_up + 2, "Upgrade: +1 gibt +2 Schaden (%d → %d)" % [dmg_up, player.attack_damage])
	_check(player.coins == 450, "Upgrade: +1 kostet 50 Münzen (450 übrig)")
	# Rüstung +0→+1 (100% Chance, immer Erfolg, +5 HP)
	player.equipment["armor"] = {"name": "Schatten-Rüstung", "bonuses": [{"id": "crit", "value": 5}], "hp": 0, "upgrade": 0}
	player._apply_equipment_stats()
	var hp_up: int = player.max_hp
	main_node._upgrade_item("armor", false)
	_check(int(player.equipment["armor"].get("upgrade", 0)) == 1, "Upgrade: Rüstung ist jetzt +1")
	_check(player.max_hp == hp_up + 5, "Upgrade: +1 Rüstung gibt +5 HP (%d → %d)" % [hp_up, player.max_hp])
	# Mit Schutz-Stein: Stein wird verbraucht
	player.inventory["stone"] = 1
	player.inventory_changed.emit(player.inventory)
	main_node._upgrade_item("weapon", true)
	_check(int(player.inventory.get("stone", 0)) == 0, "Upgrade: Schutz-Stein wurde verbraucht")
	_check(int(player.equipment["weapon"].get("upgrade", 0)) == 2, "Upgrade: Waffe mit Stein ist jetzt +2")
	# Max +9: kein weiteres Upgrade
	player.equipment["weapon"]["upgrade"] = 9
	player._apply_equipment_stats()
	var coins_max: int = player.coins
	main_node._upgrade_item("weapon", false)
	_check(int(player.equipment["weapon"].get("upgrade", 0)) == 9, "Upgrade: +9 ist das Maximum (kein +10)")
	_check(player.coins == coins_max, "Upgrade: Max-Upgrade kostet nichts")

	# --- Ergebnis ---
	if _failures.is_empty():
		print("=== ALLE TESTS BESTANDEN ===")
	else:
		print("=== FEHLER: %d Tests fehlgeschlagen: %s ===" % [_failures.size(), ", ".join(_failures)])
	quit(1 if not _failures.is_empty() else 0)
