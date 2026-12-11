extends Node2D
## Shadow-Reich: Brudis Welt - Schritt 1+2: Schatten-Dorf + Kristall-Wald,
## Laufen + Kämpfen + Drops + Inventar.
## Baut das Dorf (Boden, Häuser, Bäume), den Kristall-Wald (Osten, dunkler),
## spawnt Spieler, Schleime, Wölfe und einen Schatten-Kristall.
## Kamera folgt dem Spieler. UI: HP/EXP/Münzen, Joystick links,
## Angriff + Auto-Angriff + Tasche + Trank rechts, Ideen-Button oben rechts.

const MAP_SIZE := Vector2(1600, 1200)
const PLAYER_SCENE := preload("res://scenes/player.tscn")
const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const WOLF_SCENE := preload("res://scenes/wolf.tscn")
const CRYSTAL_SCENE := preload("res://scenes/crystal.tscn")
const ITEM_SCENE := preload("res://scenes/item.tscn")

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
@onready var _bag_button: Button = $UI/BagButton
@onready var _potion_button: Button = $UI/PotionButton
@onready var _ideas_button: Button = $UI/IdeasButton
@onready var _shop_button: Button = $UI/ShopButton
@onready var _chat_button: Button = $UI/ChatButton
@onready var _chat_panel: ShadowChat = $UI/ChatPanel
@onready var _ach_button: Button = $UI/AchButton
@onready var _ach_panel: Panel = $UI/AchPanel
@onready var _ach_list: VBoxContainer = $UI/AchPanel/VBox/AchList
@onready var _ach_close: Button = $UI/AchPanel/VBox/CloseButton

var _achievements := Achievements.new()
var _last_coins := 0
@onready var _inventory_panel: Panel = $UI/InventoryPanel
@onready var _inv_shard: Label = $UI/InventoryPanel/VBox/ShardLabel
@onready var _inv_potion: Label = $UI/InventoryPanel/VBox/PotionLabel
@onready var _inv_ore: Label = $UI/InventoryPanel/VBox/OreLabel
@onready var _inv_close: Button = $UI/InventoryPanel/VBox/CloseButton
# Ideen-Formular
@onready var _ideas_panel: Panel = $UI/IdeasPanel
@onready var _idea_title: LineEdit = $UI/IdeasPanel/VBox/TitleEdit
@onready var _idea_desc: TextEdit = $UI/IdeasPanel/VBox/DescEdit
@onready var _idea_category: OptionButton = $UI/IdeasPanel/VBox/CategoryOption
@onready var _idea_submit: Button = $UI/IdeasPanel/VBox/SubmitButton
@onready var _idea_close: Button = $UI/IdeasPanel/VBox/CloseButton
# Shop
@onready var _shop_panel: Panel = $UI/ShopPanel
@onready var _shop_close: Button = $UI/ShopPanel/VBox/CloseButton
@onready var _buy_potion: Button = $UI/ShopPanel/VBox/PotionRow/BuyPotionButton
@onready var _buy_sword: Button = $UI/ShopPanel/VBox/SwordRow/BuySwordButton
@onready var _buy_stone: Button = $UI/ShopPanel/VBox/StoneRow/BuyStoneButton

# Shop-Preise (Schatten-Münzen, nur In-Game-Währung in Version 1.0)
const PRICE_POTION := 10
const PRICE_SWORD := 50
const PRICE_STONE := 25

func _ready() -> void:
	_build_ground()
	_build_forest()
	_build_decoration()
	_spawn_player()
	_spawn_enemies()
	_spawn_crystal()
	_setup_camera()
	_connect_ui()
	# Gespeicherten Titel im Chat anzeigen
	_chat_panel.player_title = _achievements.active_title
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

func _build_forest() -> void:
	# Kristall-Wald: dunkle Fläche im Osten (x 1120-1600)
	var forest := ColorRect.new()
	forest.color = Color(0.05, 0.16, 0.08, 0.35)
	forest.position = Vector2(1120, 0)
	forest.size = Vector2(480, 1200)
	forest.z_index = -9
	add_child(forest)
	var forest_label := Label.new()
	forest_label.text = "Kristall-Wald"
	forest_label.position = Vector2(1290, 120)
	forest_label.add_theme_font_size_override("font_size", 28)
	forest_label.add_theme_color_override("font_color", Color(0.75, 0.6, 1, 0.9))
	add_child(forest_label)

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
	# Bäume rund ums Dorf
	var tree_positions := [
		Vector2(180, 200), Vector2(300, 140), Vector2(1050, 150),
		Vector2(260, 900), Vector2(140, 560), Vector2(520, 1080),
	]
	for pos in tree_positions:
		_add_obstacle(TREE_TEX, pos, 26.0, 0.9)
	# Dichter Wald im Osten (Kristall-Wald)
	var forest_trees := [
		Vector2(1240, 260), Vector2(1500, 380), Vector2(1480, 820),
		Vector2(1200, 980), Vector2(1340, 1080), Vector2(1560, 200),
		Vector2(1420, 1020), Vector2(1180, 620), Vector2(1560, 620),
		Vector2(1300, 480), Vector2(1480, 1080),
	]
	for pos in forest_trees:
		_add_obstacle(TREE_TEX, pos, 26.0, 1.0)

func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	player.position = Vector2(640, 600)
	add_child(player)
	player.hp_changed.connect(_on_hp_changed)
	player.exp_changed.connect(_on_exp_changed)
	player.level_changed.connect(_on_level_changed)
	player.coins_changed.connect(_on_coins_changed)
	player.inventory_changed.connect(_on_inventory_changed)
	player.died.connect(func() -> void: _show_toast("Du bist gefallen! Respawn im Dorf."))

func _spawn_enemies() -> void:
	# Schleime auf der Wiese (Mitte/Osten)
	var slime_spots := [
		Vector2(1150, 420), Vector2(1300, 520), Vector2(1180, 760),
		Vector2(1380, 880), Vector2(1050, 900),
	]
	for pos in slime_spots:
		var slime = ENEMY_SCENE.instantiate()
		slime.position = pos
		add_child(slime)
		slime.died.connect(func() -> void: _unlock_check(_achievements.record("slimes", 1)))
	# Wölfe im Kristall-Wald (Osten, stärker)
	var wolf_spots := [
		Vector2(1400, 300), Vector2(1520, 520), Vector2(1450, 900),
		Vector2(1260, 1050),
	]
	for pos in wolf_spots:
		var wolf = WOLF_SCENE.instantiate()
		wolf.position = pos
		add_child(wolf)
		wolf.died.connect(func() -> void: _unlock_check(_achievements.record("wolves", 1)))

func _spawn_crystal() -> void:
	var crystal = CRYSTAL_SCENE.instantiate()
	crystal.position = Vector2(1420, 600)
	add_child(crystal)
	crystal.smashed.connect(func() -> void:
		_show_toast("Schatten-Kristall zerschlagen! Loot erhalten.")
		_chat_panel.add_system("Schatten-Kristall zerschlagen! Er kommt in 30 s wieder.")
		_unlock_check(_achievements.record("crystals", 1))
	)

func spawn_drop(item_id: String, pos: Vector2) -> void:
	var item = ITEM_SCENE.instantiate()
	item.position = pos
	add_child(item)
	item.setup(item_id)

func spawn_damage_number(amount: int, pos: Vector2) -> void:
	var dmg := DamageNumber.new()
	add_child(dmg)
	dmg.setup(amount, pos)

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
	_bag_button.pressed.connect(_toggle_inventory)
	_potion_button.pressed.connect(_use_potion)
	_inv_close.pressed.connect(_toggle_inventory)
	_ideas_button.pressed.connect(_toggle_ideas)
	_idea_submit.pressed.connect(_submit_idea)
	_idea_close.pressed.connect(_toggle_ideas)
	_shop_button.pressed.connect(_toggle_shop)
	_shop_close.pressed.connect(_toggle_shop)
	_chat_button.pressed.connect(_toggle_chat)
	_ach_button.pressed.connect(_toggle_achievements)
	_ach_close.pressed.connect(_toggle_achievements)
	# Erfolge: Münzen-Verdienst + Level verfolgen
	_last_coins = player.coins
	player.coins_changed.connect(func(c: int) -> void:
		if c > _last_coins:
			_unlock_check(_achievements.record("coins", c - _last_coins))
		_last_coins = c
	)
	_buy_potion.pressed.connect(func() -> void: _buy_item("potion", PRICE_POTION, "Heiltrank"))
	_buy_sword.pressed.connect(func() -> void: _buy_item("sword", PRICE_SWORD, "Schwert-Upgrade"))
	_buy_stone.pressed.connect(func() -> void: _buy_item("stone", PRICE_STONE, "Schutz-Stein"))
	# Kategorien ins Dropdown füllen
	for cat in Ideas.CATEGORIES:
		_idea_category.add_item(cat)

func _toggle_chat() -> void:
	_chat_panel.visible = not _chat_panel.visible
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_ach_panel.visible = false

func _unlock_check(newly: Array) -> void:
	for def in newly:
		_show_toast("Erfolg freigeschaltet: %s!" % def["name"])
		_chat_panel.add_system("Erfolg freigeschaltet: %s — Titel '%s' erhalten!" % [def["name"], def["title"]])
		_chat_panel.player_title = _achievements.active_title

func _toggle_achievements() -> void:
	_ach_panel.visible = not _ach_panel.visible
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	if _ach_panel.visible:
		_refresh_achievements()

func _refresh_achievements() -> void:
	for child in _ach_list.get_children():
		child.queue_free()
	for def in Achievements.DEFS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var label := Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var prog: int = _achievements.progress(def)
		if _achievements.is_unlocked(def["id"]):
			label.text = "✓ %s (%s) — %d/%d" % [def["name"], def["desc"], prog, int(def["target"])]
			label.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
		else:
			label.text = "○ %s (%s) — %d/%d" % [def["name"], def["desc"], prog, int(def["target"])]
			label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		row.add_child(label)
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(90, 36)
		if _achievements.is_unlocked(def["id"]):
			btn.text = "Anlegen" if _achievements.active_title != def["title"] else "Aktiv"
			btn.disabled = _achievements.active_title == def["title"]
			var title: String = def["title"]
			btn.pressed.connect(func() -> void:
				_achievements.equip_title(title)
				_chat_panel.player_title = title
				_show_toast("Titel angelegt: %s" % title)
				_refresh_achievements()
			)
		else:
			btn.text = "Gesperrt"
			btn.disabled = true
		row.add_child(btn)
		_ach_list.add_child(row)

func _toggle_ideas() -> void:
	_ideas_panel.visible = not _ideas_panel.visible
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false

func _toggle_shop() -> void:
	_shop_panel.visible = not _shop_panel.visible
	_ideas_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false

func _submit_idea() -> void:
	var title := _idea_title.text.strip_edges()
	var desc := _idea_desc.text.strip_edges()
	if title.is_empty() or desc.is_empty():
		_show_toast("Bitte Titel und Beschreibung ausfüllen!")
		return
	var category: String = Ideas.CATEGORIES[_idea_category.selected]
	Ideas.save_idea("Brudi", title, desc, category)
	_idea_title.text = ""
	_idea_desc.text = ""
	_ideas_panel.visible = false
	_show_toast("Idee gesendet! Danke, Bruda.")

func _buy_item(item_id: String, price: int, label: String) -> void:
	if player.coins < price:
		_show_toast("Nicht genug Schatten-Münzen! (%d nötig)" % price)
		return
	player.coins -= price
	player.coins_changed.emit(player.coins)
	if item_id == "potion":
		player.add_item("potion", 1)
	elif item_id == "sword":
		player.attack_damage += 3
		_show_toast("%s gekauft! +3 Schaden." % label)
		return
	elif item_id == "stone":
		player.add_item("stone", 1)
	_show_toast("%s gekauft!" % label)

func _toggle_auto_attack() -> void:
	player.auto_attack = not player.auto_attack
	_auto_button.text = "AUTO: AN" if player.auto_attack else "AUTO: AUS"
	_show_toast("Auto-Angriff " + ("AN" if player.auto_attack else "AUS"))

func _toggle_inventory() -> void:
	_inventory_panel.visible = not _inventory_panel.visible
	_update_inventory_labels()

func _use_potion() -> void:
	if player.use_potion():
		_show_toast("Heiltrank benutzt! +30 HP.")
	else:
		_show_toast("Kein Heiltrank da (oder HP schon voll).")

func _on_inventory_changed(_inventory: Dictionary) -> void:
	_update_inventory_labels()

func _update_inventory_labels() -> void:
	_inv_shard.text = "Schatten-Splitter: %d" % player.item_count("shard")
	_inv_potion.text = "Heiltrank: %d" % player.item_count("potion")
	_inv_ore.text = "Schatten-Erz: %d" % player.item_count("ore")

func _on_hp_changed(current: int, maximum: int) -> void:
	_hp_bar.max_value = maximum
	_hp_bar.value = current

func _on_exp_changed(current: int, needed: int) -> void:
	_exp_bar.max_value = needed
	_exp_bar.value = current

func _on_level_changed(new_level: int) -> void:
	_level_label.text = "Level " + str(new_level)
	_show_toast("Level aufgestiegen! Level " + str(new_level))
	_chat_panel.add_system("Level aufgestiegen! Du bist jetzt Level %d." % new_level)
	_unlock_check(_achievements.set_level(new_level))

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
