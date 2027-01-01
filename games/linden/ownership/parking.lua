-- E in a private car that stands still in a bay of Berth parks it. Fuel and repairs come first, as E offers them as well.
local Assistance = require("games.linden.vehicles.assistance")
local Garages = require("games.linden.ownership.garages")
local Parking = {}

local function bay(me, car)
    if not car or not car.plate or car.driver ~= me.id or car.speed ~= 0 or Assistance.prompt(car) then return end
    return Garages.bay(car)
end

function Parking.prompt(me, car)
    local lot, fits = bay(me, car)
    if not lot then return end
    return fits and "E   Bei Berth einparken   /   " .. lot.name or "Zum Einparken gerade in die Bucht stellen"
end

-- Whether E belongs to the bay. The answer arrives as a message on the phone.
function Parking.press(hud, view, car)
    local _, fits = bay(view.me, car)
    if fits then
        view.inbox.cars.parking = true
        hud:send("cars park " .. car.plate)
    end
    return fits
end

return Parking
