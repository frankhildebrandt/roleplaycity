local Levels = require("games.linden.levels")
-- Which of the bags on the ground a person gets hold of. Client and server ask the same question.
local Reach = {distance = 1.9}
local sin, cos, sqrt = math.sin, math.cos, math.sqrt
-- Within this cosine something lies in front of the person.
local front = 0.6

local function visible(world, player, spot)
    local layer = Levels.view(world, spot.floor)
    local eyes = {x = player.x, z = player.z,
        y = layer:height(player.x, player.z) + (player.state.sitting and 1.18 or 1.57)}
    return layer:trace(eyes, {x = spot.x, y = layer:height(spot.x, spot.z) + 0.25, z = spot.z}) == 1
end

-- The distance to a bag on the same floor in plain sight, or nothing.
function Reach.to(world, player, spot)
    local state = player.state
    if (state.floor or 0) ~= spot.floor or state.depth or player.wading then return end
    local distance = sqrt((spot.x - player.x)^2 + (spot.z - player.z)^2)
    if distance <= Reach.distance and visible(world, player, spot) then return distance end
end

-- All bags within reach, the closest first.
function Reach.all(world, player, spots)
    local found = {}
    for key, spot in pairs(spots) do
        local distance = Reach.to(world, player, spot)
        if distance then found[#found+1] = {key = key, spot = spot, distance = distance} end
    end
    table.sort(found, function(a, b)
        if a.distance ~= b.distance then return a.distance < b.distance end
        return a.key < b.key
    end)
    return found
end

-- The closest bag the person faces. One right at the feet needs no particular direction.
function Reach.facing(world, player, spots)
    for _, item in ipairs(Reach.all(world, player, spots)) do
        local ahead = -sin(player.yaw)*(item.spot.x - player.x) - cos(player.yaw)*(item.spot.z - player.z)
        if item.distance < 0.4 or ahead > front*item.distance then return item end
    end
end

return Reach
