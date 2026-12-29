local Plan = require("games.linden.island.atlas").klint
local shore = require("games.linden.map.shore")
local strips = {}

local function crossing(a, b, z)
    return a.x + (z-a.z) * (b.x-a.x) / (b.z-a.z)
end

-- Cut at vertex heights so even a concave shore has straight edges within each strip.
local function slice(points, top, bottom)
    local edges, a = {}, points[#points]
    for _, b in ipairs(points) do
        if math.min(a.z, b.z) <= top and math.max(a.z, b.z) >= bottom then
            local x, u = crossing(a, b, top), crossing(a, b, bottom)
            edges[#edges+1] = {x = x, u = u, order = x + u}
        end
        a = b
    end
    table.sort(edges, function(left, right) return left.order < right.order end)
    for i = 1, #edges, 2 do
        strips[#strips+1] = {top = top, bottom = bottom, left = edges[i], right = edges[i+1]}
    end
end

local function build()
    for _, points in ipairs(Plan.coasts) do
        local levels = {}
        for i, p in ipairs(points) do levels[i] = p.z end
        table.sort(levels)
        for i = 2, #levels do
            if levels[i] > levels[i-1] then slice(points, levels[i-1], levels[i]) end
        end
    end
end

return function(l)
    if not strips[1] then build() end
    local ox, oy, s = l.ox, l.oy, l.scale
    for _, row in ipairs(strips) do
        local y, v = oy + row.top*s, oy + row.bottom*s
        if y < l.bottom and v > 0 then
            local a, b = ox + row.left.x*s, ox + row.right.x*s
            local c, d = ox + row.left.u*s, ox + row.right.u*s
            overlay.triangle(a, y, b, y, c, v, 0x647665)
            overlay.triangle(c, v, b, y, d, v, 0x647665)
        end
    end
    shore(l, 12)
end
