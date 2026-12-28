local Terrain = require("games.linden.island.terrain")
local Buildings = require("games.linden.island.buildings")
local Beacon = {period = 14, range = 620, sight = 4200}

local tower
for _, plan in ipairs(Buildings) do
    if plan.kind == "lighthouse" then tower = plan end
end

-- Every client reads the same clock, so all players see the beam pass at the same moment.
function Beacon.angle(seconds)
    return (seconds % Beacon.period) / Beacon.period * 2 * math.pi
end

-- Two opposite beams turn above the cape. Sea air shows them even in a clear night.
function Beacon.light(renderer, player, climate)
    if climate.lamps <= 0 or (player.x - tower.x)^2 + (player.z - tower.z)^2 > Beacon.sight^2 then return end
    local y = Terrain.height(tower.x, tower.z) + 0.89 * tower.h
    local angle = Beacon.angle(climate.seconds)
    for side = -1, 1, 2 do
        local dx, dz = side * math.sin(angle), side * math.cos(angle)
        renderer:beam(tower.x, y, tower.z, dx, -0.012, dz, Beacon.range, 0.9985, 0xffdc94, 15 * climate.lamps, 0.35)
    end
end

return Beacon
