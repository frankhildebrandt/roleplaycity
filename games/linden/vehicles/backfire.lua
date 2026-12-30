local Power = require("games.linden.vehicles.power")
local Setup = require("games.linden.vehicles.dynamics.setup")

-- A loud exhaust bangs when the gearbox shifts up under load. Each observer keeps its own track of a car.
return function(track, car)
    local gear, rpm = car.gear or 0, car.rpm or 0
    local before, turns = track.gear or gear, track.rpm or 0
    track.gear, track.rpm = gear, rpm
    if gear <= before or car.spec.cycle or turns <= 0.72 * Power.spec(car).redline then return false end
    return Setup.read(car).parts.loud >= 0.2
end
