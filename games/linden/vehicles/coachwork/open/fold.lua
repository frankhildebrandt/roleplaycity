local ease = require("games.linden.ease")
local sin, cos = math.sin, math.cos
-- How the soft top moves, from 0 closed to 1 stowed. Its rear bow lifts off the lid, which opens below it. The bows
-- turn back into the box, the middle stays level on top of them and the front folds over it. Then the lid closes.
-- Places are {height, Z}, and a positive angle lifts what lies before a hinge.
local Fold = {}

local function turn(hinge, angle, p)
    local h, z = p[1]-hinge[1], p[2]-hinge[2]
    return h*cos(angle) - z*sin(angle), h*sin(angle) + z*cos(angle)
end

local function follow(from, hinge, angle, p)
    local h, z = turn(hinge, angle, p)
    return {from[1] + h, from[2] + z}
end

-- The hinges of the closed top: "front" and "middle" between its parts, "rear" in the body, "header" on the windscreen
-- and "lid" before the boot.
function Fold.hinges(spec, hull)
    local s = hull.shape
    local back, first, front = s.quarter[3], s.cabin.front, s.boot.front
    local half = (first+back) / 2
    return {
        header = {hull.eaves(first), first}, front = {hull:roof(0, half)[2] + 0.01, half},
        middle = {hull.eaves(back), back}, rear = {spec.seatY + 0.865, s.soft.pivot},
        lid = {hull.hood(front), front},
    }
end

-- The angle at which the middle hinge comes to rest below the lid.
local function rest(at)
    local h, z = at.middle[1]-at.rear[1], at.middle[2]-at.rear[2]
    local low = at.lid[1] - 0.33 - at.rear[1]
    return math.acos(low / math.sqrt(h*h + z*z)) - math.atan2(z, h)
end

-- The place and the angle of every part.
function Fold.pose(at, t)
    local lift = 0.3 * ease(t/0.2) * (1 - ease((t-0.2)/0.45))
    local fold = ease((t-0.14)/0.64)
    local rear = {place = follow(at.header, at.header, -lift, at.rear), angle = rest(at)*fold - lift}
    local middle = {place = follow(rear.place, at.rear, rear.angle, at.middle), angle = -lift}
    local front = {place = follow(middle.place, at.middle, middle.angle, at.front), angle = math.pi*ease((t-0.14)/0.5) - lift}
    return {rear = rear, middle = middle, front = front,
            cover = {place = at.lid, angle = 1.45 * (ease(t/0.24) - ease((t-0.76)/0.24))}}
end

return Fold
