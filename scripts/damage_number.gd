extends Label
class_name DamageNumber
## Schwebende Schadenszahl ("-12") über einem getroffenen Gegner/Kristall.
## Steigt 40 px auf, blendet aus, löscht sich selbst nach 0,8 s.
## Wird von Main.spawn_damage_number() in der Welt erzeugt.

func setup(amount: int, world_pos: Vector2) -> void:
	text = "-%d" % amount
	position = world_pos + Vector2(-14, -34)
	add_theme_font_size_override("font_size", 22)
	add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
	add_theme_color_override("font_outline_color", Color(0, 0, 0))
	add_theme_constant_override("outline_size", 6)
	var tween := create_tween()
	tween.tween_property(self, "position:y", position.y - 40.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.8)
	tween.tween_callback(queue_free)
