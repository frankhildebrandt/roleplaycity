local Chassis = require("games.linden.vehicles.chassis")

-- Remote cars may lack contact data. Skip only a wheel known to be airborne.
return function(car, pitch, bank, x, z)
    local wheel = Chassis.wheel(car, x, z)
    if wheel and wheel.contact == false then return end
    return Chassis.hub(car, pitch, bank, x, z)
end
