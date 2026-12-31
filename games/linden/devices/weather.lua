-- The sky over every part of the islands now and in a few minutes. Showers travel, so the app follows the same cells as
-- the world outside. A shower that has not formed yet cannot be known.
local Cells = require("games.linden.environment.cells")
local regions = require("games.linden.environment.regions")
local Icons = require("games.linden.devices.icons")
local Widgets = require("games.linden.devices.widgets")
local Weather = {title = "Mistcast", kind = "Wetter", icon = "mistcast", color = 0x4c6c8c, ink = 0xeef3f6, ahead = 5}

-- Returns the word and the symbol for a sky.
function Weather.describe(sky, snow, night)
    local cloud, rain, fog, thunder = sky[1], sky[2], sky[3], sky[5]
    if rain > 0.12 then
        if snow > 0.05 then return "Schnee", "snow" end
        if thunder > 0.3 then return "Gewitter", "storm" end
        return rain > 0.6 and "Regen" or "Leichter Regen", "rain"
    end
    if fog > 0.55 then return "Nebel", "fog" end
    if cloud > 0.6 then return "Bewölkt", "cloud" end
    if cloud > 0.35 then return "Wolkig", "cloud" end
    return night and "Sternenklar" or "Klar", night and "moon" or "sun"
end

-- The sky over a place in so many minutes.
function Weather.look(climate, x, z, minutes)
    local at = {base = climate.base, weather = climate.base, cells = climate.cells,
                seconds = climate.seconds + minutes * 60}
    local night = climate.sun and climate.sun[2] < 0
    return Weather.describe(Cells.at(at, x, z), climate.snow or 0, night)
end

function Weather.draw(ui, view, hud)
    local climate = view.world.environment
    if not climate or not climate.base then
        return Widgets.empty(ui, "Keine Wetterdaten", "Die Station am Nordkap meldet sich gleich.", 170)
    end
    local x, w = Widgets.column(ui)
    local word, icon = Weather.look(climate, view.me.x, view.me.z, 0)
    local later = Weather.look(climate, view.me.x, view.me.z, Weather.ahead)
    overlay.rect(x, 98, w, 112, 16, Weather.color)
    overlay.rect(x, 176, w, 34, 16, 0x3a5571)
    overlay.rect(x, 176, w, 14, 0, 0x3a5571)
    Icons.draw(icon, x + w - 48, 136, 56, 0xffffff)
    ui:text(view.location, x + 16, 119, 16, 0xdbe6ef, w - 110)
    ui:text(word, x + 16, 148, 27, 0xffffff, w - 110, nil, "bold")
    ui:text(("In %d Minuten   ·   %s"):format(Weather.ahead, later), x + 16, 194, 16, 0xffffff, w - 32)
    Widgets.list(ui, hud, regions, 220, ui.h - 40, 40, function(region, left, y, width)
        local now, symbol = Weather.look(climate, region.x, region.z, 0)
        Widgets.row(ui, nil, left, y, width, 40)
        ui:text(region.name, left + 8, y + 19, 17, ui.theme.ink, width * 0.45, nil, "bold")
        ui:text(now, left + width - 44, y + 19, 16, ui.theme.soft, width * 0.4, "right")
        Icons.draw(symbol, left + width - 20, y + 19, 24, ui.theme.accent)
    end)
end

return Weather
