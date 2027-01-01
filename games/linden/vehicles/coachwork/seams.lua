local Joint = require("games.linden.vehicles.coachwork.joint")
local curve = require("games.linden.vehicles.coachwork.curve")
-- Panels that meet without a joint share a line but not every corner on it. A narrow strip of the same paint just
-- below the metal keeps daylight out of the hairlines between them. The lining of the cabin has strips of its own, and
-- a body with few corners needs wider ones beside the bonnet and the tailgate.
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
    strip("wall", body:steps(9, 3), function(t, side)
        return hull:across(1, hull.flat) - (body.near and 0.014 or 0.04)*side, s.low + 0.02 + (top-s.low-0.02)*t
    end, body.paint, false, body.near and depth or 0.012)
    strip("wall", 3, function(t, side)
        return hull:across(1, s.gate.side[1][2] + 0.01 + (hull.flat-s.gate.side[1][2]-0.01)*t), s.gate.lamps + 0.008*side
    end, body.paint, true)
    local from, to = s.quarter[4] - 0.05, hull:across(1, s.hatch.foot + 0.008)
    local rows, count = {}, body:steps(9, 4)
    for i = 0, count do
        local u = from + (to-from)*i/count
        local v = u < hull.heel and hull:locate(u, s.belt)
            or u < hull.toe and 3 + (u-hull.heel)/(hull.toe-hull.heel) or 4 + (u-hull.toe)/(hull:across(1, 0)-hull.toe)
        rows[i+1] = {hull:at("crown", u, 0.8, depth), hull:at("house", v, 0, depth), hull:at("house", v, 0.03, depth)}
    end
    body:grid(rows, body.paint)
    if not body.near then
        local side = curve(s.gate.side)
        for sign = -1, 1, 2 do
            local low, high = sign < 0 and s.low or s.gate.low, hull.top(sign < 0 and s.front or s.rear)
            strip("wall", 6, function(t, step)
                local y = low + (high-low)*t
                return hull:across(sign, sign < 0 and s.bonnet.front or side(y)) - 0.04*step, y
            end, body.paint, false, 0.012)
        end
        return
    end
    strip("wall", 8, function(t, side)
        return hull:across(-1, s.bonnet.front - Joint.edge) - 0.006*side, s.low + (hull.top(s.front)-s.low)*t
    end, body.paint)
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
