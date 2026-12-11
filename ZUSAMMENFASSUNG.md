# Shadow-Reich: Brudis Welt — Zusammenfassung (Stand: 11.12.2026)

**Version:** 1.3 (Quests) — **183 von 183 Tests bestanden**
**Engine:** Godot 4.3 (kostenlos) — **GitHub:** https://github.com/jobundgeld-byte/Shadow-reich-game
**Rechtssicher:** Alles eigene Namen/Designs, kein Metin2-Copy. Hinweis im Spiel: „Eigenständiges Spiel. Nicht verbunden mit, nicht gesponsert von, nicht genehmigt von WEBZEN oder Gameforge."

---

## 1. Maps (4 Gebiete)

| Map | Was gibt es da? |
|---|---|
| **Schatten-Dorf** (Start) | Häuser, Bäume, Plaza. Hier startet man. Shop, Ideen-Formular, Chat. |
| **Kristall-Wald** (Osten) | Farmgebiet, dunkler Wald. Viele Schleime + Wölfe + 1 Schatten-Kristall. |
| **Schatten-Höhle** (Südosten, Tor) | 100 Etagen NACH UNTEN. Gegner werden je tiefer stärker, Boss alle 10 Etagen. Tiefe 100 = +500 Münzen. |
| **Schatten-Arena** (Südwesten, rotes Tor) | Handelsmap. Offenes PvP überall — außer im Shop (sichere Zone). 3 Rivalen, Handel. |

## 2. Gegner & Bosse

| Gegner | HP | Schaden | EXP | Münzen | Drops |
|---|---|---|---|---|---|
| Schatten-Schleim | 30 | 6 | 10 | 1–3 | Splitter 35%, Trank 20%, Erz 10% |
| Schatten-Wolf | 55 | 10 | 22 | 2–5 | Splitter 45%, Trank 25%, Erz 15% |
| Schatten-Kristall | 50 | — | 25 | 5–10 | Respawn nach 30 s |
| Schatten-Riese (Boss, alle 30 Min im Dorf) | 300 + Level×50 | 15 + Level×2 | 100 + Level×20 | 40–60 + Level×5 | **Schatten-Herz garantiert** (Quest-Item) + Splitter/Trank/Erz |
| Höhlen-Boss (alle 10 Etagen) | Wolf ×5 HP, ×2 Schaden | — | ×10 | ×5 | — |
| Rivalen (Arena, 3 Stück) | 100 + Level×10 | 10 + Level | — | 5–12 | Splitter/Trank/Erz |

## 3. Klassen (4, wählbar am Start)

| Klasse | HP | Schaden | Tempo | Skill (balanciert PvM + PvP) |
|---|---|---|---|---|
| **Schatten-Krieger** | 120 | 14 | 210 | **Schatten-Schild:** 5 s lang 60% weniger Schaden (nicht unverwundbar) |
| **Schatten-Klinge** | 90 | 18 | 260 | **Blitz-Angriff:** 4 s lang +60% Angriffstempo |
| **Blut-Magier** | 80 | 22 | 200 | **Schatten-Blitz:** AoE 220 px, Schaden skaliert mit Level (45 auf Lvl 1, ~99 auf Lvl 10). PvP: 50% |
| **Geist-Heiler** | 100 | 10 | 220 | **Geist-Heilung:** Heilt sofort, skaliert mit Level + Max-HP (60 auf Lvl 1, ~116 auf Lvl 10) |

**Balance-Regeln:** Alles skaliert mit Level, kein hartes Unverwundbar, PvP-Schaden immer 50%.

## 4. Bonus-System (PvM / PvP, Metin2-Konzept, eigene Namen)

Ausrüstung hat 3 Slots: **Waffe, Rüstung, Amulett**. Jedes Item hat 1–2 zufällige Boni. **„Bonus ändern"** kostet 50 Münzen (neu würfeln).

| Bonus | Wirkung | PvM / PvP |
|---|---|---|
| Monster-Bonus | +% Schaden gegen Monster | PvM |
| Boss-Bonus | +% Schaden gegen Bosse | PvM |
| Duell-Bonus | +% Schaden gegen Spieler | PvP |
| Duell-Abwehr | −% Schaden von Spielern | PvP |
| Krit-Chance | +% Chance auf kritischen Treffer (2× Schaden) | Beides |
| Tempo | +% Angriffstempo | Beides |
| Leben | + Max-HP | Beides |
| EXP-Bonus | +% EXP | Beides |
| Münz-Bonus | +% Schatten-Münzen | Beides |

Man baut sich verschiedene Sets: eins zum Farmen (Monster-Bonus), eins fürs PvP (Duell-Bonus + Duell-Abwehr).

## 5. Quests (Haupt + Tages)

**Haupt-Questreihe (nacheinander):**
1. **Das erste Herz** — 1 Schatten-Herz sammeln → +50 Münzen
2. **Herz-Jäger** — 3 Schatten-Herzen sammeln → +200 Münzen + **Herz-Amulett** (Duell-Bonus +15%, +20 Max-HP)
3. **Arena-Kämpfer** — 5 Rivalen besiegen → +100 Münzen

**Tagesquests (jeden Tag neu):**
- Kristall-Zerstörer (3 Kristalle) → +30 Münzen
- Rivalen-Jäger (5 Rivalen) → +40 Münzen
- Splitter-Sammler (10 Splitter) → +25 Münzen

QUESTS-Button oben links, Fortschritt (x/y), „Abholen"-Button bei fertiger Quest.

## 6. Shop & Handel

**Shop (im Dorf, SHOP-Button):** Heiltrank 10, Schwert-Upgrade +3 Schaden 50, Schutz-Stein 25, Schatten-Rüstung 100, Schatten-Amulett 80 — alles nur In-Game-Münzen, kein Echtgeld.

**Handel (in der Arena, Shop-Zone, HANDEL-Button):** Splitter verkaufen 5/Stk, Erz 10/Stk, Herz 50/Stk, Duell-Trank kaufen (+50 HP, 15 Münzen).

## 7. Erfolge & Titel (6)

Kristall-Zerstörer (10 Kristalle), Wolf-Jäger (50 Wölfe), Schleim-Jäger (25 Schleime), Schatten-Held (Level 10), Münz-Sammler (500 Münzen), Höhlen-Taucher (Tiefe 10). Titel steht vor dem Namen im Chat, neuester Titel wird automatisch angelegt, änderbar im ERFOLGE-Panel.

## 8. Weitere Systeme

- **Level 1–99:** 100 EXP + 50 pro Level, +15 Max-HP, +3 Schaden pro Level-Up.
- **Inventar (TASCHE):** Splitter, Trank (+30 HP), Erz, Herz. TRANK-Button heilt.
- **Welt-Chat (CHAT-Button):** Log, Eingabe, Senden, /hilfe, System-Nachrichten (Willkommen, Level-Up, Kristall, Quest fertig). Titel vor dem Namen.
- **Ideen-Formular (💬-Button):** Titel, Beschreibung, Kategorie (Neuer Boss / Waffe / Map / Bug / Sonstiges), speichert in ideas.json.
- **Minimap (oben rechts):** Spieler gold, Kristall violett, Gegner rot.
- **Schadenszahlen:** Schwebende „-12" über getroffenen Gegnern, blendet nach 0,8 s aus. Krit = Toast.
- **Steuerung:** Joystick links, ANGRIFF + SKILL + AUTO + TASCHE + TRANK rechts, Auto-Angriff an/aus.
- **Währung:** Schatten-Münzen (In-Game). Kein Echtgeld, keine Lootboxen.

## 9. Was NOCH NICHT drin ist (nächste Schritte)

- **Kristall-Wald als eigene Map** (ist jetzt noch ein Gebiet im Dorf, keine eigene Map).
- **Gilden-System** (vorgeschlagen, noch keine Antwort von dir): Gilde erstellen/beitreten, Gilden-Chat, Gilden-Level, Gilden-Turnier jeden Sonntag.
- **Echter Multiplayer-Server** (andere echte Spieler, Chat, Handel, PvP, Gildenkriege) — kostet ca. 5–20 €/Monat, nur mit deinem Ja.
- **Android-APK** (Spiel auf dem Handy installieren) — ca. 1–2 Stunden, nur mit deinem Ja.
- **Echtgeld-Shop** (In-App-Käufe) — nur wenn alles läuft + dein Ja.

---

**Gesamt:** 183/183 Tests bestanden. Alle Features getestet, auf GitHub + Google Drive gesichert.
