local Gamepad = require("games.linden.gamepad")
local Setup = require("games.linden.vehicles.dynamics.setup")

-- Remind the driver of the two keys that only matter at the wheel. The line goes once the car moves.
return function(car)
    if car.speed ~= 0 or car.spec.cycle then return end
    local nitro = Setup.read(car).parts.watts > 0
    local hand, shot = "Leertaste", "Shift"
    if Gamepad.used() then hand, shot = "A", "RB" end
    return hand .. "   Handbremse" .. (nitro and "   ·   " .. shot .. "   NOS" or "")
end
