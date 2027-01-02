local Joint = require("games.linden.vehicles.coachwork.joint")
local curve = require("games.linden.vehicles.coachwork.curve")
-- Panels that meet without a joint share a line but not every corner on it. A narrow strip of the same paint just
-- below the metal keeps daylight out of the hairlines between them. The lining of the cabin has strips of its own, and
-- a body with few corners needs wider ones beside the bonnet and the tailgate. A "sealed" bonnet has one below the edge
-- of its wings, where the metal bends strongly, and another along the top of the tail.
local depth, behind, lining = 0.002, 0.031, 0x3c4549

return function(body)
    local s, hull = body.shape, body.hull
    local function strip(surface, count, place, color, back, sink)
        local rows = {}
        for i = 0, count do
            rows[i+1] = {}
            for side = -1, 1, body:steps(1, 2) do
                local a, b = place(i/count, side)
                table.insert(rows[i+1], {a, b, sink = sink or depth})
            end
        end
        body:skin(surface, rows, color, back)
    end
    local top = hull.top(s.rear)
    local foot = s.stern and s.stern.apron or s.low + 0.02
    strip("wall", body:steps(9, 3), function(t, side)
        return hull:across(1, hull.reach) - (body.near and 0.014 or 0.04)*side, foot + (top-foot)*t
    end, body.paint, false, body.near and depth or 0.012)
    if s.stern then
        local joint = body:steps(Joint.edge, 0)
        strip("deck", body:steps(8, 1), function(t, side)
            local x = s.boot.side + (s.gate.side[#s.gate.side][2]-s.boot.side)*t + joint
            return x - 0.006*side, s.boot.front + (s.rear-hull.ledge(s.rear)-s.boot.front)*t
        end, body.paint, false, 0.004)
    else
        strip("wall", 3, function(t, side)
            return hull:across(1, s.gate.side[1][2] + 0.01 + (hull.reach-s.gate.side[1][2]-0.01)*t), s.gate.lamps + 0.008*side
        end, body.paint, true)
    end
    if not s.soft then
        local from, to = hull:locate(s.quarter[4] - 0.05, s.belt), hull:pane(1, s.hatch.foot + 0.008, hull:foot(4)[2])
        strip("house", body:steps(9, 4), function(t, side) return from + (to-from)*t, 0.04*side - 0.01 end, body.paint)
    end
    if not body.near then
        local function level(sign, y, to)
            strip("wall", 2, function(t, side) return hull:across(sign, to*t), y + 0.02*side end, body.paint, sign > 0, 0.014)
        end
        if s.snout then level(-1, s.snout.cut, s.bonnet.front) end
        if s.stern then level(1, s.stern.bar, hull.reach) end
        local side = curve(s.gate.side)
        for sign = -1, s.stern and -1 or 1, 2 do
            local low, high = sign < 0 and s.low or s.gate.low, hull.top(sign < 0 and s.front or s.rear)
            strip("wall", 6, function(t, step)
                local y = low + (high-low)*t
                return hull:across(sign, sign < 0 and s.bonnet.front or side(y)) - 0.04*step, y
            end, body.paint, false, 0.012)
        end
        return
    end
    if s.bonnet.sealed then
        local from = hull:across(-1, s.bonnet.front)
        local _, first = hull:rim(from)
        strip("deck", 12, function(t, side)
            local _, rim = hull:rim(from + (s.bonnet.rear-from)*t)
            local inner = first[1] + (s.bonnet.side-first[1]) * (rim[3]-first[3])/(s.bonnet.rear-first[3])
            return math.min(rim[1], inner) - 0.012*side, rim[3]
        end, body.paint, false, 0.004)
        strip("wall", 10, function(t, side) return hull:across(1, hull.reach*t), top - 0.006 + 0.006*side end, body.paint, true)
    end
    local corner = hull:across(-1, s.bonnet.front - (s.bonnet.plain and 0 or Joint.edge))
    local rise = hull.top(s.headlamp.wing and select(2, hull:plan(corner)) or s.front) - s.low
    strip("wall", 8, function(t, side)
        return corner - 0.006*side, s.low + rise*t
    end, body.paint, false, s.bonnet.plain and 0.005)
    if s.soft then return end
    local function pillar(low, high, top)
        strip("house", 3, function(t, side)
            return hull:locate(low + (high-low)*t + 0.008*side, s.belt + (top-s.belt)*t)
        end, lining, false, behind)
    end
    for _, door in ipairs(s.doors) do pillar(door.pane[1], door.pane[2], s.lintel) end
    local q, last = s.quarter, s.doors[#s.doors].pane
    pillar(last[3], last[4], s.lintel)
    pillar(q[4], q[3], hull.eaves(q[3]))
    local first = s.doors[1].pane[2]
    strip("house", 12, function(t, side)
        return hull:locate(first + (last[4]-first)*t, s.lintel + 0.008*side)
    end, lining, true, behind)
end
