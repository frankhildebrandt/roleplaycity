-- Whether somebody is close enough to work on a car. Server and tablet ask the same question.
local Levels = require("games.linden.levels")
local Reach = {metres = 3}

function Reach.near(world, player, car)
    if player.state.car then return player.state.car == car.id end
    local range = car.spec.extent + Reach.metres
    if (car.x - player.x)^2 + (car.z - player.z)^2 > range^2 then return false end
    return math.abs(Levels.view(world, player.state.floor or 0):height(player.x, player.z) - car.y) < 2
end

-- All cars within reach, the closest first.
function Reach.list(world, player)
    local list = {}
    for _, car in pairs(world.vehicles.list) do
        if Reach.near(world, player, car) then list[#list + 1] = car end
    end
    local function distance(car) return (car.x - player.x)^2 + (car.z - player.z)^2 end
    table.sort(list, function(a, b) return distance(a) < distance(b) end)
    return list
end

function Reach.still(car)
    return car.speed == 0 and not car.tumbling and not car.righting
end

return Reach
