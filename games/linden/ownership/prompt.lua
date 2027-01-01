-- After a handover: the plate of the car and how far away it stands. At the counter of a dealer or the machine of a car
-- park: the key that opens it.
local Garages = require("games.linden.ownership.garages")
local Lots = require("games.linden.berth.lots")
local hint = require("games.linden.ui.hint")

local function route(me, car)
    local distance = math.sqrt((car.x - me.x)^2 + (car.z - me.z)^2)
    if distance > 4 then return ("%s   ·   %s   /   %d m"):format(car.plate, car.spec.name, distance) end
end

local function guidance(view)
    local me, cars, world = view.me, view.inbox and view.inbox.cars, view.world
    if not me or not me.state or not cars or me.state.car then return end
    local car = cars:awaited(world and world.vehicles)
    if car then return route(me, car) end
    local place = Garages.at(me)
    return place and "E   ·   " .. (Lots[place.id] and "Berth   /   " or "") .. place.name
end

return function(view, fonts)
    local text = guidance(view)
    if text then hint(fonts.bold, text, 64) end
    return text ~= nil
end
