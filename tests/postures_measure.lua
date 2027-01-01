-- Measure somebody on display for the tests of sitting and lying. "one" holds the motion, and "base" is the height of the
-- floor or the mattress in the world.
local Measure = {}
local joints = {"pelvis", "head", "hand_l", "hand_r", "foot_l", "foot_r", "calf_l", "calf_r"}

local function height(one)
    local motion = one.motion
    return ((motion.ground or 0) + motion.offset - (one.base or 0)) / motion.scale
end

-- Where the joints are on display, above the floor and in front of the seat.
function Measure.places(one)
    local pose, result, base = one.motion.pose, {}, height(one)
    for _, joint in ipairs(joints) do
        local x, y, z = pose:point(joint, pose:pivot(joint))
        result[joint] = {x, y + base, z}
    end
    return result
end

local function distance(a, b)
    return math.sqrt((a[1] - b[1])^2 + (a[2] - b[2])^2 + (a[3] - b[3])^2)
end

function Measure.furthest(a, b)
    local most, which = 0, nil
    for joint, place in pairs(a) do
        local way = distance(place, b[joint])
        if way > most then most, which = way, joint end
    end
    return most, which
end

-- The lowest point of both soles above the floor.
function Measure.soles(one)
    local pose, motion, lowest, base = one.motion.pose, one.motion, math.huge, height(one)
    for side, joint in ipairs({"foot_l", "foot_r"}) do
        local x, _, z = pose:pivot(joint)
        for _, way in ipairs({0.04, -motion.gait.feet[side].front}) do
            local _, y = pose:point(joint, x, 0, z + way)
            lowest = math.min(lowest, y + base)
        end
    end
    return lowest
end

-- A change is never faster than a calm reach, and no foot sinks deeper than "sink" on the way.
function Measure.smooth(label, sink)
    local past
    return function(one)
        local now = Measure.places(one)
        if past then
            local way, joint = Measure.furthest(now, past)
            assert(way < 0.06, ("%s: %s jumps %.3f m"):format(label, joint or "", way))
        end
        local sole = Measure.soles(one)
        assert(sole > -(sink or 0.005), ("%s: a foot sinks %.3f m"):format(label, sole))
        past = now
    end
end

return Measure
