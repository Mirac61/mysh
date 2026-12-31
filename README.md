# mysh

**A lightweight Unix shell written in C++23 — built to understand what happens between pressing Enter and seeing output.**

Pipes, I/O redirection, a Git-aware prompt, and persistent fuzzy history search via `fzf`.

[![CI](https://github.com/Mirac61/mysh/actions/workflows/ci.yml/badge.svg)](https://github.com/Mirac61/mysh/actions/workflows/ci.yml)
![C++23](https://img.shields.io/badge/C%2B%2B-23-8fd0ff)
![macOS / Linux](https://img.shields.io/badge/platform-macOS%20%2F%20Linux-0c0f14)
[![MIT License](https://img.shields.io/badge/license-MIT-0c0f14)](LICENSE)

[Install](#install) · [Features](#features) · [Architecture](#architecture) · [Configuration](#configuration) · [Performance](#performance) · [Tests](#tests)

![mysh in the terminal: picking ls from fzf history and re-running it](assets/mysh_16_9.gif)

<sub>Recorded in the terminal: selecting <code>ls</code> from fzf history and executing it again.</sub>

## Why mysh

I built `mysh` to understand POSIX process management from first principles: tokenizing input, wiring file descriptors for pipes and redirections, handling signals, and keeping startup latency low. It is not meant to replace Bash or Zsh, but to be a clean, readable C++23 implementation of how a Unix shell works under the hood.

## Features

- **Git-aware prompt:** Working directory, current Git branch (including detached `HEAD`), clean/dirty status, and clock. Colors and startup animations are configurable in `~/.myshrc`.
- **Command composition:** Pipes (`|`), sequences (`;`), conditionals (`&&`, `||`), and redirections (`>`, `>>`, `<`, `2>`), plus quoting, `~` expansion, and environment variables (`$HOME`).
- **Built-ins & utilities:** Custom colored `ls`, `cd`, `echo`, `export`, persistent `alias`, and background jobs (`&`).
- **Fuzzy history:** Persisted in `~/.mysh_history`. `history` opens `fzf` and immediately executes the selection; `!n` re-runs entry `n`.
- **Quick navigation:** `sf [filter]` finds a file and opens it in `$EDITOR`; `sd [filter]` jumps directly into a directory.
- **Line editing:** Tab completion via GNU Readline and safe `Ctrl+C` handling.

## Architecture

```mermaid
flowchart LR
  Input["Input (readline / getline)"] --> Parse["Parser (src/parse.cpp)"]
  Parse --> Exec["Executor (src/execute.cpp)"]
  Exec --> Builtin["Built-ins (src/builtins.cpp, src/ls.cpp)"]
  Exec --> Fork["fork / execvp / pipe / dup2 (src/process.cpp)"]
  Main["REPL & Git Prompt (src/main.cpp, src/git.cpp)"] --> Input
```

Non-interactive sessions (`!isatty(STDIN_FILENO)`) bypass Readline, startup animations, and Git prompt queries, cutting cold startup from `4.1 ms` down to `1.5 ms`.

## Install

Requires a C++23 compiler (`clang++` or `g++`), `make`, and GNU Readline 8.0+. `fzf` is optional and enables `history`, `sf`, and `sd`.

| System | Packages |
|---|---|
| Arch Linux | `sudo pacman -S clang make readline fzf` |
| Debian / Ubuntu | `sudo apt install clang make libreadline-dev fzf` |
| macOS (Apple Silicon) | `xcode-select --install && brew install readline fzf` |

```sh
git clone https://github.com/Mirac61/mysh.git
cd mysh
make              # or: make CXX=g++
./shell
```

To install system-wide as `mysh` (into `/usr/local/bin/mysh`):

```sh
sudo make install
```

On macOS, the `Makefile` links against Homebrew's Readline under `/opt/homebrew/opt/readline`.

## Usage

```sh
cd ~/projects
ls -la

export NAME=mysh
echo "Hello $NAME"

ls | grep .cpp
make && ./shell
echo "done" > output.txt

history       # search history with fzf and run the selection
!42           # re-run history entry #42
sf main       # fuzzy-find a file and open it in $EDITOR
sd proj       # fuzzy-find a directory and cd into it
```

## Configuration

Copy the starter config to `~/.myshrc`:

```sh
cp examples/example.myshrc ~/.myshrc
```

The example config uses `neofetch` for the startup banner (install separately if desired). All prompt colors use the terminal's 256-color palette.

| Option | Values | Effect |
|---|---:|---|
| `prompt_folder`, `prompt_branch`, `prompt_time` | `0–255` | Colors of prompt segments |
| `prompt_git_clean`, `prompt_git_dirty` | `0–255` | Clean / dirty Git status indicator colors |
| `startup_info` | `0–4` | None, instant, fade-in, typewriter, or `neofetch` |
| `startup_animation` | `0–4` | None, stars, boot sequence, glitch, or rain |
| `accent_color` | `0–255` | Accent color for startup animations |
| `accent_color_term` | `0–7` | Terminal accent color for `neofetch` |
| `alias` | `name="cmd"` | Persistent alias saved in `~/.myshrc` |

## Performance

Cold non-interactive startup measured on Arch Linux (`x86_64`) with `hyperfine` over 2,000 runs:

| Shell | Startup time |
|---|---:|
| `dash` | 0.53 ms |
| `bash` | 0.85 ms |
| `zsh` | 0.92 ms |
| **`mysh`** | **1.50 ms** |

With the interactive Git prompt inside a repository, startup is `4.0 ms` (dominated by `git status`).

<details>
<summary>Benchmark &amp; Valgrind memory check details</summary>

```sh
echo exit > exit.txt
hyperfine -N --warmup 20 --input exit.txt ./shell /bin/dash /bin/bash /bin/zsh
```

Valgrind run exercising pipes, redirections, aliases, and failing commands:

```sh
valgrind --leak-check=full --track-origins=yes ./shell < cmds.txt
```

```text
ERROR SUMMARY: 0 errors from 0 contexts
definitely lost: 0 bytes in 0 blocks
indirectly lost: 0 bytes in 0 blocks
possibly lost: 0 bytes in 0 blocks
```

Still-reachable allocations originate from GNU Readline.

</details>

## Tests

GitHub Actions builds with `g++` and runs the shell smoke test suite on every push and pull request:

```sh
make
(cd tests && ./test.sh)
```

## Notes

Startup animations were developed with assistance from Claude (Anthropic).

## License

[MIT License](LICENSE)
