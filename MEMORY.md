# Shadow-Reich: Brudis Welt — MEMORY.md

Eigenständiges Mobile-MMORPG für Android (Godot 4.3, 2D). 100% neu, KEIN Metin2-Klon.
Rechtshinweis im Spiel + Store: "Eigenständiges Spiel. Nicht verbunden mit, nicht gesponsert von, nicht genehmigt von WEBZEN oder Gameforge. Metin2 ist eine Marke von WEBZEN."

## Beschlüsse (Benny)
- Name: "Shadow-Reich: Brudis Welt". Klassen: Schatten-Krieger, Schatten-Klinge, Blut-Magier, Geist-Heiler.
- Währung: Schatten-Münzen (statt Yang). Kristalle: Schatten-Kristalle (statt Metin-Steine).
- Maps: Schatten-Dorf (Start), Kristall-Wald (Farm), Schatten-Arena (PvP).
- Level 1-99, EXP, Drops, Upgrade +1 bis +9, Gilde, Inventar, Shop, Bosse alle 30 Min.
- Steuerung: Joystick links, Skill-Buttons rechts, Auto-Angriff an/aus. Ziel: 60 FPS.
- Keine Zufalls-Lootboxen mit Echtgeld. DSGVO: nur Spielernamen, kein Klarname.
- AGB: Mit Einsenden einer Idee überträgt der Spieler das Nutzungsrecht an uns.
- Geld: Starter-Paket 0,99€, Münzen 1,99€-99,99€, Schutz-Stein 2,99€, Skins 4,99€-19,99€ (nur Optik), Energie/Booster 0,99€. Brudi-Pass 4,99€/Monat, Shadow-König-Pass 9,99€/Monat (1 Klick kündbar, Erinnerung 1 Monat vorher). Battle Pass 4,99€ / 30-Tage-Season. Freunde einladen = je 200 Münzen. Creator-Code z.B. BENNY10 (10% Creator, 10% Bonus Spieler). Freiwillige Werbung = 50 Münzen. Gilden-Turnier sonntags. Tägliche Login-Belohnungen 7 Tage.
- Ideen-System: 💬-Button oben rechts. Formular (Titel, Beschreibung, Kategorie: Neuer Boss / Waffe / Map / Bug / Sonstiges). Datenbank: Spielername, Datum, Likes, Status (Neu / Geprüft / Geplant / Eingebaut / Abgelehnt). Täglich sortieren: Duplikate zusammenfassen, Spam/Beleidigungen filtern, Bugs extra markieren, Top nach Likes. Täglich Dashboard in 5 Sätzen. Am 1. jeden Monats: Top 5, Benny wählt 1 oder eigene Idee, einbauen + testen + Update. In-Game-Nachricht: "Eure Idee wurde eingebaut! Danke an [Name]". Belohnung: 500 Schatten-Münzen + Pet "Ideen-Schöpfer".
- Nur kostenlose Tools: Godot, GitHub, Google Drive, Google Suche. Kein kostenpflichtiges Tool ohne Bennys "Ja".
- Nie nach Passwort, PIN oder SMS-Code fragen. Niemals.
- Verbesserungen: Erst vorschlagen ("Bruda, Idee: ... Vorteil: ... Kostet: ... Soll ich einbauen? Ja / Nein?"), auf Ja/Nein warten. Keine Antwort in 1 Stunde = ohne Verbesserung weiterbauen, später nochmal fragen.
- Stopp bei Version 1.0 spielbar: Startdorf + Laufen + Kämpfen + 1 Kristall zerschlagen + Shop-Test + Ideen-Formular. Dann: "Bruda, Version 1.0 ist fertig".

## Was gebaut wurde
### Schritt 1 (2026-12-11): Startdorf + Laufen + Kämpfen — FERTIG + GETESTET
- Godot 4.3 installiert (~/workspace/shadow-reich-game/tools/godot).
- Projekt: 2D, 1280x720, Stretch canvas_items, GL Compatibility (für alte Android-Geräte), Touch-Emulation an.
- Sprites (alle neu, mit Code gezeichnet, PIL): player.png (Schatten-Krieger), slime.png (Schatten-Schleim), crystal.png (Schatten-Kristall), tree.png, house.png, grass.png, path.png, ground.png (1600x1200 Dorf-Boden mit Platz + Steinwegen).
- Scripts: player.gd (Laufen, Angriff, HP/EXP/Level/Münzen, Auto-Angriff, Respawn), enemy.gd (Schleim-KI: Aggro 260px, Angriff, stirbt -> EXP+Münzen), crystal.gd (HP 50, zerschlagen -> Loot, Respawn 30s), joystick.gd (virtueller Joystick, Touch+Maus), main.gd (Dorf aufbauen, Spawns, Kamera, UI).
- Szenen: main.tscn (Dorf + UI), player.tscn, enemy.tscn, crystal.tscn.
- UI: HP-/EXP-Balken, Level, Münzen, Toast-Nachrichten, Joystick links, ANGRIFF- + AUTO-Button rechts, 💬-Button oben rechts (zeigt in Schritt 1 "kommt in Schritt 3").
- Input: WASD/Pfeile (Tastatur) + Joystick (Touch).
- Selbst-Check: 14/14 Tests bestanden (Laufen 216px/s, Angriff 12 Schaden, Schleim stirbt, EXP +10, Münzen, Kristall zerschlagen +10 Münzen, Level-Up 1->4, Max-HP 145). Main-Szene lief 600 Frames (10s) headless ohne Fehler.
- Balance (Schritt 1): Spieler HP 100, Schaden 12, Speed 220, Angriffs-Reichweite 78, Cooldown 0,45s. Schleim HP 30, Schaden 6, Speed 62, EXP 10, Münzen 1-3. Kristall HP 50, Loot 5-10 Münzen + 25 EXP, Respawn 30s. Level: 100 EXP + 50 pro Level, +15 Max-HP, +3 Schaden pro Level.

## Gelerntes Wissen
- Godot 4 GDScript: `:=` braucht einen klar typisierten Wert. Funktionen, die Node oder null zurückgeben, müssen `-> Node2D` deklariert sein, sonst Parse-Fehler "Cannot infer the type".
- pypdf setzt /V, aber nicht /AP: PDF-Formularfelder brauchen Appearance-Streams, sonst zeigen Handy-Reader sie leer. Fix: PyMuPDF widget.update() oder PDF flachrechnen (flatten).
- Godot headless testen: `--headless --import` prüft Szenen/Skripte. `--script` mit einem SceneTree-Skript kann Spiellogik automatisiert testen. In SceneTree-Skripten gibt es kein get_tree(), sondern direkt get_nodes_in_group().
- Godot 4.3 Linux-Binary: github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip (ca. 48 MB).

## Heute gelernt
- Godot 4.3 läuft headless in dieser Umgebung; GDScript-Typinferenz ist strikt bei `:=`.
- Ein virtueller Joystick + Touch-Steuerung lässt sich in Godot mit einem Control + _gui_input bauen.
- Automatisierte Spieltests (SceneTree-Skript) fangen Logik-Fehler, bevor ein Mensch spielt.

## Heute gefixt
- player.gd Parse-Fehler: `_nearest_attackable()` ohne Rückgabetyp -> `-> Node2D` ergänzt, `best` typisiert.
- test_game.gd Parse-Fehler: `get_tree()` gibt es in SceneTree-Skripten nicht -> `get_nodes_in_group()` direkt; alle `:=` mit Variant-Werten durch explizite Typen ersetzt.

## Morgen / Nächster Schritt
- Schritt 2: Kristall-Wald (Farmgebiet) + 2. Gegner-Typ + Drop-System (Items) + Inventar (einfach).
- GitHub-Repo "shadow-reich-game" anlegen (Benny muss klicken, 3-Satz-Anleitung liegt bei).
- Google-Drive-Backup des Projekts anlegen.
