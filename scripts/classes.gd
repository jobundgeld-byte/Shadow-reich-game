class_name GameClasses
## 4 Klassen (Benny: Ja, 2026-12-11). Jede Klasse: eigene Stats + eigene Waffe + 1 Skill.
## Schatten-Krieger (Schwert, tankig), Schatten-Klinge (Dolche, schnell),
## Blut-Magier (Zauberstab, Fernkampf, viel Schaden), Geist-Heiler (Stab, heilt).
## Auswahl wird in user://player_class.json gespeichert.

const SAVE_PATH := "user://player_class.json"

# id, name, desc, max_hp, damage, speed, attack_range, attack_cooldown,
# skill_name, skill_desc, skill_cooldown
# BALANCE (Benny, 2026-12-11): Skills müssen für PvM UND PvP fair sein.
# Regeln: 1. Alles skaliert mit Level/Angriff (keine festen Zahlen, die später nutzlos sind).
# 2. Kein hartes Unverwundbar (Krieger-Schild = 60% weniger Schaden, nicht 100%).
# 3. PvP-Schaden = 50% vom PvM-Schaden (kein One-Shot gegen Spieler).
# 4. Alle Skills etwa gleich stark (ähnlicher Nutzen pro Cooldown).
const DEFS := {
	"krieger": {
		"id": "krieger", "name": "Schatten-Krieger", "desc": "Schwert. Tankig, viel HP.",
		"max_hp": 120, "damage": 14, "speed": 210.0, "attack_range": 78.0, "attack_cooldown": 0.45,
		"skill_name": "Schatten-Schild", "skill_desc": "5 s lang 60% weniger Schaden.", "skill_cooldown": 18.0,
		"skill2_name": "Schatten-Schlag", "skill2_desc": "AoE um dich herum (200 px), Schaden skaliert.", "skill2_cooldown": 12.0, "skill2_min_level": 5,
	},
	"klinge": {
		"id": "klinge", "name": "Schatten-Klinge", "desc": "Dolche. Schnell, viel Schaden.",
		"max_hp": 90, "damage": 18, "speed": 260.0, "attack_range": 70.0, "attack_cooldown": 0.30,
		"skill_name": "Blitz-Angriff", "skill_desc": "4 s lang +60% Angriffstempo.", "skill_cooldown": 16.0,
		"skill2_name": "Doppel-Klinge", "skill2_desc": "Trifft das Ziel 2x hintereinander (2x Schaden).", "skill2_cooldown": 12.0, "skill2_min_level": 5,
	},
	"magier": {
		"id": "magier", "name": "Blut-Magier", "desc": "Zauberstab. Fernkampf, viel Schaden.",
		"max_hp": 80, "damage": 22, "speed": 200.0, "attack_range": 200.0, "attack_cooldown": 0.80,
		"skill_name": "Schatten-Blitz", "skill_desc": "Trifft alle Gegner in 220 px (Schaden skaliert mit Level). PvP: 50% Schaden.", "skill_cooldown": 14.0,
		"skill2_name": "Schatten-Feuer", "skill2_desc": "Fern-Angriff auf 1 Ziel (300 px), großer Schaden.", "skill2_cooldown": 12.0, "skill2_min_level": 5,
	},
	"heiler": {
		"id": "heiler", "name": "Geist-Heiler", "desc": "Stab. Heilt sich + Team.",
		"max_hp": 100, "damage": 10, "speed": 220.0, "attack_range": 80.0, "attack_cooldown": 0.50,
		"skill_name": "Geist-Heilung", "skill_desc": "Heilt sofort (skaliert mit Level + Max-HP).", "skill_cooldown": 18.0,
		"skill2_name": "Heil-Kreis", "skill2_desc": "Heilt dich 5 s lang (+20 HP/s).", "skill2_cooldown": 20.0, "skill2_min_level": 5,
	},
}

static func load_class_id() -> String:
	if not FileAccess.file_exists(SAVE_PATH):
		return ""
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return ""
	var text := file.get_as_text().strip_edges()
	file.close()
	if DEFS.has(text):
		return text
	return ""

static func save_class_id(class_id: String) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(class_id)
		file.close()

static func get_def(class_id: String) -> Dictionary:
	return DEFS.get(class_id, DEFS["krieger"])

static func clear() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
