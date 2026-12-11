class_name Achievements
## Erfolge + Titel (Benny: Ja, 2026-12-11).
## Erfolge werden durch Zähler freigeschaltet (Kristalle, Wölfe, Schleime, Münzen, Level).
## Jeder Erfolg gibt einen Titel, der vor dem Namen im Chat steht.
## Fortschritt + freigeschaltete Erfolge werden in user://achievements.json gespeichert.

const SAVE_PATH := "user://achievements.json"

# id, name, desc, stat, target, title
const DEFS := [
	{"id": "crystal10", "name": "Kristall-Zerstörer", "desc": "Zerschlage 10 Schatten-Kristalle", "stat": "crystals", "target": 10, "title": "Kristall-Zerstörer"},
	{"id": "wolf50", "name": "Wolf-Jäger", "desc": "Besiege 50 Schatten-Wölfe", "stat": "wolves", "target": 50, "title": "Wolf-Jäger"},
	{"id": "slime25", "name": "Schleim-Jäger", "desc": "Besiege 25 Schatten-Schleime", "stat": "slimes", "target": 25, "title": "Schleim-Jäger"},
	{"id": "level10", "name": "Schatten-Held", "desc": "Erreiche Level 10", "stat": "level", "target": 10, "title": "Schatten-Held"},
	{"id": "coins500", "name": "Münz-Sammler", "desc": "Verdiene 500 Schatten-Münzen", "stat": "coins", "target": 500, "title": "Münz-Sammler"},
	{"id": "depth10", "name": "Höhlen-Taucher", "desc": "Erreiche Tiefe 10 in der Schatten-Höhle", "stat": "depth", "target": 10, "title": "Höhlen-Taucher"},
]

var stats := {"crystals": 0, "wolves": 0, "slimes": 0, "coins": 0, "level": 1, "depth": 0}
var unlocked: Array[String] = []
var active_title := ""

func _init() -> void:
	load_data()

func load_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		if parsed.has("stats") and parsed["stats"] is Dictionary:
			for k in stats.keys():
				if parsed["stats"].has(k):
					stats[k] = int(parsed["stats"][k])
		if parsed.has("unlocked") and parsed["unlocked"] is Array:
			unlocked.clear()
			for id in parsed["unlocked"]:
				unlocked.append(String(id))
		if parsed.has("active_title"):
			active_title = String(parsed["active_title"])

func save_data() -> void:
	var data := {"stats": stats, "unlocked": unlocked, "active_title": active_title}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()

## Zähler erhöhen (z.B. record("crystals", 1)). Gibt neu freigeschaltete Erfolge zurück.
func record(stat: String, amount: int = 1) -> Array:
	if not stats.has(stat):
		return []
	stats[stat] = int(stats[stat]) + amount
	var newly: Array = []
	for def in DEFS:
		if def["stat"] == stat and int(stats[stat]) >= int(def["target"]) and not unlocked.has(def["id"]):
			unlocked.append(def["id"])
			# Neuesten Titel automatisch anlegen, damit man ihn sofort im Chat sieht
			active_title = def["title"]
			newly.append(def)
	save_data()
	return newly

func set_level(level: int) -> Array:
	if level <= int(stats["level"]):
		return []
	stats["level"] = level
	var newly: Array = []
	for def in DEFS:
		if def["stat"] == "level" and level >= int(def["target"]) and not unlocked.has(def["id"]):
			unlocked.append(def["id"])
			active_title = def["title"]
			newly.append(def)
	save_data()
	return newly

func is_unlocked(id: String) -> bool:
	return unlocked.has(id)

func progress(def: Dictionary) -> int:
	return int(stats.get(def["stat"], 0))

func equip_title(title: String) -> void:
	active_title = title
	save_data()

static func clear_all() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
