# mysh

**Eine Unix-Shell in C++ — gebaut, um zu verstehen, was bei Enter passiert.**

Pipes und Umleitungen, ein Git-Prompt und eine History zum Durchsuchen.

![C++23](https://img.shields.io/badge/C%2B%2B-23-8fd0ff)
![macOS / Linux](https://img.shields.io/badge/platform-macOS%20%2F%20Linux-0c0f14)
[![MIT License](https://img.shields.io/badge/license-MIT-0c0f14)](LICENSE)

[Installation](#installation) · [Funktionen](#funktionen) · [Konfiguration](#konfiguration) · [Performance](#performance) · [Tests](#tests)

![mysh im Terminal: `ls` wird aus der fzf-History ausgewählt und erneut ausgeführt](assets/mysh_16_9.gif)

*In der Aufnahme wähle ich `ls` aus der History und führe den Befehl nochmal aus.*

## Warum mysh

Ich wollte wissen, was zwischen Enter und Ausgabe passiert, und habe dafür mysh gebaut. Die Shell zerlegt Befehle, startet Prozesse und verbindet sie über Pipes. Sie soll Bash nicht ersetzen, sondern zeigen, wie diese Teile zusammenspielen.

## Funktionen

- **Prompt:** Verzeichnis, Git-Branch, Git-Status und Uhrzeit. Farben und Startanimation lassen sich in `~/.myshrc` einstellen.
- **Befehle kombinieren:** Pipes (`|`), Sequenzen (`;`), Bedingungen (`&&`, `||`) und Umleitungen (`>`, `>>`, `<`, `2>`). Quotes, `~` und Variablen wie `$HOME` werden ebenfalls verarbeitet.
- **Befehle:** eigenes farbiges `ls`, `echo`, `export`, Aliases, `cd` und Hintergrundjobs.
- **History:** wird in `~/.mysh_history` gespeichert. `history` öffnet fzf; die Auswahl wird direkt ausgeführt. `!n` startet einen Eintrag über seine Nummer.
- **Dateien finden:** `sf [filter]` sucht eine Datei und öffnet sie im `$EDITOR`; `sd [filter]` wechselt in den ausgewählten Ordner.
- **Eingabe:** Tab-Vervollständigung über readline und Ctrl+C.

## Installation

Zum Bauen brauchst du `clang++` mit C++23, `make` und readline 8.0 oder neuer. Für `history`, `sf` und `sd` brauchst du außerdem `fzf`.

| System | Pakete |
|---|---|
| Arch Linux | `sudo pacman -S clang make readline fzf` |
| Debian / Ubuntu | `sudo apt install clang make libreadline-dev fzf` |
| macOS (Apple Silicon) | `xcode-select --install` und `brew install readline fzf` |

Auf macOS verwendet das Makefile readline aus Homebrew unter `/opt/homebrew`.

```sh
git clone https://github.com/Mirac61/mysh
cd mysh
make
./shell
```

## Benutzung

```sh
cd ~/Projekte
ls -la

export NAME=mysh
echo "Hallo $NAME"

ls | grep .cpp
make && ./shell
echo "fertig" > output.txt

history       # fzf öffnen und einen Befehl erneut ausführen
!42           # History-Eintrag 42 ausführen
sf main       # Datei suchen und im $EDITOR öffnen
sd Proj       # Ordner suchen und dorthin wechseln
```

## Konfiguration

Mit einer Beispielkonfiguration starten:

```sh
cp examples/example.myshrc ~/.myshrc
```

Die Beispielkonfiguration nutzt `neofetch` für die Startanzeige; dafür muss es separat installiert sein.

| Option | Werte | Wirkung |
|---|---:|---|
| `prompt_folder`, `prompt_branch`, `prompt_time` | 0–255 | Farben der Prompt-Segmente |
| `prompt_git_clean`, `prompt_git_dirty` | 0–255 | Farbe für sauberen bzw. geänderten Git-Status |
| `startup_info` | 0–4 | Kein Logo, sofort, Fade-in, Typewriter oder neofetch |
| `startup_animation` | 0–4 | Keine Animation, Sterne, Boot-Sequenz, Glitch oder Regen |
| `accent_color` | 0–255 | Akzentfarbe der Startanimationen |
| `accent_color_term` | 0–7 | Terminal-Akzentfarbe für neofetch |
| `alias` | `name="befehl"` | Alias anlegen; wird in `~/.myshrc` gespeichert |

Alle Prompt-Farben verwenden die 256-Farben-Palette des Terminals.

## Performance

Auf Arch Linux (x86_64) habe ich die Startzeit mit hyperfine über 2.000 Läufe gemessen:

| Shell | Startzeit |
|---|---:|
| dash | 0,53 ms |
| bash | 0,85 ms |
| zsh | 0,92 ms |
| **mysh** | **1,5 ms** |

Mit Git-Prompt im Repository waren es 4,0 ms; den größten Teil davon braucht `git status`. Ohne interaktives Terminal zeigt mysh keinen Prompt. Bash und zsh laufen im nicht-interaktiven Vergleich ebenfalls ohne Git-Status.

<details>
<summary>Messung und Speicherprüfung</summary>

```sh
echo exit > exit.txt
hyperfine -N --warmup 20 --input exit.txt ./shell /bin/dash /bin/bash /bin/zsh
```

`-N` startet keine zusätzliche Shell für den Vergleich; so misst hyperfine direkt die Programme.

In einem Valgrind-Lauf mit Pipes, Umleitungen, Aliases und fehlschlagenden Befehlen gab es keine verlorenen Speicherblöcke:

```sh
valgrind --leak-check=full --track-origins=yes ./shell < cmds.txt
```

```text
ERROR SUMMARY: 0 errors from 0 contexts
definitely lost: 0 bytes in 0 blocks
indirectly lost: 0 bytes in 0 blocks
possibly lost: 0 bytes in 0 blocks
```

Die noch erreichbaren Blöcke stammen aus readline.

</details>

## Tests

```sh
make
(cd tests && ./test.sh)
```

## Entwicklung

Wenn du den Code lesen willst: `src/main.cpp` baut den Prompt und führt die Hauptschleife aus, `src/parse.cpp` zerlegt Eingaben, `src/execute.cpp` startet Prozesse und verbindet Pipes, `src/history.cpp` liest und speichert die History. Tests liegen in `tests/`; eine Beispielkonfiguration liegt unter `examples/example.myshrc`.

Die Startanimationen habe ich mit Unterstützung von Claude (Anthropic) entwickelt.

## Lizenz

mysh steht unter der [MIT-Lizenz](LICENSE).
