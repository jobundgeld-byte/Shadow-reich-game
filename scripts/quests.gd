class_name Quests
## Quest-System: Haupt-Questreihe (Schatten-Herz) + Tagesquests.
## Hauptquests (nacheinander, erst nach Abholen der vorherigen frei):
## 1. "Das erste Herz" — 1 Schatten-Herz sammeln (Boss-Drop). Belohnung: 50 Münzen.
## 2. "Herz-Jäger" — 3 Schatten-Herzen sammeln. Belohnung: 200 Münzen + Herz-Amulett (Duell-Bonus +15%).
## 3. "Arena-Kämpfer" — 5 Rivalen in der Arena besiegen. Belohnung: 100 Münzen.
## Tagesquests (jeden Tag neu, Reset um Mitternacht):
## - "Kristall-Zerstörer" — 3 Kristalle zerschlagen. Belohnung: 30 Münzen.
## - "Rivalen-Jäger" — 5 Rivalen besiegen. Belohnung: 40 Münzen.
## - "Splitter-Sammler" — 10 Schatten-Splitter sammeln. Belohnung: 25 Münzen.
## Speichert in user://quests.json. Tagesquests setzen sich bei Datumswechsel zurück.

const SAVE_PATH := "user://quests.json"

# id, title, desc, event (Fortschritt), target, reward_coins, reward_item, daily, needs (vorherige Quest)
const DEFS := {
	"herz1": {"id": "herz1", "title": "Das erste Herz", "desc": "Besiege den Schatten-Boss und sammle 1 Schatten-Herz.", "event": "heart", "target": 1, "reward_coins": 50, "reward_item": "", "daily": false, "needs": ""},
	"herz2": {"id": "herz2", "title": "Herz-Jäger", "desc": "Sammle 3 Schatten-Herzen vom Schatten-Boss.", "event": "heart", "target": 3, "reward_coins": 200, "reward_item": "heart_amulet", "daily": false, "needs": "herz1"},
	"arena1": {"id": "arena1", "title": "Arena-Kämpfer", "desc": "Besiege 5 Rivalen in der Schatten-Arena.", "event": "rival", "target": 5, "reward_coins": 100, "reward_item": "", "daily": false, "needs": "herz2"},
	"daily_crystal": {"id": "daily_crystal", "title": "Kristall-Zerstörer (heute)", "desc": "Zerschlage 3 Schatten-Kristalle.", "event": "crystal", "target": 3, "reward_coins": 30, "reward_item": "", "daily": true, "needs": ""},
	"daily_rival": {"id": "daily_rival", "title": "Rivalen-Jäger (heute)", "desc": "Besiege 5 Rivalen in der Arena.", "event": "rival", "target": 5, "reward_coins": 40, "reward_item": "", "daily": true, "needs": ""},
	"daily_shard": {"id": "daily_shard", "title": "Splitter-Sammler (heute)", "desc": "Sammle 10 Schatten-Splitter.", "event": "shard", "target": 10, "reward_coins": 25, "reward_item": "", "daily": true, "needs": ""},
}

var _state := {}  # quest_id -> {"progress": int, "claimed": bool}
var _date := ""

func _init() -> void:
	_date = _today()
	load_quests()

func _today() -> String:
	var dt := Time.get_datetime_dict_from_system()
	return "%04d-%02d-%02d" % [dt["year"], dt["month"], dt["day"]]

func load_quests() -> void:
	_state = {}
	if FileAccess.file_exists(SAVE_PATH):
		var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file:
			var parsed = JSON.parse_string(file.get_as_text())
			file.close()
			if parsed is Dictionary:
				_state = parsed.get("quests", {})
				_date = parsed.get("date", _today())
	# Tagesquests bei Datumswechsel zurücksetzen
	if _date != _today():
		_date = _today()
		for qid in DEFS.keys():
			if bool(DEFS[qid]["daily"]):
				_state.erase(qid)
		save_quests()
	# Alle Quests mit 0 initialisieren
	for qid in DEFS.keys():
		if not _state.has(qid):
			_state[qid] = {"progress": 0, "claimed": false}
	save_quests()

func save_quests() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"date": _date, "quests": _state}))
		file.close()

func clear_all() -> void:
	_state = {}
	_date = _today()
	for qid in DEFS.keys():
		_state[qid] = {"progress": 0, "claimed": false}
	save_quests()

## Fortschritt für ein Ereignis (heart/rival/crystal/shard) erhöhen. Gibt fertige Quests zurück.
func record(event: String, amount: int = 1) -> Array:
	var finished: Array = []
	for qid in DEFS.keys():
		var def: Dictionary = DEFS[qid]
		if def["event"] != event:
			continue
		if not is_unlocked(qid):
			continue
		var st: Dictionary = _state[qid]
		if bool(st["claimed"]):
			continue
		st["progress"] = mini(int(def["target"]), int(st["progress"]) + amount)
		_state[qid] = st
		if int(st["progress"]) >= int(def["target"]):
			finished.append(qid)
	save_quests()
	return finished

## Ist die Quest freigeschaltet? (Vorherige Quest abgeholt + nicht täglich abgelaufen)
func is_unlocked(qid: String) -> bool:
	var def: Dictionary = DEFS.get(qid, {})
	var needs: String = def.get("needs", "")
	if needs == "":
		return true
	var prev: Dictionary = _state.get(needs, {})
	return bool(prev.get("claimed", false))

func progress(qid: String) -> int:
	return int(_state.get(qid, {"progress": 0})["progress"])

func is_done(qid: String) -> bool:
	var def: Dictionary = DEFS.get(qid, {})
	return progress(qid) >= int(def.get("target", 1))

func is_claimed(qid: String) -> bool:
	return bool(_state.get(qid, {"claimed": false})["claimed"])

## Belohnung abholen. Gibt die Quest-Definition zurück (für Münzen/Item in main.gd).
func claim(qid: String) -> Dictionary:
	if not is_done(qid) or is_claimed(qid):
		return {}
	var st: Dictionary = _state[qid]
	st["claimed"] = true
	_state[qid] = st
	save_quests()
	return DEFS[qid]

## Alle sichtbaren Quests für das Panel (freigeschaltet oder abgeholt, Tagesquests immer)
func visible_quests() -> Array:
	var out: Array = []
	for qid in DEFS.keys():
		if is_unlocked(qid) or is_claimed(qid):
			out.append(DEFS[qid])
	return out
