local Fleet = require("games.linden.admin.fleet")
local Faults = require("engine.faults")
local heading = require("engine.bounds").heading
local Pose = require("games.linden.replication.pose")
local profiles = require("games.linden.vehicles.power.profiles")
-- What the motion of a car or a piece of furniture may say. The sender and the receiver ask the same functions, since
-- one refused row costs everybody in sight the whole packet.
local Bounds = {owner = 128, elevation = 1024, speed = 105, steer = 0.62}
local abs, sqrt, pi = math.abs, math.sqrt, math.pi
-- Half a turn is the largest whole step of an angle on the network, apart from the last bits.
local turn = pi + 1e-6

function Bounds.engine(id, kind)
    return profiles[Fleet.extra(id) and Fleet.kind(id) or kind or 1]
end

function Bounds.edge(world)
    return world.grid and world.grid.edge or 24600
end

local function owned(owner)
    return not owner or owner >= 1 and owner <= Bounds.owner
end

-- Every comparison fails for a value that is not a number.
function Bounds.place(p, edge)
    return abs(p.x) <= edge and abs(p.z) <= edge and abs(p.y) <= Bounds.elevation
end

-- The receiver allows the revolutions some slack, as they arrive rounded.
function Bounds.car(p, spec, edge, slack)
    local gear, rpm, signal = p.gear or 0, p.rpm or 0, p.signal or 0
    if not (Bounds.place(p, edge) and owned(p.driver) and abs(p.yaw) <= turn and abs(p.speed) <= Bounds.speed) then
        return false
    end
    if not (gear >= -1 and gear <= spec.gears and rpm >= 0 and rpm <= spec.redline + (slack or 0)) then return false end
    if not (signal >= 0 and signal <= 3) then return false end
    if p.tumbling then return abs(p.pitch) <= turn and abs(p.roll) <= turn end
    return abs(p.steer) <= Bounds.steer and abs(p.wheel) <= turn
end

function Bounds.body(p, edge)
    local norm = p.qx^2 + p.qy^2 + p.qz^2 + p.qw^2
    return Bounds.place(p, edge) and owned(p.held) and abs(norm - 1) <= 1e-4
end

-- Keep a finite value within its limits. Anything else falls back to what was sent last.
local function clamp(value, last, low, high)
    if type(value) ~= "number" or value - value ~= 0 then value = last or 0 end
    return math.max(low, math.min(high, value))
end

local function angle(value, last)
    if type(value) ~= "number" or value - value ~= 0 then value = last or 0 end
    return abs(value) <= pi and value or heading(value)
end

local function car(p, last, spec)
    p.yaw, p.speed = angle(p.yaw, last.yaw), clamp(p.speed, last.speed, -Bounds.speed, Bounds.speed)
    p.gear, p.rpm = clamp(p.gear, last.gear, -1, spec.gears), clamp(p.rpm, last.rpm, 0, spec.redline)
    p.signal = clamp(p.signal, last.signal, 0, 3)
    p.steer, p.wheel = clamp(p.steer, last.steer, -Bounds.steer, Bounds.steer), angle(p.wheel, last.wheel)
    if p.tumbling then p.pitch, p.roll = angle(p.pitch, last.pitch), angle(p.roll, last.roll) end
end

local axes = {"qx", "qy", "qz", "qw"}

local function body(p, last)
    local norm = sqrt(p.qx^2 + p.qy^2 + p.qz^2 + p.qw^2)
    local sound = norm > 0 and norm < math.huge
    for _, key in ipairs(axes) do p[key] = sound and p[key] / norm or last[key] end
end

-- Mend a copy of a pose and report each field that had to change. The last one sent was within all limits.
local function mend(object, last, edge)
    local before, copy = Pose.copy(object), Pose.copy(object)
    for _, key in ipairs({"x", "z"}) do copy[key] = clamp(copy[key], last[key], -edge, edge) end
    copy.y = clamp(copy.y, last.y, -Bounds.elevation, Bounds.elevation)
    if not owned(copy.driver) then copy.driver = nil end
    if not owned(copy.held) then copy.held = nil end
    if object.yaw then car(copy, last, Bounds.engine(object.id, object.kind)) else body(copy, last) end
    for key, value in pairs(before) do
        if copy[key] ~= value then Faults.tell(object, (object.yaw and "car " or "object ") .. object.id, key, value) end
    end
    copy.id = object.id
    return copy
end

-- The pose of an object as every receiver accepts it, which is nearly always the object itself.
function Bounds.sound(p, last, edge)
    local valid
    if p.yaw then valid = Bounds.car(p, Bounds.engine(p.id, p.kind), edge) else valid = Bounds.body(p, edge) end
    return valid and p or mend(p, last or {}, edge)
end

return Bounds
