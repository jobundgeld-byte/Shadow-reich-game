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

## 2026-12-11 — set_joystick_dir beim Klassen-Umbau aus player.gd gelöscht
- **Fehler:** Test hing, Script-Fehler: "Nonexistent function 'set_joystick_dir' in base 'CharacterBody2D (ShadowPlayer)'" (test_game.gd:34). main.gd + Test rufen die Funktion auf, sie existierte nicht mehr.
- **Warum:** Beim Einfügen der Klassen-Methoden (set_class, use_skill) wurde die Funktion set_joystick_dir aus player.gd überschrieben/gelöscht (falscher old_text beim Edit).
- **Fix:** set_joystick_dir wieder zu player.gd hinzugefügt. Danach liefen die Tests weiter (117/117 grün nach den anderen Fixes).
- **Gelernt:** Nach jedem größeren Edit in player.gd/main.gd sofort einen schnellen Syntax-Check laufen lassen (kurzer Headless-Test mit timeout), bevor der lange Test startet. Und: Ein fehlender Funktionsaufruf lässt den Headless-Test hängen — mit timeout arbeiten + Prozess killen.

## 2026-12-11 — Gespeicherte Klasse/Erfolge verfälschen den Test
- **Fehler:** Test "Spieler HP = 100" schlug fehl, weil eine gespeicherte Klasse (Magier, HP 80) aus dem Vortest beim Start geladen wurde.
- **Warum:** Klassen, Erfolge und Ideen werden in user://-JSONs gespeichert und überleben Testläufe. Der Test muss mit Standard-Werten starten.
- **Fix:** test_game.gd _run() löscht jetzt vor dem Szenen-Start: GameClasses.clear(), Achievements.clear_all(), Ideas.clear_all(). Danach alle 117 Tests grün.
- **Gelernt:** Tests, die persistente Daten nutzen, müssen den Speicher vorher leeren. user://-Dateien überleben zwischen Läufen — immer am Testanfang zurücksetzen.

## 2026-12-11 — GDScript hat KEINE List-Comprehensions (Python-Syntax ist Parse-Fehler)
- **Fehler:** Parse-Fehler in main.gd: "Expected closing ']' after array elements." Das Skript lud gar nicht, der Test hing.
- **Warum:** `", ".join([Bonuses.text(b) for b in bonuses])` — das ist Python-Syntax. GDScript kennt keine List-Comprehensions.
- **Fix:** Explizite Schleife stattdessen (Array aufbauen, dann join). Danach alle 138 Tests grün.
- **Gelernt:** Kein Python in GDScript! List-Comprehensions, Dict-Comprehensions und ähnliche Python-Kürzel gibt es in GDScript nicht. Immer eine Schleife schreiben.

## 2026-12-11 — Krieger-Schild verfälscht späteren Test (Timer läuft weiter)
- **Fehler:** Test "Duell-Abwehr -15% auf 100 Schaden" schlug fehl: HP 100 -> 66 statt 15. Der Schaden war 34 statt 85.
- **Warum:** Der Krieger-Schild (60% Reduktion, 5 s) aus einem früheren Test war noch aktiv. 100 * 0.85 (Duell-Abwehr) * 0.4 (Schild) = 34. Die Timer laufen in Echtzeit weiter, auch zwischen Testabschnitten.
- **Fix:** Im Test vor dem Duell-Abwehr-Check die Timer zurücksetzen (`player._shield_timer = 0.0`, `player._skill_timer = 0.0`). Danach alle 138 Tests grün.
- **Gelernt:** Skill-Timer/Effekte aus früheren Testabschnitten können spätere Tests verfälschen. Vor einem isolierten Test die relevanten Timer zurücksetzen.

## 2026-12-11 — Name doppelt: Variable und Funktion mit gleichem Namen
- **Fehler:** Parse-Fehler in main.gd: "Function '_buy_duel_potion' has the same name as a previously declared variable." Das Skript lud gar nicht.
- **Warum:** `@onready var _buy_duel_potion: Button` UND `func _buy_duel_potion()` — gleicher Name für Variable und Funktion.
- **Fix:** Variable umbenannt zu `_buy_duel_potion_btn`. Ebenso: `var main` war zweimal in try_attack deklariert — zweites entfernt (die erste Variable wiederverwenden).
- **Gelernt:** In GDScript darf ein Name pro Scope nur einmal vorkommen — auch nicht einmal als Variable und einmal als Funktion. Button-Variablen immer mit `_btn`-Suffix benennen, wenn eine gleichnamige Funktion existiert.

## 2026-12-11 — Klassenwechsel setzt Skill-2-Cooldown nicht zurück (echter Spielfehler)
- **Fehler:** Test "Spezial: Krieger Schatten-Schlag auslösbar" schlug fehl, obwohl Level 5 erreicht war. Der Skill 2 war blockiert.
- **Warum:** `set_class()` setzte nur `_skill_timer = 0.0` zurück, aber NICHT `_skill2_timer`. Der Magier-Spezial-Skill (Cooldown 12 s) aus dem vorherigen Testabschnitt war noch aktiv, als die Klasse gewechselt wurde. Der Cooldown überlebte den Klassenwechsel.
- **Fix:** In `set_class()` auch `_skill2_timer = 0.0` und `_heal_timer = 0.0` zurücksetzen. Danach alle 226 Tests grün.
- **Gelernt:** Beim Klassenwechsel ALLE Skill-Timer zurücksetzen, nicht nur den ersten. Jeder neue Timer, der dazukommt, muss in set_class() zurückgesetzt werden — sonst bleibt ein Skill nach Klassenwechsel blockiert.

## 2026-12-11 — Mount aus Vortest blieb gespeichert (user://mount.json)
- **Fehler:** Test "Mount: Am Anfang kein Mount" schlug fehl — der Spieler hatte schon einen Mount, obwohl der Test gerade erst startete.
- **Warum:** `set_mount(true)` speichert in user://mount.json. Der Test löscht Klasse/Erfolge/Ideen/Quests am Start, aber NICHT die Mount-Datei. Der Vortest hatte den Mount gesetzt, also lud `_load_mount()` ihn im neuen Test wieder.
- **Fix:** Test löscht jetzt `user://mount.json` am Start (`DirAccess.remove_absolute`). Danach alle 226 Tests grün.
- **Gelernt:** Jede neue persistente Datei (mount.json, equipment.json, quests.json) muss im Test-Setup gelöscht/zurückgesetzt werden, sonst verfälscht der Vortest den neuen Test. Beim Hinzufügen einer neuen Speicherdatei sofort den Test-Reset ergänzen.
