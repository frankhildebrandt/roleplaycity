local Chassis = require("games.linden.vehicles.chassis")
local Rotation = require("games.linden.character.animation.rotation")
local angle = Chassis.angle
local Pose = {}

-- Reuse the last sample on the sender and keep exact build-plan values on the client.
function Pose.copy(p, into)
    local copy = into or {}
    copy.x, copy.y, copy.z = p.x, p.y, p.z
    if p.yaw then
        copy.gear, copy.rpm, copy.burning = p.gear or 0, p.rpm or 0, p.burning or false
        copy.braking, copy.signal = p.braking or false, p.signal or 0
        copy.off, copy.locked = p.off or false, p.locked or false
        copy.yaw, copy.speed, copy.steer, copy.wheel, copy.driver = p.yaw, p.speed, p.steer, p.wheel, p.driver
        copy.tumbling, copy.pitch, copy.roll = p.tumbling, p.pitch, p.roll
    else
        copy.qx, copy.qy, copy.qz, copy.qw = p.qx, p.qy, p.qz, p.qw
        copy.held, copy.asleep = p.held, p.asleep
    end
    return copy
end

-- The faster a vehicle, the farther it gets between two samples. Allow for several lost ones.
function Pose.jump(p, last)
    local speed = math.max(math.abs(p.speed or 0), math.abs(last.speed or 0))
    return (p.x - last.x)^2 + (p.y - last.y)^2 + (p.z - last.z)^2 > (4 + 0.4 * speed)^2
end

-- Compare sleeping bodies too, since they can be moved directly between samples.
function Pose.same(p, last)
    if p.x ~= last.x or p.y ~= last.y or p.z ~= last.z then return false end
    if p.yaw then
        return p.yaw == last.yaw and p.speed == last.speed and p.steer == last.steer
            and p.wheel == last.wheel and p.driver == last.driver
            and p.tumbling == last.tumbling and p.pitch == last.pitch and p.roll == last.roll
            and (p.gear or 0) == last.gear and (p.burning or false) == last.burning and (p.rpm or 0) == last.rpm
            and (p.braking or false) == last.braking and (p.signal or 0) == last.signal
            and (p.off or false) == last.off and (p.locked or false) == last.locked
    end
    return p.asleep == last.asleep and p.held == last.held and p.qx == last.qx
        and p.qy == last.qy and p.qz == last.qz and p.qw == last.qw
end

local function mix(a, b, t)
    return a + (b - a) * t
end

-- Choose the nearer quaternion sign once and keep it through the final frame.
function Pose.align(p, target)
    if p.yaw then return end
    local dot = p.qx*target.qx + p.qy*target.qy + p.qz*target.qz + p.qw*target.qw
    if dot < 0 then
        target.qx, target.qy, target.qz, target.qw = -target.qx, -target.qy, -target.qz, -target.qw
    end
end

local function rotation(p, target, t)
    local x, y = mix(p.qx, target.qx, t), mix(p.qy, target.qy, t)
    local z, w = mix(p.qz, target.qz, t), mix(p.qw, target.qw, t)
    local norm = math.sqrt(x*x + y*y + z*z + w*w)
    return x / norm, y / norm, z / norm, w / norm
end

-- Recover whole turns lost between packets using travel along the car's forward axis.
local function roll(p, target, heading)
    local dx, dz = target.x - p.x, target.z - p.z
    local expected = (dx * math.sin(heading) + dz * math.cos(heading)) / (p.spec or Chassis).radius
    return expected + angle(target.wheel - p.wheel - expected)
end

local from, to = Rotation.new(), Rotation.new()

-- Blend the whole orientation, since a car that rolls over its nose turns its heading around at once. Back on its
-- wheels it lies on the road again.
local function tilt(p, target, t)
    if not p.tumbling and not target.tumbling then return false end
    if t >= 1 then
        p.tumbling, p.pitch, p.roll, p.yaw = target.tumbling, target.pitch, target.roll, target.yaw
    else
        Rotation.euler(from, p.pitch or 0, p.yaw, p.roll or 0)
        Rotation.mix(from, Rotation.euler(to, target.pitch or 0, target.yaw, target.roll or 0), t)
        p.tumbling, p.pitch, p.yaw, p.roll = true, Rotation.angles(from)
    end
    p.x, p.y, p.z = mix(p.x, target.x, t), mix(p.y, target.y, t), mix(p.z, target.z, t)
    p.speed, p.steer, p.driver = target.speed, target.steer, target.driver
    p.wheel, p.burning, p.gear, p.rpm = target.wheel or p.wheel, false, 0, target.rpm or 0
    p.braking, p.signal, p.off, p.locked = target.braking, target.signal, target.off, target.locked
    return true
end

-- Exact endpoints avoid residual drift and restore the original build plan on reconnect.
function Pose.apply(world, p, target, t)
    if p.yaw and tilt(p, target, t) then return end
    local x, y, z = target.x, target.y, target.z
    if t < 1 then
        x, y, z = mix(p.x, x, t), mix(p.y, y, t), mix(p.z, z, t)
    end
    if p.yaw then
        local turn = angle(target.yaw - p.yaw)
        if p.spec and p.spec.crank then
            p.crank = angle(p.crank + roll(p, target, p.yaw + turn/2) * t / 2.5)
        end
        if t < 1 then
            p.wheel = angle(p.wheel + roll(p, target, p.yaw + turn/2) * t)
            p.yaw = angle(p.yaw + turn * t)
            p.speed, p.steer = mix(p.speed, target.speed, t), mix(p.steer, target.steer, t)
        else
            p.yaw, p.wheel, p.speed, p.steer = target.yaw, target.wheel, target.speed, target.steer
        end
        p.burning, p.gear, p.rpm = target.burning, target.gear or 0, mix(p.rpm or 0, target.rpm or 0, t)
        p.x, p.y, p.z, p.driver = x, y, z, target.driver
        p.braking, p.signal, p.off, p.locked = target.braking, target.signal, target.off, target.locked
    else
        local a, b, c, d = target.qx, target.qy, target.qz, target.qw
        if t < 1 then a, b, c, d = rotation(p, target, t) end
        world.dynamic:set(p.id, x, y, z, a, b, c, d, target.held, target.asleep)
    end
end

return Pose
