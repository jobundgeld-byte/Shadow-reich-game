extends Control
class_name ShadowMinimap
## Minimap oben rechts. Zeigt das Dorf + Kristall-Wald (Hintergrundbild),
## dazu Punkte: Spieler (gold), Schatten-Kristall (violett), Gegner (rot).
## Wird jedes Frame neu gezeichnet (billig, kleine Fläche).

const MAP_SIZE := Vector2(1600, 1200)
const BG_TEX := preload("res://assets/sprites/minimap_bg.png")

func _ready() -> void:
	# Hintergrundbild einmal setzen (wird in _draw gezeichnet)
	pass

func _process(_delta: float) -> void:
	queue_redraw()

## Welt-Position -> Minimap-Position (für Tests + Zeichnen)
func map_to_minimap(world_pos: Vector2) -> Vector2:
	return Vector2(
		world_pos.x / MAP_SIZE.x * size.x,
		world_pos.y / MAP_SIZE.y * size.y
	)

func _draw() -> void:
	# Hintergrund (Dorf + Wald)
	draw_texture_rect(BG_TEX, Rect2(Vector2.ZERO, size), false)
	# Rahmen
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.6, 0.4, 0.95, 0.9), false, 2.0)
	# Gegner (rot)
	for node in get_tree().get_nodes_in_group("attackable"):
		if node is ShadowEnemy:
			draw_circle(map_to_minimap(node.global_position), 3.0, Color(1.0, 0.25, 0.3))
		elif node is ShadowCrystal:
			# Kristall nur zeigen, wenn er da ist (nicht zerschlagen)
			if node.is_in_group("attackable") and node.sprite.visible:
				draw_circle(map_to_minimap(node.global_position), 4.0, Color(0.6, 0.35, 0.9))
	# Spieler (gold, oben drauf)
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var p := map_to_minimap(player.global_position)
		draw_circle(p, 4.5, Color(1.0, 0.85, 0.4))
		draw_arc(p, 6.5, 0, TAU, 16, Color(1, 1, 1, 0.8), 1.5)
