class_name Bonuses
## Bonus-System (Metin2-Konzept, aber eigene Namen + eigene Werte — KEIN Copy).
## Idee aus Metin2: Ausrüstung hat Bonus-Attribute. PvM-Boni (gegen Monster) und
## PvP-Boni (gegen Spieler) sind getrennt. Man baut sich verschiedene Sets für
## PvM (Farmen) und PvP (Duell). Boni sind zufällig und können neu gewürfelt werden.
## Eigene Namen (Shadow-Reich): Monster-Bonus, Duell-Bonus, Duell-Abwehr, Krit, Tempo, Leben.
## Rechtssicher: Konzept (Boni auf Ausrüstung) ist eine generische Spielmechanik,
## Namen/Werte/UI sind neu. Kein "Stark gegen Monster/Menschen" aus Metin2.

# Bonus-Typen: id, name, desc, max_wert (%), pvm (gegen Monster) oder pvp (gegen Spieler)
const DEFS := {
	"monster_dmg": {"id": "monster_dmg", "name": "Monster-Bonus", "desc": "+% Schaden gegen Monster (PvM)", "max": 20, "kind": "pvm"},
	"boss_dmg": {"id": "boss_dmg", "name": "Boss-Bonus", "desc": "+% Schaden gegen Bosse", "max": 25, "kind": "pvm"},
	"duel_dmg": {"id": "duel_dmg", "name": "Duell-Bonus", "desc": "+% Schaden gegen Spieler (PvP)", "max": 20, "kind": "pvp"},
	"duel_def": {"id": "duel_def", "name": "Duell-Abwehr", "desc": "-% Schaden von Spielern (PvP)", "max": 15, "kind": "pvp"},
	"crit": {"id": "crit", "name": "Krit-Chance", "desc": "+% Chance auf kritischen Treffer (2x Schaden)", "max": 10, "kind": "all"},
	"tempo": {"id": "tempo", "name": "Tempo", "desc": "+% Angriffstempo", "max": 10, "kind": "all"},
	"max_hp": {"id": "max_hp", "name": "Leben", "desc": "+ Max-HP", "max": 50, "kind": "all"},
	"exp": {"id": "exp", "name": "EXP-Bonus", "desc": "+% EXP", "max": 20, "kind": "all"},
	"coins": {"id": "coins", "name": "Münz-Bonus", "desc": "+% Schatten-Münzen", "max": 20, "kind": "all"},
}

const PVM_TYPES := ["monster_dmg", "boss_dmg", "crit", "tempo", "max_hp", "exp", "coins"]
const PVP_TYPES := ["duel_dmg", "duel_def", "crit", "tempo", "max_hp"]

## Zufälligen Bonus erzeugen (für neue Ausrüstung). Wert: 5 bis max.
static func random_bonus(rng: RandomNumberGenerator, pvp: bool = false) -> Dictionary:
	var pool: Array = PVP_TYPES if pvp else PVM_TYPES
	var bonus_id: String = pool[rng.randi_range(0, pool.size() - 1)]
	var max_v: int = int(DEFS[bonus_id]["max"])
	var value: int = rng.randi_range(5, max_v)
	return {"id": bonus_id, "value": value}

## Bonus als Text, z.B. "Monster-Bonus +12%"
static func text(bonus: Dictionary) -> String:
	var def: Dictionary = DEFS.get(bonus["id"], {})
	var unit := "%" if bonus["id"] != "max_hp" else ""
	return "%s +%d%s" % [def.get("name", bonus["id"]), int(bonus["value"]), unit]

## Summe eines Bonus-Typs über eine Liste von Boni (z.B. alle ausgerüsteten Items)
static func total(bonuses: Array, bonus_id: String) -> int:
	var sum := 0
	for b in bonuses:
		if b is Dictionary and b.get("id", "") == bonus_id:
			sum += int(b["value"])
	return sum

## Schaden mit Bonus berechnen (PvM: Monster/Boss, PvP: Duell, Krit extra).
## base = Grundschaden, is_pvp = gegen Spieler, is_boss = gegen Boss.
## Gibt [schaden, ist_krit] zurück.
static func calc_damage(base: int, bonuses: Array, is_pvp: bool, is_boss: bool, rng: RandomNumberGenerator) -> Array:
	var dmg := float(base)
	if is_pvp:
		dmg *= 1.0 + float(total(bonuses, "duel_dmg")) / 100.0
	else:
		dmg *= 1.0 + float(total(bonuses, "monster_dmg")) / 100.0
		if is_boss:
			dmg *= 1.0 + float(total(bonuses, "boss_dmg")) / 100.0
	var is_crit := false
	var crit_chance: int = total(bonuses, "crit")
	if crit_chance > 0 and rng.randi_range(1, 100) <= crit_chance:
		dmg *= 2.0
		is_crit = true
	return [int(round(dmg)), is_crit]
