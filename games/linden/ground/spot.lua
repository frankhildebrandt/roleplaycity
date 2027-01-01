local Levels = require("games.linden.levels")
-- Where a bag comes to lie: on the floor in front of its owner, otherwise right at the feet.
local radius, apart = 0.2, 0.45
local distances, turns = {0.75, 0.55, 1}, {0, 0.6, -0.6, 1.2, -1.2}

local function round(n)
    return math.floor(n*100 + 0.5) / 100
end

local function clear(spots, x, z, floor)
    for _, spot in pairs(spots) do
        if spot.floor == floor and (spot.x-x)^2 + (spot.z-z)^2 < apart^2 then return false end
    end
    return true
end

-- Neither a wall, a ledge nor a car may separate the bag from the person.
local function free(layer, x, z, from, foot, floor)
    local y = layer:height(x, z)
    return math.abs(y - foot) < 0.25 and not layer:blocked(x, z, radius)
        and not (floor == 0 and layer.vehicles and layer.vehicles:blocked(x, z, radius))
        and layer:trace(from, {x = x, y = y + 0.25, z = z}) == 1
end

return function(world, player, spots)
    local floor = player.state.floor or 0
    local layer = Levels.view(world, floor)
    local foot = layer:height(player.x, player.z)
    local from = {x = player.x, y = foot + 1, z = player.z}
    for _, distance in ipairs(distances) do
        for _, turn in ipairs(turns) do
            local yaw = player.yaw + turn
            local x, z = round(player.x - math.sin(yaw)*distance), round(player.z - math.cos(yaw)*distance)
            if clear(spots, x, z, floor) and free(layer, x, z, from, foot, floor) then
                return {x = x, z = z, yaw = round(player.yaw), floor = floor}
            end
        end
    end
    local feet = player.state.sitting and player.standing or player
    return {x = round(feet.x), z = round(feet.z), yaw = round(player.yaw), floor = floor}
end
