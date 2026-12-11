class_name EquipmentCatalog
## Ausrüstungs-Katalog: Alle Waffen, Rüstungen und Accessoires im Spiel (eigene Namen/Designs).
## Umfang wie bei einem großen MMORPG (Metin2 hat ~278 Waffen, 324 Rüstungen/Accessoires —
## wir bauen einen eigenen Katalog mit 55+ Items in Stufen, der mit dem Level wächst).
## Waffen: 4 Klassen × 5 Stufen (Lvl 1/20/40/60/80). Rüstung: 10 Stufen (Lvl 1–90).
## Accessoires: Helm, Stiefel, Schild, Ring, Kette — je 5 Stufen (Lvl 10/30/50/70/90).
## Jede Stufe: Name, Mindest-Level, Preis (Münzen), Bonus (Schaden/HP) + 1–2 zufällige Boni.
## Rechtssicher: Eigene Namen. Kein Metin2-Copy.

# Waffen: id, name, klasse, min_level, preis, schaden_bonus, anzahl_boni
const WEAPONS := [
	{"id": "sword1", "name": "Schatten-Schwert", "class": "krieger", "min_level": 1, "price": 50, "dmg": 0, "bonuses": 1},
	{"id": "sword2", "name": "Schatten-Säbel", "class": "krieger", "min_level": 20, "price": 200, "dmg": 5, "bonuses": 1},
	{"id": "sword3", "name": "Schatten-Klinge", "class": "krieger", "min_level": 40, "price": 500, "dmg": 10, "bonuses": 2},
	{"id": "sword4", "name": "Schatten-Großschwert", "class": "krieger", "min_level": 60, "price": 1000, "dmg": 15, "bonuses": 2},
	{"id": "sword5", "name": "Schatten-Königsschwert", "class": "krieger", "min_level": 80, "price": 2000, "dmg": 25, "bonuses": 3},
	{"id": "dagger1", "name": "Schatten-Dolch", "class": "klinge", "min_level": 1, "price": 50, "dmg": 0, "bonuses": 1},
	{"id": "dagger2", "name": "Schatten-Dolche", "class": "klinge", "min_level": 20, "price": 200, "dmg": 5, "bonuses": 1},
	{"id": "dagger3", "name": "Schatten-Fänge", "class": "klinge", "min_level": 40, "price": 500, "dmg": 10, "bonuses": 2},
	{"id": "dagger4", "name": "Schatten-Tanz", "class": "klinge", "min_level": 60, "price": 1000, "dmg": 15, "bonuses": 2},
	{"id": "dagger5", "name": "Schatten-Königsdolche", "class": "klinge", "min_level": 80, "price": 2000, "dmg": 25, "bonuses": 3},
	{"id": "staff1", "name": "Schatten-Stab", "class": "magier", "min_level": 1, "price": 50, "dmg": 0, "bonuses": 1},
	{"id": "staff2", "name": "Schatten-Zauberstab", "class": "magier", "min_level": 20, "price": 200, "dmg": 5, "bonuses": 1},
	{"id": "staff3", "name": "Schatten-Kristallstab", "class": "magier", "min_level": 40, "price": 500, "dmg": 10, "bonuses": 2},
	{"id": "staff4", "name": "Schatten-Magierstab", "class": "magier", "min_level": 60, "price": 1000, "dmg": 15, "bonuses": 2},
	{"id": "staff5", "name": "Schatten-Königsstab", "class": "magier", "min_level": 80, "price": 2000, "dmg": 25, "bonuses": 3},
	{"id": "heal1", "name": "Geist-Stab", "class": "heiler", "min_level": 1, "price": 50, "dmg": 0, "bonuses": 1},
	{"id": "heal2", "name": "Geist-Zauberstab", "class": "heiler", "min_level": 20, "price": 200, "dmg": 5, "bonuses": 1},
	{"id": "heal3", "name": "Geist-Kristallstab", "class": "heiler", "min_level": 40, "price": 500, "dmg": 10, "bonuses": 2},
	{"id": "heal4", "name": "Geist-Heilerstab", "class": "heiler", "min_level": 60, "price": 1000, "dmg": 15, "bonuses": 2},
	{"id": "heal5", "name": "Geist-Königsstab", "class": "heiler", "min_level": 80, "price": 2000, "dmg": 25, "bonuses": 3},
]

# Rüstung: id, name, min_level, preis, hp_bonus, anzahl_boni
const ARMORS := [
	{"id": "armor1", "name": "Schatten-Rüstung", "min_level": 1, "price": 100, "hp": 0, "bonuses": 2},
	{"id": "armor2", "name": "Schatten-Leder", "min_level": 10, "price": 150, "hp": 10, "bonuses": 2},
	{"id": "armor3", "name": "Schatten-Platte", "min_level": 20, "price": 250, "hp": 20, "bonuses": 2},
	{"id": "armor4", "name": "Schatten-Ketten", "min_level": 30, "price": 400, "hp": 30, "bonuses": 2},
	{"id": "armor5", "name": "Schatten-Stahl", "min_level": 40, "price": 600, "hp": 40, "bonuses": 2},
	{"id": "armor6", "name": "Schatten-Mithril", "min_level": 50, "price": 900, "hp": 50, "bonuses": 3},
	{"id": "armor7", "name": "Schatten-Drachen", "min_level": 60, "price": 1300, "hp": 60, "bonuses": 3},
	{"id": "armor8", "name": "Schatten-König", "min_level": 70, "price": 1800, "hp": 70, "bonuses": 3},
	{"id": "armor9", "name": "Schatten-Legenden", "min_level": 80, "price": 2500, "hp": 80, "bonuses": 3},
	{"id": "armor10", "name": "Schatten-Götter", "min_level": 90, "price": 3500, "hp": 100, "bonuses": 3},
]

# Accessoires: slot, id, name, min_level, preis, anzahl_boni (1–2)
const ACCESSORIES := [
	{"slot": "helmet", "id": "helm1", "name": "Schatten-Helm", "min_level": 10, "price": 80, "bonuses": 1},
	{"slot": "helmet", "id": "helm2", "name": "Schatten-Haube", "min_level": 30, "price": 200, "bonuses": 1},
	{"slot": "helmet", "id": "helm3", "name": "Schatten-Krone", "min_level": 50, "price": 500, "bonuses": 2},
	{"slot": "helmet", "id": "helm4", "name": "Schatten-Diadem", "min_level": 70, "price": 1000, "bonuses": 2},
	{"slot": "helmet", "id": "helm5", "name": "Schatten-Königskrone", "min_level": 90, "price": 1800, "bonuses": 2},
	{"slot": "boots", "id": "boot1", "name": "Schatten-Stiefel", "min_level": 10, "price": 80, "bonuses": 1},
	{"slot": "boots", "id": "boot2", "name": "Schatten-Schuhe", "min_level": 30, "price": 200, "bonuses": 1},
	{"slot": "boots", "id": "boot3", "name": "Schatten-Läufer", "min_level": 50, "price": 500, "bonuses": 2},
	{"slot": "boots", "id": "boot4", "name": "Schatten-Wind", "min_level": 70, "price": 1000, "bonuses": 2},
	{"slot": "boots", "id": "boot5", "name": "Schatten-Königsstiefel", "min_level": 90, "price": 1800, "bonuses": 2},
	{"slot": "shield", "id": "shield1", "name": "Schatten-Schild", "min_level": 10, "price": 80, "bonuses": 1},
	{"slot": "shield", "id": "shield2", "name": "Schatten-Rundschild", "min_level": 30, "price": 200, "bonuses": 1},
	{"slot": "shield", "id": "shield3", "name": "Schatten-Turm", "min_level": 50, "price": 500, "bonuses": 2},
	{"slot": "shield", "id": "shield4", "name": "Schatten-Wall", "min_level": 70, "price": 1000, "bonuses": 2},
	{"slot": "shield", "id": "shield5", "name": "Schatten-Königsschild", "min_level": 90, "price": 1800, "bonuses": 2},
	{"slot": "ring", "id": "ring1", "name": "Schatten-Ring", "min_level": 10, "price": 80, "bonuses": 1},
	{"slot": "ring", "id": "ring2", "name": "Schatten-Band", "min_level": 30, "price": 200, "bonuses": 1},
	{"slot": "ring", "id": "ring3", "name": "Schatten-Siegel", "min_level": 50, "price": 500, "bonuses": 2},
	{"slot": "ring", "id": "ring4", "name": "Schatten-Juwel", "min_level": 70, "price": 1000, "bonuses": 2},
	{"slot": "ring", "id": "ring5", "name": "Schatten-Königsring", "min_level": 90, "price": 1800, "bonuses": 2},
	{"slot": "necklace", "id": "neck1", "name": "Schatten-Kette", "min_level": 10, "price": 80, "bonuses": 1},
	{"slot": "necklace", "id": "neck2", "name": "Schatten-Amulett", "min_level": 30, "price": 200, "bonuses": 1},
	{"slot": "necklace", "id": "neck3", "name": "Schatten-Perle", "min_level": 50, "price": 500, "bonuses": 2},
	{"slot": "necklace", "id": "neck4", "name": "Schatten-Juwel", "min_level": 70, "price": 1000, "bonuses": 2},
	{"slot": "necklace", "id": "neck5", "name": "Schatten-Königskette", "min_level": 90, "price": 1800, "bonuses": 2},
]

## Alle Waffen für eine Klasse (sortiert nach Level)
static func weapons_for_class(p_class: String) -> Array:
	var out: Array = []
	for w in WEAPONS:
		if w["class"] == p_class:
			out.append(w)
	return out

## Alle Rüstungen (sortiert nach Level)
static func armors() -> Array:
	return ARMORS

## Alle Accessoires für einen Slot
static func accessories_for_slot(slot: String) -> Array:
	var out: Array = []
	for a in ACCESSORIES:
		if a["slot"] == slot:
			out.append(a)
	return out

## Gesamtzahl aller Katalog-Items
static func total_count() -> int:
	return WEAPONS.size() + ARMORS.size() + ACCESSORIES.size()
