--!nonstrict

-- Natural-language subtitle for the snow widget and panel.
-- Picks a template by situation; the choice is stable for a given day.
-- Placeholders: {win} {from} {to} {peak} {in} {pct} {day} {n} {cnt} {fromS}

local M = {}

local DAYS = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" }
local STORM_IN = 4
local RAIN_HEAVY_IN = 1

local T = {
  -- today, snow still to come
  upcoming = {
    "Snow {win} · peak {peak}",
    "Flakes arrive around {from}, heaviest near {peak}",
    "Expect {in} of snow, starting {from}",
    "Snow's on the way — {win}",
    "Bundle up, snow rolls in at {from}",
    "{in} on the way, mostly around {peak}",
    "Snow starts {from} and tapers off by {to}",
    "Quiet for now — snow from {from}, {pct}% likely",
  },
  -- today, snowing now, peak still ahead
  ongoing_peak = {
    "Snowing now, heaviest around {peak}",
    "Snow until {to} · peak {peak}",
  },
  -- today, snowing now, peak behind us
  ongoing = {
    "Snowing now, easing around {to}",
    "It's coming down — clears by {to}",
    "Past the heaviest — snow until {to}",
    "Still snowing, {in} total today",
    "Snow continues until {to}",
    "Flakes falling till {to}, {in} total",
    "In the thick of it — wraps up near {to}",
  },
  -- today, snow finished
  ended = {
    "Snow wrapped up at {to}",
    "All done — snow ended {to}",
    "Today's snow is behind us, {in} fell",
    "Flurries finished around {to}",
    "Snow's over for today",
  },
  -- today, snow but no hourly detail
  today_plain = {
    "Snow expected today · {in}",
    "Some snow today, {pct}% chance",
    "Flurries possible today",
  },
  -- dry today, snow tomorrow
  tomorrow = {
    "Dry today · snow tomorrow, {in}",
    "Nothing today, but snow tomorrow{fromS}",
    "Enjoy the dry day — snow tomorrow",
    "Snow returns tomorrow — {in} expected",
    "No snow today · tomorrow brings {in}",
    "Quiet today, flakes tomorrow{fromS}",
  },
  -- dry today, snow in 2–3 days
  near = {
    "No snow today · next up {day}",
    "Dry until {day}, then {in} of snow",
    "Snow returns {day}{fromS}",
    "Next snow {day}, {in} expected",
    "Clear for {n} days — snow {day}",
    "A calm stretch — flakes on {day}",
    "Nothing today. {day} brings snow",
  },
  -- dry today, snow 4+ days out
  far = {
    "Quiet week so far — snow {day}",
    "Dry for {n} days, snow on {day}",
    "Nothing soon · next snow {day}",
    "Clear stretch ahead, snow {day}",
    "Next snow is a few days out — {day}",
  },
  -- dry today, several snowy days later
  snowy_week = {
    "Dry today, {cnt} snowy days ahead",
    "A snowy week ahead — starting {day}",
    "Today's clear · snow on {cnt} days this week",
    "Calm today, then snow on and off",
  },
  -- dry today, a big storm coming
  storm = {
    "Big one coming — {in} on {day}",
    "Storm watch: {in} forecast {day}",
    "Quiet now, but {day} looks heavy — {in}",
    "Brace for {day}: {in} of snow",
  },
  -- rain today (no snow)
  rain_upcoming = {
    "Rain {win} · peak {peak}",
    "Showers arrive around {from}, heaviest near {peak}",
    "Expect {in} of rain, starting {from}",
    "Rain's on the way — {win}",
    "Grab an umbrella — rain at {from}",
    "{in} on the way, mostly around {peak}",
    "Rain starts {from} and clears by {to}",
    "Dry for now — rain from {from}, {pct}% likely",
  },
  rain_ongoing_peak = {
    "Raining now, heaviest around {peak}",
    "Rain until {to} · peak {peak}",
    "Showers building — peak near {peak}",
  },
  rain_ongoing = {
    "Raining now, easing around {to}",
    "Still wet — clears by {to}",
    "Past the heaviest — rain until {to}",
    "Rain continues until {to}",
    "Showers till {to}, {in} total",
    "In the thick of it — dries out near {to}",
    "Drizzling on until {to}",
  },
  rain_ended = {
    "Rain wrapped up at {to}",
    "All done — rain ended {to}",
    "Today's rain is behind us, {in} fell",
    "Showers finished around {to}",
    "Rain's over for today",
    "Dry again after {to}",
  },
  rain_plain = {
    "Rain expected today · {in}",
    "Some rain today, {pct}% chance",
    "Showers possible today",
    "Chance of drizzle today",
  },
  -- snow and rain today. a = the one that starts first, b = the other.
  mix_before = {
    "{a} {awin}, then {b} {bwin}",
    "{a} first, {b} after — {ain} then {bin}",
    "{a} from {astart}, turning to {b} around {bstart}",
    "Mixed day — {a} {awin}, {b} {bwin}",
    "Starts as {a}, ends as {b}",
    "Expect {a} at {astart}, {b} by {bstart}",
  },
  mix_first = {
    "{a} now, {b} arrives around {bstart}",
    "{a} until {aend}, then {b} {bwin}",
    "Currently {a} — {b} follows at {bstart}",
    "{a} now, turning to {b} by {bstart}",
  },
  mix_second = {
    "{b} now, easing around {end}",
    "{b} until {end} · {bin} in all",
    "Switched over to {b} — until {end}",
    "{b} continues till {end}",
  },
  mix_ended = {
    "{a} and {b} are done for today",
    "Both wrapped up by {end}",
    "{ain} of {a} and {bin} of {b} fell today",
    "The wet stuff is behind us — done by {end}",
  },
  mix_plain = {
    "Rain and snow both possible today",
    "A mix of rain and snow today · {pct}%",
    "Wintry mix on the way today",
  },
  -- dry today, rain tomorrow
  rain_tomorrow = {
    "Dry today · rain tomorrow, {in}",
    "Nothing today, but rain tomorrow{fromS}",
    "Enjoy the dry day — rain tomorrow",
    "Rain returns tomorrow — {in} expected",
    "No rain today · tomorrow brings {in}",
    "Quiet today, showers tomorrow{fromS}",
  },
  -- dry today, rain in 2–3 days
  rain_near = {
    "No rain today · next up {day}",
    "Dry until {day}, then {in} of rain",
    "Rain returns {day}{fromS}",
    "Next rain {day}, {in} expected",
    "Dry for {n} days — rain {day}",
    "A calm stretch — showers on {day}",
    "Nothing today. {day} brings rain",
  },
  -- dry today, rain 4+ days out
  rain_far = {
    "Quiet week so far — rain {day}",
    "Dry for {n} days, rain on {day}",
    "Nothing soon · next rain {day}",
    "Dry stretch ahead, rain {day}",
    "Next rain is a few days out — {day}",
  },
  -- dry today, several rainy days later
  rainy_week = {
    "Dry today, {cnt} rainy days ahead",
    "A wet week ahead — starting {day}",
    "Today's dry · rain on {cnt} days this week",
    "Calm today, then rain on and off",
  },
  -- dry today, a soaker coming
  rain_heavy = {
    "Soaker coming — {in} on {day}",
    "Heavy rain {day}: {in} forecast",
    "Quiet now, but {day} looks wet — {in}",
    "Brace for {day}: {in} of rain",
  },
  -- nothing all week
  none = {
    "Dry all week",
    "No rain or snow in sight this week",
    "Nothing wet in the forecast",
    "Not a drop in the 7-day forecast",
    "Smooth sailing — dry all week",
  },
}

local function ampm(h) return ((h + 11) % 12 + 1) .. (h % 24 < 12 and " am" or " pm") end

-- Weekday index (1=Sun) from "YYYY-MM-DD" (Sakamoto).
local function weekday(date)
  local y, m, d = date:match("(%d+)-(%d+)-(%d+)")
  y, m, d = tonumber(y), tonumber(m), tonumber(d)
  local t = { 0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4 }
  if m < 3 then y = y - 1 end
  return (y + math.floor(y / 4) - math.floor(y / 100) + math.floor(y / 400) + t[m] + d) % 7 + 1
end

-- "2–6 pm", "10 am–2 pm", or "around 4 pm" for a one-hour burst.
local function window(d)
  if d.to - d.from <= 1 then return "around " .. ampm(d.from) end
  local a, b = ampm(d.from), ampm(d.to)
  if a:sub(-2) == b:sub(-2) then a = a:sub(1, -4) end
  return a .. "–" .. b
end

local function amount(d)
  if (d.inches or 0) < 0.3 then return "a dusting" end
  return tostring(d.inches) .. '"'
end

local function rainAmount(d)
  if (d.rain_in or 0) < 0.1 then return "a sprinkle" end
  return tostring(d.rain_in) .. '"'
end

local function seedOf(s)
  local n = 0
  for i = 1, #s do n = (n * 31 + s:byte(i)) % 100003 end
  return n
end

local function fill(tpl, vars)
  local out = tpl:gsub("{(%w+)}", function(k) return vars[k] or "" end)
  return (out:gsub("^%l", string.upper))
end

local function pick(list, seed) return list[seed % #list + 1] end

-- Headline for today: snow / rain / both / dry.
function M.title(t)
  if t.snow and t.rain then return "Snow and rain today" end
  if t.snow then return "Snow today" end
  if t.rain then return "Rain today" end
  return "Dry today"
end

-- Headline for today lives above (M.title); M.make builds the one-line subtitle.
function M.make(days, now)
  local t = days[1]
  local seed = seedOf(t.date)
  local vars = { ["in"] = amount(t), pct = tostring(math.floor(t.pct or 0)) }

  -- snow and rain today
  if t.snow and t.rain then
    if not (t.from and t.rfrom) then return fill(pick(T.mix_plain, seed), vars) end
    local sn = { word = "snow", from = t.from, to = t.to, amt = amount(t) }
    local rn = { word = "rain", from = t.rfrom, to = t.rto, amt = rainAmount(t) }
    local a, b = sn, rn
    if rn.from <= sn.from then a, b = rn, sn end
    vars = { a = a.word, b = b.word, awin = window(a), bwin = window(b), astart = ampm(a.from), bstart = ampm(b.from),
      aend = ampm(a.to), ["end"] = ampm(math.max(a.to, b.to)), ain = a.amt, bin = b.amt, pct = vars.pct }
    if now >= math.max(a.to, b.to) then return fill(pick(T.mix_ended, seed), vars) end
    if now >= b.from then return fill(pick(T.mix_second, seed), vars) end
    if now >= a.from and now < a.to then return fill(pick(T.mix_first, seed), vars) end
    return fill(pick(T.mix_before, seed), vars)
  end

  if t.rain then
    vars["in"] = rainAmount(t)
    if not t.rfrom then return fill(pick(T.rain_plain, seed), vars) end
    local r = { from = t.rfrom, to = t.rto }
    vars.from, vars.to, vars.peak, vars.win = ampm(r.from), ampm(r.to), ampm(t.rpeak or r.from), window(r)
    if now >= r.to then return fill(pick(T.rain_ended, seed), vars) end
    if now >= r.from then
      if (t.rpeak or 0) > now then return fill(pick(T.rain_ongoing_peak, seed), vars) end
      return fill(pick(T.rain_ongoing, seed), vars)
    end
    return fill(pick(T.rain_upcoming, seed), vars)
  end

  if t.snow then
    if not t.from then return fill(pick(T.today_plain, seed), vars) end
    vars.from, vars.to, vars.peak, vars.win = ampm(t.from), ampm(t.to), ampm(t.peak or t.from), window(t)
    if now >= t.to then return fill(pick(T.ended, seed), vars) end
    if now >= t.from then
      if (t.peak or 0) > now then return fill(pick(T.ongoing_peak, seed), vars) end
      return fill(pick(T.ongoing, seed), vars)
    end
    return fill(pick(T.upcoming, seed), vars)
  end

  -- dry today: look ahead for the first snow or rain day; snow wins a tie
  local sFirst, sCnt, rFirst, rCnt = nil, 0, nil, 0
  for i = 2, #days do
    if days[i].snow then sCnt = sCnt + 1; sFirst = sFirst or i end
    if days[i].rain then rCnt = rCnt + 1; rFirst = rFirst or i end
  end
  if not sFirst and not rFirst then return fill(pick(T.none, seed), vars) end

  local isSnow = sFirst ~= nil and (rFirst == nil or sFirst <= rFirst)
  local first, cnt = isSnow and sFirst or rFirst, isSnow and sCnt or rCnt
  local d = days[first]
  vars = { ["in"] = isSnow and amount(d) or rainAmount(d), pct = tostring(math.floor(d.pct or 0)), cnt = tostring(cnt),
    n = tostring(first - 1), day = DAYS[weekday(d.date)] }
  local from = isSnow and d.from or d.rfrom
  vars.fromS = from and (" from " .. ampm(from)) or ""

  if isSnow then
    if (d.inches or 0) >= STORM_IN then return fill(pick(T.storm, seed), vars) end
    if first == 2 then return fill(pick(T.tomorrow, seed), vars) end
    if cnt >= 3 and seed % 3 == 0 then return fill(pick(T.snowy_week, seed), vars) end
    if first <= 4 then return fill(pick(T.near, seed), vars) end
    return fill(pick(T.far, seed), vars)
  end
  if (d.rain_in or 0) >= RAIN_HEAVY_IN then return fill(pick(T.rain_heavy, seed), vars) end
  if first == 2 then return fill(pick(T.rain_tomorrow, seed), vars) end
  if cnt >= 3 and seed % 3 == 0 then return fill(pick(T.rainy_week, seed), vars) end
  if first <= 4 then return fill(pick(T.rain_near, seed), vars) end
  return fill(pick(T.rain_far, seed), vars)
end

return M
