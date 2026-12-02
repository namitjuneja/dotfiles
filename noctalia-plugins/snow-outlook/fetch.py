#!/usr/bin/env python3
"""Print 7-day snow outlook as JSON. Location from Noctalia's cache; data: Open-Meteo."""
import json, os, sys, time, urllib.request

loc = json.load(open(os.path.expanduser("~/.cache/noctalia/location.json")))
url = ("https://api.open-meteo.com/v1/forecast?latitude=%s&longitude=%s"
       "&current=temperature_2m,apparent_temperature,wind_speed_10m&hourly=temperature_2m,snowfall,rain,showers,precipitation_probability&daily=snowfall_sum,rain_sum,showers_sum,weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset"
       "&wind_speed_unit=mph&precipitation_unit=inch&forecast_days=7&timezone=auto"
       % (loc["latitude"], loc["longitude"]))
CACHE = os.path.expanduser("~/.cache/noctalia/snow-last.json")  # last good output, served if API is down
r = None
for attempt in range(3):
    try:
        r = json.load(urllib.request.urlopen(url, timeout=15))
        break
    except Exception:
        time.sleep(3 * (attempt + 1))
MAX_AGE = 3 * 3600  # never show a cached outlook older than this
if r is None:
    if os.path.exists(CACHE) and time.time() - os.path.getmtime(CACHE) < MAX_AGE:
        sys.stdout.write(open(CACHE).read())
    else:
        json.dump({"error": "The weather service is busy right now."}, sys.stdout)
    sys.exit(0)
d = r["daily"]
now_c = r["current"]["temperature_2m"]
SNOW_CODES = {71, 73, 75, 77, 85, 86}
RAIN_CODES = {51, 53, 55, 56, 57, 61, 63, 65, 66, 67, 80, 81, 82, 95, 96, 99}  # drizzle, rain, showers, thunder
# One rule everywhere: snow needs enough chance AND (a little snow OR a snow weather code).
MIN_POP = 15       # % chance of precipitation
DAY_MIN_IN = 0.02   # forecast inches for a day
HOUR_MIN_IN = 0.01  # forecast inches for one hour
RAIN_DAY_IN = 0.02
RAIN_HOUR_IN = 0.005
days = []
for t, s, rs, ss, c, hi, lo, p in zip(d["time"], d["snowfall_sum"], d["rain_sum"], d["showers_sum"], d["weather_code"], d["temperature_2m_max"], d["temperature_2m_min"], d["precipitation_probability_max"]):
    s = s or 0
    ri = (rs or 0) + (ss or 0)
    snow = (p or 0) >= MIN_POP and (s >= DAY_MIN_IN or c in SNOW_CODES)
    rain = (p or 0) >= MIN_POP and (ri >= RAIN_DAY_IN or c in RAIN_CODES)  # independent of snow: a day can be both
    days.append({"date": t, "snow": snow, "rain": rain, "rain_in": round(ri, 2), "code": c, "inches": round(s, 1), "hi": round(hi), "lo": round(lo), "pct": p or 0})
sf = r["hourly"]["snowfall"]
hp = r["hourly"]["precipitation_probability"]
# an hour counts only if it passes the chance test too; others are zeroed
sf = [(x or 0) if (x or 0) >= HOUR_MIN_IN and (hp[k] or 0) >= MIN_POP else 0 for k, x in enumerate(sf)]
for i, day in enumerate(days):
    v = sf[24 * i:24 * i + 24]
    on = [k for k, x in enumerate(v) if x > 0]
    if on and day["snow"]:
        day.update({"from": on[0], "to": on[-1] + 1, "peak": v.index(max(v))})
rf = [((a or 0) + (b or 0)) if ((a or 0) + (b or 0)) >= RAIN_HOUR_IN and (hp[k] or 0) >= MIN_POP else 0
      for k, (a, b) in enumerate(zip(r["hourly"]["rain"], r["hourly"]["showers"]))]
for i, day in enumerate(days):
    v = rf[24 * i:24 * i + 24]
    on = [k for k, x in enumerate(v) if x > 0]
    if on and day["rain"]:
        day.update({"rfrom": on[0], "rto": on[-1] + 1, "rpeak": v.index(max(v))})  # rain window; snow uses from/to/peak
pop = [x or 0 for x in r["hourly"]["precipitation_probability"][:24]]
# Words follow the day's WMO weather code (same source as Noctalia's own labels); glyph says rain vs snow.
# Rainfall/snowfall amount is only a fallback when the code isn't a rain/snow code (e.g. a mixed day).
RAIN_BY_CODE = {51: "Drizzle", 53: "Drizzle", 55: "Drizzle", 56: "Drizzle", 57: "Drizzle",
                61: "Showers", 80: "Showers", 63: "Rain", 81: "Rain", 66: "Rain",
                65: "Heavy", 82: "Heavy", 67: "Heavy", 95: "Storm", 96: "Storm", 99: "Storm"}
SNOW_BY_CODE = {77: "Flurries", 71: "Light", 85: "Light", 73: "Snow", 75: "Heavy", 86: "Heavy"}
def snow_word(i, c):  # i = daily snowfall, inches
    if c in SNOW_BY_CODE: return SNOW_BY_CODE[c]
    return "Flurries" if i < 0.3 else "Light" if i < 1.5 else "Snow" if i < 4 else "Heavy"
def rain_word(i, c):  # i = daily rain, inches
    if c in RAIN_BY_CODE: return RAIN_BY_CODE[c]
    return "Drizzle" if i < 0.1 else "Showers" if i < 0.25 else "Rain" if i < 0.5 else "Heavy"
for day in days:  # one label per day, shared by bar tooltip and columns (snow wins)
    day["word"] = snow_word(day["inches"], day["code"]) if day["snow"] else rain_word(day["rain_in"], day["code"]) if day["rain"] else ""
def hr(x): return round(int(x[11:13]) + int(x[14:16]) / 60, 2)
sun = {"sunrise": hr(d["sunrise"][0]), "sunset": hr(d["sunset"][0])}
h = r["hourly"]["temperature_2m"]
periods = [{"name": n, "c": round(h[i]), "f": round(h[i] * 9 / 5 + 32)} for n, i in (("Morning", 8), ("Afternoon", 14), ("Evening", 21))]
out = ({"pop_hourly": pop, "rain_hourly": [round(x, 3) for x in (rf if len(rf) == 24 else rf[:24])], "snow_hourly": [round(x or 0, 2) for x in sf[:24]], "now_hour": int(r["current"]["time"][11:13]), "periods": periods, "hourly": [round(x, 1) for x in h[:24]], "place": loc.get("name", ""), "now_c": round(now_c), "now_f": round(now_c * 9 / 5 + 32), "feels_c": round(r["current"]["apparent_temperature"]), "wind": round(r["current"]["wind_speed_10m"]), "days": days, **sun})
open(CACHE, "w").write(json.dumps(out))
json.dump(out, sys.stdout)
