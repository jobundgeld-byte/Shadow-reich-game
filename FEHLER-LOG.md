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

## 2026-12-11 — Wolf hatte falsche Werte (max_hp 30 statt 55)
- **Fehler:** Der Schatten-Wolf spawnte mit Schleim-Werten (HP 30, Schaden 6) statt Wolf-Werten (HP 55, Schaden 10). Test "Schatten-Wolf vorhanden" schlug fehl.
- **Warum:** In wolf.tscn standen die @export-Werte (speed, max_hp, damage ...) VOR der Zeile `script = ExtResource("1")`. Godot wendet .tscn-Eigenschaften in Dateireihenfolge an — ohne Skript gab es die Eigenschaften noch nicht, also wurden sie verworfen und die Defaults (Schleim) blieben.
- **Fix:** `script = ExtResource("1")` in wolf.tscn direkt nach der [node]-Zeile gesetzt, erst danach die @export-Werte. Danach: max_hp = 55, alle Tests grün.
- **Gelernt:** In .tscn-Dateien IMMER zuerst `script = ...` setzen, dann erst die @export-Eigenschaften. Sonst werden sie still verworfen.

## 2026-12-11 — RichTextLabel.text bleibt leer nach append_text()
- **Fehler:** Chat-Tests schlugen fehl: `_log.text` war leer, obwohl Nachrichten per append_text() hinzugefügt wurden. 5 Tests betroffen.
- **Warum:** In Godot 4.3 spiegelt `RichTextLabel.text` den Inhalt von `append_text()` NICHT wider (nur per `text =` gesetzter Text steht in der Eigenschaft). Der echte Inhalt steht nur in `get_parsed_text()`.
- **Fix:** Chat hält die Zeilen selbst in `_lines: Array[String]` (BBCode je Zeile), trimmt dort (max 100, dann Log neu aufbauen). Neue Methode `has_text()` nutzt `get_parsed_text().contains()`. Danach alle 57 Tests grün.
- **Gelernt:** Bei RichTextLabel nie auf `.text` verlassen, wenn man append_text() nutzt. Inhalt über get_parsed_text() lesen, Zeilen selbst verwalten.

## 2026-12-11 — .godot-Ordner gelöscht -> class_name-Typen weg (Parse-Fehler)
- **Fehler:** Nach `rm -rf .godot` (vor dem Commit) schlugen alle Tests mit Parse-Fehler fehl: "Could not find type 'ShadowPlayer' in the current scope" (test_game.gd:28). Alle class_name-Typen (ShadowPlayer, ShadowEnemy, ShadowChat, Achievements, ...) waren unbekannt.
- **Warum:** Die globalen Klassen (class_name) werden in `.godot/global_script_class_cache.cfg` registriert. Ohne den .godot-Ordner kennt Godot die Typen nicht mehr.
- **Fix:** `./tools/godot --headless --path . --import` neu laufen lassen — der .godot-Ordner + Klassen-Cache werden neu erzeugt. Danach alle 72 Tests grün.
- **Gelernt:** .godot-Ordner NIEMALS löschen, ohne danach sofort --import laufen zu lassen. Vor einem Commit: erst importieren, dann testen, dann committen. (Der .godot-Ordner ist in .gitignore, er gehört nicht ins Repo — aber lokal muss er da sein.)

## 2026-12-11 — GDScript `:=` kann Typ von Variant-Vergleich nicht ableiten
- **Fehler:** Parse-Fehler in main.gd: "Cannot infer the type of 'is_wolf' variable because the value doesn't have a set type." Das Skript lud gar nicht, der Test hing (Prozess musste gekillt werden).
- **Warum:** `var is_wolf := enemy.max_hp > 40` — `enemy` kommt aus `scene.instantiate()` (Typ Node), also ist `enemy.max_hp` ein Variant. Ein Vergleich von Variant gibt Variant zurück, `:=` kann daraus kein bool ableiten.
- **Fix:** Explizit typisieren: `var is_wolf: bool = int(enemy.max_hp) > 40`. Danach alle 87 Tests grün.
- **Gelernt:** Bei Werten aus untypisierten Nodes (instantiate(), get_node()) IMMER explizit typisieren (`var x: bool = ...`), nie `:=` bei Variant-Vergleichen. Und: Ein Parse-Fehler lässt den Headless-Test hängen — Prozess killen, Fehler fixen, neu importieren.
