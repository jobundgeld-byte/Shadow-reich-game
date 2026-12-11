class_name Admin
## Administrator-System (nur für Benny).
## 1. Admin-Login: Name + Code. Nur der Admin (Benny) kommt rein.
## 2. Admin-Chat mit Muse (Brudi): Benny schreibt einen Bug oder eine Idee rein,
##    die Nachricht wird in user://admin_messages.json gespeichert. Brudi liest die
##    Datei und fixt den Bug / baut die Idee direkt. (Prototyp: lokal gespeichert.)
## 3. Admin-Inventar: Alle Items, die es im Spiel gibt, sind gelistet. Der Admin kann
##    sie einfach benutzen (Geben-Button -> direkt in die Tasche / ausrüsten).
## Rechtssicher: Eigene Namen. Kein Metin2-Copy.

const SAVE_PATH := "user://admin.json"
const MESSAGES_PATH := "user://admin_messages.json"

# Admin-Zugang (nur für Benny). Code steht hier im Spiel-Code — Prototyp, kein Server.
const ADMIN_NAME := "Benny"
const ADMIN_CODE := "BRUDI"

var is_admin := false
var _messages: Array = []  # [{"time": "...", "from": "Benny"/"Brudi", "text": "..."}]

func _init() -> void:
	load_admin()
	load_messages()

## Einloggen: Name + Code prüfen. Gibt true zurück, wenn korrekt.
func login(p_name: String, p_code: String) -> bool:
	if p_name.strip_edges().to_lower() == ADMIN_NAME.to_lower() and p_code.strip_edges() == ADMIN_CODE:
		is_admin = true
		save_admin()
		return true
	return false

func logout() -> void:
	is_admin = false
	save_admin()

## Nachricht an Brudi schreiben (Bug / Idee). Wird gespeichert, Brudi liest sie.
func send_message(text: String) -> void:
	var clean: String = text.strip_edges()
	if clean == "":
		return
	var dt := Time.get_datetime_dict_from_system()
	var stamp := "%02d.%02d. %02d:%02d" % [dt["day"], dt["month"], dt["hour"], dt["minute"]]
	_messages.append({"time": stamp, "from": "Benny", "text": clean})
	# Lokale Bestätigung von Brudi (Prototyp: Brudi liest die Datei und antwortet im Chat)
	_messages.append({"time": stamp, "from": "Brudi", "text": "Notiert! Ich schaue mir das an und fixe/baue es. — Brudi"})
	if _messages.size() > 100:
		_messages = _messages.slice(_messages.size() - 100)
	save_messages()

func messages() -> Array:
	return _messages

## Alle Items, die es im Spiel gibt (Admin-Inventar). type: item/equipment/coins/level/mount
const ALL_ITEMS := [
	{"id": "shard", "name": "Schatten-Splitter", "type": "item", "amount": 10},
	{"id": "potion", "name": "Heiltrank (+30 HP)", "type": "item", "amount": 10},
	{"id": "strong_potion", "name": "Starker Heiltrank (+60 HP)", "type": "item", "amount": 10},
	{"id": "ore", "name": "Schatten-Erz", "type": "item", "amount": 10},
	{"id": "heart", "name": "Schatten-Herz (Quest-Item)", "type": "item", "amount": 10},
	{"id": "stone", "name": "Schutz-Stein", "type": "item", "amount": 10},
	{"id": "shop_key", "name": "Schlüssel zum Item-Shop", "type": "item", "amount": 1},
	{"id": "weapon_blade", "name": "Schatten-Klinge (Waffe, 2 Boni)", "type": "equipment", "slot": "weapon", "amount": 1},
	{"id": "weapon_sword", "name": "Schatten-Schwert (Waffe, 1 Bonus)", "type": "equipment", "slot": "weapon", "amount": 1},
	{"id": "armor", "name": "Schatten-Rüstung (2 Boni)", "type": "equipment", "slot": "armor", "amount": 1},
	{"id": "amulet", "name": "Schatten-Amulett (2 Boni)", "type": "equipment", "slot": "amulet", "amount": 1},
	{"id": "heart_amulet", "name": "Herz-Amulett (Duell-Bonus +15%)", "type": "equipment", "slot": "amulet", "amount": 1},
	{"id": "coins", "name": "1000 Schatten-Münzen", "type": "coins", "amount": 1000},
	{"id": "mount", "name": "Mount: Schatten-Wolf (+30% Tempo)", "type": "mount", "amount": 1},
	{"id": "level", "name": "Level +5", "type": "level", "amount": 5},
]

func load_admin() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var parsed = JSON.parse_string(file.get_as_text())
			file.close()
			if parsed is Dictionary:
				is_admin = bool(parsed.get("is_admin", false))

func save_admin() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"is_admin": is_admin}))
		file.close()

func load_messages() -> void:
	_messages.clear()
	if FileAccess.file_exists(MESSAGES_PATH):
		var file := FileAccess.open(MESSAGES_PATH, FileAccess.READ)
		if file:
			var parsed = JSON.parse_string(file.get_as_text())
			file.close()
			if parsed is Array:
				_messages = parsed

func save_messages() -> void:
	var file := FileAccess.open(MESSAGES_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(_messages))
		file.close()

func clear_all() -> void:
	is_admin = false
	_messages.clear()
	save_admin()
	save_messages()
