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
- GitHub: Account jobundgeld-byte (Benny, 2026-12-11). Benny hat "Shadow-reich-game" (großes S) ins Namensfeld eingetippt, GitHub zeigt "is available". Repo noch NICHT erstellt — Benny muss noch auf "Create repository" klicken (github.com/new offen, Owner jobundgeld-byte, Public voreingestellt).
- Projekt: 2D, 1280x720, Stretch canvas_items, GL Compatibility (für alte Android-Geräte), Touch-Emulation an.
- Sprites (alle neu, mit Code gezeichnet, PIL): player.png (Schatten-Krieger), slime.png (Schatten-Schleim), crystal.png (Schatten-Kristall), tree.png, house.png, grass.png, path.png, ground.png (1600x1200 Dorf-Boden mit Platz + Steinwegen).
- Scripts: player.gd (Laufen, Angriff, HP/EXP/Level/Münzen, Auto-Angriff, Respawn), enemy.gd (Schleim-KI: Aggro 260px, Angriff, stirbt -> EXP+Münzen), crystal.gd (HP 50, zerschlagen -> Loot, Respawn 30s), joystick.gd (virtueller Joystick, Touch+Maus), main.gd (Dorf aufbauen, Spawns, Kamera, UI).
- Szenen: main.tscn (Dorf + UI), player.tscn, enemy.tscn, crystal.tscn.
- UI: HP-/EXP-Balken, Level, Münzen, Toast-Nachrichten, Joystick links, ANGRIFF- + AUTO-Button rechts, 💬-Button oben rechts (zeigt in Schritt 1 "kommt in Schritt 3").
- Input: WASD/Pfeile (Tastatur) + Joystick (Touch).
- Selbst-Check: 14/14 Tests bestanden (Laufen 216px/s, Angriff 12 Schaden, Schleim stirbt, EXP +10, Münzen, Kristall zerschlagen +10 Münzen, Level-Up 1->4, Max-HP 145). Main-Szene lief 600 Frames (10s) headless ohne Fehler.
- Balance (Schritt 1): Spieler HP 100, Schaden 12, Speed 220, Angriffs-Reichweite 78, Cooldown 0,45s. Schleim HP 30, Schaden 6, Speed 62, EXP 10, Münzen 1-3. Kristall HP 50, Loot 5-10 Münzen + 25 EXP, Respawn 30s. Level: 100 EXP + 50 pro Level, +15 Max-HP, +3 Schaden pro Level.

### Schritt 2 (2026-12-11): Kristall-Wald + 2. Gegner + Drop-System + Inventar — FERTIG + GETESTET
- Kristall-Wald im Osten (dunkle Fläche, dichte Bäume, Schild "Kristall-Wald").
- 2. Gegner: Schatten-Wolf (HP 55, Schaden 10, Speed 110, Aggro 320, EXP 22, Münzen 2-5). Gegner-Logik auf @export umgestellt (enemy.gd = ShadowEnemy, Schleim + Wolf nutzen dasselbe Skript).
- Drop-System: Gegner droppen Schatten-Splitter (35% Schleim / 45% Wolf), Heiltrank (20%/25%), Schatten-Erz (10%/15%). Items schweben auf dem Boden, werden beim Drüberlaufen eingesammelt.
- Inventar: TASCHE-Button öffnet Panel (Splitter/Trank/Erz mit Anzahl), TRANK-Button benutzt Heiltrank (+30 HP, wird verbraucht).
- Neue Sprites: wolf.png, shard.png, potion.png, ore.png (alle neu gezeichnet).
- Selbst-Check: 26/26 Tests bestanden (14 aus Schritt 1 + 12 neu: Wolf da/stärker/stirbt, Drop eingesammelt, Trank heilt +30 und wird verbraucht, Inventar zählt). Main-Szene lief 600 Frames ohne Fehler.
- Balance (Schritt 2): Wolf HP 55, Schaden 10, Speed 110, EXP 22. Heiltrank +30 HP. Kristall-Wald = Farmgebiet für Wölfe.
### Minimap (Benny: Ja, 2026-12-11) — FERTIG + GETESTET
- Minimap oben rechts (200x150), Hintergrund aus Dorf-Boden + dunklem Wald. Punkte: Spieler (gold), Schatten-Kristall (violett, nur wenn nicht zerschlagen), Gegner (rot). Neue Dateien: scripts/minimap.gd, assets/sprites/minimap_bg.png.
- Selbst-Check: 30/30 Tests bestanden (14 Schritt 1 + 12 Schritt 2 + 4 Minimap: vorhanden, Spieler-Punkt (80,75), Kristall-Punkt (178,75), Größe 200x150).
- GitHub: Repo "Shadow-reich-game" erstellt von Benny am 2026-12-11: https://github.com/jobundgeld-byte/Shadow-reich-game (Public, Owner jobundgeld-byte, Branch master). Erster Push am 2026-12-11 (Commit 4a90ff5, Minimap). `gh` CLI ist eingeloggt als jobundgeld-byte (Token mit repo-Scope, `gh auth setup-git` eingerichtet) — weitere Pushes gehen ohne Bennys Zutun.
### Schadenszahlen (Benny: Ja, gute Idee, 2026-12-11) — FERTIG + GETESTET
- Schwebende Schadenszahl ("-12", gold, mit schwarzem Rand) über jedem getroffenen Gegner/Kristall. Steigt 40 px auf, blendet in 0,8 s aus, löscht sich selbst. Neue Datei: scripts/damage_number.gd. Gegner + Kristall rufen Main.spawn_damage_number() in take_damage() auf.
- Selbst-Check: 33/33 Tests bestanden (14 Schritt 1 + 12 Schritt 2 + 4 Minimap + 3 Schadenszahlen: zeigt "-12", gespawnt, löscht sich selbst). Commit 386224c, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1-schritt2-schadenszahlen.zip".
### Schritt 3 (2026-12-11): Ideen-Formular + Shop-Test — FERTIG + GETESTET — VERSION 1.0 SPIELBAR
- Ideen-Formular (💬-Button): Panel mit Titel (LineEdit), Beschreibung (TextEdit), Kategorie-Dropdown (Neuer Boss / Waffe / Map / Bug / Sonstiges), Absenden-Button. Speichert in user://ideas.json (Spieler, Datum, Titel, Beschreibung, Kategorie, Likes 0, Status "Neu"). Leere Felder werden abgelehnt. Neue Datei: scripts/ideas.gd.
- Shop-Test (SHOP-Button, oben links): Panel mit 3 Items, alles nur In-Game-Währung (Schatten-Münzen, kein Echtgeld in 1.0): Heiltrank 10 Münzen (+1 Trank), Schwert-Upgrade 50 Münzen (+3 Schaden), Schutz-Stein 25 Münzen (+1 Stein im Inventar). Kauf nur mit genug Münzen, sonst Toast "Nicht genug Schatten-Münzen!".
- Selbst-Check: 49/49 Tests bestanden (14 Schritt 1 + 12 Schritt 2 + 4 Minimap + 3 Schadenszahlen + 16 Schritt 3). Main-Szene lief 600 Frames ohne Fehler.
- VERSION 1.0 FERTIG (2026-12-11): Startdorf + Laufen + Kämpfen + 1 Kristall zerschlagen + Shop-Test + Ideen-Formular. Commit 15131b7, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.0.zip".
### Version 1.1 (2026-12-11): Welt-Chat + ROADMAP — FERTIG + GETESTET
- Benny will das Spiel so groß wie Metin2 (genau so viele In-Game-Möglichkeiten), aber ALLES umbenannt/neu designt, damit er rechtlich nie verklagt werden kann. Lang, fesselnd, mit Chat. Neue Datei: ROADMAP.md (v1.1 bis v2.0 + später: echter Multiplayer-Server, APK, Echtgeld-Shop).
- Welt-Chat (CHAT-Button, unten links): Chat-Panel mit Log (RichTextLabel), Eingabe + Senden. Eigene Nachrichten, System-Nachrichten (Willkommen, Level-Up, Kristall zerschlagen), Befehl /hilfe. Neue Datei: scripts/chat.gd. Gilden-Chat kommt mit Gilde (v1.3). Echter Chat mit anderen Spielern braucht später einen Server.
- Selbst-Check: 57/57 Tests bestanden (49 aus v1.0 + 8 Chat). Main-Szene lief 600 Frames ohne Fehler. Ein Fehler gefunden + gefixt (RichTextLabel.text spiegelt append_text() nicht wider — Zeilen werden in _lines gehalten, has_text() nutzt get_parsed_text()). Commit 0e456c8, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.1-chat.zip".
### Schatten-Höhle (Benny: Ja, 2026-12-11) — FERTIG + GETESTET
- KEIN Turm (Copyright — Metin2 hat den Dämonenturm), sondern eine HÖHLE: 100 Etagen nach unten. Höhlen-Eingang im Südosten (Kristall-Wald). Näherkommen -> Button "Höhle betreten". Drinnen: dunkler Höhlen-Boden, Gegner skalieren mit der Tiefe (HP +12%, Schaden +6%, EXP +10%, Münzen +8% pro Etage), mehr Gegner je tiefer (max 10 Schleime + 6 Wölfe). Etage gesäubert -> Treppe erscheint, drauf laufen -> eine Etage tiefer. Boss alle 10 Etagen (großer Wolf, 1,8x groß, 5x HP, 10x EXP). Tiefe 100 gemeistert -> +500 Münzen + zurück ins Dorf. "Dorf"-Button verlässt die Höhle jederzeit. Neuer Erfolg: Höhlen-Taucher (Tiefe 10).
- Selbst-Check: 87/87 Tests bestanden (72 aus v1.1 + 15 Höhle). Main-Szene lief 600 Frames ohne Fehler. Ein Fehler gefunden + gefixt (GDScript `:=` kann Typ von Variant-Vergleich nicht ableiten — `var is_wolf: bool = ...` explizit typisieren). Commit 05f2d4c, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.1-hoehle.zip".
### Schatten-Boss alle 30 Min (Benny: Ja, 2026-12-11) — FERTIG + GETESTET
- Schatten-Riese erscheint alle 30 Minuten im Dorf (Timer in _process). 5 Minuten vorher: Chat-Ankündigung "Boss erscheint in 5 Minuten!" + Toast. Boss: großer Wolf (2,5x), skaliert mit Spieler-Level (HP 300 + Level*50, Schaden 15 + Level*2, EXP 100 + Level*20, Münzen 40-60 + Level*5), garantierte Drops (Splitter + Trank, 50% Erz). Boss-Balken oben (HP-Anzeige) nur solange der Boss lebt. Nach dem Tod: Timer zurück, nächster Boss in 30 Min.
- Selbst-Check: 98/98 Tests bestanden (87 aus v1.1 + 11 Boss). Main-Szene lief 600 Frames ohne Fehler. Commit a2e7af6, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.1-boss.zip".
### Version 1.2 (2026-12-11): 4 Klassen + Boss-Drop Schatten-Herz — FERTIG + GETESTET
- 4 Klassen wählbar am Start (Auswahl-Panel, gespeichert in user://player_class.json): Schatten-Krieger (Schwert, 120 HP, 14 DMG, Skill Schatten-Schild = 5 s unverwundbar), Schatten-Klinge (Dolche, 90 HP, 18 DMG, Speed 260, Skill Blitz-Angriff = 5 s doppeltes Tempo), Blut-Magier (Zauberstab, 80 HP, 22 DMG, Range 200, Skill Schatten-Blitz = AoE 30 Schaden in 220 px), Geist-Heiler (Stab, 100 HP, 10 DMG, Skill Geist-Heilung = +50 HP). Neue Datei: scripts/classes.gd. SKILL-Button über dem ANGRIFF-Button zeigt den Skill-Namen. player.gd: SPEED/ATTACK_RANGE/ATTACK_COOLDOWN sind jetzt Variablen (Klassen setzen sie), Skill-Timer + Schild/Tempo-Effekte.
- Boss-Drop: Schatten-Herz (neues Item, violettes Herz-Sprite) — Boss droppt es garantiert (drop_heart_chance 1.0), normale Gegner 0%. Im Inventar als "Schatten-Herz: X (Quest-Item)". Quest-Item für die Questreihe (kommt als Nächstes).
- Selbst-Check: 117/117 Tests bestanden (98 aus v1.1 + 19 Klassen/Herz). Main-Szene lief 600 Frames ohne Fehler. Zwei Fehler gefunden + gefixt (1. set_joystick_dir wurde beim Klassen-Umbau aus player.gd gelöscht — wieder hinzugefügt. 2. Magier-Skill traf nichts, weil kein Gegner in 220 px war — Test stellt den Spieler erst neben den Gegner. 3. Gespeicherte Klasse vom Vortest ließ den HP-Test fehlschlagen — Test löscht jetzt Klasse/Erfolge/Ideen vor dem Start). Commit fd680c7, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.2-klassen.zip".
### Skills ausbalanciert PvM + PvP (Benny, 2026-12-11) — FERTIG + GETESTET
- Benny: Die Skills waren schlecht/unfair. Neu balanciert für PvM UND PvP:
  - Krieger-Schild: war 5 s UNVERWUNDBAR (im PvP broken) -> jetzt 5 s lang 60% weniger Schaden. Cooldown 18 s.
  - Klinge-Blitz: war 5 s doppeltes Tempo (zu viel Burst) -> jetzt 4 s lang +60% Angriffstempo. Cooldown 16 s.
  - Magier-Blitz: war feste 30 Schaden (später nutzlos) -> jetzt skaliert: 20 + Level*3 + Angriff. Level 1 = 45, Level 10 = ~99. PvP: 50% Schaden gegen Spieler (PVP_DAMAGE_MULT 0.5). Cooldown 14 s.
  - Heiler-Heilung: war feste +50 HP (später nutzlos) -> jetzt skaliert: 30 + Level*5 + Max-HP/4. Level 1 = 60, Level 10 = ~116. Cooldown 18 s.
  - Balance-Regeln in classes.gd dokumentiert: alles skaliert, kein hartes Unverwundbar, PvP = 50%, alle Skills etwa gleich stark.
- Selbst-Check: 119/119 Tests bestanden (117 aus v1.2 + 2 neue Balance-Checks, u.a. Schild reduziert 50 -> 20 Schaden, Magier macht genau 45 Schaden auf Level 1). Main-Szene lief 600 Frames ohne Fehler. Commit 181fe34, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.2-balance.zip".
### Bonus-System PvM/PvP (Metin2-Konzept, eigene Namen) (Benny, 2026-12-11) — FERTIG + GETESTET
- Benny fand das Metin2-Bonus-System sehr gut und will es als Vorbild — aber ohne strafrechtlich zu kopieren. Umsetzung (Konzept = generische Mechanik, Namen/Werte/UI neu):
  - Ausrüstung mit 3 Slots: Waffe, Rüstung, Amulett. Jedes Item hat 1-2 zufällige Boni. Start: Schatten-Schwert mit 1 PvM-Bonus. Shop: Schatten-Rüstung (100 Münzen), Schatten-Amulett (80 Münzen).
  - Boni (eigene Namen): Monster-Bonus (+% gegen Monster, PvM), Boss-Bonus (+% gegen Bosse, PvM), Duell-Bonus (+% gegen Spieler, PvP), Duell-Abwehr (-% von Spielern, PvP), Krit-Chance (2x Schaden), Tempo (+% Angriffstempo), Leben (+Max-HP), EXP-Bonus, Münz-Bonus.
  - "Bonus ändern" (Metin2 "Bonus ändern", eigene Umsetzung): 50 Münzen, würfelt einen Bonus neu. AUSRÜSTUNG-Button (oben links) zeigt alle Slots + Boni.
  - Kampf: Monster-Bonus/Boss-Bonus/Krit wirken auf Schaden gegen Monster/Bosse, Duell-Bonus gegen Spieler, Duell-Abwehr reduziert Schaden von Spielern. EXP/Münz-Bonus wirken auf Gewinne. Neue Datei: scripts/bonuses.gd.
- Selbst-Check: 138/138 Tests bestanden (119 aus v1.2 + 19 Boni, u.a. Monster+Boss = 150 auf 100, Krit 100% = 200, Duell-Abwehr -15% auf 100 = 85). Main-Szene lief 600 Frames ohne Fehler. Zwei Fehler gefunden + gefixt (1. GDScript hat KEINE List-Comprehensions wie Python — "[x for x in y]" ist ein Parse-Fehler, Schleife stattdessen. 2. Krieger-Schild war im Test noch aktiv und verfälschte den Duell-Abwehr-Test — Timer im Test zurückgesetzt). Commit 82e0405, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.2-boni.zip".
### Schatten-Arena: Handelsmap + offenes PvP + Shop als sichere Zone (Benny, 2026-12-11) — FERTIG + GETESTET
- Benny: Ja zur Arena, aber als Handelsmap, wo die verschiedenen Rassen/Klassen jederzeit feindlich sein können — außer im Shop. Umsetzung:
  - Arena-Tor im Südwesten des Dorfs (rotes Tor). Betreten: Boden wechselt zu Arena-Boden, Schriftzug "SCHATTEN-ARENA — Handelsmap: PvP überall, außer im Shop!", Dorf-Gegner/Kristall ausgeblendet.
  - 3 Rivalen (Rot-Krieger, Violett-Magier, Grün-Klinge), verschiedene Klassen, jagen den Spieler, greifen an. Sie sind in den Gruppen "player" + "attackable": PvP-Schaden (50% + Duell-Bonus) und Duell-Abwehr greifen. Besiegt: Münzen + Item-Drop, nach 20 s spawnen neue Rivalen.
  - Shop-Zone (sichere Zone, Norden um das Handelszelt): Hier ist KEIN Kampf erlaubt — weder der Spieler noch Rivalen können angreifen, Rivalen jagen nicht in den Shop. HANDEL-Button erscheint in der Zone.
  - Handel (im Shop): Schatten-Splitter verkaufen (5/Stk), Schatten-Erz (10/Stk), Schatten-Herz (50/Stk), Duell-Trank kaufen (+50 HP, 15 Münzen). Neue Dateien: scripts/rival.gd, scenes/rival.tscn, Sprites arena_ground.png + shop_tent.png.
- Selbst-Check: 162/162 Tests bestanden (138 aus v1.2 + 24 Arena/Handel, u.a. Shop-Zone erkannt, Rivalen angreifbar, im Shop kein Kampf, Verkauf + Duell-Trank). Main-Szene lief 600 Frames ohne Fehler. Drei Fehler gefunden + gefixt (1. Funktions- und Variablenname doppelt (_buy_duel_potion) — Variable umbenannt. 2. `var main` zweimal in try_attack — zweites entfernt. 3. Test: Gegner-Spieler war nicht im Baum, also nicht in Gruppe "player" — Duell-Abwehr griff nicht, Spieler starb und respawnte mit halber HP; Fix: Gegner in den Baum hängen. Außerdem: Angriffs-Cooldown im Test zurücksetzen, Verkaufs-Erwartung mit Münz-Bonus rechnen). Commit cb8de19, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.3-arena.zip".
### Quests: Haupt-Questreihe Schatten-Herz + Tagesquests (Benny, 2026-12-11) — FERTIG + GETESTET
- Benny: Ja zur Questreihe. Umsetzung:
  - Hauptquests (nacheinander, erst nach Abholen der vorherigen frei): "Das erste Herz" (1 Schatten-Herz, +50 Münzen), "Herz-Jäger" (3 Schatten-Herzen, +200 Münzen + Herz-Amulett mit Duell-Bonus +15% und +20 Max-HP), "Arena-Kämpfer" (5 Rivalen besiegen, +100 Münzen).
  - Tagesquests (jeden Tag neu, Reset um Mitternacht): "Kristall-Zerstörer" (3 Kristalle, +30), "Rivalen-Jäger" (5 Rivalen, +40), "Splitter-Sammler" (10 Splitter, +25).
  - QUESTS-Button (oben links), Panel zeigt alle Quests mit Fortschritt (x/y) + "Abholen"-Button bei fertiger Quest. Fortschritt wird automatisch gezählt (Herz/Splitter beim Sammeln, Rivalen beim Besiegen, Kristalle beim Zerschlagen). Neue Datei: scripts/quests.gd (Speicher user://quests.json).
- Selbst-Check: 183/183 Tests bestanden (162 aus v1.3 + 21 Quests, u.a. Kette gesperrt bis Vorgänger abgeholt, Herz-Amulett mit Duell-Bonus, Tagesquest fertig). Main-Szene lief 600 Frames ohne Fehler. Drei Fehler gefunden + gefixt (alle Test-, keine Spielfehler: 1. Magier-Test rechnete Monster-Bonus nicht mit — Erwartung jetzt mit Bonus berechnet. 2./3. Quest-Belohnungen bekommen Münz-Bonus (add_coins) — Erwartung jetzt mit Bonus berechnet). Commit b1abc74, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.3-quests.zip".
### Alles was Benny wollte (Erlaubnis, 2026-12-11) — FERTIG + GETESTET
- Benny gab die Erlaubnis für alles, was brudi einfällt: Werkbank, Alchemie, Spezial-Attacken, komplette Hauptstory Lvl 1–99 mit Schlüssel-Belohnung, Nebenquests (kategorisiert), Reiter-Quest ab Lvl 20, Item-Shop. Alles gebaut:
  - **Werkbank & Alchemie** (WERKBANK-Button): 4 Rezepte — Heiltrank (3 Splitter, +30 HP), Starker Heiltrank (2 Erz + 1 Splitter, +60 HP), Schutz-Stein (3 Erz), Schatten-Klinge (5 Erz + 10 Splitter, Waffe mit 2 Boni). TRANK-Button nimmt starken Trank zuerst. Neue Items: strong_potion, stone. Neue Datei: scripts/crafting.gd.
  - **Spezial-Attacken** (SPEZIAL-Button, ab Level 5, je Klasse 1 neue): Krieger Schatten-Schlag (AoE 200 px), Klinge Doppel-Klinge (Ziel 2x), Magier Schatten-Feuer (Fern, 300 px, großer Schaden), Heiler Heil-Kreis (+20 HP/s für 5 s). Cooldown 12–20 s. Klassen-Definitionen in classes.gd erweitert (skill2_*).
  - **Hauptstory "Der Schatten-König"** (10 Quests, Lvl 1–99, nacheinander): Dunkelheit erwacht (5 Schleime) → erster Kristall (3) → Wölfe (10) → Höhle Tiefe 5 → Schatten-Wolf/Reiter (3 Rivalen, ab Lvl 20) → Schatten-Riese (1x) → Herz-Sammler (5 Herzen) → Arena-Champion (20 Rivalen) → tiefe Höhle (Tiefe 50) → FINALE Der Schatten-König (10 Herzen, ab Lvl 90). Belohnung: +500 Münzen + **Schlüssel zum Item-Shop** (1 Echtgeld-Item gratis). Quests haben jetzt min_level + category.
  - **Nebenquests (kategorisiert)**: Waffen (Schmiede dein Schwert: 1x herstellen; Scharfe Klinge: 5000 Schaden), Rüstung (Gut gerüstet: Rüstung kaufen; Eisenhaut: Level 10), Verbessern (Bonus-Jäger: 3x neu würfeln; Perfekte Boni: 20 Erz sammeln), Fähigkeiten (Skill-Meister: 20x Skill; Spezialist: Level 5).
  - **Reiter-Quest** (Story 5, ab Lvl 20): Belohnung Mount Schatten-Wolf (+30% Tempo, Wolf-Sprite hinter dem Spieler, gespeichert in user://mount.json).
  - **Item-Shop (Echtgeld-Katalog)**: Starter-Paket 0,99€ (500 Münzen), 1000 Münzen 1,99€, 3000 Münzen 4,99€, Schutz-Stein 2,99€, Mini-Shadow Pet 4,99€ (+500 Münzen). Mit Schlüssel (aus Hauptstory-Finale) 1 Item gratis wählbar ("Gratis mit Schlüssel"-Button, Schlüssel wird verbraucht).
  - Quest-Events neu: slime, wolf, boss, depth, craft, buy_armor, reroll, skill_use, damage (gesamt), ore, level (gesetzt, nicht addiert).
- Selbst-Check: 226/226 Tests bestanden (183 aus v1.3 + 43 neu: Werkbank, Spezial, Mount, Story, Nebenquests, Item-Shop). Main-Szene lief 600 Frames ohne Fehler. Zwei echte Fehler gefunden + gefixt (1. set_class setzte _skill2_timer nicht zurück — Klassenwechsel ließ Spezial-Attacke blockiert; Fix: alle Skill-Timer in set_class zurücksetzen. 2. Mount aus Vortest blieb gespeichert (user://mount.json) — Test löscht die Datei jetzt am Start). Commit 424c577, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.4-alles.zip".
- Nächster Schritt: Mini-Shadow Pet + Upgrade +1 bis +9 + Android-APK + Multiplayer-Server (Server kostet Geld).
- Kristall-Wald als eigene Map (Benny: Ja, 2026-12-11) FERTIG + GETESTET: Eigene Map mit eigenem Tor im Nordosten (grünes Tor), 5 Schatten-Kristalle, 6 Schleime + 4 Wölfe, Wald-Riese (Boss, Skala 2.0, skaliert mit Level, droppt garantiert ein Schatten-Herz, respawnt nach 60 s, zählt für Boss-Quests + Gilden-EXP), Wald-Händler (Händler-Zelt: Heiltrank 10, Starker Heiltrank 25, Splitter kaufen 10, Erz kaufen 20 Münzen). 302/302 Tests bestanden. Commit 597fddf, auf GitHub, Drive-Backup "shadow-reich-game-v1.5-wald.zip".
- Gilden-System (Benny: Ja, 2026-12-11) FERTIG + GETESTET: Gilde gründen (100 Münzen, eigener Name, du bist Gründer), Gilden-Level 1–10 (EXP nötig = 100 × Level, Kill +1, Quest +10, Boss +50 EXP), 3 NPC-Mitglieder (Schatten-Lena, Blitz-Max, Mond-Kai) + Gilden-Chat (eigene Nachrichten + NPC-Antworten), Gilden-Turnier jeden Sonntag (Herausforderung: 10 Rivalen in der Arena besiegen, Sieg = Turnier-Sieg + 200 Münzen). Neue Datei: scripts/guilds.gd (Speicher user://guild.json + user://guild_chat.json). 243/243 Tests bestanden. Commit fa2a73d, auf GitHub, Drive-Backup "shadow-reich-game-v1.4-gilde.zip".
- Administrator-System (Benny, 2026-12-11) FERTIG + GETESTET: Admin-Login (ADMIN-Button, Name "Benny" + Code "BRUDI" — nur für Benny, Prototyp-Code im Spiel-Code), Admin-Chat mit Brudi (Bug/Idee reinschreiben, wird in user://admin_messages.json gespeichert, Brudi liest die Datei und fixt/baut es direkt, lokale Bestätigung "Notiert!"), Admin-Inventar (alle 15 Items die es gibt gelistet: Splitter, Tränke, Erz, Herz, Schutz-Stein, Schlüssel, Waffen/Rüstung/Amulette, 1000 Münzen, Mount, Level +5 — jeweils "Geben"-Button, direkt in die Tasche/ausrüsten). 258/258 Tests bestanden. Commit b8a38a0, auf GitHub, Drive-Backup "shadow-reich-game-v1.4-admin.zip". Nächster Schritt: Kristall-Wald als eigene Map + Mini-Shadow Pet + Upgrade +1 bis +9 + Android-APK + Multiplayer-Server (Server kostet Geld).
- Gross wie Metin2 (Benny, 2026-12-11) FERTIG + GETESTET: Recherche zu Metin2 (Report: ~/workspace/research_notes/metin2-content-scope-20261211-2220/report.md): ~5.319 Items, 278 Waffen, 324 Rüstungen/Accessoires, 1.400 Monster, 148 Bosse, 130 Maps, ~20 Dungeons, ~100+ Quests, Max-Level 120. Eigene Umsetzung (100% eigene Namen, kein Copy): Ausrüstungs-Katalog mit 55+ Items (20 Waffen: 4 Klassen × 5 Stufen Lvl 1–80; 10 Rüstungen Lvl 1–90; 25 Accessoires: Helm/Stiefel/Schild/Ring/Kette je 5 Stufen), 8 Ausrüstungs-Slots (Waffe, Rüstung, Amulett, Helm, Stiefel, Schild, Ring, Kette), Katalog im Shop (Kaufen-Button, Level-Sperre, Preis, Schaden/HP-Bonus), Hauptstory bis Level 100 (story11–13: letzte Prüfung 30 Rivalen, tiefster Abgrund Tiefe 100, FINALE Schatten-König 5x Boss + 1000 Münzen + Schlüssel), 6 Farm-Nebenquests (Splitter/Erz/Schleime/Wölfe/Kristalle/Bosse), Item-Shop erweitert auf 12 Items (Münzen-Pakete, 5x Schutz-Stein, EXP-Ring, Diebes-Handschuh, Brudi-Pass, Schatten-König-Pass, Skin), Level-Cap 100. 287/287 Tests bestanden. Commit b3e564b, auf GitHub, Drive-Backup "shadow-reich-game-v1.5-gross.zip".

### Erfolge + Titel (Benny: Ja, 2026-12-11) — FERTIG + GETESTET
- 5 Erfolge mit Titeln: Kristall-Zerstörer (10 Kristalle), Wolf-Jäger (50 Wölfe), Schleim-Jäger (25 Schleime), Schatten-Held (Level 10), Münz-Sammler (500 Münzen verdient). Neue Datei: scripts/achievements.gd (Speichern in user://achievements.json). ERFOLGE-Button (oben links) öffnet Panel mit Fortschritt (z.B. 3/10) + "Anlegen"-Button pro freigeschaltetem Titel. Neuester Titel wird automatisch angelegt. Titel steht vor dem Namen im Chat ("[Kristall-Zerstörer] Brudi: ..."). Gegner-Tode (Signal died), Kristall-Zerschlagen, Münzen-Verdienst und Level-Up werden verfolgt.
- Selbst-Check: 72/72 Tests bestanden (57 aus v1.1 + 15 Erfolge). Main-Szene lief 600 Frames ohne Fehler. Ein Fehler gefunden + gefixt (.godot-Ordner gelöscht -> class_name-Typen weg, Parse-Fehler; Fix: --import neu laufen lassen, .godot NICHT ohne Re-Import löschen). Commit cb3a1f0, auf GitHub gepusht, Drive-Backup "shadow-reich-game-v1.1-erfolge.zip".

## Gelerntes Wissen
- Godot 4 GDScript: `:=` braucht einen klar typisierten Wert. Funktionen, die Node oder null zurückgeben, müssen `-> Node2D` deklariert sein, sonst Parse-Fehler "Cannot infer the type".
- pypdf setzt /V, aber nicht /AP: PDF-Formularfelder brauchen Appearance-Streams, sonst zeigen Handy-Reader sie leer. Fix: PyMuPDF widget.update() oder PDF flachrechnen (flatten).
- Godot headless testen: `--headless --import` prüft Szenen/Skripte. `--script` mit einem SceneTree-Skript kann Spiellogik automatisiert testen. In SceneTree-Skripten gibt es kein get_tree(), sondern direkt get_nodes_in_group().
- Godot 4.3 Linux-Binary: github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip (ca. 48 MB).

## Heute gelernt
- Godot 4.3 läuft headless in dieser Umgebung; GDScript-Typinferenz ist strikt bei `:=`.
- Ein virtueller Joystick + Touch-Steuerung lässt sich in Godot mit einem Control + _gui_input bauen.
- Automatisierte Spieltests (SceneTree-Skript) fangen Logik-Fehler, bevor ein Mensch spielt.
- In .tscn-Dateien muss `script = ...` VOR den @export-Eigenschaften stehen, sonst werden die Werte still verworfen.
- Gegner lassen sich mit @export-Werten in einem Skript (ShadowEnemy) für mehrere Typen (Schleim/Wolf) wiederverwenden.

## Heute gefixt
- player.gd Parse-Fehler: `_nearest_attackable()` ohne Rückgabetyp -> `-> Node2D` ergänzt, `best` typisiert.
- test_game.gd Parse-Fehler: `get_tree()` gibt es in SceneTree-Skripten nicht -> `get_nodes_in_group()` direkt; alle `:=` mit Variant-Werten durch explizite Typen ersetzt.
- Wolf hatte Schleim-Werte (HP 30 statt 55): `script = ...` in wolf.tscn vor die @export-Werte gezogen. Danach alle 26 Tests grün.

## Morgen / Nächster Schritt
- Schritt 3: Ideen-Formular (💬-Button: Titel, Beschreibung, Kategorie) + Shop-Test — dann Version 1.0.
- GitHub-Repo "shadow-reich-game" anlegen (Benny muss den Namen eintippen + Create klicken, github.com/new offen).
- Google-Drive-Backup des Projekts aktualisieren (Schritt 2).
