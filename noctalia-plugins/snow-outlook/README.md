# snow-outlook

Noctalia plugin: 7-day snow + rain outlook (desktop widget, bar icon, panel). Data: Open-Meteo, location from Noctalia.

## Rules (all in `fetch.py`)
- Snow day: ≥15% chance and (≥0.02" or snow code). Rain day: same test with rain/drizzle/showers/thunder.
- Independent flags: a day can be both. Snow has `from/to/peak`, rain `rfrom/rto/rpeak`.
- Per-day word (`day.word`) from daily total; glyph/colour per type.

| Rain | Word | Icon |
|---|---|---|
| <0.1" | Drizzle | `droplet` glyph (outline) |
| 0.1–0.25" or showers code | Showers | `droplet-showers.png` (35%) |
| 0.25–0.5" | Rain | `droplet-rain.png` (65%) |
| ≥0.5" | Heavy | `droplet-heavy.png` (solid) |
| thunder code | Storm | `cloud-storm` glyph |

| Snow | Word | Icon |
|---|---|---|
| <0.3" | Flurries | `flake-flurries.png` (core lit) |
| 0.3–1.5" | Light | `flake-light.png` |
| 1.5–4" | Snow | `flake-snow.png` |
| ≥4" | Heavy | `storm.png` |

Mixed day: columns show snow; hourly ribbon colours each hour (yellow snow, blue rain, snow wins an hour); title "Snow and rain today"; subtitle "Rain 9 am–1 pm, then snow 1–9 pm".

Colours: snow `#FFEF00`, rain `#5BC0EB`. Words follow Noctalia's weather labels.

## Files
- `fetch.py` data + rules · `service.luau` refresh (30 min) · `subtitle.luau` title + subtitle templates
- `widget.luau` / `panel.luau` / `bar.luau` UI · `errorview.luau` error state
- `assets/` pre-rendered icons · `tools/` regenerate them (`python3 tools/gen_droplets.py assets`, same for flakes; needs Pillow)

## Demo data
`echo <mode> > ~/.cache/noctalia/snow-fake`, restart noctalia. Modes: _(empty)_ snow, `rain`, `mixed`, `levels`, `levels2`. Remove the file to go back to real data.
