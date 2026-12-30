local Setup = require("games.linden.vehicles.dynamics.setup")
local Steering = require("games.linden.vehicles.dynamics.steering")

-- The largest wheel angle the car accepts at its present speed, which turns a wanted angle into a key position.
return function(car)
    return Steering.lock(Setup.read(car), math.max(0, car.speed))
end
