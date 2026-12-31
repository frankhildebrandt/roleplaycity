local Air = require("games.linden.vehicles.air")
local Feel = require("games.linden.vehicles.dynamics.feel")
local Parts = require("games.linden.vehicles.tuning.parts")
local Power = require("games.linden.vehicles.power")
local layouts = require("games.linden.vehicles.dynamics.layout")
local struts = require("games.linden.vehicles.suspension.setup")
local wear = require("games.linden.vehicles.damage.wear")

local nobody = {mass = 0, ahead = 0, high = 0, spin = 0}

-- The numbers one car drives with, from its model, its parts, its dents and the people in it. The centre of mass lies
-- "ahead" metres in front of the middle between the axles. Heavy passengers on the rear bench move it back and up.
local function build(car)
    local spec, engine, layout, parts = car.spec, Power.spec(car), layouts[car.kind], Parts.sum(car.fit)
    local dents = wear(car)
    local load, empty = car.load or nobody, (engine.mass + parts.mass) * (1 + parts.heft)
    local mass = empty + load.mass
    local ahead = (empty * spec.axle * (2 * layout.weight - 1) + load.ahead) / mass
    local lever = (empty * struts[car.kind].lever * (1 + parts.lever) + load.high) / mass
    local grip = layout.grip * Feel.grip * dents.grip
    return {
        code = car.code, dents = car.dents, damage = car.damage, load = car.load,
        mass = mass, inertia = empty * (spec.halfLength^2 + spec.halfWidth^2) / 3 + load.spin,
        base = 2 * spec.axle, ahead = ahead, nose = spec.axle - ahead, tail = spec.axle + ahead,
        lever = lever, track = spec.track,
        front = grip * (1 + parts.grip), rear = grip * (1 + parts.grip + parts.bite) * (1 + parts.balance), wet = parts.wet,
        drive = layout.drive, brake = spec.brake * Feel.brake * (1 + parts.brake) * empty, steer = dents.pull,
        lift = {front = layout.front + parts.front, rear = layout.rear + parts.rear},
        area = (Air.area(car) + parts.drag + dents.drag) * (1 + parts.wind),
        limit = parts.pace > 0 and parts.pace or spec.limit or math.huge,
        thrust = Feel.thrust * dents.power, parts = parts,
    }
end

local Setup = {}

function Setup.read(car)
    local setup = car.setup
    if not setup or setup.code ~= car.code or setup.dents ~= car.dents or setup.damage ~= car.damage
        or setup.load ~= car.load then
        setup = build(car)
        car.setup = setup
    end
    return setup
end

return Setup
