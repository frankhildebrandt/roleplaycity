local Atlas = require("games.linden.island.atlas")
local Layout = require("games.linden.map.layout")
local Style = require("games.linden.map.style")
local Panel = {}
local route = ("Nord-Süd   %s  ·  ca. %.0f Min."):format(
    Style.distance(Atlas.journey.meters), Atlas.journey.minutes)

local function button(area, color)
    overlay.rect(area.x, area.y, area.w, area.h, 8, color)
end

-- Underline the selected caption and highlight the one under the cursor.
local function caption(font, text, area, size, selected, hover, color)
    size = math.min(size, size * (area.w - 6) / font:width(text, size, 0))
    if hover then button(area, Style.track) end
    Style.center(font, text, area.cx, area.cy - 2, size, selected and color or Style.soft)
    overlay.rect(area.x, area.y + area.h - 3, area.w, selected and 3 or 1, 0, selected and color or Style.border)
end

local function heading(map, l, over)
    local fonts, close = map.fonts, l.close
    for i, area in ipairs(l.islands) do
        local island = Atlas.islands[i]
        caption(fonts.serif, island.name, area, l.small and 23 or 34, island == map.island, over(area), Style.paper)
    end
    button(close, over(close) and Style.border or Style.track)
    Style.center(fonts.bold, "Esc", close.cx, close.cy, l.small and 14 or 17, Style.paper)
    local line = l.klint and ("Fähre ab " .. Atlas.targets.klint.name .. " zum " .. Atlas.targets.sued.name) or route
    Style.fit(fonts.body, line, l.x, l.tabs[1].y - (l.small and 11 or 18), l.small and 14 or 17, Style.gold, l.size)
    for group, tab in ipairs(l.tabs) do
        local category = l.groups[group]
        caption(fonts.bold, category.name, tab, l.small and 14 or 17, group == map.group, over(tab), Style.accent(category))
    end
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
        Style.badge(fonts.bold, l.groups[map.group], i, area.x + pad + radius, area.cy, radius,
            selected and accent or Style.track, selected and Style.ink or accent)
        Style.fit(fonts.bold, item.name, x, area.cy, size, selected and accent or Style.paper, edge - x - 5)
        fonts.body:draw(distance, edge, area.cy - (size - 1) / 2, size - 1, Style.soft, 0)
    end
end

local function details(map, l, player, over, accent)
    local obstacle = map:obstacle(player)
    local fonts, go, target = map.fonts, l.go, l.targets[map.index]
    local name = target.name
    local description = target.description
    if target.w then name = ("%s  ·  %d × %d m"):format(name, target.w, target.d) end
    if map.pin then
        local distance = math.sqrt((map.pin.x - target.x)^2 + (map.pin.z - target.z)^2)
        name = "Ankunft bei " .. target.name
        description = "Von dort " .. Style.distance(distance) .. " zum Treffpunkt"
    end
    overlay.rect(l.x, l.footer, l.size, 1, 0, Style.border)
    Style.fit(fonts.bold, name, l.x, l.footer + (l.small and 14 or 25), l.small and 16 or 22, accent, l.size)
    Style.fit(fonts.body, description, l.x, l.footer + (l.small and 33 or 53),
        l.small and 14 or 17, Style.soft, l.size)
    button(go, obstacle and Style.track or (over(go) and 0xb5f4dd or Style.mint))
    Style.center(fonts.bold, obstacle or "Schnellreise   ·   Enter", go.cx, go.cy, l.small and 15 or 19, obstacle and Style.soft or Style.ink)
end

function Panel.draw(map, layout, player)
    local x, y = map:cursor()
    local function over(area) return Layout.contains(area, x, y) end
    local accent = Style.accent(layout.groups[map.group])
    overlay.rect(layout.stage, 0, layout.w - layout.stage, layout.h, 0, Style.ink)
    overlay.rect(layout.stage, 0, 1, layout.h, 0, Style.border)
    heading(map, layout, over)
    listing(map, layout, player, accent)
    details(map, layout, player, over, accent)
end

return Panel
