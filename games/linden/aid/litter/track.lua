-- Where a stretcher stands: in the rail of its ambulance, on the way out of it or back in, in front of somebody who pushes
-- it, or on its own. Both ends work this out from the same few numbers.
local Chassis = require("games.linden.vehicles.chassis")
local Levels = require("games.linden.levels")
local Mesh = require("games.linden.aid.litter.mesh")
local slope = require("games.linden.vehicles.slope")
-- The pusher walks this far behind the middle. Getting it in or out takes some seconds, the doors open first.
local Track = {lead = 1.5, seconds = 2.4, doors = 0.55, half = Mesh.length / 2}
local sin, cos, pi, max, min = math.sin, math.cos, math.pi, math.max, math.min

local function ease(t)
    t = max(0, min(1, t))
    return t*t*(3 - 2*t)
end

-- The place behind the open doors, in the frame of the car.
function Track.behind(spec)
    return spec.litter.x, spec.halfLength + 0.4 + Track.half
end

-- How far the stretcher is out of the car after some seconds of the way out or in.
function Track.share(stage, time)
    if stage == "car" then return 0 end
    local t = ease((time - Track.doors) / (Track.seconds - Track.doors))
    return stage == "out" and t or 1 - t
end

-- It rolls level until only its head rests on the floor of the car, then the legs reach the road.
local function rail(car, fleet, share)
    local spec = car.spec
    local x, last = Track.behind(spec)
    local z = spec.litter.z + (last - spec.litter.z) * share
    local pitch, roll = slope(fleet, car)
    local u, y, v = Chassis.mount(car, pitch, roll, x, spec.floorY, z)
    local sunk = ease((z - (last - 0.62)) / 0.62)
    if sunk > 0 then
        y = y + (fleet.world:height(u, v) - y) * sunk
        pitch, roll = pitch * (1 - sunk), roll * (1 - sunk)
    end
    return u, y, v, car.yaw, pitch, roll
end

-- Follow the ground below both ends.
local function ground(world, litter, x, z, yaw, floor)
    local layer = Levels.view(world, floor)
    local a, b = sin(yaw) * 0.72, cos(yaw) * 0.72
    local head, foot = layer:height(x - a, z - b), layer:height(x + a, z + b)
    litter.x, litter.y, litter.z, litter.yaw, litter.floor = x, (head + foot) / 2, z, yaw, floor
    litter.pitch, litter.roll = math.atan((head - foot) / 1.44), 0
end

function Track.pushed(pusher)
    return pusher.x - sin(pusher.yaw) * Track.lead, pusher.z - cos(pusher.yaw) * Track.lead, pusher.yaw
end

-- Where somebody has to stand to push a stretcher away from its place.
function Track.grip(litter)
    return litter.x + sin(litter.yaw) * Track.lead, litter.z + cos(litter.yaw) * Track.lead
end

-- Bring the pose up to date. Return false while it cannot be known, such as far away from the one who pushes.
function Track.place(world, litter, pusher, time)
    local stage = litter.stage
    if stage == "free" then
        ground(world, litter, litter.x, litter.z, litter.yaw, litter.floor or 0)
    elseif stage == "push" then
        if not pusher then return false end
        local x, z, yaw = Track.pushed(pusher)
        ground(world, litter, x, z, yaw, pusher.state.floor or 0)
    else
        local car = world.vehicles.list[litter.car]
        if not car or not car.spec.litter then return false end
        local share = Track.share(stage, time)
        local x, y, z, yaw, pitch, roll = rail(car, world.vehicles, share)
        -- On the way in it first lines up with the car.
        local from, t = litter.from, ease(time / 0.7)
        if stage == "in" and from and t < 1 then
            x, z = from.x + (x - from.x) * t, from.z + (z - from.z) * t
            yaw = from.yaw + ((yaw - from.yaw + pi) % (2*pi) - pi) * t
        end
        litter.x, litter.y, litter.z, litter.yaw, litter.pitch, litter.roll = x, y, z, yaw, pitch, roll
        litter.floor = stage == "car" and litter.floor or 0
    end
    return true
end

return Track
