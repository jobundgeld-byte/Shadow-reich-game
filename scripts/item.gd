extends Area2D
class_name ShadowItem
## Drop-Item auf dem Boden (Schatten-Splitter, Heiltrank, Schatten-Erz).
## Schwebt leicht auf und ab. Wird eingesammelt, wenn der Spieler drüberläuft.
## Item-Namen (fürs Inventar): "shard", "potion", "ore".

const ITEM_NAMES := {
	"shard": "Schatten-Splitter",
	"potion": "Heiltrank",
	"ore": "Schatten-Erz",
	"heart": "Schatten-Herz",
	"strong_potion": "Starker Heiltrank",
	"stone": "Schutz-Stein",
	"shop_key": "Schlüssel zum Item-Shop",
}

var item_id := "shard"
var _bob_time := 0.0
var _base_y := 0.0

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	_base_y = position.y
	body_entered.connect(_on_body_entered)

func setup(p_item_id: String) -> void:
	item_id = p_item_id
	sprite.texture = load("res://assets/sprites/%s.png" % item_id)

func _process(delta: float) -> void:
	_bob_time += delta
	sprite.position.y = sin(_bob_time * 3.0) * 4.0

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("add_item"):
		body.add_item(item_id, 1)
		queue_free()

static func display_name(p_item_id: String) -> String:
	return ITEM_NAMES.get(p_item_id, p_item_id)
