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
const RIVAL_SCENE := preload("res://scenes/rival.tscn")

const HOUSE_TEX := preload("res://assets/sprites/house.png")
const TREE_TEX := preload("res://assets/sprites/tree.png")
const GROUND_TEX := preload("res://assets/sprites/ground.png")
const CAVE_GROUND_TEX := preload("res://assets/sprites/cave_ground.png")
const FOREST_GROUND_TEX := preload("res://assets/sprites/forest_ground.png")
const FOREST_GATE_POS := Vector2(1520, 200)
const FOREST_MERCHANT_POS := Vector2(800, 200)
const FOREST_CRYSTAL_POSITIONS := [Vector2(300, 300), Vector2(1300, 300), Vector2(300, 1000), Vector2(1300, 1000), Vector2(800, 600)]
var _forest_mode := false
var _forest_gate_sprite: Sprite2D
var _forest_merchant_sprite: Sprite2D
var _forest_crystals: Array = []
var _forest_boss: ShadowEnemy = null
var _forest_boss_respawn_timer := 0.0
const CAVE_ENTRANCE_TEX := preload("res://assets/sprites/cave_entrance.png")
const STAIRS_TEX := preload("res://assets/sprites/stairs.png")
const CAVE_ENTRANCE_POS := Vector2(1520, 1000)
const ARENA_GROUND_TEX := preload("res://assets/sprites/arena_ground.png")
const SHOP_TENT_TEX := preload("res://assets/sprites/shop_tent.png")
const ARENA_GATE_POS := Vector2(80, 1000)
# Schatten-Arena: Handelsmap. Offenes PvP überall AUSSER im Shop (sichere Zone).
# Shop-Zone: Rechteck um das Handelszelt (Norden, Mitte). Hier kein Kampf, hier wird gehandelt.
const SHOP_ZONE := Rect2(600, 80, 400, 220)
const SHOP_TENT_POS := Vector2(800, 190)
const MAX_CAVE_DEPTH := 100
# Schatten-Boss alle 30 Minuten im Dorf
const BOSS_INTERVAL := 1800.0
const BOSS_WARN_BEFORE := 300.0
const BOSS_SPAWN_POS := Vector2(800, 400)

var player: ShadowPlayer
var _toast_timer := 0.0
var _ground_sprite: Sprite2D
var _crystal_ref: Node2D
var _crystal_pos := Vector2.ZERO
var _cave_entrance_sprite: Sprite2D
# Schatten-Höhle: 100 Etagen nach unten (kein Turm — Copyright)
var _cave_mode := false
var _cave_depth := 0
var _cave_enemies: Array = []
var _stairs_sprite: Sprite2D
var _stairs_pos := Vector2.ZERO
# Schatten-Boss alle 30 Minuten
var _boss_timer := 0.0
var _boss_warned := false
var _boss: ShadowEnemy
# Schatten-Arena: Handelsmap mit offenem PvP (Rivalen), außer im Shop (sichere Zone)
var _arena_mode := false
var _arena_gate_sprite: Sprite2D
var _shop_tent_sprite: Sprite2D
var _arena_label: Label
var _rivals: Array = []
var _rival_respawn_timer := 0.0
const RIVAL_CLASSES := ["krieger", "magier", "klinge"]
const RIVAL_NAMES := ["Rot-Krieger", "Violett-Magier", "Grün-Klinge"]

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
# Schatten-Höhle
@onready var _depth_label: Label = $UI/DepthLabel
@onready var _enter_cave_button: Button = $UI/EnterCaveButton
@onready var _leave_cave_button: Button = $UI/LeaveCaveButton
@onready var _enter_forest_button: Button = $UI/EnterForestButton
@onready var _leave_forest_button: Button = $UI/LeaveForestButton
@onready var _merchant_button: Button = $UI/MerchantButton
@onready var _merchant_panel: Panel = $UI/MerchantPanel
@onready var _buy_merchant_potion: Button = $UI/MerchantPanel/VBox/BuyPotionRow/BuyPotionButton
@onready var _buy_merchant_strong: Button = $UI/MerchantPanel/VBox/BuyStrongPotionRow/BuyStrongPotionButton
@onready var _buy_merchant_shard: Button = $UI/MerchantPanel/VBox/BuyShardRow/BuyShardButton
@onready var _buy_merchant_ore: Button = $UI/MerchantPanel/VBox/BuyOreRow/BuyOreButton
@onready var _merchant_close: Button = $UI/MerchantPanel/VBox/CloseButton
# Schatten-Boss
@onready var _boss_bar: ProgressBar = $UI/BossBar
@onready var _boss_label: Label = $UI/BossBar/BossLabel
# Klassen
@onready var _class_panel: Panel = $UI/ClassPanel
@onready var _skill_button: Button = $UI/SkillButton
@onready var _krieger_button: Button = $UI/ClassPanel/VBox/KriegerButton
@onready var _klinge_button: Button = $UI/ClassPanel/VBox/KlingeButton
@onready var _magier_button: Button = $UI/ClassPanel/VBox/MagierButton
@onready var _heiler_button: Button = $UI/ClassPanel/VBox/HeilerButton
# Ausrüstung & Boni
@onready var _equip_button: Button = $UI/EquipButton
@onready var _equip_panel: Panel = $UI/EquipPanel
@onready var _equip_list: VBoxContainer = $UI/EquipPanel/VBox/EquipList
@onready var _equip_close: Button = $UI/EquipPanel/VBox/CloseButton
@onready var _buy_armor: Button = $UI/ShopPanel/VBox/ArmorRow/BuyArmorButton
@onready var _buy_amulet: Button = $UI/ShopPanel/VBox/AmuletRow/BuyAmuletButton
@onready var _catalog_button: Button = $UI/ShopPanel/VBox/CatalogButton
@onready var _catalog_panel: Panel = $UI/CatalogPanel
@onready var _catalog_list: VBoxContainer = $UI/CatalogPanel/VBox/CatalogList
@onready var _catalog_close: Button = $UI/CatalogPanel/VBox/CloseButton

const PRICE_ARMOR := 100
const PRICE_AMULET := 80
const REROLL_COST := 50
var _equip_rng := RandomNumberGenerator.new()
# Schatten-Arena + Handel (UI)
@onready var _enter_arena_button: Button = $UI/EnterArenaButton
@onready var _leave_arena_button: Button = $UI/LeaveArenaButton
@onready var _trade_button: Button = $UI/TradeButton
@onready var _trade_panel: Panel = $UI/TradePanel
@onready var _trade_close: Button = $UI/TradePanel/VBox/CloseButton
@onready var _sell_shard: Button = $UI/TradePanel/VBox/ShardRow/SellShardButton
@onready var _sell_ore: Button = $UI/TradePanel/VBox/OreRow/SellOreButton
@onready var _sell_heart: Button = $UI/TradePanel/VBox/HeartRow/SellHeartButton
@onready var _buy_duel_potion_btn: Button = $UI/TradePanel/VBox/DuelPotionRow/BuyDuelPotionButton
# Quests (Haupt-Questreihe + Tagesquests)
var _quests := Quests.new()
var _prev_item_counts := {}
@onready var _quest_button: Button = $UI/QuestButton
@onready var _quest_panel: Panel = $UI/QuestPanel
@onready var _quest_list: VBoxContainer = $UI/QuestPanel/VBox/QuestList
@onready var _quest_close: Button = $UI/QuestPanel/VBox/CloseButton
# Werkbank + Alchemie
@onready var _workbench_button: Button = $UI/WorkbenchButton
@onready var _workbench_panel: Panel = $UI/WorkbenchPanel
@onready var _recipe_list: VBoxContainer = $UI/WorkbenchPanel/VBox/RecipeList
@onready var _workbench_close: Button = $UI/WorkbenchPanel/VBox/CloseButton
# Item-Shop (Echtgeld) + Schlüssel
@onready var _itemshop_button: Button = $UI/ItemShopButton
@onready var _itemshop_panel: Panel = $UI/ItemShopPanel
@onready var _item_list: VBoxContainer = $UI/ItemShopPanel/VBox/ItemList
@onready var _shop_key_label: Label = $UI/ItemShopPanel/VBox/ShopKeyLabel
@onready var _itemshop_close: Button = $UI/ItemShopPanel/VBox/CloseButton
# Spezial-Attacke (Skill 2, ab Level 5)
@onready var _skill2_button: Button = $UI/Skill2Button
# Gilden-System
var _guilds := Guilds.new()
var _tournament_active := false
var _tournament_rivals := 0
@onready var _guild_button: Button = $UI/GuildButton
@onready var _guild_panel: Panel = $UI/GuildPanel
@onready var _guild_info: Label = $UI/GuildPanel/VBox/GuildInfoLabel
@onready var _guild_name_input: LineEdit = $UI/GuildPanel/VBox/CreateRow/GuildNameInput
@onready var _create_guild_button: Button = $UI/GuildPanel/VBox/CreateRow/CreateGuildButton
@onready var _tournament_label: Label = $UI/GuildPanel/VBox/TournamentLabel
@onready var _tournament_button: Button = $UI/GuildPanel/VBox/TournamentButton
@onready var _guild_chat_label: Label = $UI/GuildPanel/VBox/GuildChatLabel
@onready var _guild_chat_input: LineEdit = $UI/GuildPanel/VBox/ChatRow/GuildChatInput
@onready var _guild_chat_send: Button = $UI/GuildPanel/VBox/ChatRow/GuildChatSend
@onready var _leave_guild_button: Button = $UI/GuildPanel/VBox/LeaveGuildButton
@onready var _guild_close: Button = $UI/GuildPanel/VBox/CloseButton
# Administrator (nur Benny)
var _admin := Admin.new()
@onready var _admin_button: Button = $UI/AdminButton
@onready var _admin_panel: Panel = $UI/AdminPanel
@onready var _admin_name_input: LineEdit = $UI/AdminPanel/VBox/LoginRow/AdminNameInput
@onready var _admin_code_input: LineEdit = $UI/AdminPanel/VBox/LoginRow/AdminCodeInput
@onready var _admin_login_button: Button = $UI/AdminPanel/VBox/LoginRow/AdminLoginButton
@onready var _admin_status: Label = $UI/AdminPanel/VBox/AdminStatusLabel
@onready var _admin_chat_label: Label = $UI/AdminPanel/VBox/AdminChatLabel
@onready var _admin_chat_input: LineEdit = $UI/AdminPanel/VBox/AdminChatRow/AdminChatInput
@onready var _admin_chat_send: Button = $UI/AdminPanel/VBox/AdminChatRow/AdminChatSend
@onready var _admin_item_list: VBoxContainer = $UI/AdminPanel/VBox/AdminItemList
@onready var _admin_logout_button: Button = $UI/AdminPanel/VBox/AdminLogoutButton
@onready var _admin_close: Button = $UI/AdminPanel/VBox/CloseButton

# Item-Shop (Echtgeld-Katalog, wie bei einem großen MMORPG — Kategorien: Pakete, Münzen, Aufwertung, VIP, Aussehen)
const ITEMSHOP_ITEMS := [
	{"id": "starter", "name": "Starter-Paket", "price": "0,99 €", "desc": "500 Münzen + Schatten-Schwert", "reward_coins": 500, "reward_item": ""},
	{"id": "coins_small", "name": "1000 Schatten-Münzen", "price": "1,99 €", "desc": "1000 Münzen für Shop & Werkbank", "reward_coins": 1000, "reward_item": ""},
	{"id": "coins_big", "name": "3000 Schatten-Münzen", "price": "4,99 €", "desc": "3000 Münzen für Shop & Werkbank", "reward_coins": 3000, "reward_item": ""},
	{"id": "coins_huge", "name": "10000 Schatten-Münzen", "price": "9,99 €", "desc": "10000 Münzen für Shop & Werkbank", "reward_coins": 10000, "reward_item": ""},
	{"id": "stone_pack", "name": "Schutz-Stein", "price": "2,99 €", "desc": "1 Schutz-Stein (schützt beim Verbessern)", "reward_coins": 0, "reward_item": "stone"},
	{"id": "stone_pack5", "name": "5x Schutz-Stein", "price": "9,99 €", "desc": "5 Schutz-Steine (schützen beim Verbessern)", "reward_coins": 0, "reward_item": "stone", "reward_amount": 5},
	{"id": "pet", "name": "Mini-Shadow Pet", "price": "4,99 €", "desc": "Kleiner Schatten-Kater als Begleiter (+500 Münzen)", "reward_coins": 500, "reward_item": ""},
	{"id": "exp_ring", "name": "EXP-Ring (7 Tage)", "price": "4,99 €", "desc": "+50% EXP für 7 Tage (+1000 Münzen)", "reward_coins": 1000, "reward_item": ""},
	{"id": "thief_glove", "name": "Diebes-Handschuh (7 Tage)", "price": "2,99 €", "desc": "Doppelte Drop-Chance für 7 Tage (+500 Münzen)", "reward_coins": 500, "reward_item": ""},
	{"id": "vip_pass", "name": "Brudi-Pass (30 Tage)", "price": "4,99 €", "desc": "Täglich 100 Münzen, +20% EXP, exklusives Pet (+1000 Münzen)", "reward_coins": 1000, "reward_item": ""},
	{"id": "king_pass", "name": "Schatten-König-Pass (30 Tage)", "price": "9,99 €", "desc": "Alles vom Brudi-Pass + täglich 1 Schutz-Stein + VIP-Abzeichen (+3000 Münzen)", "reward_coins": 3000, "reward_item": "stone"},
	{"id": "skin", "name": "Brudi-Rüstung (Skin)", "price": "9,99 €", "desc": "Exklusive goldene Rüstung (nur Aussehen, +1000 Münzen)", "reward_coins": 1000, "reward_item": ""},
]

var _achievements := Achievements.new()
var _last_coins := 0
@onready var _inventory_panel: Panel = $UI/InventoryPanel
@onready var _inv_shard: Label = $UI/InventoryPanel/VBox/ShardLabel
@onready var _inv_potion: Label = $UI/InventoryPanel/VBox/PotionLabel
@onready var _inv_ore: Label = $UI/InventoryPanel/VBox/OreLabel
@onready var _inv_heart: Label = $UI/InventoryPanel/VBox/HeartLabel
@onready var _inv_strong_potion: Label = $UI/InventoryPanel/VBox/StrongPotionLabel
@onready var _inv_stone: Label = $UI/InventoryPanel/VBox/StoneLabel
@onready var _inv_key: Label = $UI/InventoryPanel/VBox/KeyLabel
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
	# Klasse: gespeicherte Klasse laden, sonst Auswahl zeigen
	var saved_class := GameClasses.load_class_id()
	if saved_class.is_empty():
		_class_panel.visible = true
		_skill_button.text = "SKILL"
	else:
		_class_panel.visible = false
		_apply_class(saved_class)
	_show_toast("Willkommen im Schatten-Dorf, Bruda!")

func _apply_class(class_id: String) -> void:
	player.set_class(class_id)
	GameClasses.save_class_id(class_id)
	var def: Dictionary = GameClasses.get_def(class_id)
	_skill_button.text = def["skill_name"]
	_class_panel.visible = false
	_show_toast("Klasse gewählt: %s" % def["name"])
	_chat_panel.add_system("Klasse gewählt: %s — Skill: %s" % [def["name"], def["skill_name"]])

func _use_skill() -> void:
	if player.use_skill():
		var def: Dictionary = GameClasses.get_def(player.class_id)
		_show_toast("Skill: %s!" % def["skill_name"])
		_record_quest("skill_use", 1)
	else:
		_show_toast("Skill lädt noch... (%d s)" % int(ceil(player.skill_cooldown_left())))

func show_crit(pos: Vector2) -> void:
	_show_toast("Kritischer Treffer!")

# ===== AUSRÜSTUNG & BONI (Metin2-Konzept, eigene Namen/Werte) =====
func _toggle_equipment() -> void:
	_equip_panel.visible = not _equip_panel.visible
	_quest_panel.visible = false
	_workbench_panel.visible = false
	_itemshop_panel.visible = false
	_admin_panel.visible = false
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false
	if _equip_panel.visible:
		_refresh_equipment()

func _refresh_equipment() -> void:
	for child in _equip_list.get_children():
		child.queue_free()
	var slot_names := {"weapon": "Waffe", "armor": "Rüstung", "amulet": "Amulett", "helmet": "Helm", "boots": "Stiefel", "shield": "Schild", "ring": "Ring", "necklace": "Kette"}
	for slot in ["weapon", "armor", "amulet", "helmet", "boots", "shield", "ring", "necklace"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var label := Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 17)
		if player.equipment.has(slot):
			var item: Dictionary = player.equipment[slot]
			var bonus_texts: Array[String] = []
			for b in item.get("bonuses", []):
				bonus_texts.append(Bonuses.text(b))
			# Upgrade-Stufe anzeigen (z.B. "Schatten-Schwert +3")
			var up: int = int(item.get("upgrade", 0))
			var up_text: String = " +%d" % up if up > 0 else ""
			var stat_text: String = ""
			if slot == "weapon":
				stat_text = " (+%d Schaden durch Upgrade)" % (up * 2) if up > 0 else ""
			elif slot == "armor":
				stat_text = " (+%d HP durch Upgrade)" % (up * 5) if up > 0 else ""
			label.text = "%s: %s%s\n%s%s" % [slot_names[slot], item.get("name", slot), up_text, ", ".join(bonus_texts), stat_text]
		else:
			label.text = "%s: (leer — im Shop kaufen)" % slot_names[slot]
			label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		row.add_child(label)
		# Bonus ändern (neu würfeln, 50 Münzen)
		if player.equipment.has(slot):
			var btn := Button.new()
			btn.text = "Bonus ändern (50)"
			btn.custom_minimum_size = Vector2(150, 40)
			var s: String = slot
			btn.pressed.connect(func() -> void: _reroll_bonus(s))
			row.add_child(btn)
			# Verbessern (Waffe & Rüstung, +1 bis +9)
			if slot == "weapon" or slot == "armor":
				var item2: Dictionary = player.equipment[slot]
				var cur: int = int(item2.get("upgrade", 0))
				var up_btn := Button.new()
				if cur >= MAX_UPGRADE:
					up_btn.text = "MAX +9"
					up_btn.disabled = true
				else:
					up_btn.text = "Verbessern +%d (%d Münzen, %d%%)" % [cur + 1, upgrade_cost(cur), upgrade_chance(cur)]
				up_btn.custom_minimum_size = Vector2(200, 40)
				var s2: String = slot
				up_btn.pressed.connect(func() -> void: _upgrade_item(s2, false))
				row.add_child(up_btn)
				# Mit Schutz-Stein (verbraucht 1 Stein, schützt vor Abstieg)
				var stone_btn := Button.new()
				var stones: int = int(player.inventory.get("stone", 0))
				stone_btn.text = "Mit Stein (%d)" % stones
				stone_btn.custom_minimum_size = Vector2(120, 40)
				stone_btn.disabled = stones < 1 or cur >= MAX_UPGRADE
				var s3: String = slot
				stone_btn.pressed.connect(func() -> void: _upgrade_item(s3, true))
				row.add_child(stone_btn)
		_equip_list.add_child(row)

func _buy_equipment(slot: String, item_name: String, price: int, pvp: bool) -> void:
	if player.coins < price:
		_show_toast("Nicht genug Schatten-Münzen! (%d nötig)" % price)
		return
	if slot == "armor":
		_record_quest("buy_armor", 1)
	player.coins -= price
	player.coins_changed.emit(player.coins)
	# 2 zufällige Boni (PvM für Waffe/Rüstung, PvP für Amulett)
	var bonuses: Array = [Bonuses.random_bonus(_equip_rng, pvp), Bonuses.random_bonus(_equip_rng, pvp)]
	player.equip(slot, {"name": item_name, "bonuses": bonuses})
	var bonus_texts: Array[String] = []
	for b in bonuses:
		bonus_texts.append(Bonuses.text(b))
	var bonus_str: String = ", ".join(bonus_texts)
	_show_toast("%s gekauft! Boni: %s" % [item_name, bonus_str])
	_chat_panel.add_system("Neue Ausrüstung: %s (%s)" % [item_name, bonus_str])

# ===== AUSRÜSTUNGS-KATALOG (55+ Items in Stufen) =====
func _toggle_catalog() -> void:
	_catalog_panel.visible = not _catalog_panel.visible
	_shop_panel.visible = false
	if _catalog_panel.visible:
		_refresh_catalog()

func _refresh_catalog() -> void:
	for child in _catalog_list.get_children():
		child.queue_free()
	# Waffen (nur eigene Klasse, 5 Stufen)
	_add_catalog_section("Waffen (%s)" % GameClasses.get_def(player.class_id)["name"])
	for w in EquipmentCatalog.weapons_for_class(player.class_id):
		_add_catalog_row("weapon", w, "Schaden +%d" % int(w["dmg"]))
	# Rüstung (10 Stufen)
	_add_catalog_section("Rüstung")
	for a in EquipmentCatalog.armors():
		_add_catalog_row("armor", a, "HP +%d" % int(a["hp"]))
	# Accessoires (Helm, Stiefel, Schild, Ring, Kette — je 5 Stufen)
	for slot in ["helmet", "boots", "shield", "ring", "necklace"]:
		var slot_name: String = str({"helmet": "Helm", "boots": "Stiefel", "shield": "Schild", "ring": "Ring", "necklace": "Kette"}.get(slot, slot))
		_add_catalog_section(slot_name)
		for acc in EquipmentCatalog.accessories_for_slot(slot):
			_add_catalog_row(slot, acc, "")

func _add_catalog_section(title: String) -> void:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 19)
	label.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	label.text = title
	_catalog_list.add_child(label)

func _add_catalog_row(slot: String, item: Dictionary, stat_text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var label := Label.new()
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 16)
	var min_lvl: int = int(item["min_level"])
	var price: int = int(item["price"])
	var locked: bool = player.level < min_lvl
	var afford: bool = player.coins >= price
	label.text = "%s (Lvl %d) — %d Münzen%s%s" % [
		item["name"], min_lvl, price,
		(" | " + stat_text) if stat_text != "" else "",
		" | %d Boni" % int(item["bonuses"])]
	if locked or not afford:
		label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	row.add_child(label)
	var btn := Button.new()
	btn.text = "Kaufen"
	btn.custom_minimum_size = Vector2(90, 36)
	btn.disabled = locked or not afford
	var it: Dictionary = item
	var sl: String = slot
	btn.pressed.connect(func() -> void: _buy_catalog_item(sl, it))
	row.add_child(btn)
	_catalog_list.add_child(row)

## Katalog-Item kaufen: Münzen abziehen, mit zufälligen Boni + Katalog-Stats ausrüsten
func _buy_catalog_item(slot: String, item: Dictionary) -> void:
	var price: int = int(item["price"])
	var min_lvl: int = int(item["min_level"])
	if player.level < min_lvl:
		_show_toast("Du brauchst Level %d für %s!" % [min_lvl, item["name"]])
		return
	if player.coins < price:
		_show_toast("Nicht genug Schatten-Münzen! (%d nötig)" % price)
		return
	player.coins -= price
	player.coins_changed.emit(player.coins)
	var is_pvp: bool = slot == "amulet" or slot == "ring" or slot == "necklace"
	var bonuses: Array = []
	for i in int(item["bonuses"]):
		bonuses.append(Bonuses.random_bonus(_equip_rng, is_pvp))
	var eq: Dictionary = {"name": item["name"], "bonuses": bonuses}
	if item.has("dmg"):
		eq["dmg"] = int(item["dmg"])
	if item.has("hp"):
		eq["hp"] = int(item["hp"])
	player.equip(slot, eq)
	if slot == "armor":
		_record_quest("buy_armor", 1)
	var bonus_texts: Array[String] = []
	for b in bonuses:
		bonus_texts.append(Bonuses.text(b))
	_show_toast("%s gekauft! Boni: %s" % [item["name"], ", ".join(bonus_texts)])
	_chat_panel.add_system("Neue Ausrüstung: %s (%s)" % [item["name"], ", ".join(bonus_texts)])
	_refresh_catalog()

func _reroll_bonus(slot: String) -> void:
	if player.coins < REROLL_COST:
		_show_toast("Nicht genug Schatten-Münzen! (%d nötig)" % REROLL_COST)
		return
	var item: Dictionary = player.equipment.get(slot, {})
	var bonuses: Array = item.get("bonuses", [])
	if bonuses.is_empty():
		return
	player.coins -= REROLL_COST
	player.coins_changed.emit(player.coins)
	# Einen zufälligen Bonus des Items neu würfeln
	var idx: int = _equip_rng.randi_range(0, bonuses.size() - 1)
	if player.reroll_bonus(slot, idx):
		_show_toast("Bonus neu gewürfelt: %s" % Bonuses.text(player.equipment[slot]["bonuses"][idx]))
		_record_quest("reroll", 1)
		_refresh_equipment()

# ===== UPGRADE +1 BIS +9 (Waffe & Rüstung) =====
## Erfolgschance pro Stufe (von +0 auf +1 bis von +8 auf +9)
const UPGRADE_CHANCES := [100, 95, 90, 85, 80, 70, 60, 50, 40]
## Kosten pro Stufe (Münzen): 50 × (Stufe + 1)
const UPGRADE_BASE_COST := 50
const MAX_UPGRADE := 9

## Upgrade-Kosten für die nächste Stufe
func upgrade_cost(current_level: int) -> int:
	return UPGRADE_BASE_COST * (current_level + 1)

## Erfolgschance für die nächste Stufe (in %)
func upgrade_chance(current_level: int) -> int:
	if current_level < 0 or current_level >= UPGRADE_CHANCES.size():
		return 0
	return UPGRADE_CHANCES[current_level]

## Item verbessern (Waffe +2 Schaden/Stufe, Rüstung +5 HP/Stufe, max +9).
## Fehlschlag: unter +5 keine Strafe, ab +5 eine Stufe runter.
## Mit Schutz-Stein (wird verbraucht): Fehlschlag hat keine Strafe.
func _upgrade_item(slot: String, use_stone: bool) -> void:
	if slot != "weapon" and slot != "armor":
		return
	if not player.equipment.has(slot):
		_show_toast("Kein Item in diesem Slot!")
		return
	var item: Dictionary = player.equipment[slot]
	var current: int = int(item.get("upgrade", 0))
	if current >= MAX_UPGRADE:
		_show_toast("%s ist schon +9 (max)!" % item.get("name", slot))
		return
	var cost: int = upgrade_cost(current)
	if player.coins < cost:
		_show_toast("Nicht genug Schatten-Münzen! (%d nötig)" % cost)
		return
	if use_stone:
		if player.inventory.get("stone", 0) < 1:
			_show_toast("Du hast keinen Schutz-Stein! (Im Shop kaufen)")
			return
		player.inventory["stone"] = int(player.inventory.get("stone", 0)) - 1
		player.inventory_changed.emit(player.inventory)
	player.coins -= cost
	player.coins_changed.emit(player.coins)
	var chance: int = upgrade_chance(current)
	var roll: int = _equip_rng.randi_range(1, 100)
	if roll <= chance:
		# ERFOLG: eine Stufe höher
		item["upgrade"] = current + 1
		player.equipment[slot] = item
		player._apply_equipment_stats()
		player._save_equipment()
		var stat: String = "+2 Schaden" if slot == "weapon" else "+5 HP"
		_show_toast("ERFOLG! %s ist jetzt +%d (%s)" % [item.get("name", slot), current + 1, stat])
		_chat_panel.add_system("Upgrade erfolgreich: %s +%d!" % [item.get("name", slot), current + 1])
	else:
		# FEHLSCHLAG
		if use_stone:
			_show_toast("FEHLSCHLAG! Aber der Schutz-Stein hat %s gerettet (bleibt +%d)." % [item.get("name", slot), current])
			_chat_panel.add_system("Upgrade fehlgeschlagen — Schutz-Stein hat %s gerettet." % item.get("name", slot))
		elif current >= 5:
			item["upgrade"] = current - 1
			player.equipment[slot] = item
			player._apply_equipment_stats()
			player._save_equipment()
			_show_toast("FEHLSCHLAG! %s fällt auf +%d zurück." % [item.get("name", slot), current - 1])
			_chat_panel.add_system("Upgrade fehlgeschlagen: %s fällt auf +%d zurück." % [item.get("name", slot), current - 1])
		else:
			_show_toast("FEHLSCHLAG! %s bleibt +%d (keine Strafe unter +5)." % [item.get("name", slot), current])
	_refresh_equipment()

func _build_ground() -> void:
	var ground := Sprite2D.new()
	ground.texture = GROUND_TEX
	ground.position = MAP_SIZE / 2.0
	ground.z_index = -10
	add_child(ground)
	_ground_sprite = ground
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
	# Höhlen-Eingang im Südosten (Schatten-Höhle, 100 Etagen nach unten)
	_cave_entrance_sprite = Sprite2D.new()
	_cave_entrance_sprite.texture = CAVE_ENTRANCE_TEX
	_cave_entrance_sprite.position = CAVE_ENTRANCE_POS
	_cave_entrance_sprite.z_index = 1
	add_child(_cave_entrance_sprite)
	# Kristall-Wald: Tor im Nordosten (grün eingefärbt), Händler im Wald
	_forest_gate_sprite = Sprite2D.new()
	_forest_gate_sprite.texture = CAVE_ENTRANCE_TEX
	_forest_gate_sprite.position = FOREST_GATE_POS
	_forest_gate_sprite.modulate = Color(0.5, 1.0, 0.5)
	_forest_gate_sprite.z_index = 1
	add_child(_forest_gate_sprite)
	_forest_merchant_sprite = Sprite2D.new()
	_forest_merchant_sprite.texture = SHOP_TENT_TEX
	_forest_merchant_sprite.position = FOREST_MERCHANT_POS
	_forest_merchant_sprite.visible = false
	_forest_merchant_sprite.z_index = 1
	add_child(_forest_merchant_sprite)
	# Arena-Tor im Südwesten (Schatten-Arena: Handelsmap, offenes PvP, außer im Shop)
	_arena_gate_sprite = Sprite2D.new()
	_arena_gate_sprite.texture = CAVE_ENTRANCE_TEX
	_arena_gate_sprite.position = ARENA_GATE_POS
	_arena_gate_sprite.modulate = Color(1.0, 0.6, 0.5)
	_arena_gate_sprite.z_index = 1
	add_child(_arena_gate_sprite)
	# Handelszelt im Norden (nur in der Arena sichtbar) + Arena-Schriftzug
	_shop_tent_sprite = Sprite2D.new()
	_shop_tent_sprite.texture = SHOP_TENT_TEX
	_shop_tent_sprite.position = SHOP_TENT_POS
	_shop_tent_sprite.z_index = 2
	_shop_tent_sprite.visible = false
	add_child(_shop_tent_sprite)
	_arena_label = Label.new()
	_arena_label.position = Vector2(600, 320)
	_arena_label.add_theme_font_size_override("font_size", 30)
	_arena_label.add_theme_color_override("font_color", Color(1.0, 0.5, 0.4, 0.95))
	_arena_label.visible = false
	add_child(_arena_label)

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
		slime.died.connect(func() -> void: _unlock_check(_achievements.record("slimes", 1)); _record_quest("slime", 1); _record_damage(); _guild_add_exp(1))
	# Wölfe im Kristall-Wald (Osten, stärker)
	var wolf_spots := [
		Vector2(1400, 300), Vector2(1520, 520), Vector2(1450, 900),
		Vector2(1260, 1050),
	]
	for pos in wolf_spots:
		var wolf = WOLF_SCENE.instantiate()
		wolf.position = pos
		add_child(wolf)
		wolf.died.connect(func() -> void: _unlock_check(_achievements.record("wolves", 1)); _record_quest("wolf", 1); _record_damage(); _guild_add_exp(1))

func _spawn_crystal() -> void:
	var crystal = CRYSTAL_SCENE.instantiate()
	crystal.position = Vector2(1420, 600)
	add_child(crystal)
	_crystal_ref = crystal
	_crystal_pos = crystal.position
	crystal.smashed.connect(func() -> void:
		_show_toast("Schatten-Kristall zerschlagen! Loot erhalten.")
		_chat_panel.add_system("Schatten-Kristall zerschlagen! Er kommt in 30 s wieder.")
		_unlock_check(_achievements.record("crystals", 1))
		_record_quest("crystal", 1)
	)

func spawn_drop(item_id: String, pos: Vector2) -> void:
	var item = ITEM_SCENE.instantiate()
	item.position = pos
	add_child(item)
	item.setup(item_id)

# ===== SCHATTEN-HÖHLE (100 Etagen nach unten) =====
func _enter_cave() -> void:
	if _cave_mode:
		return
	_cave_mode = true
	_cave_depth = 1
	# Dorf-Gegner weg, Kristall weg (außer Reichweite)
	for node in get_tree().get_nodes_in_group("attackable"):
		if node is ShadowEnemy:
			node.queue_free()
	if _crystal_ref:
		_crystal_ref.position = Vector2(-1000, -1000)
	# Höhle: dunkler Boden, Eingang verstecken
	_ground_sprite.texture = CAVE_GROUND_TEX
	_cave_entrance_sprite.visible = false
	_enter_cave_button.visible = false
	# Spieler startet in der Höhlen-Mitte
	player.position = Vector2(800, 600)
	_depth_label.text = "Tiefe 1 / 100"
	_depth_label.visible = true
	_leave_cave_button.visible = true
	_show_toast("Du betrittst die Schatten-Höhle! Tiefe 1.")
	_chat_panel.add_system("Du betrittst die Schatten-Höhle. 100 Etagen nach unten!")
	_spawn_cave_floor(1)

func _leave_cave() -> void:
	if not _cave_mode:
		return
	_cave_mode = false
	_cave_depth = 0
	_clear_cave_enemies()
	if _stairs_sprite:
		_stairs_sprite.queue_free()
		_stairs_sprite = null
	# Dorf zurück: heller Boden, Kristall zurück, Eingang wieder da
	_ground_sprite.texture = GROUND_TEX
	_cave_entrance_sprite.visible = true
	if _crystal_ref:
		_crystal_ref.position = _crystal_pos
	_depth_label.visible = false
	_leave_cave_button.visible = false
	# Spieler kommt am Höhlen-Eingang wieder raus
	player.position = CAVE_ENTRANCE_POS + Vector2(-80, 40)
	_spawn_enemies()
	_show_toast("Zurück im Dorf.")

# ===== KRISTALL-WALD (eigene Map: mehr Kristalle, eigene Bosse, Wald-Händler) =====
func _enter_forest() -> void:
	if _forest_mode or _cave_mode or _arena_mode:
		return
	_forest_mode = true
	# Dorf-Gegner weg, Kristall weg (außer Reichweite)
	for node in get_tree().get_nodes_in_group("attackable"):
		if node is ShadowEnemy:
			node.queue_free()
	if _crystal_ref:
		_crystal_ref.position = Vector2(-1000, -1000)
	# Wald: grüner Boden, Tor verstecken, Händler zeigen
	_ground_sprite.texture = FOREST_GROUND_TEX
	_forest_gate_sprite.visible = false
	_forest_merchant_sprite.visible = true
	_enter_forest_button.visible = false
	# Spieler startet am Wald-Eingang
	player.position = Vector2(800, 1000)
	_leave_forest_button.visible = true
	_show_toast("Du betrittst den Kristall-Wald! 5 Kristalle, ein Wald-Riese und ein Händler.")
	_chat_panel.add_system("Du betrittst den Kristall-Wald. Zerschlage die Kristalle und besiege den Wald-Riesen!")
	_spawn_forest()

func _leave_forest() -> void:
	if not _forest_mode:
		return
	_forest_mode = false
	_clear_forest()
	# Dorf zurück: heller Boden, Kristall zurück, Tor wieder da
	_ground_sprite.texture = GROUND_TEX
	_forest_gate_sprite.visible = true
	_forest_merchant_sprite.visible = false
	_merchant_button.visible = false
	_merchant_panel.visible = false
	if _crystal_ref:
		_crystal_ref.position = _crystal_pos
	_leave_forest_button.visible = false
	# Spieler kommt am Wald-Tor wieder raus
	player.position = FOREST_GATE_POS + Vector2(-80, 40)
	_spawn_enemies()
	_show_toast("Zurück im Dorf.")

func _clear_forest() -> void:
	for c in _forest_crystals:
		if is_instance_valid(c):
			c.queue_free()
	_forest_crystals.clear()
	for node in get_tree().get_nodes_in_group("attackable"):
		if node is ShadowEnemy:
			node.queue_free()
	_forest_boss = null

func _spawn_forest() -> void:
	_clear_forest()
	# 5 Kristalle im Wald (eigene Positionen)
	for pos in FOREST_CRYSTAL_POSITIONS:
		var crystal = CRYSTAL_SCENE.instantiate()
		crystal.position = pos
		add_child(crystal)
		_forest_crystals.append(crystal)
	# Wald-Gegner: 6 Schleime + 4 Wölfe
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in 6:
		var slime = ENEMY_SCENE.instantiate()
		slime.position = Vector2(rng.randf_range(150, 1450), rng.randf_range(150, 1050))
		add_child(slime)
	for i in 4:
		var wolf = WOLF_SCENE.instantiate()
		wolf.position = Vector2(rng.randf_range(150, 1450), rng.randf_range(150, 1050))
		add_child(wolf)
	# Wald-Boss: Wald-Riese (großer Wolf)
	_spawn_forest_boss()

## Wald-Boss: großer Wolf, skaliert mit Level, droppt garantiert ein Schatten-Herz
func _spawn_forest_boss() -> void:
	var boss = WOLF_SCENE.instantiate()
	boss.position = Vector2(800, 500)
	boss.scale = Vector2(2.0, 2.0)
	boss.max_hp = 200 + player.level * 30
	boss.hp = boss.max_hp
	boss.damage = 12 + player.level
	boss.exp_reward = 80 + player.level * 10
	boss.coins_min = 30
	boss.coins_max = 50
	boss.drop_heart_chance = 1.0
	add_child(boss)
	_forest_boss = boss
	_forest_boss_respawn_timer = 60.0
	boss.died.connect(func() -> void:
		_forest_boss = null
		_forest_boss_respawn_timer = 60.0
		_show_toast("Wald-Riese besiegt! Nächster Wald-Riese in 60 Sekunden.")
		_chat_panel.add_system("Wald-Riese besiegt! Nächster Wald-Riese in 60 Sekunden.")
		_record_quest("boss", 1)
		_record_damage()
		_guild_add_exp(50)
	)

# ===== WALD-HÄNDLER (Tränke + Material kaufen) =====
func _toggle_merchant() -> void:
	_merchant_panel.visible = not _merchant_panel.visible
	if _merchant_panel.visible:
		_merchant_button.visible = false
	else:
		_merchant_button.visible = player.global_position.distance_to(FOREST_MERCHANT_POS) < 120.0

func _buy_merchant_item(item_id: String, price: int) -> void:
	if player.coins < price:
		_show_toast("Nicht genug Schatten-Münzen! (%d nötig)" % price)
		return
	player.coins -= price
	player.coins_changed.emit(player.coins)
	player.add_item(item_id, 1)
	var item_name: String = {"potion": "Heiltrank", "strong_potion": "Starker Heiltrank", "shard": "Schatten-Splitter", "ore": "Schatten-Erz"}.get(item_id, item_id)
	_show_toast("%s gekauft! (-%d Münzen)" % [item_name, price])
	_chat_panel.add_system("Wald-Händler: %s gekauft." % item_name)

func _clear_cave_enemies() -> void:
	for e in _cave_enemies:
		if is_instance_valid(e):
			e.queue_free()
	_cave_enemies.clear()

func _spawn_cave_floor(depth: int) -> void:
	_clear_cave_enemies()
	if _stairs_sprite:
		_stairs_sprite.queue_free()
		_stairs_sprite = null
	var hp_mult := 1.0 + float(depth - 1) * 0.12
	var dmg_mult := 1.0 + float(depth - 1) * 0.06
	var exp_mult := 1.0 + float(depth - 1) * 0.10
	var coin_mult := 1.0 + float(depth - 1) * 0.08
	var slime_count := mini(3 + depth / 5, 10)
	var wolf_count := mini(1 + depth / 10, 6)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(slime_count):
		_spawn_cave_enemy(ENEMY_SCENE, rng, hp_mult, dmg_mult, exp_mult, coin_mult, false)
	for i in range(wolf_count):
		_spawn_cave_enemy(WOLF_SCENE, rng, hp_mult, dmg_mult, exp_mult, coin_mult, false)
	# Boss alle 10 Etagen (großer Wolf, viel HP)
	if depth % 10 == 0:
		_spawn_cave_enemy(WOLF_SCENE, rng, hp_mult * 5.0, dmg_mult * 2.0, exp_mult * 10.0, coin_mult * 5.0, true)

func _spawn_cave_enemy(scene: PackedScene, rng: RandomNumberGenerator, hp_mult: float, dmg_mult: float, exp_mult: float, coin_mult: float, is_boss: bool) -> void:
	var enemy = scene.instantiate()
	var pos := Vector2(rng.randf_range(150, 1450), rng.randf_range(150, 1050))
	# Nicht direkt auf den Spieler spawnen
	while pos.distance_to(player.position) < 200.0:
		pos = Vector2(rng.randf_range(150, 1450), rng.randf_range(150, 1050))
	enemy.position = pos
	enemy.max_hp = int(round(float(enemy.max_hp) * hp_mult))
	enemy.hp = enemy.max_hp
	enemy.damage = int(round(float(enemy.damage) * dmg_mult))
	enemy.exp_reward = int(round(float(enemy.exp_reward) * exp_mult))
	enemy.coins_min = int(round(float(enemy.coins_min) * coin_mult))
	enemy.coins_max = int(round(float(enemy.coins_max) * coin_mult))
	if is_boss:
		enemy.scale = Vector2.ONE * 1.8
	add_child(enemy)
	_cave_enemies.append(enemy)
	var is_wolf: bool = int(enemy.max_hp) > 40
	enemy.died.connect(func() -> void:
		# Erfolge: Schleim/Wolf-Zähler (Boss zählt als Wolf)
		if is_wolf:
			_unlock_check(_achievements.record("wolves", 1))
			_record_quest("wolf", 1)
		else:
			_unlock_check(_achievements.record("slimes", 1))
			_record_quest("slime", 1)
		_record_damage()
		_guild_add_exp(1)
		_on_cave_enemy_died(enemy)
	)

func _on_cave_enemy_died(enemy: Node) -> void:
	_cave_enemies.erase(enemy)
	if _cave_enemies.is_empty():
		_spawn_stairs()

func _spawn_stairs() -> void:
	if _stairs_sprite:
		return
	_stairs_pos = Vector2(800, 300)
	_stairs_sprite = Sprite2D.new()
	_stairs_sprite.texture = STAIRS_TEX
	_stairs_sprite.position = _stairs_pos
	_stairs_sprite.z_index = 2
	add_child(_stairs_sprite)
	if _cave_depth >= MAX_CAVE_DEPTH:
		_show_toast("Du hast die tiefste Etage erreicht! Treppe führt zurück ins Dorf.")
	else:
		_show_toast("Etage gesäubert! Treppe nach unten gefunden.")

func _descend() -> void:
	if not _cave_mode or not _stairs_sprite:
		return
	if _cave_depth >= MAX_CAVE_DEPTH:
		_show_toast("Schatten-Höhle gemeistert! +500 Münzen Belohnung.")
		_chat_panel.add_system("Du hast die Schatten-Höhle gemeistert! Tiefe 100 geschafft.")
		player.add_coins(500)
		_leave_cave()
		return
	_cave_depth += 1
	_record_quest("depth", 1)
	_unlock_check(_achievements.record("depth", 1))
	_depth_label.text = "Tiefe %d / 100" % _cave_depth
	_show_toast("Tiefe %d — es wird dunkler..." % _cave_depth)
	_spawn_cave_floor(_cave_depth)

# ===== SCHATTEN-ARENA: Handelsmap, offenes PvP, außer im Shop =====
## Ist diese Position in der Shop-Zone (sichere Zone, kein Kampf, hier wird gehandelt)?
func is_in_shop_zone(pos: Vector2) -> bool:
	return SHOP_ZONE.has_point(pos)

func _enter_arena() -> void:
	if _arena_mode or _cave_mode:
		return
	_arena_mode = true
	# Boden + Beschriftung wechseln
	_ground_sprite.texture = ARENA_GROUND_TEX
	_arena_label.visible = true
	_arena_label.text = "SCHATTEN-ARENA — Handelsmap\nPvP überall, außer im Shop!"
	_shop_tent_sprite.visible = true
	_leave_arena_button.visible = true
	_enter_arena_button.visible = false
	# Dorf-Gegner/Kristall ausblenden (Arena hat eigene Gegner: Rivalen)
	for enemy in get_tree().get_nodes_in_group("attackable"):
		if enemy is ShadowEnemy or enemy is ShadowCrystal:
			enemy.visible = false
			enemy.set_process(false)
			enemy.set_physics_process(false)
	# Spieler in die Arena-Mitte, Rivalen spawnen
	player.position = Vector2(800, 700)
	_spawn_rivals()
	_show_toast("Schatten-Arena betreten! PvP überall — außer im Shop.")
	_chat_panel.add_system("Willkommen in der Schatten-Arena! Hier kann dich jeder angreifen — außer im Shop.")

func _leave_arena() -> void:
	if not _arena_mode:
		return
	_arena_mode = false
	_ground_sprite.texture = GROUND_TEX
	_arena_label.visible = false
	_shop_tent_sprite.visible = false
	_leave_arena_button.visible = false
	_trade_panel.visible = false
	_trade_button.visible = false
	# Rivalen entfernen
	for rival in _rivals.duplicate():
		if is_instance_valid(rival):
			rival.queue_free()
	_rivals.clear()
	# Dorf-Gegner/Kristall wieder einblenden
	for enemy in get_tree().get_nodes_in_group("attackable"):
		if enemy is ShadowEnemy or enemy is ShadowCrystal:
			enemy.visible = true
			enemy.set_process(true)
			enemy.set_physics_process(true)
	player.position = Vector2(640, 600)
	_show_toast("Zurück im Schatten-Dorf.")

func _spawn_rivals() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var spots := [Vector2(400, 500), Vector2(1200, 500), Vector2(800, 1000)]
	for i in range(3):
		var rival = RIVAL_SCENE.instantiate()
		rival.class_id = RIVAL_CLASSES[i]
		rival.rival_name = RIVAL_NAMES[i]
		rival.position = spots[i]
		# Rivalen skalieren leicht mit dem Spieler-Level
		var lvl: int = player.level
		rival.max_hp = 100 + lvl * 10
		rival.hp = rival.max_hp
		rival.damage = 10 + lvl
		add_child(rival)
		_rivals.append(rival)

## Wird vom Rivalen aufgerufen, wenn er stirbt: Drop + Respawn-Timer starten
func on_rival_died(rival: Node, pos: Vector2) -> void:
	_rivals.erase(rival)
	_record_quest("rival", 1)
	_guild_add_exp(1)
	# Gilden-Turnier (Sonntag): 10 Rivalen = Turnier-Sieg
	if _tournament_active:
		_tournament_rivals += 1
		if _tournament_rivals >= 10:
			_tournament_active = false
			_tournament_rivals = 0
			_guilds.complete_tournament()
			player.add_coins(200)
			_show_toast("TURNIER GEWONNEN! Gilde '%s' hat den Sonntag gewonnen! +200 Münzen!" % _guilds.guild_name)
			_chat_panel.add_system("TURNIER GEWONNEN! Gilde '%s' gewinnt das Sonntags-Turnier! +200 Münzen!" % _guilds.guild_name)
			_guilds.add_chat("System", "TURNIER GEWONNEN! Wir sind die Besten!")
		elif _guild_panel.visible:
			_refresh_guild()
	player.add_coins(rival.coins_min + _equip_rng.randi_range(0, rival.coins_max - rival.coins_min))
	spawn_drop(["shard", "potion", "ore"][randi() % 3], pos)
	_show_toast("%s besiegt! PvP-Sieg." % rival.rival_name)
	_chat_panel.add_system("Du hast %s im Duell besiegt!" % rival.rival_name)
	_rival_respawn_timer = 20.0

# ===== HANDEL im Shop (sichere Zone) =====
func _toggle_trade() -> void:
	_trade_panel.visible = not _trade_panel.visible
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false
	_equip_panel.visible = false
	_admin_panel.visible = false
	if _trade_panel.visible:
		_update_trade_labels()

func _update_trade_labels() -> void:
	# Labels zeigen den aktuellen Bestand (z.B. "Schatten-Splitter (x3) - 5 Münzen/Stk")
	var shard_n: int = player.item_count("shard")
	var ore_n: int = player.item_count("ore")
	var heart_n: int = player.item_count("heart")
	($UI/TradePanel/VBox/ShardRow/ShardLabel as Label).text = "Schatten-Splitter (x%d) - 5 Münzen/Stk" % shard_n
	($UI/TradePanel/VBox/OreRow/OreLabel as Label).text = "Schatten-Erz (x%d) - 10 Münzen/Stk" % ore_n
	($UI/TradePanel/VBox/HeartRow/HeartLabel as Label).text = "Schatten-Herz (x%d) - 50 Münzen/Stk" % heart_n

## Item an den Händler verkaufen (nur im Shop, sichere Zone)
func _sell_item(item_id: String, price_each: int) -> void:
	var count: int = player.item_count(item_id)
	if count <= 0:
		_show_toast("Du hast nichts davon zum Verkaufen.")
		return
	player.inventory[item_id] = 0
	player.inventory_changed.emit(player.inventory)
	player.add_coins(count * price_each)
	_show_toast("%d x verkauft! +%d Münzen." % [count, count * price_each])
	_update_trade_labels()

## Duell-Trank kaufen (heilt +50 HP, nur im Shop)
func _buy_duel_potion() -> void:
	if player.coins < 15:
		_show_toast("Nicht genug Schatten-Münzen! (15 nötig)")
		return
	player.coins -= 15
	player.coins_changed.emit(player.coins)
	player.add_item("potion", 1)
	_show_toast("Duell-Trank gekauft! (+50 HP, in der Tasche)")

# ===== QUESTS (Haupt-Questreihe + Tagesquests) =====
func _toggle_quests() -> void:
	_quest_panel.visible = not _quest_panel.visible
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false
	_equip_panel.visible = false
	_trade_panel.visible = false
	_workbench_panel.visible = false
	_itemshop_panel.visible = false
	_guild_panel.visible = false
	_admin_panel.visible = false
	if _quest_panel.visible:
		_refresh_quests()

func _refresh_quests() -> void:
	for child in _quest_list.get_children():
		child.queue_free()
	for def in _quests.visible_quests(player.level):
		var qid: String = def["id"]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var label := Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 17)
		var prog: int = _quests.progress(qid)
		var target: int = int(def["target"])
		var status := ""
		if _quests.is_claimed(qid):
			status = " ✓ Abgeholt"
			label.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6))
		elif _quests.is_done(qid):
			status = " — FERTIG! Belohnung abholen"
			label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
		var reward_extra := ""
		if def["reward_item"] == "heart_amulet":
			reward_extra = " + Herz-Amulett"
		elif def["reward_item"] == "mount":
			reward_extra = " + Mount"
		elif def["reward_item"] == "shop_key":
			reward_extra = " + SCHLÜSSEL (Item-Shop)"
		label.text = "[%s] %s\n%s (%d/%d) — %d Münzen%s%s" % [
			def.get("category", ""), def["title"], def["desc"], prog, target, int(def["reward_coins"]),
			reward_extra, status]
		row.add_child(label)
		if _quests.is_done(qid) and not _quests.is_claimed(qid):
			var btn := Button.new()
			btn.text = "Abholen"
			btn.custom_minimum_size = Vector2(110, 40)
			var id: String = qid
			btn.pressed.connect(func() -> void: _claim_quest(id))
			row.add_child(btn)
		_quest_list.add_child(row)

func _claim_quest(qid: String) -> void:
	var def: Dictionary = _quests.claim(qid)
	if def.is_empty():
		return
	var coins: int = int(def["reward_coins"])
	player.add_coins(coins)
	var extra := ""
	var reward_item: String = def.get("reward_item", "")
	if reward_item == "heart_amulet":
		# Herz-Amulett: garantierter Duell-Bonus +15% (selten)
		player.equip("amulet", {"name": "Herz-Amulett", "bonuses": [{"id": "duel_dmg", "value": 15}, {"id": "max_hp", "value": 20}]})
		extra = " + Herz-Amulett (Duell-Bonus +15%)"
	elif reward_item == "mount":
		# Mount: Schatten-Wolf (+30% Tempo)
		player.set_mount(true)
		extra = " + Mount: Schatten-Wolf (+30% Tempo)!"
	elif reward_item == "shop_key":
		# Schlüssel zum Item-Shop (1 Echtgeld-Item gratis)
		player.add_item("shop_key", 1)
		extra = " + SCHLÜSSEL zum Item-Shop (1 Echtgeld-Item gratis)!"
	_show_toast("Quest '%s' abgeschlossen! +%d Münzen%s" % [def["title"], coins, extra])
	_chat_panel.add_system("Quest abgeschlossen: %s (+%d Münzen%s)" % [def["title"], coins, extra])
	_refresh_quests()

## Quest-Fortschritt melden (heart/rival/crystal/shard). Toast bei fertiger Quest.
func _record_quest(event: String, amount: int = 1) -> void:
	var finished: Array = _quests.record(event, amount)
	for qid in finished:
		var def: Dictionary = Quests.DEFS[qid]
		_show_toast("Quest fertig: %s — Belohnung abholen!" % def["title"])
		_chat_panel.add_system("Quest fertig: %s — hol dir die Belohnung bei QUESTS ab!" % def["title"])
		_guild_add_exp(10)

## Gesamt-Schaden seit letztem Mal an die Waffen-Quest melden
var _last_damage := 0
func _record_damage() -> void:
	var now: int = player.total_damage_dealt
	if now > _last_damage:
		_record_quest("damage", now - _last_damage)
		_last_damage = now

# ===== SPEZIAL-ATTACKE (Skill 2, ab Level 5) =====
func _use_skill2() -> void:
	if player.level < 5:
		_show_toast("Spezial-Attacke ab Level 5! (Du bist Level %d)" % player.level)
		return
	if player.use_skill2():
		var def: Dictionary = GameClasses.get_def(player.class_id)
		_show_toast("Spezial: %s!" % def["skill2_name"])
		_record_quest("skill_use", 1)
	else:
		_show_toast("Spezial lädt noch... (%d s)" % int(ceil(player.skill2_cooldown_left())))

# ===== WERKBANK & ALCHEMIE =====
func _toggle_workbench() -> void:
	_workbench_panel.visible = not _workbench_panel.visible
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false
	_equip_panel.visible = false
	_trade_panel.visible = false
	_quest_panel.visible = false
	_itemshop_panel.visible = false
	_guild_panel.visible = false
	_admin_panel.visible = false
	if _workbench_panel.visible:
		_refresh_workbench()

func _refresh_workbench() -> void:
	for child in _recipe_list.get_children():
		child.queue_free()
	for recipe_id in Crafting.RECIPES.keys():
		var recipe: Dictionary = Crafting.RECIPES[recipe_id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var label := Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 17)
		var can: bool = Crafting.can_craft(player.inventory, recipe_id)
		label.text = "%s\n%s\nKosten: %s" % [recipe["name"], recipe["desc"], Crafting.cost_text(recipe_id)]
		if not can:
			label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		row.add_child(label)
		var btn := Button.new()
		btn.text = "Herstellen"
		btn.custom_minimum_size = Vector2(120, 40)
		btn.disabled = not can
		var rid: String = recipe_id
		btn.pressed.connect(func() -> void: _craft(rid))
		row.add_child(btn)
		_recipe_list.add_child(row)

func _craft(recipe_id: String) -> void:
	var recipe: Dictionary = Crafting.RECIPES.get(recipe_id, {})
	if not Crafting.consume(player.inventory, recipe_id):
		_show_toast("Nicht genug Material!")
		return
	player.inventory_changed.emit(player.inventory)
	if recipe["result_type"] == "item":
		player.add_item(recipe["result_id"], int(recipe["result_amount"]))
		_show_toast("%s hergestellt!" % ShadowItem.display_name(recipe["result_id"]))
	else:
		# Ausrüstung: neue Waffe mit 2 zufälligen Boni
		var bonuses: Array = [Bonuses.random_bonus(_equip_rng, false), Bonuses.random_bonus(_equip_rng, false)]
		player.equip("weapon", {"name": "Schatten-Klinge", "bonuses": bonuses})
		var bonus_texts: Array[String] = []
		for b in bonuses:
			bonus_texts.append(Bonuses.text(b))
		_show_toast("Schatten-Klinge geschmiedet! Boni: %s" % ", ".join(bonus_texts))
	_record_quest("craft", 1)
	_refresh_workbench()

# ===== ITEM-SHOP (Echtgeld) + SCHLÜSSEL =====
func _toggle_itemshop() -> void:
	_itemshop_panel.visible = not _itemshop_panel.visible
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false
	_equip_panel.visible = false
	_trade_panel.visible = false
	_quest_panel.visible = false
	_workbench_panel.visible = false
	_guild_panel.visible = false
	_admin_panel.visible = false
	if _itemshop_panel.visible:
		_refresh_itemshop()

func _refresh_itemshop() -> void:
	for child in _item_list.get_children():
		child.queue_free()
	var keys: int = player.item_count("shop_key")
	_shop_key_label.text = "Schlüssel: %d (aus der Hauptstory — 1 Item gratis wählen)" % keys
	for item in ITEMSHOP_ITEMS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var label := Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 17)
		label.text = "%s — %s\n%s" % [item["name"], item["price"], item["desc"]]
		row.add_child(label)
		if keys > 0:
			var btn := Button.new()
			btn.text = "Gratis mit Schlüssel"
			btn.custom_minimum_size = Vector2(170, 40)
			var it: Dictionary = item
			btn.pressed.connect(func() -> void: _redeem_with_key(it))
			row.add_child(btn)
		_item_list.add_child(row)

## 1 Echtgeld-Item mit dem Schlüssel aus der Hauptstory gratis wählen
func _redeem_with_key(item: Dictionary) -> void:
	if player.item_count("shop_key") <= 0:
		_show_toast("Du hast keinen Schlüssel! (Hauptstory bis Level 90 spielen)")
		return
	player.inventory["shop_key"] = player.item_count("shop_key") - 1
	player.inventory_changed.emit(player.inventory)
	var coins: int = int(item["reward_coins"])
	if coins > 0:
		player.add_coins(coins)
	var reward_item: String = item.get("reward_item", "")
	if reward_item != "":
		player.add_item(reward_item, int(item.get("reward_amount", 1)))
	_show_toast("Schlüssel benutzt! Du hast '%s' gratis bekommen!" % item["name"])
	_chat_panel.add_system("Schlüssel eingelöst: %s (gratis aus dem Item-Shop)!" % item["name"])
	_refresh_itemshop()

# ===== GILDEN-SYSTEM =====
func _toggle_guild() -> void:
	_guild_panel.visible = not _guild_panel.visible
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false
	_equip_panel.visible = false
	_trade_panel.visible = false
	_quest_panel.visible = false
	_workbench_panel.visible = false
	_itemshop_panel.visible = false
	_admin_panel.visible = false
	if _guild_panel.visible:
		_refresh_guild()

func _refresh_guild() -> void:
	if _guilds.has_guild():
		var members_text := ", ".join(_guilds.members())
		_guild_info.text = "Gilde: %s\nLevel %d (EXP %d/%d)\nMitglieder: %s\nTurnier-Siege: %d" % [
			_guilds.guild_name, _guilds.guild_level, _guilds.guild_exp, _guilds.exp_needed(),
			members_text, _guilds.tournament_wins]
		_guild_name_input.visible = false
		_create_guild_button.visible = false
		_leave_guild_button.visible = true
		_tournament_button.visible = true
		_guild_chat_input.visible = true
		_guild_chat_send.visible = true
		# Turnier-Status
		if _guilds.tournament_available():
			_tournament_label.text = "Turnier: HEUTE (Sonntag)! Herausforderung: Besiege 10 Rivalen in der Arena. Belohnung: Turnier-Sieg + 200 Münzen."
			_tournament_button.text = "Turnier starten!"
		elif _tournament_active:
			_tournament_label.text = "Turnier läuft! Rivalen besiegt: %d/10" % _tournament_rivals
			_tournament_button.text = "Turnier läuft..."
		elif _guilds.is_sunday():
			_tournament_label.text = "Turnier: Heute schon gespielt. Nächster Turnier-Tag: nächsten Sonntag."
			_tournament_button.text = "Turnier vorbei"
		else:
			_tournament_label.text = "Turnier: Jeden Sonntag. Nächster Turnier-Tag: Sonntag."
			_tournament_button.text = "Turnier-Status prüfen"
		# Gilden-Chat anzeigen (letzte 8 Zeilen)
		var lines: Array[String] = _guilds.chat_lines()
		var show: Array[String] = lines.slice(maxi(0, lines.size() - 8))
		_guild_chat_label.text = "\n".join(show) if not show.is_empty() else "(Noch keine Nachrichten.)"
	else:
		_guild_info.text = "Keine Gilde. Gründe deine eigene Gilde (100 Münzen) — du bist Gründer, Schatten-Lena, Blitz-Max und Mond-Kai sind dabei!"
		_guild_name_input.visible = true
		_create_guild_button.visible = true
		_leave_guild_button.visible = false
		_tournament_button.visible = false
		_guild_chat_input.visible = false
		_guild_chat_send.visible = false
		_tournament_label.text = "Turnier: Jeden Sonntag (nur mit Gilde)."
		_guild_chat_label.text = "(Kein Chat — tritt einer Gilde bei.)"

func _create_guild() -> void:
	if player.coins < 100:
		_show_toast("Gilde gründen kostet 100 Münzen! (Du hast %d)" % player.coins)
		return
	var gname: String = _guild_name_input.text.strip_edges()
	if gname == "":
		_show_toast("Gib einen Gilden-Namen ein!")
		return
	if _guilds.create_guild(gname):
		player.coins -= 100
		player.coins_changed.emit(player.coins)
		_show_toast("Gilde '%s' gegründet! Willkommen, Gründer!" % gname)
		_chat_panel.add_system("Gilde '%s' gegründet!" % gname)
		_refresh_guild()
	else:
		_show_toast("Gilde konnte nicht gegründet werden.")

func _leave_guild() -> void:
	var gname: String = _guilds.guild_name
	_guilds.leave_guild()
	_tournament_active = false
	_tournament_rivals = 0
	_show_toast("Du hast die Gilde '%s' verlassen." % gname)
	_refresh_guild()

func _check_tournament() -> void:
	if not _guilds.has_guild():
		return
	if _tournament_active:
		_show_toast("Turnier läuft schon! Rivalen: %d/10" % _tournament_rivals)
		return
	if not _guilds.tournament_available():
		_show_toast("Heute ist kein Turnier-Tag. Turnier ist jeden Sonntag!")
		return
	_tournament_active = true
	_tournament_rivals = 0
	_show_toast("Turnier gestartet! Besiege 10 Rivalen in der Arena!")
	_chat_panel.add_system("Gilden-Turnier gestartet! Besiege 10 Rivalen!")
	_guilds.add_chat("System", "Turnier gestartet! Besiege 10 Rivalen in der Arena!")
	_refresh_guild()

func _send_guild_chat() -> void:
	if not _guilds.has_guild():
		return
	var text: String = _guild_chat_input.text.strip_edges()
	if text == "":
		return
	_guilds.add_chat("Du", text)
	_guild_chat_input.text = ""
	# Manchmal antwortet ein NPC-Mitglied
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	if rng.randf() < 0.5:
		_guilds.npc_message()
	_refresh_guild()

## Gilden-EXP geben (Kill/Quest/Boss). Toast + Chat bei Level-Up.
func _guild_add_exp(amount: int) -> void:
	if not _guilds.has_guild():
		return
	if _guilds.add_exp(amount):
		_show_toast("Gilde '%s' ist jetzt Level %d!" % [_guilds.guild_name, _guilds.guild_level])
		_chat_panel.add_system("Gilde '%s' Level-Up! Jetzt Level %d!" % [_guilds.guild_name, _guilds.guild_level])
		_guilds.add_chat("System", "Gilde ist jetzt Level %d!" % _guilds.guild_level)

## NPC-Mitglied schreibt im Gilden-Chat (bei Boss-Sieg / Level-Up)
func _guild_npc_message() -> void:
	if not _guilds.has_guild():
		return
	_guilds.npc_message()

# ===== ADMINISTRATOR (nur Benny) =====
func _toggle_admin() -> void:
	_admin_panel.visible = not _admin_panel.visible
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false
	_equip_panel.visible = false
	_trade_panel.visible = false
	_quest_panel.visible = false
	_workbench_panel.visible = false
	_itemshop_panel.visible = false
	_guild_panel.visible = false
	if _admin_panel.visible:
		_refresh_admin()

func _refresh_admin() -> void:
	# Login-Bereich: nur anzeigen, wenn nicht eingeloggt
	_admin_name_input.visible = not _admin.is_admin
	_admin_code_input.visible = not _admin.is_admin
	_admin_login_button.visible = not _admin.is_admin
	_admin_logout_button.visible = _admin.is_admin
	if _admin.is_admin:
		_admin_status.text = "Eingeloggt als Administrator (Benny). Du hast alle Rechte!"
		_admin_status.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6))
	else:
		_admin_status.text = "Nicht eingeloggt. Nur für den Administrator (Benny)."
		_admin_status.add_theme_color_override("font_color", Color(1, 1, 1))
	# Admin-Chat (nur als Admin)
	_admin_chat_input.visible = _admin.is_admin
	_admin_chat_send.visible = _admin.is_admin
	var msgs: Array = _admin.messages()
	if msgs.is_empty():
		_admin_chat_label.text = "(Noch keine Nachrichten. Schreib Brudi einen Bug oder eine Idee!)"
	else:
		var lines: Array[String] = []
		for m in msgs.slice(maxi(0, msgs.size() - 6)):
			lines.append("[%s] %s: %s" % [m.get("time", ""), m.get("from", ""), m.get("text", "")])
		_admin_chat_label.text = "\n".join(lines)
	# Admin-Inventar (nur als Admin): alle Items mit Geben-Button
	for child in _admin_item_list.get_children():
		child.queue_free()
	if _admin.is_admin:
		for item in Admin.ALL_ITEMS:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			var label := Label.new()
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.add_theme_font_size_override("font_size", 16)
			label.text = item["name"]
			row.add_child(label)
			var btn := Button.new()
			btn.text = "Geben"
			btn.custom_minimum_size = Vector2(90, 36)
			var it: Dictionary = item
			btn.pressed.connect(func() -> void: _admin_give_item(it))
			row.add_child(btn)
			_admin_item_list.add_child(row)

func _admin_login() -> void:
	if _admin.login(_admin_name_input.text, _admin_code_input.text):
		_show_toast("Willkommen, Administrator Benny!")
		_admin_code_input.text = ""
		_refresh_admin()
	else:
		_show_toast("Falscher Name oder Code!")

func _admin_logout() -> void:
	_admin.logout()
	_show_toast("Ausgeloggt.")
	_refresh_admin()

## Nachricht an Brudi (Bug / Idee). Wird in user://admin_messages.json gespeichert.
func _send_admin_message() -> void:
	if not _admin.is_admin:
		return
	var text: String = _admin_chat_input.text.strip_edges()
	if text == "":
		return
	_admin.send_message(text)
	_admin_chat_input.text = ""
	_show_toast("An Brudi geschickt! Er liest es und fixt/baut es.")
	_refresh_admin()

## Admin-Item geben (alle Items, die es gibt — einfach benutzen)
func _admin_give_item(item: Dictionary) -> void:
	if not _admin.is_admin:
		return
	var itype: String = item["type"]
	var amount: int = int(item["amount"])
	match itype:
		"item":
			player.add_item(item["id"], amount)
			_show_toast("Admin: %dx %s gegeben!" % [amount, item["name"]])
		"equipment":
			var slot: String = item["slot"]
			var bonuses: Array = []
			var count := 2
			if item["id"] == "weapon_sword":
				count = 1
			for i in count:
				bonuses.append(Bonuses.random_bonus(_equip_rng, slot == "amulet"))
			var eq_name: String = str(item["name"]).split(" (")[0]
			player.equip(slot, {"name": eq_name, "bonuses": bonuses})
			_show_toast("Admin: %s ausgerüstet!" % eq_name)
		"coins":
			player.add_coins(amount)
			_show_toast("Admin: +%d Münzen!" % amount)
		"mount":
			player.set_mount(true)
			_show_toast("Admin: Mount Schatten-Wolf erhalten!")
		"level":
			for i in amount:
				player.gain_exp(player.exp_needed)
			_show_toast("Admin: +%d Level! (Jetzt Level %d)" % [amount, player.level])
	_refresh_admin()

# ===== SCHATTEN-BOSS alle 30 Minuten =====
func _spawn_boss() -> void:
	if _boss and is_instance_valid(_boss):
		return
	_boss_timer = 0.0
	_boss_warned = false
	var boss = WOLF_SCENE.instantiate()
	boss.position = BOSS_SPAWN_POS
	# Boss skaliert mit dem Spieler-Level (bleibt immer eine Herausforderung)
	var lvl: int = player.level
	boss.max_hp = 300 + lvl * 50
	boss.hp = boss.max_hp
	boss.damage = 15 + lvl * 2
	boss.exp_reward = 100 + lvl * 20
	boss.coins_min = 40 + lvl * 5
	boss.coins_max = 60 + lvl * 5
	boss.drop_shard_chance = 1.0
	boss.drop_potion_chance = 1.0
	boss.drop_ore_chance = 0.5
	# Besonderer Boss-Drop: Schatten-Herz (garantiert, Quest-Item für die Questreihe)
	boss.drop_heart_chance = 1.0
	boss.scale = Vector2.ONE * 2.5
	boss.speed = 90.0
	add_child(boss)
	_boss = boss
	_boss_bar.visible = true
	_boss_bar.max_value = boss.max_hp
	_boss_bar.value = boss.hp
	_boss_label.text = "Schatten-Riese  %d / %d" % [boss.hp, boss.max_hp]
	_show_toast("Schatten-Riese erscheint im Dorf!")
	_chat_panel.add_system("Der Schatten-Riese ist da! Besiegt ihn für viel Loot!")
	boss.died.connect(func() -> void:
		_boss = null
		_boss_timer = 0.0
		_boss_warned = false
		_boss_bar.visible = false
		_show_toast("Schatten-Riese besiegt! Nächster Boss in 30 Minuten.")
		_chat_panel.add_system("Schatten-Riese besiegt! Nächster Boss in 30 Minuten.")
		_record_quest("boss", 1)
		_record_damage()
		_guild_add_exp(50)
		_guild_npc_message()
	)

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
	_enter_cave_button.pressed.connect(_enter_cave)
	_leave_cave_button.pressed.connect(_leave_cave)
	_enter_forest_button.pressed.connect(_enter_forest)
	_leave_forest_button.pressed.connect(_leave_forest)
	_merchant_button.pressed.connect(_toggle_merchant)
	_merchant_close.pressed.connect(_toggle_merchant)
	_buy_merchant_potion.pressed.connect(func() -> void: _buy_merchant_item("potion", 10))
	_buy_merchant_strong.pressed.connect(func() -> void: _buy_merchant_item("strong_potion", 25))
	_buy_merchant_shard.pressed.connect(func() -> void: _buy_merchant_item("shard", 10))
	_buy_merchant_ore.pressed.connect(func() -> void: _buy_merchant_item("ore", 20))
	_skill_button.pressed.connect(_use_skill)
	_krieger_button.pressed.connect(func() -> void: _apply_class("krieger"))
	_klinge_button.pressed.connect(func() -> void: _apply_class("klinge"))
	_magier_button.pressed.connect(func() -> void: _apply_class("magier"))
	_heiler_button.pressed.connect(func() -> void: _apply_class("heiler"))
	_equip_button.pressed.connect(_toggle_equipment)
	_equip_close.pressed.connect(_toggle_equipment)
	_buy_armor.pressed.connect(func() -> void: _buy_equipment("armor", "Schatten-Rüstung", PRICE_ARMOR, false))
	_buy_amulet.pressed.connect(func() -> void: _buy_equipment("amulet", "Schatten-Amulett", PRICE_AMULET, true))
	_catalog_button.pressed.connect(_toggle_catalog)
	_catalog_close.pressed.connect(_toggle_catalog)
	_equip_rng.randomize()
	# Schatten-Arena + Handel
	_enter_arena_button.pressed.connect(_enter_arena)
	_leave_arena_button.pressed.connect(_leave_arena)
	_trade_button.pressed.connect(_toggle_trade)
	_trade_close.pressed.connect(_toggle_trade)
	_sell_shard.pressed.connect(func() -> void: _sell_item("shard", 5))
	_sell_ore.pressed.connect(func() -> void: _sell_item("ore", 10))
	_sell_heart.pressed.connect(func() -> void: _sell_item("heart", 50))
	_buy_duel_potion_btn.pressed.connect(_buy_duel_potion)
	# Quests
	_quest_button.pressed.connect(_toggle_quests)
	_quest_close.pressed.connect(_toggle_quests)
	# Werkbank + Alchemie
	_workbench_button.pressed.connect(_toggle_workbench)
	_workbench_close.pressed.connect(_toggle_workbench)
	# Item-Shop (Echtgeld) + Schlüssel
	_itemshop_button.pressed.connect(_toggle_itemshop)
	_itemshop_close.pressed.connect(_toggle_itemshop)
	# Spezial-Attacke (Skill 2)
	_skill2_button.pressed.connect(_use_skill2)
	# Gilden-System
	_guild_button.pressed.connect(_toggle_guild)
	_guild_close.pressed.connect(_toggle_guild)
	_create_guild_button.pressed.connect(_create_guild)
	_leave_guild_button.pressed.connect(_leave_guild)
	_tournament_button.pressed.connect(_check_tournament)
	_guild_chat_send.pressed.connect(_send_guild_chat)
	_guild_chat_input.text_submitted.connect(func(_text: String) -> void: _send_guild_chat())
	# Administrator (nur Benny)
	_admin_button.pressed.connect(_toggle_admin)
	_admin_close.pressed.connect(_toggle_admin)
	_admin_login_button.pressed.connect(_admin_login)
	_admin_logout_button.pressed.connect(_admin_logout)
	_admin_chat_send.pressed.connect(_send_admin_message)
	_admin_chat_input.text_submitted.connect(func(_text: String) -> void: _send_admin_message())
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
	_quest_panel.visible = false
	_workbench_panel.visible = false
	_itemshop_panel.visible = false
	_admin_panel.visible = false
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_ach_panel.visible = false
	_equip_panel.visible = false

func _unlock_check(newly: Array) -> void:
	for def in newly:
		_show_toast("Erfolg freigeschaltet: %s!" % def["name"])
		_chat_panel.add_system("Erfolg freigeschaltet: %s — Titel '%s' erhalten!" % [def["name"], def["title"]])
		_chat_panel.player_title = _achievements.active_title

func _toggle_achievements() -> void:
	_ach_panel.visible = not _ach_panel.visible
	_quest_panel.visible = false
	_workbench_panel.visible = false
	_itemshop_panel.visible = false
	_admin_panel.visible = false
	_ideas_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_equip_panel.visible = false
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
	_quest_panel.visible = false
	_workbench_panel.visible = false
	_itemshop_panel.visible = false
	_admin_panel.visible = false
	_shop_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false
	_equip_panel.visible = false

func _toggle_shop() -> void:
	_shop_panel.visible = not _shop_panel.visible
	_quest_panel.visible = false
	_workbench_panel.visible = false
	_itemshop_panel.visible = false
	_admin_panel.visible = false
	_ideas_panel.visible = false
	_inventory_panel.visible = false
	_chat_panel.visible = false
	_ach_panel.visible = false
	_equip_panel.visible = false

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
	_admin_panel.visible = false
	_update_inventory_labels()

func _use_potion() -> void:
	if player.use_potion():
		_show_toast("Heiltrank benutzt! +30 HP.")
	else:
		_show_toast("Kein Heiltrank da (oder HP schon voll).")

func _on_inventory_changed(_inventory: Dictionary) -> void:
	# Quest-Fortschritt: nur Zuwachs zählen (Herz + Splitter + Erz beim Sammeln)
	for item_id in ["heart", "shard", "ore"]:
		var now: int = int(_inventory.get(item_id, 0))
		var before: int = int(_prev_item_counts.get(item_id, 0))
		if now > before:
			_record_quest(item_id, now - before)
		_prev_item_counts[item_id] = now
	_update_inventory_labels()

func _update_inventory_labels() -> void:
	_inv_shard.text = "Schatten-Splitter: %d" % player.item_count("shard")
	_inv_potion.text = "Heiltrank: %d" % player.item_count("potion")
	_inv_ore.text = "Schatten-Erz: %d" % player.item_count("ore")
	_inv_heart.text = "Schatten-Herz: %d (Quest-Item)" % player.item_count("heart")
	_inv_strong_potion.text = "Starker Heiltrank: %d (+60 HP)" % player.item_count("strong_potion")
	_inv_stone.text = "Schutz-Stein: %d" % player.item_count("stone")
	_inv_key.text = "Schlüssel (Item-Shop): %d" % player.item_count("shop_key")

func _on_hp_changed(current: int, maximum: int) -> void:
	_hp_bar.max_value = maximum
	_hp_bar.value = current

func _on_exp_changed(current: int, needed: int) -> void:
	_exp_bar.max_value = needed
	_exp_bar.value = current

func _on_level_changed(new_level: int) -> void:
	_record_quest("level", new_level)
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
	# Höhlen-Eingang: Button zeigen, wenn der Spieler nah dran ist (nur im Dorf)
	if not _cave_mode and not _arena_mode and not _forest_mode and player:
		_enter_cave_button.visible = player.global_position.distance_to(CAVE_ENTRANCE_POS) < 110.0
		_enter_arena_button.visible = player.global_position.distance_to(ARENA_GATE_POS) < 110.0
		_enter_forest_button.visible = player.global_position.distance_to(FOREST_GATE_POS) < 110.0
	# Kristall-Wald: Händler-Button zeigen, wenn der Spieler nah am Händler ist
	if _forest_mode and player:
		_merchant_button.visible = player.global_position.distance_to(FOREST_MERCHANT_POS) < 120.0
		# Wald-Boss nach 60 s wieder spawnen (Wald bleibt belebt)
		if _forest_boss == null or not is_instance_valid(_forest_boss):
			_forest_boss_respawn_timer -= delta
			if _forest_boss_respawn_timer <= 0.0:
				_spawn_forest_boss()
				_show_toast("Der Wald-Riese ist wieder da!")
	# Arena: Handels-Button zeigen, wenn der Spieler in der Shop-Zone ist
	if _arena_mode and player:
		_trade_button.visible = is_in_shop_zone(player.global_position)
		# Rivalen nach 20 s wieder spawnen (Arena bleibt belebt)
		if _rivals.is_empty():
			_rival_respawn_timer -= delta
			if _rival_respawn_timer <= 0.0:
				_spawn_rivals()
				_show_toast("Neue Rivalen sind in der Arena!")
	# Treppe in der Höhle: nah dran = eine Etage tiefer
	if _cave_mode and _stairs_sprite and player:
		if player.global_position.distance_to(_stairs_pos) < 70.0:
			_descend()
	# Schatten-Boss alle 30 Minuten (nur im Dorf, nicht in der Höhle)
	if not _cave_mode:
		if _boss and is_instance_valid(_boss):
			_boss_bar.max_value = _boss.max_hp
			_boss_bar.value = _boss.hp
			_boss_label.text = "Schatten-Riese  %d / %d" % [_boss.hp, _boss.max_hp]
		else:
			_boss_timer += delta
			if not _boss_warned and _boss_timer >= BOSS_INTERVAL - BOSS_WARN_BEFORE:
				_boss_warned = true
				_chat_panel.add_system("Schatten-Boss erscheint in 5 Minuten! Macht euch bereit!")
				_show_toast("Schatten-Boss erscheint in 5 Minuten!")
			if _boss_timer >= BOSS_INTERVAL:
				_spawn_boss()
