# snow-outlook

Noctalia plugin: 7-day snow + rain outlook (desktop widget, bar icon, panel). Data: Open-Meteo, location from Noctalia.

## Rules (all in `fetch.py`)
- Snow day: ≥15% chance and (≥0.02" or snow code). Rain day: same test with rain/drizzle/showers/thunder.
- Independent flags: a day can be both. Snow has `from/to/peak`, rain `rfrom/rto/rpeak`.
- Per-day word (`day.word`) from the day's WMO weather code, like Noctalia. Amount is only a fallback (mixed days, non-precip code).

| Rain codes | Word | Icon |
|---|---|---|
| 51–57 | Drizzle | `droplet` glyph (outline) |
| 61, 80 | Showers | `droplet-showers.png` (35%) |
| 63, 81, 66 | Rain | `droplet-rain.png` (65%) |
| 65, 82, 67 | Heavy | `droplet-heavy.png` (solid) |
| 95, 96, 99 | Storm | `cloud-storm` glyph |

| Snow codes | Word | Icon |
|---|---|---|
| 77 | Flurries | `flake-flurries.png` (core lit) |
| 71, 85 | Light | `flake-light.png` |
| 73 | Snow | `flake-snow.png` |
| 75, 86 | Heavy | `storm.png` |

Mixed day: columns show snow; hourly ribbon colours each hour (yellow snow, blue rain, snow wins an hour); title "Snow and rain today"; subtitle "Rain 9 am–1 pm, then snow 1–9 pm".

Colours: snow `#FFEF00`, rain `#5BC0EB`. Words follow Noctalia's weather labels.

## Files
- `fetch.py` data + rules · `service.luau` refresh (30 min) · `subtitle.luau` title + subtitle templates
- `widget.luau` / `panel.luau` / `bar.luau` UI · `errorview.luau` error state
- `assets/` pre-rendered icons · `tools/` regenerate them (`python3 tools/gen_droplets.py assets`, same for flakes; needs Pillow)
