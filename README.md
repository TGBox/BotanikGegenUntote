# BotanikGegenUntote

Eine Godot Adaption von Plants vs. Zombies.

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

---

## 🌲 Prototyp „Wurzelwacht“

Eigenständiges Lane-Defense-Spiel (Arbeitstitel): Waldgeister verteidigen den Herzbaum gegen das Totenreich. Startszene ist `scenes/battle.tscn`, die Regeln und Balance-Werte stehen in `scripts/gameplay/lane_battle.gd`.

- **Dornenwolf (50):** kämpft auf seinem Feld und je einem Feld davor und dahinter.
- **Sporenkreis (40):** macht aus Totenerde im Umkreis von 2 Feldern Lebenssaft.
- **Knochenknecht:** hinterlässt Totenerde. Bleibt sie 14 Sekunden liegen, steht er geschwächt wieder auf.

---

## 🖥️ Steuerung & Fenster-/Vollbildmodus

- **Verteidiger wählen:** `1` / `2` oder Klick auf die Karte
- **Setzen:** Linksklick auf ein Feld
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

---

## 📦 Git LFS & Git Hooks

- **Git LFS:** Für Binär-Assets (`.png`, `.jpg`, `.webp`, `.ogg`, `.wav`, `.mp3`, `.glb`, `.gltf`, `.blend`, `.fbx`, `.psd`) vorkonfiguriert.
- **Post-Commit Hook:** Synchronisiert SemVer-Versionsbumps automatisch in `project.godot` (`config/version="X.Y.Z"`).
- **Pre-Push Hook:** Führt bei aktivem Test-Gate automatisch den Godot Headless-Testrunner aus.