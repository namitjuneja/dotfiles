# file-open

Noctalia launcher provider: fuzzy-find any file, Enter opens it with its default app (`xdg-open`).

## Use
- `Mod+O` opens the launcher pre-filled with `/f ` (bound in `niri/config.kdl`; Overview moved to `Mod+Shift+O`).
- Or type `/f <text>`, or just text in the plain launcher (3+ characters).
- One word: fuzzy match on the file name (`snwo` → `snow-outlook`).
- Several words: all must appear in the full path (`snow widget`).

## How it works
- `fd` filters per query (respects `.gitignore`); top 400 hits are ranked in Luau, 40 shown.
- A Luau-side full scan exceeds noctalia's per-callback CPU budget, hence `fd` per query.
- Ranking: exact name > starts with > contains > fuzzy; then recently modified (1d/7d/30d), fuzzy score, shorter path.
- Icons by extension (Tabler glyphs). Folder shows as the row subtitle: needs `[shell.launcher] compact = false`.
- Home folder is searched 1 level deep (second `fd` run); hits get mtimes from one `stat`.

## Settings (Settings → Plugins → File Open)
| Key | Default | Does |
|---|---|---|
| `roots` | codes, Documents, Downloads, Pictures, Videos, Music, Desktop, Projects, .config | folders searched |
| `include_home` | on | files directly in `~` |
| `include_hidden` | off | dotfiles/hidden folders |
| `min_chars` | 3 | applies to `/f` and plain search |

## Limits
- Provider can't tell `/f` from plain search, so `min_chars` covers both.
- To drop plain-search results, remove `include_in_global_search` from `plugin.toml`.
- Needs `fd`. Changing `plugin.toml` needs `noctalia msg plugins disable/enable namitjuneja/file-open` (script edits hot-reload).
