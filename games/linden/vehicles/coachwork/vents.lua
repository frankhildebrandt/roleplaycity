local patch = require("games.linden.vehicles.coachwork.patch")
local dark, slat, matt = 0x3d0d1113, 0x3d2c373d, 0x0d1113

-- A raised outlet has edges down to the metal, and a painted blade stands along its rear edge.
local function frame(body, corners, at, edge, lift)
    local function wall(from, to, pieces, low, high, color, back)
        local rows = {}
        for i = 0, pieces do
            local p = edge(from, to, i/pieces)
            rows[i+1] = {at(low)(p[1], p[2]), at(high)(p[1], p[2])}
        end
        body:grid(rows, color, back)
    end
    for i, a in ipairs(corners) do wall(a, corners[i%4+1], 3, 0.004, -lift, dark) end
    local b, c, rows = corners[2], corners[3], {}
    for i = 0, 4 do
        local p = edge(b, c, i/4)
        rows[i+1] = {at(0.004)(p[1]-0.004, p[2]), at(-2.6*lift)(p[1], p[2]), at(-2.6*lift)(p[1]+0.008, p[2]), at(0.004)(p[1]+0.018, p[2])}
    end
    body:grid(rows, body.paint, true)
end

-- Dark outlets in the metal, each between four corners on its "surface". The corners run counterclockwise as seen from
-- outside, and "slats" counts the blades that stand up towards the last edge. With a "lift" the outlet stands above a
-- hollow wall. The blades of a matt outlet wear its "tone", and one in metal that
-- bends strongly lies "proud" of it.
return function(body)
    for _, vent in ipairs(body.shape.vents) do
        local corners, lift = vent.corners, vent.lift or vent.proud or 0
        local function at(depth)
            return function(a, b) return body.hull:at(vent.surface, a, b, depth) end
        end
        body:grid(patch(corners, body:steps(5, 1), body:steps(3, 1), at(body:steps(-0.0015, -0.004) - lift)), vent.tone and matt or dark)
        local function edge(from, to, t) return {from[1] + (to[1]-from[1])*t, from[2] + (to[2]-from[2])*t} end
        for i = 1, body:steps(vent.slats, 0) do
            local rows, low, high = {}, (i-0.75)/vent.slats, i/vent.slats - 0.08
            local a, b = edge(corners[1], corners[4], low), edge(corners[2], corners[3], low)
            local c, d = edge(corners[1], corners[4], high), edge(corners[2], corners[3], high)
            for k = 0, 4 do
                local t = 0.03 + 0.94*k/4
                local p, q = edge(a, b, t), edge(c, d, t)
                rows[k+1] = {at(-0.002 - lift)(p[1], p[2]), at(-0.012 - lift)(q[1], q[2]), at(0.002 - lift)(q[1], q[2])}
            end
            body:grid(rows, vent.tone or slat)
        end
        if body.near and vent.lift then frame(body, corners, at, edge, lift) end
    end
end
