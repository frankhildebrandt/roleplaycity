-- Colleagues on duty, open emergencies and ankle monitors on the island map. The colour of a colleague is their status.
local Atlas = require("games.linden.island.atlas")
local Own = require("games.linden.jobs.own")
local Style = require("games.linden.map.style")
local Units = require("games.linden.records.units")
local Chart = {colors = {Style.mint, Style.gold, Style.coral, Style.soft}}

-- Everything on both islands that somebody on duty should see, or nothing for everybody else.
function Chart.collect(view)
    local base, inbox = Own.base(view), view.inbox
    if base ~= 1 and base ~= 2 then return end
    local list = {}
    for _, mate in ipairs(inbox.police:mates()) do
        if mate.id ~= view.me.id then
            list[#list + 1] = {x = mate.x, z = mate.z, name = Units.signs[base] .. " " .. mate.sign, color = Chart.colors[mate.state]}
        end
    end
    for _, entry in ipairs(base == 1 and inbox.police:monitors() or {}) do
        list[#list + 1] = {x = entry.x, z = entry.z, name = entry.name, color = entry.out and 0xff7767 or Style.mint,
                           urgent = entry.out, zone = entry.zone}
    end
    for _, case in ipairs(inbox.hotline and inbox.cases or {}) do
        list[#list + 1] = {x = case.x, z = case.z, name = case.name, color = 0xff7767, urgent = not case.helper, case = true}
    end
    return list
end

-- A shield for a colleague, a round warning for an emergency. Nothing else on the map looks like either.
local function shield(x, y, r, color)
    overlay.rect(x - r, y - r, 2 * r, r * 1.2, r * 0.25, color)
    overlay.triangle(x - r, y + r * 0.1, x + r, y + r * 0.1, x, y + r * 1.35, color)
end

-- The permitted area of a monitor, and its wearer as a small ring.
local function area(layout, item)
    local x, y = layout:point(item.zone)
    local r = item.zone.radius * layout.scale
    if r > 4 then overlay.circle(x, y, r, item.urgent and 0x50ff7767 or 0x4891e2c6) end
end

local function symbol(item, x, y)
    if item.zone then
        overlay.circle(x, y, 9.5, Style.paper)
        overlay.circle(x, y, 8, Style.ink)
        overlay.circle(x, y, 5.5, item.color)
        return overlay.circle(x, y, 2.5, Style.ink)
    end
    if not item.case then
        shield(x, y, 11.5, Style.paper)
        shield(x, y, 9.5, Style.ink)
        return shield(x, y, 6.5, item.color)
    end
    overlay.circle(x, y, 10.5, Style.ink)
    overlay.circle(x, y, 8.5, item.color)
    overlay.rect(x - 1.5, y - 5.5, 3, 6.5, 1, Style.ink)
    overlay.circle(x, y + 3.8, 1.8, Style.ink)
end

local function caption(font, layout, item, x, y)
    local size = layout.small and 13 or 14
    local w = font:width(item.name, size, 0) + 10
    for side = 1, -1, -2 do
        local cx = x + side * (w / 2 + 16)
        if layout:label(cx, y, w, size + 6) then
            overlay.rect(cx - w / 2, y - size / 2 - 3, w, size + 6, 5, 0xe0132735)
            return Style.center(font, item.name, cx, y, size, item.color)
        end
    end
end

function Chart.draw(map, layout, time)
    for _, item in ipairs(map.crew or {}) do
        if item.zone and Atlas.island(item.zone) == map.island then area(layout, item) end
    end
    for _, item in ipairs(map.crew or {}) do
        if Atlas.island(item) == map.island then
            local x, y = layout:point(item)
            if x > 0 and x < layout.stage and y > 0 and y < layout.bottom then
                if item.urgent then overlay.circle(x, y, 13 + 3 * math.sin(time * 4), 0x66ff7767) end
                symbol(item, x, y)
                caption(map.fonts.bold, layout, item, x, y)
            end
        end
    end
end

return Chart
