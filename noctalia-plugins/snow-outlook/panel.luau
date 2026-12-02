--!nonstrict

-- Panel: same outlook as the desktop widget, opened by clicking the bar icon.

local SNOW = "#FFEF00" -- accent for everything snow (matches assets/storm.png)
local Subtitle = require("./subtitle.luau")
local ErrorView = require("./errorview.luau")
local RAIN = "#5BC0EB" -- accent for rain days
-- pre-rendered droplets (assets/): water level rises with intensity; Drizzle = outline glyph, Storm = cloud-storm glyph
-- snow flake fills radially from the centre; Heavy snow = storm.png
local SNOW_IMG = { Flurries = "flake-flurries", Light = "flake-light", Snow = "flake-snow" }
local RAIN_IMG = { Showers = "droplet-showers", Rain = "droplet-rain", Heavy = "droplet-heavy" }

local WD = { "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" }

-- Weekday index (1=Sun) from "YYYY-MM-DD" (Sakamoto).
local function weekday(date)
  local y, m, d = date:match("(%d+)-(%d+)-(%d+)")
  y, m, d = tonumber(y), tonumber(m), tonumber(d)
  local t = { 0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4 }
  if m < 3 then y = y - 1 end
  return (y + math.floor(y / 4) - math.floor(y / 100) + math.floor(y / 400) + t[m] + d) % 7 + 1
end

local FULL_IN = 0.5 -- in/hr that counts as heavy snow; one scale for every hour
local FULL_RAIN = 0.2 -- in/hr that counts as heavy rain
local GAP = 4
local EMPTY = "on_surface/0.16" -- track colour for hours with no snow or rain

local function hourLabels(w)
  local labels = {}
  for i, t in ipairs({ "12 am", "6 am", "12 pm", "6 pm" }) do
    labels[i] = ui.column({ width = 6 * (w + GAP), align = "start" }, {
      ui.label({ text = t, fontSize = 10, color = "on_surface_variant", opacity = 0.45 }),
    })
  end
  return ui.row({ gap = 0, align = "start" }, labels)
end

-- Hourly ribbon: one rounded track. Snow hours yellow, rain hours blue (snow wins an hour),
-- opacity = intensity. Past hours are dimmed; a dull dot above the track marks the current hour.
local function ribbon(data, total)
  local w = (total - 23 * GAP) / 24
  local snowH, rainH, now = data.snow_hourly or {}, data.rain_hourly or {}, data.now_hour or 0
  local cells, dots = {}, {}
  for h = 0, 23 do
    local s, r = snowH[h + 1] or 0, rainH[h + 1] or 0
    local fill, a = EMPTY, 1
    if s >= 0.01 then
      fill, a = SNOW, 0.3 + 0.7 * math.min(1, s / FULL_IN)
    elseif r > 0 then
      fill, a = RAIN, 0.3 + 0.7 * math.min(1, r / FULL_RAIN)
    end
    cells[#cells + 1] = ui.box({ width = w, height = 8, radius = 4,
      fill = fill, opacity = (a < 1 or fill ~= EMPTY) and h < now and a * 0.5 or a })
    dots[#dots + 1] = ui.column({ width = w, height = 4, align = "center" }, {
      ui.box({ width = 4, height = 4, radius = 2, fill = h == now and "on_surface/0.5" or "#00000000" }),
    })
  end
  return ui.column({ gap = 3, align = "start" }, {
    ui.row({ gap = GAP, align = "start" }, dots),
    ui.row({ gap = GAP, align = "start" }, cells),
    hourLabels(w),
  })
end

local function timeline(data, total)
  return ribbon(data, total)
end

local STORM_IN = 4 -- forecast inches that count as a snowstorm

local function columns(data, size, gap)
  local cols = {}
  for i, day in ipairs(data.days) do
    local snow, rain = day.snow, day.rain and not day.snow
    local storm = snow and (day.word == "Heavy" or (day.inches or 0) >= STORM_IN)
    local kids = {
      ui.label({ text = i == 1 and "Today" or WD[weekday(day.date)], fontSize = 12,
        color = i == 1 and "on_surface" or "on_surface_variant", fontWeight = i == 1 and "bold" or nil, opacity = i == 1 and 1 or 0.7 }),
      ui.box({ width = 1, height = math.max(1, 6 - gap), fill = "#00000000" }),
      (storm and ui.image({ path = noctalia.pluginDir() .. "/assets/storm.png", width = size, height = size * 0.888, fit = "contain" })
        or ((snow and SNOW_IMG[day.word] or rain and RAIN_IMG[day.word]) and ui.image({
          path = noctalia.pluginDir() .. "/assets/" .. (snow and SNOW_IMG[day.word] or RAIN_IMG[day.word]) .. ".png",
          width = size, height = size, fit = "contain" }))
        or ui.glyph({ name = rain and (day.word == "Storm" and "cloud-storm" or "droplet") or "snowflake", size = size,
          color = snow and SNOW or rain and RAIN or "on_surface_variant",
          opacity = (snow or rain) and 1 or 0.15 })),
      ui.box({ width = 1, height = math.max(1, 7 - gap), fill = "#00000000" }), -- flake centred between label and amount
    }
    kids[#kids + 1] = ui.label({ text = (snow or rain) and (day.word or "") or " ",
      fontSize = 11, color = rain and RAIN or SNOW })
    kids[#kids + 1] = ui.label({ text = (snow or rain) and (tostring(math.floor(day.pct or 0)) .. "%") or " ",
      fontSize = 11, color = "on_surface_variant", opacity = 0.7 })
    kids[#kids + 1] = ui.box({ width = 1, height = math.max(1, 7 - gap), fill = "#00000000" }) -- separates snow info from temps
    kids[#kids + 1] = ui.column({ gap = 1, align = "center" }, {
      ui.label({ text = tostring(day.hi) .. "°", fontSize = 12, color = "on_surface" }),
      ui.label({ text = tostring(day.lo) .. "°", fontSize = 12, color = "on_surface_variant", opacity = 0.5 }),
    })
    cols[#cols + 1] = ui.column({ gap = gap, align = "center", width = 62, height = 170, paddingV = 12, radius = 14,
      fill = i == 1 and "on_surface/0.11" or nil,
      border = i == 1 and "on_surface/0.16" or nil, borderWidth = i == 1 and 1 or 0 }, kids)
  end
  return ui.row({ gap = 4, align = "center" }, cols)
end

-- Side card: today's temperature through the day. Same height and fill as the Today pill.
local function sideCard(data)
  local items = {}
  for i, p in ipairs(data.periods or {}) do
    if i > 1 then items[#items + 1] = ui.box({ width = 108, height = 1, fill = "on_surface/0.07" }) end
    items[#items + 1] = ui.row({ width = 108, flexGrow = 1, align = "center" }, {
      ui.column({ flexGrow = 1, align = "start" }, {
        ui.label({ text = p.name, fontSize = 12, color = "on_surface_variant", opacity = 0.9 }),
      }),
      ui.row({ gap = 5, align = "end" }, {
        ui.label({ text = tostring(p.c) .. "°", fontSize = 13, color = "on_surface", opacity = 0.8 }),
        ui.label({ text = tostring(p.f or "–") .. "°F", fontSize = 10, color = "on_surface_variant", opacity = 0.45 }),
      }),
    })
  end
  return ui.column({ gap = 0, align = "center", width = 132, height = 170,
    paddingH = 12, radius = 14, fill = "on_surface/0.11",
    border = "on_surface/0.16", borderWidth = 1 }, items)
end

local function windWord(mph)
  if type(mph) ~= "number" then return "" end
  if mph < 4 then return "Calm" elseif mph < 12 then return "Light"
  elseif mph < 20 then return "Breezy" elseif mph < 30 then return "Windy" end
  return "Strong"
end

local data = noctalia.state.get("snow.data")

local function render()
  if data and data.error then
    panel.render(ErrorView.make(data.error))
    return
  end
  if data == nil or data.days == nil then
    panel.render(ui.label({ text = "…", fontSize = 14, color = "on_surface_variant" }))
    return
  end
  panel.render(ui.column({ gap = 16, align = "start", paddingTop = 18, paddingBottom = 28, paddingH = 20 }, {
    ui.row({ width = 612, align = "end" }, {
      ui.column({ gap = 4, align = "start", flexGrow = 1 }, {
        ui.label({ text = Subtitle.title(data.days[1]),
          fontSize = 26, fontWeight = "bold", color = "on_surface" }),
        ui.label({ text = Subtitle.make(data.days, data.now_hour or 0), fontSize = 12, color = "on_surface_variant", opacity = 0.85 }),
      }),
      ui.column({ gap = 4, align = "end" }, {
        ui.row({ gap = 5, align = "end" }, {
          ui.column({ gap = 0, align = "end" }, { -- spacer lifts the small number onto the big one's baseline
            ui.row({ gap = 2, align = "end" }, { -- tight gap between 37° and the slash
              ui.label({ text = tostring(data.now_f or "–") .. "°", fontSize = 12, color = "on_surface_variant", opacity = 0.5 }),
              ui.label({ text = "/", fontSize = 12, color = "on_surface_variant", opacity = 0.5 }),
            }),
            ui.box({ width = 1, height = 5, fill = "#00000000" }),
          }),
          ui.label({ text = tostring(data.now_c or "–") .. "°", fontSize = 26, fontWeight = "bold", color = "on_surface" }),
        }),
        ui.row({ gap = 6, align = "center" }, {
          ui.label({ text = "Feels " .. tostring(data.feels_c or "–") .. "°", fontSize = 12, color = "on_surface_variant", opacity = 0.85 }),
          ui.glyph({ name = "wind", size = 13, color = "on_surface_variant", opacity = 0.85 }),
          ui.label({ text = windWord(data.wind) .. " · " .. tostring(data.wind or "–") .. " mph", fontSize = 12, color = "on_surface_variant", opacity = 0.85 }),
        }),
      }),
    }),
    timeline(data, 612),
    ui.row({ gap = 16, align = "start" }, { columns(data, 26, 5), sideCard(data) }),
  }))
end

noctalia.state.watch("snow.data", function(v)
  if type(v) == "table" then
    data = v
    render()
  end
end)

function onOpen(_context)
  data = noctalia.state.get("snow.data") or data
  render()
end

render()
