class_name Crafting
## Werkbank (Schmieden) + Alchemie (Tränke brauen).
## Rezepte: Material (Splitter/Erz) -> Item (Trank/Waffe/Stein).
## Werkbank = Schmieden (Waffen), Alchemie = Tränke. Beides in einem Panel ("WERKBANK").
## Rechtssicher: Eigene Rezepte/Namen. Kein Metin2-Copy.

# id, name, desc, kosten {item_id: anzahl}, ergebnis {type: item/equipment, id, name, bonuses}
const RECIPES := {
	"potion": {"id": "potion", "name": "Heiltrank brauen", "desc": "Alchemie: Heilt +30 HP.", "cost": {"shard": 3}, "result_type": "item", "result_id": "potion", "result_amount": 1},
	"strong_potion": {"id": "strong_potion", "name": "Starker Heiltrank brauen", "desc": "Alchemie: Heilt +60 HP.", "cost": {"ore": 2, "shard": 1}, "result_type": "item", "result_id": "strong_potion", "result_amount": 1},
	"stone": {"id": "stone", "name": "Schutz-Stein schmieden", "desc": "Schmieden: Schützt vor Zerstörung beim Verbessern.", "cost": {"ore": 3}, "result_type": "item", "result_id": "stone", "result_amount": 1},
	"blade": {"id": "blade", "name": "Schatten-Klinge schmieden", "desc": "Schmieden: Neue Waffe mit 2 zufälligen Boni.", "cost": {"ore": 5, "shard": 10}, "result_type": "equipment", "result_id": "weapon", "result_amount": 1},
}

## Kann der Spieler das Rezept herstellen? (genug Material?)
static func can_craft(inventory: Dictionary, recipe_id: String) -> bool:
	var recipe: Dictionary = RECIPES.get(recipe_id, {})
	for item_id in recipe.get("cost", {}).keys():
		var need: int = int(recipe["cost"][item_id])
		var have: int = int(inventory.get(item_id, 0))
		if have < need:
			return false
	return true

## Kosten als Text, z.B. "3x Schatten-Splitter, 2x Schatten-Erz"
static func cost_text(recipe_id: String) -> String:
	var recipe: Dictionary = RECIPES.get(recipe_id, {})
	var parts: Array[String] = []
	for item_id in recipe.get("cost", {}).keys():
		parts.append("%dx %s" % [int(recipe["cost"][item_id]), ShadowItem.display_name(item_id)])
	return ", ".join(parts)

## Material abziehen (nach erfolgreichem Craft). Gibt true zurück, wenn genug da war.
static func consume(inventory: Dictionary, recipe_id: String) -> bool:
	if not can_craft(inventory, recipe_id):
		return false
	var recipe: Dictionary = RECIPES[recipe_id]
	for item_id in recipe.get("cost", {}).keys():
		inventory[item_id] = int(inventory.get(item_id, 0)) - int(recipe["cost"][item_id])
	return true
