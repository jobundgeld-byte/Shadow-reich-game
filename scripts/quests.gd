class_name Quests
## Quest-System: Hauptstory (Lvl 1–99) + Haupt-Questreihe (Herz) + Tagesquests + Nebenquests (kategorisiert) + Reiter-Quest.
## HAUPTSTORY "Der Schatten-König": Die Welt ist in Dunkelheit gehüllt. Der Schatten-König
## hat das Licht gestohlen. Der Spieler sammelt Schatten-Herzen, besiegt Bosse und stellt
## sich am Ende dem Schatten-König. Belohnung am Ende: Schlüssel zum Item-Shop
## (1 Echtgeld-Item gratis aussuchen).
## Nebenquests (kategorisiert): Waffen, Rüstung, Ausrüstung verbessern, Fähigkeiten verbessern.
## Reiter-Quest ab Lvl 20: Mount Schatten-Wolf (+30% Tempo).
## Speichert in user://quests.json. Tagesquests setzen sich bei Datumswechsel zurück.

const SAVE_PATH := "user://quests.json"

# id, title, desc, event, target, reward_coins, reward_item, daily, needs, min_level, category
const DEFS := {
	# --- HAUPTSTORY: Der Schatten-König (Lvl 1–99) ---
	"story1": {"id": "story1", "title": "Die Dunkelheit erwacht", "desc": "Das Schatten-Dorf ist in Dunkelheit gehüllt. Der Älteste bittet dich: Vertreibe 5 Schleime!", "event": "slime", "target": 5, "reward_coins": 20, "reward_item": "", "daily": false, "needs": "", "min_level": 1, "category": "Story"},
	"story2": {"id": "story2", "title": "Der erste Kristall", "desc": "Die Schatten-Kristalle saugen das Licht. Zerschlage 3 Kristalle!", "event": "crystal", "target": 3, "reward_coins": 50, "reward_item": "", "daily": false, "needs": "story1", "min_level": 5, "category": "Story"},
	"story3": {"id": "story3", "title": "Die Wölfe des Waldes", "desc": "Schatten-Wölfe streunen im Kristall-Wald. Besiege 10 Wölfe!", "event": "wolf", "target": 10, "reward_coins": 80, "reward_item": "", "daily": false, "needs": "story2", "min_level": 10, "category": "Story"},
	"story4": {"id": "story4", "title": "Die Höhle ruft", "desc": "Tief unten in der Schatten-Höhle lauert etwas. Erreiche Tiefe 5!", "event": "depth", "target": 5, "reward_coins": 100, "reward_item": "", "daily": false, "needs": "story3", "min_level": 15, "category": "Story"},
	"story5": {"id": "story5", "title": "Der Schatten-Wolf", "desc": "Ein wilder Schatten-Wolf lässt sich nur von einem wahren Kämpfer zähmen. Besiege 3 Rivalen in der Arena — der Wolf wird dein Reittier!", "event": "rival", "target": 3, "reward_coins": 100, "reward_item": "mount", "daily": false, "needs": "story4", "min_level": 20, "category": "Story"},
	"story6": {"id": "story6", "title": "Der Schatten-Riese", "desc": "Der Schatten-Riese erscheint alle 30 Minuten im Dorf. Besiege ihn 1x!", "event": "boss", "target": 1, "reward_coins": 150, "reward_item": "", "daily": false, "needs": "story5", "min_level": 30, "category": "Story"},
	"story7": {"id": "story7", "title": "Herz-Sammler", "desc": "Der Schatten-König braucht die Herzen. Sammle 5 Schatten-Herzen, bevor er sie bekommt!", "event": "heart", "target": 5, "reward_coins": 200, "reward_item": "", "daily": false, "needs": "story6", "min_level": 40, "category": "Story"},
	"story8": {"id": "story8", "title": "Arena-Champion", "desc": "Nur der Stärkste darf dem Schatten-König gegenübertreten. Besiege 20 Rivalen!", "event": "rival", "target": 20, "reward_coins": 250, "reward_item": "", "daily": false, "needs": "story7", "min_level": 50, "category": "Story"},
	"story9": {"id": "story9", "title": "Die tiefe Höhle", "desc": "Der Schatten-König versteckt sich in der tiefsten Etage. Erreiche Tiefe 50!", "event": "depth", "target": 50, "reward_coins": 300, "reward_item": "", "daily": false, "needs": "story8", "min_level": 70, "category": "Story"},
	"story10": {"id": "story10", "title": "Der Schatten-König", "desc": "Sammle 10 Schatten-Herzen und schwäche den Bann! Das Licht flackert schon.", "event": "heart", "target": 10, "reward_coins": 500, "reward_item": "", "daily": false, "needs": "story9", "min_level": 90, "category": "Story"},
	"story11": {"id": "story11", "title": "Die letzte Prüfung", "desc": "Der Schatten-König schickt seine stärksten Krieger. Besiege 30 Rivalen in der Arena!", "event": "rival", "target": 30, "reward_coins": 400, "reward_item": "", "daily": false, "needs": "story10", "min_level": 95, "category": "Story"},
	"story12": {"id": "story12", "title": "Tiefster Abgrund", "desc": "Nur wer die tiefste Etage erreicht, darf dem König gegenübertreten. Erreiche Tiefe 100!", "event": "depth", "target": 100, "reward_coins": 500, "reward_item": "", "daily": false, "needs": "story11", "min_level": 98, "category": "Story"},
	"story13": {"id": "story13", "title": "FINALE: Der Schatten-König", "desc": "FINALE (Level 100): Besiege den Schatten-Riesen 5x und brich den Bann für immer! Das Licht kehrt zurück — und du bekommst den Schlüssel zum Item-Shop (1 Echtgeld-Item gratis) + 1000 Münzen!", "event": "boss", "target": 5, "reward_coins": 1000, "reward_item": "shop_key", "daily": false, "needs": "story12", "min_level": 100, "category": "Story"},
	# --- HAUPT-QUESTREIHE: Schatten-Herz (wie bisher) ---
	"herz1": {"id": "herz1", "title": "Das erste Herz", "desc": "Besiege den Schatten-Boss und sammle 1 Schatten-Herz.", "event": "heart", "target": 1, "reward_coins": 50, "reward_item": "", "daily": false, "needs": "", "min_level": 1, "category": "Herz"},
	"herz2": {"id": "herz2", "title": "Herz-Jäger", "desc": "Sammle 3 Schatten-Herzen vom Schatten-Boss.", "event": "heart", "target": 3, "reward_coins": 200, "reward_item": "heart_amulet", "daily": false, "needs": "herz1", "min_level": 1, "category": "Herz"},
	"arena1": {"id": "arena1", "title": "Arena-Kämpfer", "desc": "Besiege 5 Rivalen in der Schatten-Arena.", "event": "rival", "target": 5, "reward_coins": 100, "reward_item": "", "daily": false, "needs": "herz2", "min_level": 1, "category": "Herz"},
	# --- TAGESQUESTS ---
	"daily_crystal": {"id": "daily_crystal", "title": "Kristall-Zerstörer (heute)", "desc": "Zerschlage 3 Schatten-Kristalle.", "event": "crystal", "target": 3, "reward_coins": 30, "reward_item": "", "daily": true, "needs": "", "min_level": 1, "category": "Tages"},
	"daily_rival": {"id": "daily_rival", "title": "Rivalen-Jäger (heute)", "desc": "Besiege 5 Rivalen in der Arena.", "event": "rival", "target": 5, "reward_coins": 40, "reward_item": "", "daily": true, "needs": "", "min_level": 1, "category": "Tages"},
	"daily_shard": {"id": "daily_shard", "title": "Splitter-Sammler (heute)", "desc": "Sammle 10 Schatten-Splitter.", "event": "shard", "target": 10, "reward_coins": 25, "reward_item": "", "daily": true, "needs": "", "min_level": 1, "category": "Tages"},
	# --- NEBENQUESTS: Waffen ---
	"side_weapon1": {"id": "side_weapon1", "title": "Schmiede dein Schwert", "desc": "Stelle 1 Item an der Werkbank her.", "event": "craft", "target": 1, "reward_coins": 30, "reward_item": "", "daily": false, "needs": "", "min_level": 1, "category": "Waffen"},
	"side_weapon2": {"id": "side_weapon2", "title": "Scharfe Klinge", "desc": "Teile insgesamt 5000 Schaden aus.", "event": "damage", "target": 5000, "reward_coins": 50, "reward_item": "", "daily": false, "needs": "side_weapon1", "min_level": 1, "category": "Waffen"},
	# --- NEBENQUESTS: Rüstung ---
	"side_armor1": {"id": "side_armor1", "title": "Gut gerüstet", "desc": "Kaufe eine Schatten-Rüstung im Shop.", "event": "buy_armor", "target": 1, "reward_coins": 30, "reward_item": "", "daily": false, "needs": "", "min_level": 1, "category": "Rüstung"},
	"side_armor2": {"id": "side_armor2", "title": "Eisenhaut", "desc": "Erreiche Level 10.", "event": "level", "target": 10, "reward_coins": 50, "reward_item": "", "daily": false, "needs": "side_armor1", "min_level": 1, "category": "Rüstung"},
	# --- NEBENQUESTS: Ausrüstung verbessern ---
	"side_improve1": {"id": "side_improve1", "title": "Bonus-Jäger", "desc": "Würfle 3x einen Bonus neu (AUSRÜSTUNG → Bonus ändern).", "event": "reroll", "target": 3, "reward_coins": 40, "reward_item": "", "daily": false, "needs": "", "min_level": 1, "category": "Verbessern"},
	"side_improve2": {"id": "side_improve2", "title": "Perfekte Boni", "desc": "Sammle 20 Schatten-Erz (für die Werkbank).", "event": "ore", "target": 20, "reward_coins": 60, "reward_item": "", "daily": false, "needs": "side_improve1", "min_level": 1, "category": "Verbessern"},
	# --- NEBENQUESTS: Farmen/Sammeln (für alles was es gibt) ---
	"side_farm1": {"id": "side_farm1", "title": "Splitter-Jäger", "desc": "Sammle 50 Schatten-Splitter.", "event": "shard", "target": 50, "reward_coins": 60, "reward_item": "", "daily": false, "needs": "", "min_level": 1, "category": "Farmen"},
	"side_farm2": {"id": "side_farm2", "title": "Erz-Sammler", "desc": "Sammle 50 Schatten-Erz.", "event": "ore", "target": 50, "reward_coins": 80, "reward_item": "", "daily": false, "needs": "side_farm1", "min_level": 1, "category": "Farmen"},
	"side_farm3": {"id": "side_farm3", "title": "Schleim-Plage", "desc": "Besiege 100 Schleime.", "event": "slime", "target": 100, "reward_coins": 100, "reward_item": "", "daily": false, "needs": "", "min_level": 1, "category": "Farmen"},
	"side_farm4": {"id": "side_farm4", "title": "Wolfs-Rudel", "desc": "Besiege 100 Wölfe.", "event": "wolf", "target": 100, "reward_coins": 120, "reward_item": "", "daily": false, "needs": "side_farm3", "min_level": 1, "category": "Farmen"},
	"side_farm5": {"id": "side_farm5", "title": "Kristall-Meister", "desc": "Zerschlage 50 Schatten-Kristalle.", "event": "crystal", "target": 50, "reward_coins": 150, "reward_item": "", "daily": false, "needs": "", "min_level": 1, "category": "Farmen"},
	"side_farm6": {"id": "side_farm6", "title": "Boss-Jäger", "desc": "Besiege den Schatten-Riesen 10x.", "event": "boss", "target": 10, "reward_coins": 300, "reward_item": "", "daily": false, "needs": "side_farm5", "min_level": 1, "category": "Farmen"},
	# --- NEBENQUESTS: Fähigkeiten verbessern ---
	"side_skill1": {"id": "side_skill1", "title": "Skill-Meister", "desc": "Benutze 20x einen Skill.", "event": "skill_use", "target": 20, "reward_coins": 30, "reward_item": "", "daily": false, "needs": "", "min_level": 1, "category": "Fähigkeiten"},
	"side_skill2": {"id": "side_skill2", "title": "Spezialist", "desc": "Erreiche Level 5 und schalte die Spezial-Attacke frei.", "event": "level", "target": 5, "reward_coins": 50, "reward_item": "", "daily": false, "needs": "side_skill1", "min_level": 1, "category": "Fähigkeiten"},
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

## Fortschritt für ein Ereignis erhöhen. Gibt fertige Quests zurück.
## "level" ist speziell: progress = aktuelles Level (nicht addiert, sondern gesetzt).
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
		if event == "level":
			st["progress"] = maxi(int(st["progress"]), amount)
		else:
			st["progress"] = mini(int(def["target"]), int(st["progress"]) + amount)
		_state[qid] = st
		if int(st["progress"]) >= int(def["target"]):
			finished.append(qid)
	save_quests()
	return finished

## Ist die Quest freigeschaltet? (Vorherige Quest abgeholt + Mindest-Level erreicht)
## min_level wird vom Aufrufer (main.gd) mit dem Spieler-Level geprüft — hier nur "needs".
func is_unlocked(qid: String, player_level: int = 1) -> bool:
	var def: Dictionary = DEFS.get(qid, {})
	var needs: String = def.get("needs", "")
	if needs != "":
		var prev: Dictionary = _state.get(needs, {})
		if not bool(prev.get("claimed", false)):
			return false
	if player_level < int(def.get("min_level", 1)):
		return false
	return true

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
func visible_quests(player_level: int = 1) -> Array:
	var out: Array = []
	for qid in DEFS.keys():
		if is_unlocked(qid, player_level) or is_claimed(qid):
			out.append(DEFS[qid])
	return out
