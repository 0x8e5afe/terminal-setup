# ⚡ terminal-setup

> One-script terminal setup: Hyper + Zsh + Oh My Zsh + Powerlevel10k + modern CLI tools.  
> Cross-platform — macOS & Linux (Debian/Ubuntu/Kali, Arch, Fedora).

![zsh](https://img.shields.io/badge/shell-zsh-blue?style=flat-square)
![platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey?style=flat-square)
![arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64%20%7C%20armhf-green?style=flat-square)
![license](https://img.shields.io/badge/license-MIT-orange?style=flat-square)

---

## What it installs

| Layer | Tool |
|---|---|
| Terminal | [Hyper](https://hyper.is) *(macOS only)* |
| Shell | Zsh |
| Framework | [Oh My Zsh](https://ohmyz.sh) |
| Prompt | [Powerlevel10k](https://github.com/romkatv/powerlevel10k) |
| Font | [JetBrains Mono Nerd Font](https://github.com/ryanoasis/nerd-fonts) |
| Autocomplete | [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) |
| Highlighting | [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting) |
| Fuzzy finder | [fzf](https://github.com/junegunn/fzf) |
| Directory jump | [zoxide](https://github.com/ajeetdsouza/zoxide) |
| File listing | [eza](https://github.com/eza-community/eza) |
| File viewer | [bat](https://github.com/sharkdp/bat) |
| Search | [ripgrep](https://github.com/BurntSushi/ripgrep) + [fd](https://github.com/sharkdp/fd) |
| Git TUI | [lazygit](https://github.com/jesseduffield/lazygit) |
| Git diff | [delta](https://github.com/dandavison/delta) |

---

## Install

```bash
git clone https://github.com/0x8e5afe/terminal-setup
cd terminal-setup
chmod +x setup.sh
bash setup.sh
```

Or directly:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/0x8e5afe/terminal-setup/refs/heads/main/setup.sh)
```

After the script completes:

```bash
exec zsh          # reload shell
p10k configure    # configure your prompt interactively
```

Then set your terminal font to **JetBrainsMono Nerd Font**.

---

## Platform notes

### macOS
- Installs [Homebrew](https://brew.sh) if not present
- Installs and configures **Hyper** terminal + plugins automatically
- Font installs to `~/Library/Fonts`

### Linux
- Hyper is **not installed** — use your existing terminal (GNOME Terminal, Konsole, Tilix, Kitty, etc.)
- eza installs via the [official apt repo](http://deb.gierens.de) on Debian/Ubuntu/Kali — **arch-aware** (x86_64, aarch64, armhf)
- Font installs to `~/.local/share/fonts` and `fc-cache` is run automatically

| Distro family | Package manager used |
|---|---|
| Debian / Ubuntu / Kali / Parrot | `apt` |
| Arch / Manjaro / EndeavourOS | `pacman` |
| Fedora / RHEL | `dnf` |

---

## What gets configured

### `~/.zshrc`
A complete, opinionated config is written (your existing `.zshrc` is backed up):

- Powerlevel10k with instant prompt
- Plugin list including `fzf`, `docker`, `extract`, `colored-man-pages` and more
- `zoxide` as a drop-in `cd` replacement
- Aliases for all installed modern tools (`cat` → `bat`, `ls` → `eza`, `grep` → `rg`, etc.)
- Git shortcuts (`gs`, `ga`, `gc`, `gp`, `gl`, ...)
- Smart history (100k entries, deduped, shared across sessions)
- Case-insensitive tab completion with menu select
- FZF with `bat` preview and custom color scheme

### `~/.gitconfig`
`git delta` is configured as the default pager with side-by-side diffs and line numbers.

### `~/.hyper.js` *(macOS only)*
GitHub Dark color palette, JetBrains Mono Nerd Font, beam cursor, and three plugins:
`hypercwd` · `hyper-search` · `hyper-pane`

---

## Aliases reference

### Navigation
| Alias | Command |
|---|---|
| `..` | `cd ..` |
| `...` | `cd ../..` |
| `-` | `cd -` (previous dir) |
| `mkcd <dir>` | `mkdir -p <dir> && cd <dir>` |

### Modern replacements
| Alias | Replaces |
|---|---|
| `ls` | `eza --icons` |
| `ll` | `eza -lah --icons --git` |
| `lt` | `eza --tree --icons --level=2` |
| `cat` | `bat --paging=never` |
| `find` | `fd` |
| `grep` | `rg` |
| `cd` | `zoxide` |
| `lg` | `lazygit` |

### Git
| Alias | Command |
|---|---|
| `gs` | `git status` |
| `ga` | `git add .` |
| `gc "msg"` | `git commit -m "msg"` |
| `gp` | `git push` |
| `gpl` | `git pull` |
| `gl` | `git log --oneline --graph --decorate --all` |
| `gd` | `git diff` |

### Utilities
| Alias | What it does |
|---|---|
| `myip` | Print public IP |
| `ports` | List open ports |
| `reload` | Re-source `~/.zshrc` |
| `dush` | Disk usage, sorted by size |
| `pubkey` | Copy SSH public key to clipboard |
| `extract <file>` | Extract any archive format |

---

## Troubleshooting

**Icons show as boxes (`□`)**  
Your terminal font is not set to a Nerd Font. Set it to `JetBrainsMono Nerd Font` in your terminal preferences.

**`exec format error` on a tool**  
You have a binary built for the wrong architecture. Check with:
```bash
uname -m
file $(which <tool>)
```
Re-run `setup.sh` — it detects your arch automatically and installs the correct binary.

**`p10k configure` doesn't launch**  
Run it manually after restarting the shell:
```bash
exec zsh
p10k configure
```

**Zsh not the default shell after script**  
```bash
chsh -s $(which zsh)
```
Then log out and back in.

---

## File structure

```
terminal-setup/
├── setup.sh          # Main install script
├── README.md         # This file
└── article.md        # Blog post (byreference.net)
```

---

## License

MIT — do whatever you want with it.

---

> Made with ☕ by [Giuseppe Toscano](https://gtoscano.me)