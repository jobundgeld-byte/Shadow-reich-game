# FEHLER-LOG.md — Shadow-Reich: Brudis Welt
Jeder Fehler + Warum + Wie gefixt + Was gelernt. Ein Fehler darf nur 1x passieren.

## 2026-12-11 — player.gd Parse-Fehler "Cannot infer the type of target"
- **Fehler:** `var target := _nearest_attackable()` — GDScript konnte den Typ nicht ableiten.
- **Warum:** `_nearest_attackable()` hatte keinen Rückgabetyp deklariert (gibt Node oder null zurück = Variant).
- **Fix:** Funktion zu `func _nearest_attackable() -> Node2D:` geändert, `var best: Node2D = null` typisiert.
- **Gelernt:** In GDScript 4 immer Rückgabetypen angeben, wenn eine Funktion Node/null zurückgibt. `:=` nur bei klar typisierten Werten nutzen.

## 2026-12-11 — test_game.gd Parse-Fehler (mehrere)
- **Fehler:** `get_tree()` nicht gefunden; `:=` konnte Typen von Variant-Werten nicht ableiten (start_pos, moved, slime_hp_before, exp_before, coins_before, level_before).
- **Warum:** Ein Skript, das `extends SceneTree` hat, IST der Tree — `get_tree()` existiert dort nicht. Und `player`/`slime` waren untypisiert (Variant), also waren auch ihre Felder Variant.
- **Fix:** `get_nodes_in_group()` / `get_first_node_in_group()` direkt aufrufen (SceneTree-Methoden). `player: ShadowPlayer` und `slime: ShadowSlime` explizit typisieren, alle `:=` durch explizite Typen (`Vector2`, `float`, `int`) ersetzen.
- **Gelernt:** In SceneTree-Testskripten direkt die Tree-Methoden nutzen. Variablen immer explizit typisieren, wenn der Wert aus einer Variant-Quelle kommt.
