local Atlas = require("games.linden.island.atlas")
local shore = require("games.linden.island.shore")
local min, max, floor, sqrt = math.min, math.max, math.floor, math.sqrt
local spacing, reach, rays, calm = 64, 900, 12, 0.09
local lattice = {}

local function fade(low, high, value)
    local t = min(1, max(0, (value - low) / (high - low)))
    return t * t * (3 - 2 * t)
end

local lakes = {}
for i, points in ipairs(Atlas.lakes) do
    local box = {left = math.huge, right = -math.huge, top = math.huge, bottom = -math.huge}
    for _, p in ipairs(points) do
        box.left, box.right = min(box.left, p.x), max(box.right, p.x)
        box.top, box.bottom = min(box.top, p.z), max(box.bottom, p.z)
    end
    lakes[i] = box
end

local function inland(x, z)
    for _, box in ipairs(lakes) do
        if x > box.left - 60 and x < box.right + 60 and z > box.top - 60 and z < box.bottom + 60 then return true end
    end
end

-- Walk out from the beach first, so a lattice point on land describes the water in front of it.
local function launch(x, z)
    local distance = shore(x, z)
    if distance < -30 then return x, z end
    local dx, dz = shore(x + 4, z) - shore(x - 4, z), shore(x, z + 4) - shore(x, z - 4)
    local scale = (distance + 30) / max(0.01, sqrt(dx * dx + dz * dz))
    return x - dx * scale, z - dz * scale
end

-- Average stretch of open water in all directions. A straight coast faces the sea with half of them.
local function fetch(x, z)
    local sum = 0
    for i = 1, rays do
        local angle = i * 2 * math.pi / rays
        local dx, dz, along = math.cos(angle), math.sin(angle), 0
        while along < reach do
            local distance = shore(x + along * dx, z + along * dz)
            if distance > 0 then break end
            along = along + max(24, -distance)
        end
        sum = sum + min(reach, along)
    end
    return sum / (rays * reach)
end

local function harbour(x, z)
    local open = 1
    for _, port in ipairs(Atlas.ports) do
        open = min(open, fade(80, 260, sqrt((x - port.x)^2 + (z - port.z)^2)))
    end
    return open
end

local function vertex(i, j)
    local key = i * 4096 + j
    local value = lattice[key]
    if not value then
        local x, z = i * spacing, j * spacing
        if inland(x, z) then
            value = calm
        else
            value = calm + (1 - calm) * fade(0.20, 0.44, fetch(launch(x, z)))
        end
        lattice[key] = value
    end
    return value
end

-- How much of the ocean's waves reaches a place: one on the open coast, almost none in harbours and lakes.
return function(x, z)
    local u, v = x / spacing, z / spacing
    local i, j = floor(u), floor(v)
    u, v = u - i, v - j
    local near = vertex(i, j) * (1 - u) + vertex(i + 1, j) * u
    local far = vertex(i, j + 1) * (1 - u) + vertex(i + 1, j + 1) * u
    return max(calm, (near * (1 - v) + far * v) * harbour(x, z))
end
