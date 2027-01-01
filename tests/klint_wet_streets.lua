-- Wet streets keep their mirror image while somebody walks past kerbs and along the harbour. Ramps have none.
local Scenery = require("games.linden.scenery")
local rain = {weather = {0.9, 0.45, 0.1, 0.8}}

local function walk(world, from, to, check)
    for i = 0, 200 do
        local x, z = from[1] + (to[1] - from[1]) * i / 200, from[2] + (to[2] - from[2]) * i / 200
        check(Scenery.reflection(world, {x = x, z = z}, rain), x, z)
    end
end

local function mirrored(plane, x, z)
    assert(plane and math.abs(plane) < 0.06, ("The wet street at %.1f, %.1f lost its mirror image"):format(x, z))
end

return function(world)
    walk(world, {1053, 12303}, {1013, 12259}, mirrored)
    walk(world, {690, 12200}, {706, 12200}, mirrored)
    assert(not Scenery.reflection(world, {x = 645, z = 12000}, rain), "A ramp cannot mirror as level water")
    assert(not Scenery.reflection(world, {x = 1050, z = 12300}, {weather = {0.2, 0, 0, 0}}), "A dry street needs no image")
    print("PASS klint_wet_streets")
end
