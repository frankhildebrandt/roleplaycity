local Lanes = require("games.linden.island.lanes")
local offsets = {}

-- Put the first visitors opposite the door. Expand in square rings for larger parties.
for _, z in ipairs({-0.5, 0.5, -1.5, 1.5}) do
    for _, x in ipairs({-0.5, 0.5, -1.5, 1.5}) do
        offsets[#offsets + 1] = {x, z}
    end
end
for ring = 2.5, 10.5 do
    for a = -ring, ring - 1 do
        offsets[#offsets + 1] = {a, ring}
        offsets[#offsets + 1] = {ring, -a}
        offsets[#offsets + 1] = {-a, -ring}
        offsets[#offsets + 1] = {-ring, a}
    end
end

local function free(players, player, x, z, radius)
    for _, other in pairs(players or {}) do
        if other ~= player and (other.state.floor or 0) == 0
            and (other.x - x)^2 + (other.z - z)^2 < (2 * radius)^2 then return false end
    end
    return true
end

-- Gathering points can be on footpaths. Keep people clear of through traffic.
local function safe(target, x, z, radius)
    if target.gathering then return Lanes.nearest(x, z, true) > radius end
    return not target.origin or Lanes.nearest(x, z) > radius
end

-- Keep the door, pavement and player spacing valid after a rotation or a change to the map.
-- On narrow pavements a large group's outer rings may reach behind a fixed facade.
return function(world, target, player, players, radius)
    -- Narrow pavements may supply their own offsets in metres, still subject to the same clearance tests.
    local slots = target.arrivalOffsets or offsets
    local step = target.arrivalOffsets and 1 or target.gathering and 0.70 or target.origin and 0.76 or 0.95
    local c, s = step, 0
    if target.origin then c, s = math.cos(target.yaw) * step, math.sin(target.yaw) * step end
    local start = player.id <= 16 and player.id or 1
    for i = 0, #slots - 1 do
        local offset = slots[(start + i - 1) % #slots + 1]
        if not target.origin and i == 0 and player.id <= 16 then
            offset = {(player.id - 1) % 4 - 1.5, math.floor((player.id - 1) / 4) - 1.5}
        end
        local x = target.x + c * offset[1] - s * offset[2]
        local z = target.z + s * offset[1] + c * offset[2]
        local outside = not target.fixed or target.distance + step * offset[2] > 0
        local close = not target.limit or (x-target.x)^2 + (z-target.z)^2 <= target.limit^2
        if close and outside and free(players, player, x, z, radius) and not world:blocked(x, z, radius)
            and not (world.vehicles and world.vehicles:blocked(x, z, radius))
            and not (world.occupants and world.occupants:occupied(player, x, z, world:height(x, z), radius))
            and safe(target, x, z, radius) then return x, z end
    end
end
