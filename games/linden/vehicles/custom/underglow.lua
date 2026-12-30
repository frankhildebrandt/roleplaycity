local Chassis = require("games.linden.vehicles.chassis")
local Parts = require("games.linden.vehicles.tuning.parts")
local Underglow = {}
local cycle, count = 1.6, 8     -- seconds of a round and places along the edge of the floor

-- Share of the full light at each place. Breathing fades all of them, the running light chases round the car.
local patterns = {
    function() return 1 end,
    function(phase) return 0.12 + 0.88 * (0.5 - 0.5 * math.cos(2 * math.pi * phase)) end,
    function(phase, place)
        local behind = (phase - place / count) % 1
        return math.max(0.06, 1 - 2.2 * behind)
    end,
}

function Underglow.lit(car)
    return car.fit and car.fit.pulse > 0 and (car.driver or car.studio) and true or false
end

-- Four lamps hide below the floor. From outside only their light on the road shows.
local spots = {{0, -1, 0.5}, {1, 0, 2.5}, {0, 1, 4.5}, {-1, 0, 6.5}}

function Underglow.light(renderer, car, time, power)
    local spec, phase = car.spec or Chassis, (time / cycle) % 1
    local color, share = Parts.glow[car.fit.glow + 1].color, patterns[car.fit.pulse]
    local pitch, roll = car.tumbling and car.pitch or 0, car.tumbling and car.roll or 0
    for _, spot in ipairs(spots) do
        local x, y, z = Chassis.mount(car, pitch, roll, spot[1] * (spec.halfWidth - 0.22), 0.12, spot[2] * (spec.halfLength - 0.4))
        renderer:movingLight(x, y, z, 2.6, color, power * share(phase, spot[3]))
    end
end

return Underglow
