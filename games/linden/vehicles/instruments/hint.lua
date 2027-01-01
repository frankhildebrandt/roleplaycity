local Gamepad = require("games.linden.gamepad")
local Ignition = require("games.linden.vehicles.ignition")
local Setup = require("games.linden.vehicles.dynamics.setup")

-- Remind the driver of the keys that only matter at the wheel. The line goes once the car moves.
return function(car)
    if car.off then return "Z   Motor starten" end
    if car.speed ~= 0 or car.spec.cycle then return end
    local nitro = Setup.read(car).parts.watts > 0
    local padded = Gamepad.used()
    local text = (padded and "A" or "Leertaste") .. "   Handbremse"
    if nitro then text = text .. "   ·   " .. (padded and "RB" or "Shift") .. "   NOS" end
    if padded then return text end
    return text .. (Ignition.has(car) and "   ·   Z   Zündung" or "") .. "   ·   L   " .. (car.locked and "Aufschließen" or "Abschließen")
end
