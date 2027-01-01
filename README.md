# BotanikGegenUntote

Ein eigenständiges Lane-Defense-Spiel in Godot: Wilder Wald gegen Totenreich.

---

## 🎮 Projektübersicht

- **Engine:** Godot 4.4 (`config_version=5`)
- **Skriptsprache:** GDScript (statisch typisiert)- **Dimension:** 2D
- **Renderer:** Forward+ (Desktop Vulkan / D3D12 / Metal)- **Tests:** Eingebauter Headless-SceneTree-Testrunner (`tests/run_tests.gd`)
---

## 🚀 Schnellstart

### Im Godot Editor öffnen

```bash
godot --editor --path .
```

Oder im Godot Project Manager auf **Importieren** klicken und die Datei `project.godot` auswählen.

### Direkt starten

```bash
godot --path .
```

Nach einem `git pull` oder Branch-Wechsel mit neuen Dateien liest Godot das Projekt beim direkten Start nicht neu ein. Dann fehlen Klassen und Bilder, und im Kampf erscheinen laufend Fehler wie `Invalid access to property or key 'awaits_call' on a base object of type 'Nil'`. Vorher einmal den Editor öffnen, in VS Code die Aufgabe „Godot: Projekt neu einlesen“ starten oder:

```bash
godot --headless --import --path .
```

---

## 🌲 Prototyp „Wurzelwacht“

Eigenständiges Lane-Defense-Spiel (Arbeitstitel): Waldgeister verteidigen den Herzbaum gegen das Totenreich. Startszene ist `scenes/main_menu.tscn`, danach folgen Levelkarte, Teamauswahl (bis zu 5 von 27 Verteidigern) und Level, die Regeln und Balance-Werte stehen in `scripts/gameplay/lane_battle.gd`, die Fähigkeiten in `defender_abilities.gd` und `enemy_abilities.gd`.

Sechsunddreißig Level in fünf Kapiteln mit je 4 Reihen (`scripts/gameplay/level_catalog.gd`). Wer ein Level gewinnt, öffnet das nächste und schaltet in den meisten davon einen Verteidiger frei. Der Fortschritt liegt in `user://progress.cfg`. Das Waldbuch beschreibt alle Figuren. Gerettete Lebensringe schalten Segen frei (`blessing_catalog.gd`), einer davon darf mit in den Kampf. Reihenfolge und Reihen der Gegner wechseln von Runde zu Runde.

Ein Kauf lässt sich 8 Sekunden lang zum vollen Preis zurücknehmen (Knopf „Rückgängig“ oder Z), solange der Verteidiger noch nichts getan hat. Danach gibt das Ausgraben (X oder Rechtsklick) höchstens die Hälfte zurück.

### Spielmodi

Alle Modi sind von Anfang an offen (`scripts/gameplay/game_mode.gd`).

| Modus | Regeln |
| --- | --- |
| Endlose Nacht | Wellen wachsen ohne Ende (`endless_waves.gd`), alle zehn Wellen kommt ein Endgegner, dazwischen eine Totenflut |
| Nachtwanderung | Zehn Nächte, nach jeder eine von drei Gaben, das Team wächst unterwegs (`wander_run.gd`) |
| Igelkegeln | Mit der Maus zielen und Igel, Findlinge und Glutzapfen rollen lassen, Ketten geben mehr Punkte (`hedgehog_alley.gd`) |

| Verteidiger | Saft | Aufgabe |
| --- | --- | --- |
| Dornenwolf | 50 | Beißt Gegner auf seinem Feld und den Feldern daneben |
| Sporenkreis | 40 | Macht Totenerde (2 Felder weit, auch in Nachbarreihen) zu Lebenssaft |
| Alte Eibe | 60 | Hält bis zu 2 Gegner fest und verliert dabei Kraft |
| Eulenweide | 80 | Schießt 5 Felder weit in die eigene und die Nachbarreihen |
| Quellnymphe | 60 | Heilt Verteidiger auf den Feldern ringsum |
| Grimmdachs | 70 | Bewirft Gegner in seiner Reihe mit Totenerde |
| Weberspinne | 50 | Netze halbieren das Tempo der Gegner, auch in den Nachbarreihen |
| Glockenunke | 80 | Ruf schiebt Gegner zurück und setzt Glocken und Klagen zurück |
| Mondfalter | 60 | Gegner in seinem Licht nehmen 50 % mehr Schaden |
| Moosbär | 90 | Hält viel aus und wächst bis zu dreimal an Totenerde |
| Geisterhirsch | 110 | Stürmt durch die Reihe und trifft jeden Gegner auf dem Weg |
| Samenbirke | 70 | Lässt gefallene Nachbarn nachwachsen (bis zu 3 Samen) |
| Grubenmaulwurf | 70 | Gräbt eine Grube, in der ein Gegner 4 Sekunden feststeckt |
| Tauschnecke | 50 | Belebt verdorrten Boden, Nachbarn handeln ein Viertel schneller |
| Rosskastanie | 100 | Kastanien springen auf zwei weitere Gegner über |
| Glühschwarm | 90 | Fliegt in allen Reihen zum schwächsten Gegner und beleuchtet ihn |
| Echofledermaus | 60 | Wiederholt Schüsse der Nachbarn mit halber Kraft |
| Harzkiefer | 70 | Schützt sich und Nachbarn mit Harz |
| Dammbiber | 80 | Sein Damm fängt Schaden ab, bricht Wellen und hält das Wasser zurück |
| Alraune | 50 | Schreit, wenn sie fällt: verletzt und betäubt alle Toten ringsum |
| Graureiher | 100 | Fliegt zum stärksten Gegner seiner Reihe und sticht durch jeden Schild |
| Feuersalamander | 80 | Spuckt Gift, das weiterbrennt und Flickarbeit verhindert |
| Sonnentau | 80 | Klebt einen Gegner fest und verdaut ihn, ohne Totenerde zu hinterlassen |
| Hirschkäfer | 90 | Schleudert den ersten Gegner 4 Felder zurück |

| Gegner | Besonderheit |
| --- | --- |
| Knochenknecht | Schwach, kommt in Massen |
| Glöckner | Weckt mit seiner Glocke alle Totenerde seiner Reihe |
| Grabfürstin | Macht aus Totenerde einen Schild |
| Irrwisch | Wechselt die Reihe und sucht die Lücke |
| Grabkäfer | Sammelt Totenerde und lässt sie beim Sterben auf einen Haufen fallen |
| Kerzenmönch | Halbiert den Schaden an allen Toten ringsum |
| Klagewitwe | Lähmt Verteidiger in drei Reihen |
| Fährmann | Setzt beim Sterben zwei Knechte in den Nachbarreihen ab |
| Torfkoloss | Lässt sich nicht festhalten und zerfällt zu Totenerde in drei Reihen |
| Der hohle König | Endgegner: streut Totenerde und nimmt nur halben Schaden, solange welche liegt |
| Spiegelritter | Wirft die ersten drei Geschosse zurück |
| Dürregärtner | Lässt freie Felder verdorren |
| Zwillingsschatten | Kommt zu zweit, einer ruft den anderen zurück |
| Nebelträgerin | Verbirgt die Toten ringsum vor entfernten Schützen |
| Flickschneiderin | Heilt verletzte Tote |
| Knochenpfeifer | Macht die Toten ringsum schneller |
| Die Dürrekönigin | Endgegnerin: verdorrt den Boden und heilt sich daran |
| Muschelknecht | Seine Muschel wächst nach, wenn er 4 Sekunden Ruhe hat |
| Netzfischer | Fängt einen Verteidiger im Netz |
| Strandräuberin | Stiehlt Saft und lässt ihn beim Sterben fallen |
| Leuchtturmwärter | Sein Licht wandert durch die Reihen und macht Verteidiger halb so schnell |
| Quallenbraut | Verbrennt jeden, der sie beißt |
| Ankerschlepper | Ein gewaltiger Schlag mit dem Anker, danach ist er schnell und leicht |
| Der Admiral der Tiefe | Endgegner: schickt Wellen und Sturmfluten und ruft seine Mannschaft |

Schriften: Grenze Gotisch und Alegreya Sans, beide unter der SIL Open Font License (`assets/fonts/`). Knöpfe und Tafeln zeichnet `paper_style.gd`.

Jede Landschaft hat eigene Farben, Pflanzen, Silhouetten und eigenes Wetter (`scripts/visuals/landscape.gd`). Ein Level folgt seinem Kapitel oder nennt im `level_catalog.gd` unter `landscape` eine andere. Die Teile dafür liegen als SVG in `assets/sprites/scenery/`, ihre Tabellen stehen in `scenery_art.gd`. Boden und Nebel malen zwei Shader in `assets/shaders/`, Treffer, Staub und Laub steuert `battle_effects.gd`. Alle Figuren sind Puppen aus einzelnen Vektorteilen: Die Teile liegen als SVG in `assets/sprites/figures/`, Posen und Bewegungen stehen je Figur in `scripts/visuals/puppets/`. Welche Puppe zu welchem Wesen gehört, steht in `puppet_catalog.gd`. Farbe von Mond und Nebel legt jedes Level im `level_catalog.gd` fest.

Musik und Geräusche sind selbst komponiert und komplett synthetisch. `tools/audio/generate_audio.py` erzeugt sie neu (benötigt Python mit numpy sowie ffmpeg).

Im vierten Kapitel steigt das Wasser (`tide.gd`): Bei Flut laufen die Toten schneller und Verteidiger handeln langsamer, dafür ruht die Totenerde und verdorrter Boden erholt sich. Wasser, Wellen und Netze zeichnet `scripts/visuals/tide_layer.gd`.

Im fünften Kapitel kommt die Kälte (`frost.gd`): Kälteeinbrüche kündigen sich an und frieren jeden Verteidiger ohne Nachbarn für einige Sekunden ein. Danach liegt Eis auf freien Feldern, auf dem die Toten schneller gleiten. Bepflanzen bricht das Eis, der Feuersalamander schmilzt es. Eis, Hagel und Frost zeichnet `scripts/visuals/frost_layer.gd`.

Neben jeder Reihe schläft eine Wurzel des Herzbaums. Erreicht ein Gegner das Ende seiner Reihe, schlägt sie einmal pro Kampf durch die ganze Reihe und reißt alle normalen Gegner mit. Bosse verletzt sie nur und wirft sie zurück. Erst danach kosten Durchbrüche Lebensringe. Gezeichnet wird sie in `scripts/visuals/root_layer.gd`.

Auf Quellen heilen Verteidiger von selbst. Verdorrte Felder sind gesperrt, bis Kompost oder eine Tauschnecke sie belebt.

Besiegte Gegner hinterlassen Totenerde. Bleibt sie 18 Sekunden liegen, steht ein geschwächter Knochenknecht daraus auf.

---

## 🖥️ Steuerung & Fenster-/Vollbildmodus

- **Verteidiger wählen:** `1` bis `5` oder Klick auf die Karte
- **Setzen:** Linksklick auf ein Feld
- **Ausgraben:** Rechtsklick, gibt bis zur Hälfte des Safts zurück
- **Tempo 1x/2x:** Leertaste
- **Pause:** `Esc`
- **Vollbild ↔ Fenstermodus:** `F11` oder `Alt + Enter`

Der `ScreenModeController` merkt sich beim Wechsel in den Vollbildmodus automatisch die vorherige Fenstergröße (Standard: `1280x720`) und Position und stellt diese beim Zurückwechseln sauber wieder her.

---

## 🏗️ Projektstruktur

```text
BotanikGegenUntote/
├── assets/
│   ├── audio/                    # Soundeffekte & Musik (.gitkeep)
│   ├── fonts/                    # Schriftarten (.gitkeep)
│   ├── materials/                # Materialien & Shader (.gitkeep)
│   └── sprites/                  # 2D-Texturen & Sprites (.gitkeep)
├── scenes/
│   └── main.tscn                 # Hauptszene (2D)
├── scripts/
│   ├── main.gd                   # HUD-Verbindung
│   ├── core/
│   │   ├── game_state.gd         # Entkoppelte Spiellogik (RefCounted)
│   │   ├── game_manager.gd       # Zentrales Autoload (Pause, Punkte)
│   │   └── screen_mode_controller.gd # F11 / Alt+Enter Vollbild-Toggle
│   └── gameplay/
│       └── player_controller.gd  # Spielerbewegung mit Delta-Time
├── tests/
│   ├── run_tests.gd              # Headless-SceneTree-Testrunner
│   └── test_game_state.gd        # Unit-Tests für GameState
├── .editorconfig                 # Einrückungs- und Zeilenendungs-Standards
├── .gitattributes                # LF-Zeilenenden & Git-LFS-Regeln
├── .gitignore                    # Godot-Ignores (.godot/, builds/, etc.)
├── icon.svg                      # Projekt-Icon
└── project.godot                 # Godot-4-Projektkonfiguration
```

---

## 🧪 Tests ausführen

```bash
godot --headless --path . --script res://tests/run_tests.gd
```

Einzelne Testdateien: `-- test_progress test_audio` anhängen. Die langsame Balance-Prüfung lässt sich mit der Umgebungsvariable `LEVELS=1-5` auf Level begrenzen.

---

## 📦 Git LFS & Git Hooks

- **Git LFS:** Für Binär-Assets (`.png`, `.jpg`, `.webp`, `.ogg`, `.wav`, `.mp3`, `.glb`, `.gltf`, `.blend`, `.fbx`, `.psd`) vorkonfiguriert.
- **Post-Commit Hook:** Synchronisiert SemVer-Versionsbumps automatisch in `project.godot` (`config/version="X.Y.Z"`).
- **Pre-Push Hook:** Führt bei aktivem Test-Gate automatisch den Godot Headless-Testrunner aus.