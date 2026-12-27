local S = require("games.linden.workshop.ui.style")
local catalog = require("games.linden.workshop.ui.catalog")

local function header(fonts, l, view, hover)
    local q = l.quit
    local size = l.small and 15 or 18
    S.text(fonts.serif, "Bauansicht", l.x, q.cy, l.small and 27 or 36, S.paper, q.x - l.x - 6)
    S.box(q, hover == "quit" and S.border or S.track)
    S.center(fonts.bold, "Esc", q.cx, q.cy, size, S.paper)
    local count = "Lokal  ·  " .. view.count .. (view.count == 1 and " Objekt" or " Objekte")
    local y = l.place.y - (l.small and 15 or 20)
    S.text(fonts.body, count, l.x, y, size - 1, S.soft, l.width * 0.62)
    if view.dirty then
        S.text(fonts.bold, "Geändert", l.x + l.width, y, size - 1, S.gold, l.width * 0.36, 1)
    end
end

local function modes(font, l, view, hover)
    local size = l.small and 15 or 18
    overlay.rect(l.x, l.place.y, l.width, l.place.h, 9, S.track)
    for i, area in ipairs({l.place, l.select}) do
        local active = (view.mode == "place") == (i == 1)
        local color = active and S.ink or S.paper
        if active or area.action == hover then
            overlay.rect(area.x + 3, area.y + 3, area.w - 6, area.h - 6, 6, active and S.mint or S.border)
        end
        local x, y = area.x + (l.small and 15 or 20), area.cy
        if i == 1 then
            overlay.line(x, y - 6, x, y + 6, 2, color)
            overlay.line(x - 6, y, x + 6, y, 2, color)
        else
            overlay.triangle(x - 5, y - 7, x - 3, y + 6, x + 6, y - 2, color)
            overlay.line(x - 1, y - 1, x + 4, y + 6, 2, color)
        end
        local label = i == 1 and "Platzieren" or "Auswählen"
        S.center(font, label, area.cx + 9, y, size, color, area.w - (l.small and 31 or 40))
    end
end

local function toggle(font, area, key, label, active, hover, size)
    if area.action == hover then S.box(area, S.track) end
    local color = active and S.mint or S.soft
    local w, x = size + 15, area.x + area.w - size - 18
    S.key(font, key, area.x + 2, area.cy, w, size - 2)
    S.text(font, label, area.x + w + 11, area.cy, size, color, area.w - 2 * w - 20)
    overlay.rect(x, area.cy - 9, w, 18, 9, active and S.mint or S.border)
    overlay.circle(x + (active and w - 9 or 9), area.cy, 6, active and S.ink or S.soft)
end

local function tools(font, l, view, hover)
    local size = l.small and 15 or 18
    overlay.rect(l.x, l.footer + 4, l.width, 1, 0, S.border)
    local left, right = l.rotateLeft, l.rotateRight
    S.text(font, "Drehung", l.x + 2, left.cy, size, S.paper, left.x - l.x - 6)
    local yaw = ("%.1f"):format(math.floor(view.yaw * 10 + 0.5) % 3600 / 10):gsub("%.0$", ""):gsub("%.", ",")
    S.center(font, yaw .. "°", (left.cx + right.cx) / 2, left.cy, size, S.gold, right.x - left.x - left.w - 4)
    for i, area in ipairs({left, right}) do
        S.box(area, hover == area.action and S.border or S.track)
        S.turn(area.cx - 8, area.cy, i == 1 and -1 or 1)
        S.center(font, i == 1 and "Q" or "E", area.cx + 10, area.cy, size - 1, S.paper)
    end
    toggle(font, l.snap, "G", "Raster", view.snap, hover, size)
    toggle(font, l.collisions, "F3", "Kollisionen", view.hitboxes, hover, size)
    local go = l.save
    S.box(go, hover == "save" and 0xb5f4dd or S.mint)
    local x, y = go.cx - font:width("Lua speichern", size + 1, 0) / 2 - 13, go.cy
    overlay.rect(x - 8, y - 8, 16, 16, 2, S.ink)
    overlay.rect(x - 4, y - 8, 7, 5, 0, S.mint)
    overlay.rect(x - 5, y + 1, 10, 5, 1, S.mint)
    S.center(font, "Lua speichern", go.cx + 12, y, size + 1, S.ink)
end

return function(fonts, layout, view, hover)
    overlay.rect(layout.stage, 0, layout.w - layout.stage, layout.h, 0, S.ink)
    overlay.rect(layout.stage, 0, 1, layout.h, 0, S.border)
    header(fonts, layout, view, hover)
    modes(fonts.bold, layout, view, hover)
    catalog(fonts, layout, view, hover)
    tools(fonts.bold, layout, view, hover)
end
