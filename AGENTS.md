# Agent Workspace Configuration

Dieses Projekt ('BotanikGegenUntote') enthält projektspezifische Richtlinien und Skills für Coding-Agenten im Verzeichnis `.agents/`.

## Aktive Regeln (`.agents/rules/`)

- **Allgemeine Architektur & Code-Standards**: Grundregeln: Saubere Modularisierung, lesbarer Code, englische Variablennamen/Kommentare, deutsche Nutzeroberflächentexte.
- **Godot 4 Game Development Richtlinien**: Godot 4 Best Practices: Szenen-Komposition, entkoppelter GameState, strikte GDScript-/C#-Typisierung, Delta-Time, Fenster- & Vollbildmodus (F11 / Alt+Enter) und Headless-Tests.

## Aktive Skills (`.agents/skills/`)

- **Code-Review Skill**: Strukturierte Überprüfung von Code-Änderungen hinsichtlich Korrektheit, Lesbarkeit, Sicherheit und Performance.
- **Test-Runner & Diagnose Skill**: Automatisiertes Ausführen und Analysieren von Tests mit den passenden Werkzeugen des Projekts (pytest, cargo test, vitest, unity, godot, ctest, gradle).
- **Godot Scene & Project Checker**: Prüft Godot-4-Projekte auf gültige project.godot-Einträge, res://-Szenenpfade, Vollbild-Toggle, Git-Hygiene und C#-Projektkonsistenz.

## Richtlinien für KI-Agenten

1. Lies vor größeren Änderungen die anwendbaren Regeln in `.agents/rules/`.
2. Verwende die Skills in `.agents/skills/` für automatisierte Workflows wie Reviews und Tests.
3. Behalte die Projektstruktur sauber und folge den etablierten Konventionen.
4. **Branch-Schutz aktiv**: Ein Pre-Push-Hook blockiert direkte Pushes auf `main`/`master`. Lege vor `git add`/`git commit` stets einen Feature-Branch an (z. B. `git switch -c feature/<name>`) und weise den Nutzer auf mögliche Push-Probleme hin, falls direkt auf `main`/`master` gearbeitet wird.
