--!nonstrict

-- Launcher provider: fuzzy-finds files, Enter opens with the default app. Answers "/f <text>" and,
-- if enabled, plain launcher search. Settings (folders, hidden files, min chars) are in
-- Settings -> Plugins. `fd` does the filtering (respects .gitignore): the query becomes a
-- subsequence regex on the file name ("snwo" -> s.*n.*w.*o). Only a few hundred hits come back and
-- are ranked here; scanning every file in Luau blows the per-callback CPU budget.

local FETCH = 400       -- hits asked from fd per query
local MAX_RESULTS = 40  -- rows shown
local DAY = 86400

local home = noctalia.expandPath("~")

-- file type -> icon (Tabler glyph names)
local ICONS = {}
local function icons(glyph, list) for e in list:gmatch("%S+") do ICONS[e] = glyph end end
icons("photo", "png jpg jpeg gif webp avif bmp heic tiff ico")
icons("file-vector", "svg")
icons("movie", "mp4 mkv webm mov avi m4v")
icons("music", "mp3 flac wav ogg m4a opus aac")
icons("file-type-pdf", "pdf")
icons("markdown", "md mdx")
icons("file-text", "txt log rtf")
icons("file-type-doc", "doc docx odt")
icons("file-spreadsheet", "xls xlsx ods csv")
icons("presentation", "ppt pptx odp")
icons("file-zip", "zip tar gz xz zst 7z rar bz2 tgz")
icons("file-code", "py lua luau js ts jsx tsx rs c cpp h hpp go java kt sh fish zsh html css ipynb")
icons("settings", "json toml yaml yml kdl conf ini cfg")
icons("brand-android", "apk")
icons("package", "deb rpm appimage pkg")

local function glyphFor(base)
  local ext = base:match("%.([^.]+)$")
  return (ext and ICONS[ext:lower()]) or "file"
end

local function shorten(dir)
  if dir:sub(1, #home) == home then return "~" .. dir:sub(#home + 1) end
  return dir
end

local function escape(word) return (word:gsub("%p", "\\%0")) end

-- "snw" -> "s.*n.*w"
local function subsequence(text)
  local parts = {}
  for c in text:gmatch("%S") do parts[#parts + 1] = (c:gsub("%p", "\\%0")) end
  return table.concat(parts, ".*")
end

-- One word: fuzzy subsequence on the file name. Several words ("snow widget"): every word must
-- appear in the full path, so a folder name plus a file name works.
local function fdArgs(words, roots, extra)
  local argv = { "fd", "-t", "f", "-i", "--max-results", tostring(FETCH) }
  for _, e in ipairs(extra) do argv[#argv + 1] = e end
  if #words == 1 then
    argv[#argv + 1] = subsequence(words[1])
  else
    argv[#argv + 1] = "-p"
    for i = 1, #words - 1 do argv[#argv + 1] = "--and"; argv[#argv + 1] = escape(words[i]) end
    argv[#argv + 1] = escape(words[#words])
  end
  for _, r in ipairs(roots) do argv[#argv + 1] = noctalia.expandPath(r) end
  return argv
end

-- Ranking: 3 = name is exactly the query (ignoring extension), 2 = name starts with it,
-- 1 = name contains it, 0 = fuzzy only. Within a tier: recently modified first, then closer
-- fuzzy match, then shorter path. (Tier 0 puts the fuzzy match first.)
local function tierOf(base, q)
  local b = base:lower()
  local stem = b:match("^(.*)%.[^.]*$") or b
  if b == q or stem == q then return 3 end
  if b:sub(1, #q) == q then return 2 end
  if b:find(q, 1, true) then return 1 end
  return 0
end

local function recency(mtime, now)
  local age = now - mtime
  if age < DAY then return 3 elseif age < 7 * DAY then return 2 elseif age < 30 * DAY then return 1 end
  return 0
end

local function better(a, b)
  if a.tier ~= b.tier then return a.tier > b.tier end
  if a.tier == 0 and a.fuzzy ~= b.fuzzy then return a.fuzzy > b.fuzzy end
  if a.rec ~= b.rec then return a.rec > b.rec end
  if a.fuzzy ~= b.fuzzy then return a.fuzzy > b.fuzzy end
  return #a.path < #b.path
end

local function cfg(key, default)
  local v = noctalia.getConfig(key)
  if v == nil then return default end
  return v
end

function onQuery(text)
  local q = text:match("^%s*(.-)%s*$")
  local minChars = cfg("min_chars", 3)
  if q == "" then
    launcher.setResults(text, { { id = "hint", title = "Type to find a file", glyph = "file-search" } })
    return
  end
  if #q < minChars then
    -- plain launcher search shows nothing for short text; "/f" shows a hint
    launcher.setResults(text, { { id = "hint", title = "Keep typing… (" .. minChars .. "+ characters)", glyph = "file-search" } })
    return
  end

  local words = {}
  for w in q:gmatch("%S+") do words[#words + 1] = w end
  local last = words[#words]:lower()
  local flags = cfg("include_hidden", false) and { "-H" } or {}

  -- two searches, merged: ROOTS (deep), and the home folder itself (1 level, so caches and tool
  -- folders under ~ stay out)
  local roots = cfg("roots", { "~/codes", "~/Documents", "~/Downloads", "~/Pictures", "~/.config" })
  local runs = { fdArgs(words, roots, flags) }
  if cfg("include_home", true) then
    local shallow = { "-d", "1" }
    for _, f in ipairs(flags) do shallow[#shallow + 1] = f end
    runs[#runs + 1] = fdArgs(words, { "~" }, shallow)
  end

  local pending, hits, seen = #runs, {}, {}

  local function rank(mtimes)
    local now = (os and os.time and os.time()) or 0
    if now == 0 then for _, m in pairs(mtimes) do now = math.max(now, m) end end
    for _, h in ipairs(hits) do
      h.tier = tierOf(h.base, last)
      h.fuzzy = noctalia.fuzzyScore(last, h.base:lower()) or 0
      h.rec = recency(mtimes[h.path] or 0, now)
    end
    table.sort(hits, better)
    local out = {}
    for i = 1, math.min(MAX_RESULTS, #hits) do
      local h = hits[i]
      -- descending scores keep this order in the launcher
      out[i] = { id = h.path, title = h.base, subtitle = shorten(h.dir), glyph = glyphFor(h.base), score = MAX_RESULTS - i }
    end
    if #out == 0 then out[1] = { id = "none", title = "No files match", glyph = "file-off" } end
    launcher.setResults(text, out)
  end

  local function done(res)
    for path in (res.stdout or ""):gmatch("[^\n]+") do
      if not seen[path] then
        seen[path] = true
        local dir, base = path:match("^(.*)/([^/]+)$")
        if base then hits[#hits + 1] = { path = path, dir = dir, base = base } end
      end
    end
    pending = pending - 1
    if pending > 0 then return end
    if #hits == 0 then rank({}) return end
    -- one stat over all hits (argv form: no shell, paths passed as-is) for modification times
    local argv = { "stat", "-c", "%Y\t%n" }
    for _, h in ipairs(hits) do argv[#argv + 1] = h.path end
    noctalia.runAsync(argv, function(r)
      local mtimes = {}
      for line in (r.stdout or ""):gmatch("[^\n]+") do
        local m, path = line:match("^(%d+)\t(.+)$")
        if path then mtimes[path] = tonumber(m) end
      end
      rank(mtimes)
    end)
  end
  for _, argv in ipairs(runs) do noctalia.runAsync(argv, done) end
  launcher.setResults(text, { { id = "wait", title = "Searching…", glyph = "loader" } })
end

function onActivate(id)
  if id == "hint" or id == "wait" or id == "none" then return end
  noctalia.runAsync({ "xdg-open", id })
end
