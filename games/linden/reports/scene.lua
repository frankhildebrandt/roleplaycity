-- Where something happened and who was involved, as the server sees it. Nothing here comes from a client.
local Scene = {}

-- The height of the feet, or of the vehicle somebody sits in.
local function height(world, player)
    local car = player.state.car and world.vehicles.list[player.state.car]
    return car and car.y or world.groundHeight(player, player.x, player.z)
end

-- The straight distance, so that somebody two storeys above is further away than somebody at the same table.
function Scene.distance(world, one, other)
    return math.sqrt((one.x - other.x)^2 + (one.z - other.z)^2 + (height(world, one) - height(world, other))^2)
end

function Scene.person(player, distance)
    return {account = player.name, figure = player.characterName, distance = distance}
end

-- Add the place of a person to an event.
function Scene.at(sim, player, event)
    event.place = (player.z > 10000 and "Klint" or "Lindenholm") .. " · " .. sim.game.location(sim.world, player)
    event.x, event.y, event.z = player.x, height(sim.world, player), player.z
    return event
end

-- Everybody within this distance, the closest first.
function Scene.around(sim, player, radius)
    local list = {}
    sim.interest:near(player, radius, function(other)
        if other == player or not other.created then return end
        local distance = Scene.distance(sim.world, player, other)
        if distance <= radius then list[#list + 1] = Scene.person(other, distance) end
    end)
    table.sort(list, function(a, b) return a.distance < b.distance end)
    return list
end

return Scene
