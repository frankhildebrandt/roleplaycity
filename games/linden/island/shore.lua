local Klint = require("games.linden.klint.plan")
local Atlas = require("games.linden.island.atlas")
local inlet = require("games.linden.places.marsh.inlet")
local Buckets = require("engine.world.buckets")
local floor, min, max = math.floor, math.min, math.max
local band, radius = 96, 220
local coasts, scan, empty = Buckets.new(band), {}, {}

local function outline(points)
    local a = points[#points]
    for _, b in ipairs(points) do
        local dx, dz = b.x - a.x, b.z - a.z
        local edge = {x = a.x, z = a.z, dx = dx, dz = dz, scale = 1 / (dx * dx + dz * dz)}
        local low, high = min(a.z, b.z), max(a.z, b.z)
        for j = floor(low / band), floor(high / band) do
            local list = scan[j] or {}
            list[#list + 1] = edge
            scan[j] = list
        end
        coasts:add(edge, min(a.x, b.x) - radius, low - radius, max(a.x, b.x) + radius, high + radius)
        a = b
    end
end
outline(Atlas.coast)
for _, lake in ipairs(Atlas.lakes) do outline(lake) end

-- Even/odd crossing also cuts inlets and lake shores out of the land mass.
return function(x, z)
    if z > 10000 then return Klint.shore(x, z) end
    -- Even beyond the last crossing band, nearby edges still shape the seabed and waves.
    local lines = scan[floor(z / band)] or empty
    if x < Atlas.bounds.left or x > Atlas.bounds.right then return -radius end
    local land = false
    for i = 1, #lines do
        local l = lines[i]
        if (z < l.z) ~= (z < l.z + l.dz) and x < l.x + (z - l.z) * l.dx / l.dz then
            land = not land
        end
    end
    local distance = radius * radius
    local edges = coasts:at(x, z)
    if edges then
        for i = 1, #edges do
            local l = edges[i]
            local dx, dz = x - l.x, z - l.z
            local t = min(1, max(0, (dx * l.dx + dz * l.dz) * l.scale))
            local u, v = dx - t * l.dx, dz - t * l.dz
            distance = min(distance, u * u + v * v)
        end
    end
    return inlet(x, z, (land and 1 or -1) * math.sqrt(distance))
end
