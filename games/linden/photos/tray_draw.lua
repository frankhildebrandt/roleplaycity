local Filters = require("games.linden.photos.filters")
local Panel = require("games.linden.ui.panel")
local Tray = require("games.linden.photos.tray")
local paper, mint, quiet, line, button = 0xfff9ee, 0x91e2c6, 0xaac0c2, 0x3f5960, 0x243b43
local rect, circle, label = overlay.rect, overlay.circle, Panel.label
local titles = {strength = "Stärke", angle = "Licht", brightness = "Helligkeit", contrast = "Kontrast",
                warmth = "Wärme", saturation = "Sättigung"}
local sides = {"oben", "rechts oben", "rechts", "rechts unten", "unten", "links unten", "links", "links oben"}

local function reading(name, value)
    if name == "angle" then return sides[math.floor(value / 45 + 0.5) % 8 + 1] end
    return (name == "strength" and "%d %%" or value == 0 and "0" or "%+d"):format(math.floor(value * 100 + 0.5))
end

local function slider(fonts, r, name, value, small)
    local hover = Panel.hit(r, input.position())
    local x, width, y = Tray.track(r)
    local share, size = Tray.share(name, value), small and 12 or 14
    local text = reading(name, value)
    local used = fonts.bold:width(text, size, 0)
    label(fonts.body, titles[name], x, r.y + size * 0.65 + 1, size, quiet, width - used - 6)
    label(fonts.bold, text, x + width, r.y + size * 0.65 + 1, size, paper, width, "right")
    rect(x, y - 1.5, width, 3, 1, line)
    local zero = name == "strength" and 0 or 0.5
    local from, to = math.min(zero, share), math.max(zero, share)
    if name ~= "angle" then rect(x + width * from, y - 1.5, width * (to - from), 3, 1, mint) end
    circle(x + width * share, y, hover and 7 or 6, hover and mint or paper)
end

local function tile(fonts, r, index, chosen, tray)
    local hover = Panel.hit(r, input.position())
    if chosen or hover then rect(r.x - 3, r.y - 3, r.w + 6, r.h + 6, 4, chosen and mint or line) end
    rect(r.x, r.y, r.w, r.h, 0, button)
    if index == 0 then pictures.review(r.x, r.y, r.w, r.h, true)
    else pictures.drawSample(index, r.x, r.y, r.w, r.h) end
    if tray.label > 0 then
        label(fonts.bold, index == 0 and "Original" or Filters[index].name, r.cx, r.y + r.h + 14, 13,
              chosen and mint or paper, r.w + 4, "center")
    end
    return hover
end

-- Returns the name of the look under the mouse, or of the chosen one.
return function(fonts, tray, darkroom)
    local name = darkroom.filter and Filters[darkroom.filter].name or darkroom:changed() and "Bearbeitet" or "Original"
    if darkroom.compare then name = "Original" end
    for i, r in ipairs(tray.tabs) do
        local hover, title = Panel.hit(r, input.position()), Filters.groups[i] and Filters.groups[i].name or "Regler"
        rect(r.x, r.y, r.w, r.h, 7, hover and line or button)
        label(fonts.bold, title, r.cx, r.cy, tray.small and 12 or 15, i == darkroom.tab and mint or paper, r.w - 10, "center")
        if i == darkroom.tab then rect(r.x + 8, r.y + r.h - 3, r.w - 16, 2, 0, mint) end
    end
    for id, r in pairs(tray:sliders(darkroom)) do slider(fonts, r, id, darkroom[id], tray.small) end
    for index, r in pairs(tray:tiles(darkroom.tab)) do
        if tile(fonts, r, index, index == (darkroom.filter or 0), tray) then
            name = index == 0 and "Original" or Filters[index].name
        end
    end
    if darkroom.tab == 3 then
        local r = tray.reset
        rect(r.x, r.y, r.w, r.h, 7, Panel.hit(r, input.position()) and line or button)
        label(fonts.bold, tray.small and "R   Original" or "R   Zurücksetzen", r.cx, r.cy, tray.small and 12 or 14, paper, r.w - 10, "center")
    end
    return name
end
