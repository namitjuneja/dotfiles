--!nonstrict

-- Friendly centered error state shared by panel and desktop widget.
local M = {}

function M.make(message)
  return ui.column({ width = 678, height = 336, gap = 10, align = "center", justify = "center" }, {
    ui.glyph({ name = "cloud-off", size = 40, color = "on_surface_variant", opacity = 0.6 }),
    ui.label({ text = "Can't load the forecast", fontSize = 16, fontWeight = "bold", color = "on_surface" }),
    ui.label({ text = message or "Weather service unavailable.", fontSize = 12, color = "on_surface_variant", opacity = 0.7 }),
    ui.label({ text = "Retrying automatically", fontSize = 11, color = "on_surface_variant", opacity = 0.45 }),
  })
end

return M
