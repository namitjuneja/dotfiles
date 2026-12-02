# Fish aliases & functions

Defined in `config.fish` (and `functions/`). Reload: `source ~/.config/fish/config.fish`.

## Launchers
| Cmd | Does |
|---|---|
| `cc` | cd `~/.config`, start Claude |
| `nc` | cd `~/codes/namitjuneja.github.io`, start Claude |
| `nn` | cd site, `npm run dev` |

`cc`/`nc` pass extra args to `claude` (e.g. `cc --resume`). `cc` shadows the C compiler in fish.

## Files & navigation
| Cmd | Does |
|---|---|
| `ll` | eza long list: hidden files, oldest first, git status, icons, no perms/owner |
| `..` / `...` | up 1 / 2 folders |
| `mkcd dir` | make folder (+parents) and cd in |
| `fcd` | fuzzy-pick a subfolder and cd (Esc cancels) |
| `fo` | fuzzy-pick any file, open with its default app (`xdg-open`) |
| `x file…` | extract by extension: tar.gz/bz2/xz/zst, tar, zip, jar, rar, 7z, gz, bz2, xz, zst |

## fzf keys
| Key | Does |
|---|---|
| `Ctrl+R` | fuzzy history search |
| `Ctrl+T` | pick a file, paste its path |
| `Alt+C` | fuzzy cd |

## Git
| Cmd | Does |
|---|---|
| `gs` | `git status` |
| `gd [args]` | clear, then `git diff` |
| `gc "msg"` | status, then `commit -am` (tracked files only) |
| `gcane` | amend last commit, keep message |
| `gpo` | push current branch to origin |
| `gpumr` | pull upstream master with rebase |
| `gl` | pretty one-line log |
| `glast` | last commit + changed files |
| `grecent` | branches by recent commit |

## Misc
| Cmd | Does |
|---|---|
| `hg text` | search history for matches |
| `jl` | `jupyter-lab` |
| `vpn` | Cisco AnyConnect UI |
| `ccr` | ssh to CCR (vortex.ccr.buffalo.edu) |
| `wallpaper img` | set Hyprland/hyprpaper wallpaper (old; Hyprland only, not niri) |
