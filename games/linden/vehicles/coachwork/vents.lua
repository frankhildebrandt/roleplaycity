local patch = require("games.linden.vehicles.coachwork.patch")
local dark, slat = 0x3d0d1113, 0x3d2c373d

-- Dark outlets in the metal, each between four corners on its "surface". The corners run counterclockwise as seen from
-- outside, and "slats" counts the blades that stand up towards the last edge. On a bent surface "lift" raises an outlet
-- above the metal.
return function(body)
    for _, vent in ipairs(body.shape.vents) do
        local corners, lift = vent.corners, vent.lift or 0
        local function at(depth)
            return function(a, b) return body.hull:at(vent.surface, a, b, depth - lift) end
        end
        body:grid(patch(corners, body:steps(5, 1), body:steps(3, 1), at(body:steps(-0.0015, -0.004))), dark)
        local function edge(from, to, t) return {from[1] + (to[1]-from[1])*t, from[2] + (to[2]-from[2])*t} end
        for i = 1, body:steps(vent.slats, 0) do
            local rows, low, high = {}, (i-0.75)/vent.slats, i/vent.slats - 0.08
            local a, b = edge(corners[1], corners[4], low), edge(corners[2], corners[3], low)
            local c, d = edge(corners[1], corners[4], high), edge(corners[2], corners[3], high)
            for k = 0, 4 do
                local t = 0.03 + 0.94*k/4
                local p, q = edge(a, b, t), edge(c, d, t)
                rows[k+1] = {at(-0.002)(p[1], p[2]), at(-0.012)(q[1], q[2]), at(0.002)(q[1], q[2])}
            end
            body:grid(rows, slat)
        end
    end
end
