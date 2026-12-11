class_name Ideas
## Ideen-System: speichert Spieler-Ideen lokal als JSON (user://ideas.json).
## Jede Idee: Spielername, Datum, Titel, Beschreibung, Kategorie, Likes, Status.
## Kategorien: Neuer Boss / Waffe / Map / Bug / Sonstiges.
## Status: Neu / Geprüft / Geplant / Eingebaut / Abgelehnt.
## (Echter Server + Datenbank kommen nach Version 1.0; bis dahin lokal.)

const SAVE_PATH := "user://ideas.json"
const CATEGORIES := ["Neuer Boss", "Waffe", "Map", "Bug", "Sonstiges"]

static func load_ideas() -> Array:
	if not FileAccess.file_exists(SAVE_PATH):
		return []
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return []
	var text := file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(text)
	if parsed is Array:
		return parsed
	return []

static func save_idea(player_name: String, title: String, description: String, category: String) -> Dictionary:
	var ideas := load_ideas()
	var idea := {
		"player": player_name,
		"date": Time.get_date_string_from_system(),
		"title": title,
		"description": description,
		"category": category,
		"likes": 0,
		"status": "Neu",
	}
	ideas.append(idea)
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(ideas, "\t"))
		file.close()
	return idea

static func count() -> int:
	return load_ideas().size()

static func clear_all() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
