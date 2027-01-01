-- At the counter of a dealer: the key that opens it. After a handover: the plate of the car and how far away it stands.
local Dealers = require("games.linden.ownership.dealers")
local hint = require("games.linden.ui.hint")

local function guidance(view)
    local me, cars, world = view.me, view.inbox and view.inbox.cars, view.world
    if not me or not me.state or not cars or me.state.car then return end
    local dealer = Dealers.at(me)
    if dealer then return "E   ·   " .. dealer.name end
    local car = cars:awaited(world and world.vehicles)
    if not car then return end
    local distance = math.sqrt((car.x - me.x)^2 + (car.z - me.z)^2)
    if distance > 4 then return ("%s   ·   %s   /   %d m"):format(car.plate, car.spec.name, distance) end
end

return function(view, fonts)
    local text = guidance(view)
    if text then hint(fonts.bold, text, 64) end
    return text ~= nil
end
