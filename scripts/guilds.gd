class_name Guilds
## Gilden-System: Gilde erstellen/beitreten, Gilden-Level, Gilden-Chat, Gilden-Turnier (jeden Sonntag).
## Prototyp (noch kein echter Multiplayer-Server): Die Gilde ist lokal. Der Spieler ist
## Gründer, NPC-Mitglieder (Schatten-Lena, Blitz-Max, Mond-Kai) sind dabei und schreiben
## im Gilden-Chat. Gilden-EXP kommt von den Aktivitäten des Spielers (Kill, Quest, Boss).
## Gilden-Level 1–10: EXP nötig = 100 * Level. Turnier: Jeden Sonntag, Herausforderung
## "Besiege 10 Rivalen" — Sieg = Turnier-Sieg + 200 Münzen + Trophäe.
## Speichert in user://guild.json. Gilden-Chat in user://guild_chat.json.
## Rechtssicher: Eigene Namen. Kein Metin2-Copy.

const SAVE_PATH := "user://guild.json"
const CHAT_PATH := "user://guild_chat.json"

const NPC_MEMBERS := ["Schatten-Lena", "Blitz-Max", "Mond-Kai"]
const NPC_MESSAGES := [
	"Gute Arbeit, Bruda! Weiter so!",
	"Die Gilde wird immer stärker!",
	"Ich hab gerade 3 Wölfe besiegt. Und du?",
	"Wer kommt mit in die Höhle?",
	"Der Schatten-König hat keine Chance gegen uns!",
	"Level-Up! Ich bin jetzt Level %d!",
	"Hat jemand einen Schutz-Stein übrig?",
	"Sonntag ist Turnier! Seid ihr bereit?",
]

var guild_name := ""
var guild_level := 1
var guild_exp := 0
var tournament_wins := 0
var tournament_done_this_week := false
var _tournament_week := ""
var _chat_lines: Array[String] = []

func _init() -> void:
	load_guild()
	load_chat()

func exp_needed() -> int:
	return 100 * guild_level

func has_guild() -> bool:
	return guild_name != ""

func create_guild(p_name: String) -> bool:
	if has_guild() or p_name.strip_edges() == "":
		return false
	guild_name = p_name.strip_edges()
	guild_level = 1
	guild_exp = 0
	tournament_wins = 0
	tournament_done_this_week = false
	_tournament_week = _week_id()
	_chat_lines.clear()
	_chat_lines.append("System: Gilde '%s' gegründet! Willkommen!" % guild_name)
	save_guild()
	save_chat()
	return true

func leave_guild() -> void:
	guild_name = ""
	guild_level = 1
	guild_exp = 0
	tournament_wins = 0
	tournament_done_this_week = false
	_chat_lines.clear()
	save_guild()
	save_chat()

## Gilden-EXP geben (Kill/Quest/Boss). Level-Up bei genug EXP. Gibt true bei Level-Up zurück.
func add_exp(amount: int) -> bool:
	if not has_guild():
		return false
	guild_exp += amount
	var leveled := false
	while guild_level < 10 and guild_exp >= exp_needed():
		guild_exp -= exp_needed()
		guild_level += 1
		leveled = true
	save_guild()
	return leveled

## Ist heute Sonntag? (Turnier-Tag)
func is_sunday() -> bool:
	var dt := Time.get_datetime_dict_from_system()
	return int(dt["weekday"]) == 0  # 0 = Sonntag in Godot

func _week_id() -> String:
	var dt := Time.get_datetime_dict_from_system()
	return "%04d-%02d-W%02d" % [dt["year"], dt["month"], int(dt["day"]) / 7]

## Turnier diese Woche schon gemacht? (Reset bei neuer Woche)
func tournament_available() -> bool:
	if not has_guild():
		return false
	if _tournament_week != _week_id():
		_tournament_week = _week_id()
		tournament_done_this_week = false
		save_guild()
	return is_sunday() and not tournament_done_this_week

func complete_tournament() -> void:
	tournament_wins += 1
	tournament_done_this_week = true
	_tournament_week = _week_id()
	save_guild()

## Gilden-Chat: Nachricht hinzufügen (Spieler oder NPC)
func add_chat(sender: String, text: String) -> void:
	_chat_lines.append("%s: %s" % [sender, text])
	if _chat_lines.size() > 50:
		_chat_lines = _chat_lines.slice(_chat_lines.size() - 50)
	save_chat()

## Zufällige NPC-Nachricht (wird bei Ereignissen aufgerufen)
func npc_message() -> String:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var member: String = NPC_MEMBERS[rng.randi_range(0, NPC_MEMBERS.size() - 1)]
	var msg: String = NPC_MESSAGES[rng.randi_range(0, NPC_MESSAGES.size() - 1)]
	if "%d" in msg:
		msg = msg % rng.randi_range(2, 50)
	add_chat(member, msg)
	return "%s: %s" % [member, msg]

func chat_lines() -> Array[String]:
	return _chat_lines

func members() -> Array[String]:
	if not has_guild():
		return []
	var out: Array[String] = ["Du (Gründer)"]
	for m in NPC_MEMBERS:
		out.append(m)
	return out

func load_guild() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var parsed = JSON.parse_string(file.get_as_text())
			file.close()
			if parsed is Dictionary:
				guild_name = parsed.get("name", "")
				guild_level = int(parsed.get("level", 1))
				guild_exp = int(parsed.get("exp", 0))
				tournament_wins = int(parsed.get("tournament_wins", 0))
				tournament_done_this_week = bool(parsed.get("tournament_done", false))
				_tournament_week = parsed.get("week", "")

func save_guild() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({
			"name": guild_name, "level": guild_level, "exp": guild_exp,
			"tournament_wins": tournament_wins, "tournament_done": tournament_done_this_week,
			"week": _tournament_week}))
		file.close()

func load_chat() -> void:
	_chat_lines.clear()
	if FileAccess.file_exists(CHAT_PATH):
		var file := FileAccess.open(CHAT_PATH, FileAccess.READ)
		if file:
			var parsed = JSON.parse_string(file.get_as_text())
			file.close()
			if parsed is Array:
				for line in parsed:
					_chat_lines.append(str(line))

func save_chat() -> void:
	var file := FileAccess.open(CHAT_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(_chat_lines))
		file.close()

func clear_all() -> void:
	guild_name = ""
	guild_level = 1
	guild_exp = 0
	tournament_wins = 0
	tournament_done_this_week = false
	_tournament_week = ""
	_chat_lines.clear()
	save_guild()
	save_chat()
