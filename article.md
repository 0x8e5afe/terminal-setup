# Stop Suffering in a Vanilla Terminal

I spend most of my working day in a terminal.

Pentesting, scripting, managing infra, reviewing code — it all happens there. After years of iterating, I've landed on a setup that's fast, informative, and actually enjoyable to use. This post breaks it down, with a single script that installs everything on macOS and Linux.

---

## The Problem with Most Terminal Setups

They're either **too much** — fifty plugins, three theme managers, a startup time that makes you regret being a developer — or **too little**, a bare bash prompt that gives you nothing.

I wanted something in between. Every tool in this stack earns its place. Nothing is here because it looked cool in a screenshot.

The other hard requirement: it had to work the same on **macOS** and **Kali Linux on ARM** (aarch64). No maintaining two configs.

---

## The Full Stack at a Glance

| Layer | Tool |
|---|---|
| Terminal | [Hyper](https://hyper.is) *(macOS only)* |
| Shell | Zsh |
| Framework | [Oh My Zsh](https://ohmyz.sh) |
| Prompt | [Powerlevel10k](https://github.com/romkatv/powerlevel10k) |
| Font | [JetBrains Mono Nerd Font](https://github.com/ryanoasis/nerd-fonts) |
| Autocomplete | zsh-autosuggestions |
| Highlighting | zsh-syntax-highlighting |
| Fuzzy finder | fzf |
| Directory jump | zoxide |
| `ls` replacement | eza |
| `cat` replacement | bat |
| `grep` / `find` replacement | ripgrep + fd |
| Git TUI | lazygit |
| Git diff | delta |

Let's go through each layer and why it's there.

---

## The Terminal: Hyper

> macOS only. On Linux, use whatever terminal you prefer — the rest of this setup is identical.

[Hyper](https://hyper.is) is configured through a single JavaScript file (`~/.hyper.js`). That's the whole appeal. No GUI dialogs, no hunting through menus — just edit a file, reload, done.

**The three plugins I actually use:**

| Plugin | What it does |
|---|---|
| `hypercwd` | New tabs open in the current directory, not `~` |
| `hyper-search` | `Ctrl+F` search through terminal output |
| `hyper-pane` | Split panes without tmux |

Color scheme: GitHub Dark. Consistent with everything else I look at all day, which reduces cognitive load more than I expected.

---

## The Shell: Zsh + Oh My Zsh

Zsh's completion engine alone is worth switching from bash — case-insensitive, menu-driven, context-aware. [Oh My Zsh](https://ohmyz.sh) wraps it with plugin and theme management that just works.

I've tried Zinit and Zplug. They're faster, but the maintenance overhead killed my productivity when things broke. Oh My Zsh is boring in the best way.

**Active plugins:**

```
git  zsh-autosuggestions  zsh-syntax-highlighting  zsh-completions
fzf  docker  docker-compose  z  extract  colored-man-pages
```

**The three that actually change how you work:**

**`zsh-autosuggestions`** — as you type, it shows a ghost-text suggestion from your history. Right arrow or `Ctrl+Space` to accept. Within a week it feels like your shell can read your mind.

**`zsh-syntax-highlighting`** — commands turn green when valid, red when the binary doesn't exist. You catch typos before hitting enter, not after.

**`fzf` integration** — replaces the default `Ctrl+R` with a fuzzy, interactive history search. Also adds `Ctrl+T` to pick files and `Alt+C` to jump directories.

---

## The Prompt: Powerlevel10k

[Powerlevel10k](https://github.com/romkatv/powerlevel10k) renders **asynchronously**. That means it never blocks your input while checking git status or fetching virtualenv info. The difference is obvious the moment you `cd` into a large repo.

**What it shows in my config:**

- Current directory (with smart truncation)
- Git branch + staged / unstaged state + ahead / behind count
- Python virtualenv or conda env
- Last command exit code (only when non-zero — no noise)
- Current time

After installing, run `p10k configure` and follow the interactive wizard. Two minutes, and you get a prompt tuned exactly to what you want to see.

---

## The Font: JetBrains Mono Nerd Font

[Nerd Fonts](https://github.com/ryanoasis/nerd-fonts) are standard monospace fonts patched with thousands of extra icons — the same glyphs that eza, Powerlevel10k, and git tools use to render file types, branch symbols, and status indicators.

JetBrains Mono is my pick:

- Excellent readability at small sizes
- Clean ligature support
- The Nerd Font variant covers every glyph I've encountered

> **Seeing boxes (`□`) instead of icons?** Your terminal font isn't set to the Nerd Font variant. That's always the culprit.

---

## The CLI Replacements

Drop-in replacements for tools you use dozens of times a day. This is where the compounding begins.

---

### `ls` → eza

```bash
alias ls='eza --icons'
alias ll='eza -lah --icons --git'
alias lt='eza --tree --icons --level=2'
```

File type icons, colored output, and `--git` adds a per-file git status column. The tree view is great for orienting yourself in an unfamiliar codebase fast.

> **Linux users:** install eza via the [official apt repo](http://deb.gierens.de), not from GitHub releases. The releases page only ships x86_64 binaries — on aarch64 you'll get an `exec format error`. The apt repo handles arch automatically.

---

### `cat` → bat

```bash
alias cat='bat --paging=never'
```

Syntax highlighting, line numbers, git diff markers in the gutter. `--paging=never` keeps it behaving like `cat` — inline output, no pager.

Bonus — use it for man pages:

```bash
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
```

Man pages with syntax highlighting are a different experience.

---

### `Ctrl+R` → fzf

fzf is the tool I'd remove last. After installing:

| Shortcut | What it does |
|---|---|
| `Ctrl+R` | Fuzzy interactive history search |
| `Ctrl+T` | Fuzzy file picker, result inserted into current command |
| `Alt+C` | Fuzzy directory jump |

With bat preview:

```bash
export FZF_CTRL_T_OPTS='--preview "bat --color=always --style=numbers {}"'
```

`Ctrl+T` now shows a syntax-highlighted preview as you scroll through files.

---

### `cd` → zoxide

```bash
eval "$(zoxide init zsh)"
alias cd='z'
```

zoxide tracks your directory visits by frequency. After a few days:

```bash
z proj   # → /home/user/projects/myapp
z api    # → /home/user/work/client/backend/api
```

No more typing full paths for directories you visit constantly.

---

### `git diff` → delta

```bash
git config --global core.pager delta
git config --global delta.side-by-side true
git config --global delta.syntax-theme "GitHub"
```

Every `git diff`, `git show`, and `git log -p` renders side-by-side with full syntax highlighting. If you've never used delta, the first `git diff` after installing it will surprise you.

---

### lazygit

```bash
alias lg='lazygit'
```

A full TUI for git. Stage individual lines, manage branches, squash commits, resolve conflicts — without leaving the terminal or memorizing obscure flags.

I reach for `lg` for anything beyond a quick `git add . && git commit`. It's faster than any GUI client I've used.

---

## Three Config Decisions Worth Knowing

**100k history, shared across sessions:**

```bash
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY
```

Every terminal window sees the same history in real time. Nothing gets lost.

**Case-insensitive tab completion:**

```bash
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
```

`cd desk` → `Desktop`. Small thing, constant payoff.

**`Ctrl+Space` to accept autosuggestions:**

```bash
bindkey '^ ' autosuggest-accept
```

More ergonomic than reaching for the right arrow mid-thought.

---

## Install Everything in One Shot

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/terminal-setup/main/setup.sh)
```

The script handles:

- OS detection (macOS, Debian / Ubuntu / Kali, Arch, Fedora)
- Architecture detection (x86_64, aarch64, armhf)
- Native package manager for every tool
- `.zshrc` backup before overwriting
- Hyper + plugins on macOS, skipped on Linux
- JetBrains Mono Nerd Font download + registration
- git delta global config

**After it finishes:**

```bash
exec zsh        # reload the shell
p10k configure  # interactive prompt wizard
```

Set your terminal font to `JetBrainsMono Nerd Font`. Done.

---

## Source

[github.com/0x8e5afe/terminal-setup](https://github.com/0x8e5afe/terminal-setup)

Script, configs, and this article in the repo. Hit an issue on a specific distro or architecture? Open an issue.

