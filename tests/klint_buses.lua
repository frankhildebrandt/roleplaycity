local Chassis = require("games.linden.vehicles.chassis")
local Game = require("games.linden")
local bus = require("games.linden.vehicles.transit.bus")
local routes = require("games.linden.klint.transit.routes")
local Stage = require("games.linden.vehicles.workshop.stage")

-- Approach the front passenger door with no team role, then drive off with all other bays occupied.
return function(world, car)
    local spec = car.spec
    assert(spec == bus and not car.keeper and not car.temporary)
    local line = assert(routes.lines[tonumber(car.display.number)])
    assert(car.display.name == line.name or car.display.name == line.stops.field.name)
    assert(Stage.new(car).car.display == car.display)
    local p = Game.spawn(1, "Guest")
    p.x, p.z = Chassis.point(car, spec.halfWidth+0.46, spec.seatZ)
    assert(not world:blocked(p.x, p.z, Game.radius) and not world.vehicles:blocked(p.x, p.z, Game.radius))
    assert(world.vehicles:nearest(p) == car, "Bus door " .. car.id)
    return p
end
