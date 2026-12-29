local Airfield = require("games.linden.klint.airport.airfield")
local Atlas = require("games.linden.island.atlas")
local Layout = require("games.linden.map.layout")
local Style = require("games.linden.map.style")
local Panel = {}
local title = {"Orte", "Bauflächen", "RP-Orte", "Gebäude", "Klint"}
local route = ("Nord-Süd   %s  ·  ca. %.0f Min."):format(
    Style.distance(Atlas.journey.meters), Atlas.journey.minutes)

local function button(area, color)
    overlay.rect(area.x, area.y, area.w, area.h, 8, color)
end

local function heading(map, l, over)
    local fonts, close = map.fonts, l.close
    Style.fit(fonts.serif, l.klint and "Klint" or Atlas.name, l.x, close.cy, l.small and 27 or 40, Style.paper, close.x - l.x - 8)
    button(close, over(close) and Style.border or Style.track)
    Style.center(fonts.bold, "Esc", close.cx, close.cy, l.small and 14 or 17, Style.paper)
    local line = l.klint and ("Fähre ab " .. Atlas.targets.klint.name .. " zum " .. Atlas.targets.sued.name) or route
    Style.fit(fonts.body, line, l.x, l.tabs[1].y - (l.small and 11 or 18), l.small and 14 or 17, Style.gold, l.size)
    for group, tab in ipairs(l.tabs) do
        local selected = group == map.group
        local color = Style.accent(group)
        local label = l.small and group == 2 and "Bauen" or title[group]
        local size = l.small and 14 or 17
        local width = fonts.bold:width(label, size, 0)
        if width > tab.w - 6 then size = size * (tab.w - 6) / width end
        if over(tab) then button(tab, Style.track) end
        Style.center(fonts.bold, label, tab.cx, tab.cy - 2, size, selected and color or Style.soft)
        overlay.rect(tab.x, tab.y + tab.h - 3, tab.w, selected and 3 or 1, 0, selected and color or Style.border)
    end
end

local function sections(font, l, over, accent)
    local left, right = l.prev, l.next
    local size = l.small and 14 or 17
    button(left, over(left) and Style.border or Style.track)
    button(right, over(right) and Style.border or Style.track)
    Style.center(font, "Q", left.cx, left.cy, size, accent)
    Style.center(font, "E", right.cx, right.cy, size, accent)
    local room = right.x - left.x - left.w - 8
    local fitted = math.min(size, size * room / font:width(l.page, size, 0))
    Style.center(font, l.page, l.x + l.size / 2, left.cy, fitted, accent)
end

local function listing(map, l, player, accent)
    local fonts, bar = map.fonts, l.scroll
    if bar then overlay.rect(bar.x, bar.y, bar.w, bar.h, 1, Style.soft) end
    for _, area in ipairs(l.rows) do
        local i = area.index
        local item = l.targets[i]
        local selected = i == map.index
        local hover = l.hoverGroup == map.group and l.hover == i
        local radius = math.min(l.radius, area.h / 2 - 2)
        local size = math.min(l.small and 15 or 19, area.h - 2)
        local pad = l.small and 6 or 11
        local x = area.x + pad * 2 + 2 * radius
        local distance = Style.distance(math.sqrt((item.x - player.x)^2 + (item.z - player.z)^2))
        local edge = area.x + area.w - pad - fonts.body:width(distance, size - 1, 0)
        if selected or hover then button(area, selected and Style.border or Style.track) end
        Style.badge(fonts.bold, map.group, i, area.x + pad + radius, area.cy, radius,
            selected and accent or Style.track, selected and Style.ink or accent)
        Style.fit(fonts.bold, item.name, x, area.cy, size, selected and accent or Style.paper, edge - x - 5)
        fonts.body:draw(distance, edge, area.cy - (size - 1) / 2, size - 1, Style.soft, 0)
    end
end

local function details(map, l, player, over, accent)
    local restricted = Airfield.contains(player.x, player.z)
    local disabled = restricted or player.state.sitting
    local fonts, go, target = map.fonts, l.go, l.targets[map.index]
    local name = target.name
    local description = target.description
    if map.group == 2 then name = ("%s  ·  %d × %d m"):format(name, target.w, target.d) end
    if map.pin then
        local distance = math.sqrt((map.pin.x - target.x)^2 + (map.pin.z - target.z)^2)
        name = "Ankunft bei " .. target.name
        description = "Von dort " .. Style.distance(distance) .. " zum Treffpunkt"
    end
    overlay.rect(l.x, l.footer, l.size, 1, 0, Style.border)
    Style.fit(fonts.bold, name, l.x, l.footer + (l.small and 14 or 25), l.small and 16 or 22, accent, l.size)
    Style.fit(fonts.body, description, l.x, l.footer + (l.small and 33 or 53),
        l.small and 14 or 17, Style.soft, l.size)
    button(go, disabled and Style.track or (over(go) and 0xb5f4dd or Style.mint))
    local text = restricted and "Erst zum Hauptausgang" or disabled and "Zum Reisen erst aufstehen" or "Schnellreise   ·   Enter"
    Style.center(fonts.bold, text, go.cx, go.cy, l.small and 15 or 19, disabled and Style.soft or Style.ink)
end

function Panel.draw(map, layout, player)
    local x, y = map:cursor()
    local function over(area) return Layout.contains(area, x, y) end
    local accent = Style.accent(map.group)
    overlay.rect(layout.stage, 0, layout.w - layout.stage, layout.h, 0, Style.ink)
    overlay.rect(layout.stage, 0, 1, layout.h, 0, Style.border)
    heading(map, layout, over)
    if layout.page then sections(map.fonts.bold, layout, over, accent) end
    listing(map, layout, player, accent)
    details(map, layout, player, over, accent)
end

return Panel
