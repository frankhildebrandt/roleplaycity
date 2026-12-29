local Atlas = require("games.linden.island.atlas")

-- Share the shore normals at segment joins so the shallow-water bands have no gaps.
local function outline(points, lake)
    local area, previous = 0, points[#points]
    for _, point in ipairs(points) do
        area = area + previous.x * point.z - previous.z * point.x
        previous = point
    end
    local sign = (area < 0) == lake and 1 or -1
    local ring = {}
    for i, point in ipairs(points) do
        local a, b = points[(i - 2) % #points + 1], points[i % #points + 1]
        local dx, dz = b.x - a.x, b.z - a.z
        local scale = sign / math.sqrt(dx * dx + dz * dz)
        ring[i] = {x = point.x, z = point.z, nx = dz * scale, ny = -dx * scale}
    end
    return ring
end

local mainland, lakes, coasts = {Atlas.coast}, {}, {}
for i, lake in ipairs(Atlas.lakes) do lakes[i] = outline(lake, true) end

local function strip(layout, ring, lo, hi, color)
    local previous = ring[#ring]
    local px, py = layout:point(previous)
    local ax, ay = px + lo * previous.nx, py + lo * previous.ny
    local bx, by = px + hi * previous.nx, py + hi * previous.ny
    for _, point in ipairs(ring) do
        local x, y = layout:point(point)
        local cx, cy = x + lo * point.nx, y + lo * point.ny
        local dx, dy = x + hi * point.nx, y + hi * point.ny
        overlay.triangle(ax, ay, bx, by, cx, cy, color)
        overlay.triangle(cx, cy, bx, by, dx, dy, color)
        ax, ay, bx, by = cx, cy, dx, dy
    end
end

return function(layout, cell)
    local bank = cell * layout.scale * 0.75
    local shelf = math.max(4.5, bank * 0.6)
    for _, points in ipairs(layout.klint and Atlas.klint.coasts or mainland) do
        local coast = coasts[points] or outline(points, false)
        coasts[points] = coast
        strip(layout, coast, shelf, math.max(9, bank), 0x204956)
        strip(layout, coast, 0, shelf, 0x306272)
        strip(layout, coast, -bank, 0, layout.klint and 0xb5ab89 or 0xc8bc91)
    end
    if layout.klint then return end
    for _, lake in ipairs(lakes) do
        strip(layout, lake, 0, bank, 0x265666)
        strip(layout, lake, -bank, 0, 0xa2b799)
    end
end
