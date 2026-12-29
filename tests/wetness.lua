local Wetness = require("games.linden.character.wetness")
local roof = {x = 0, z = 0, w = 3, d = 3, y = 2.4, h = 0.1}
local cell = {shops = {}, solids = {}}
local environment = {seconds = 0, weather = {1, 1, 0, 1}}
local world = {grid = {at = function() return cell end}, height = function() return 0 end,
               environment = environment, open = {}}

local function figure(state)
    return {x = 0, z = 0, state = state or {}}, {height = 1.65}
end

-- Advance in steps of a tenth of a second and return the wetness at the end.
local function pass(actor, motion, from, seconds)
    for i = 0, seconds * 10 do Wetness.advance(actor, motion, world, from + i / 10) end
    return actor.wetness.amount
end

-- Whoever comes into view in the rain is wet already. Under a roof, in a car and in dry weather nobody is.
local actor, motion = figure()
assert(pass(actor, motion, 0, 0) == 1)
cell.solids[1] = roof
local sheltered, inside = figure()
assert(pass(sheltered, inside, 0, 60) == 0)

-- A doorway changes nothing at once. The figure dries within the given time.
local before = actor.wetness.amount
assert(before - pass(actor, motion, 0.1, 1) < 0.02)
local half = pass(actor, motion, 1.2, Wetness.drying / 2)
assert(half > 0.4 and half < 0.6)
assert(pass(actor, motion, 200, Wetness.drying) == 0)

-- Rain soaks the dry figure step by step, a drizzle never completely.
cell.solids[1] = nil
half = pass(sheltered, inside, 60.1, Wetness.soaking / 2)
assert(half > 0.4 and half < 0.6)
assert(pass(sheltered, inside, 82.8, Wetness.soaking) == 1)
environment.weather[2] = 0.3
local drizzle, light = figure()
drizzle.wetness = {amount = 0, time = 0}
local damp = pass(drizzle, light, 0, 600)
assert(math.abs(damp - 0.3) < 0.001)
environment.weather[2] = 1
local driver, seat = figure({car = 1})
assert(pass(driver, seat, 0, 60) == 0)

-- Water soaks at once, even in the sun, and the sun dries the swimmer again.
environment.weather[2] = 0
local swimmer, stroke = figure({depth = 1})
assert(pass(swimmer, stroke, 0, 0) == 1)
swimmer.state.depth = nil
local ashore = pass(swimmer, stroke, 0.1, 10)
assert(ashore > 0.9 and ashore < 1)

-- The fitting room has no weather.
local model, stand = figure()
Wetness.advance(model, stand, nil, 0)
assert(model.wetness.amount == 0)
print("Rain and water soak a figure, a roof dries it slowly, and a car keeps it dry")
