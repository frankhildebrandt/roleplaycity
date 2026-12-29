local Atlas = require("games.linden.island.atlas")
local Style = require("games.linden.map.style")
local Symbols = require("games.linden.map.symbols")
local relief = require("games.linden.map.relief")
local klint = require("games.linden.map.klint")
local Chart = {}
local returnRoute = {{x = Atlas.targets.klint.x, z = Atlas.targets.klint.z, dx = 0, dz = -1, target = Atlas.name}}

local function stroke(l, points, width, color)
    local x, y = l:point(points[1])
    for i = 2, #points do
        local a, b = l:point(points[i])
        overlay.line(x, y, a, b, width, color)
        x, y = a, b
    end
end

local function landscape(l)
    overlay.rect(0, 0, l.stage, l.h, 0, Style.sea)
    local grid = l.scale * (l.scale > 0.15 and 500 or 1000)
    for x = l.ox % grid, l.stage, grid do overlay.line(x, 0, x, l.h, 1, 0x0f95d3ed) end
    for y = l.oy % grid, l.h, grid do overlay.line(0, y, l.stage, y, 1, 0x0f95d3ed) end
end

local function roads(l)
    local width = 2.4 + l.scale * 5
    for _, road in ipairs(Atlas.roads) do
        if road.kind == "local" then
            stroke(l, road.points, width * 0.6, 0xf2e5bf)
        elseif road.kind == "street" and l.scale > 0.05 then
            stroke(l, road.points, math.max(1, l.scale * road.width), 0xddd8bf)
        elseif road.kind == "trail" then
            stroke(l, road.points, 1.3, 0xb6e5cb)
        end
    end
    for _, road in ipairs(Atlas.roads) do
        if road.kind == "main" then stroke(l, road.points, width + 2.3, 0x6d5943) end
    end
    for _, road in ipairs(Atlas.roads) do
        if road.kind == "main" then stroke(l, road.points, width, Style.gold) end
    end
    for _, plot in ipairs(Atlas.plots) do
        local x, y = l:point(plot)
        local w, h = plot.w * l.scale, plot.d * l.scale
        if math.max(w, h) > 10 then
            overlay.rect(x - w / 2, y - h / 2, w, h, 0, 0xccffcf8f)
            overlay.rect(x - w / 2 + 1, y - h / 2 + 1, w - 2, h - 2, 0, 0xa6574939)
        end
    end
end

local function room(position, direction, size)
    if direction == 0 then return math.huge end
    return ((direction > 0 and size - 6 or 6) - position) / direction
end

local function ferries(l, font)
    local size, blue = l.small and 14 or 17, Style.blue
    for _, port in ipairs(l.klint and returnRoute or Atlas.ports) do
        local x, y = l:point(port)
        local dx, dy = port.dx, port.dz
        local length = math.min(125, room(x, dx, l.stage), room(y, dy, l.bottom))
        if length > 14 and x > 0 and x < l.stage and y > 0 and y < l.h then
            for i = 9, length - 5, 8 do
                overlay.line(x + dx * i, y + dy * i, x + dx * (i + 4), y + dy * (i + 4), 2, blue)
            end
            local a, b = x + dx * length, y + dy * length
            overlay.triangle(a, b, a - 7 * dx + dy * 4, b - 7 * dy + dx * 4,
                a - 7 * dx - dy * 4, b - 7 * dy - dx * 4, blue)
            local label = port.target
            for _, island in ipairs(Atlas.reservations) do
                if label == island.name then label = label .. " · geplant" end
            end
            local w, h = font:width(label, size, 0) + 10, size + 4
            for side = 1, -1, -2 do
                local cx = math.min(l.stage - w / 2, math.max(w / 2, a + side * dy * (w / 2 + 16)))
                local cy = b + side * dx * (h / 2 + 16) - dy * 6
                if l:label(cx, cy, w, h) then
                    overlay.rect(cx - w / 2, cy - h / 2, w, h, 5, 0xe9183b49)
                    Style.center(font, label, cx, cy, size, blue)
                    break
                end
            end
            l.labels[#l.labels + 1] = {x = (x + a) / 2, y = (y + b) / 2, w = math.abs(a - x), h = math.abs(b - y)}
        end
    end
end

function Chart.draw(map, layout, player, time)
    if map.frame then map.frame:clip(0, map.top, layout.stage, layout.h)
    else overlay.clip(0, 0, layout.stage, layout.h) end
    landscape(layout)
    if layout.klint then
        klint(layout)
    else
        relief(layout)
        roads(layout)
    end
    ferries(layout, map.fonts.bold)
    Symbols.draw(map, layout, player, time)
    overlay.unclip()
end

return Chart
