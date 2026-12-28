local bus = require("games.linden.vehicles.transit.bus")

-- A rounded strip must follow its ellipse and keep each normal within smoothing range of its neighbour.
local function quarter(g, axis, sign, center, radius, tolerance, probe)
    local last
    local limit = math.cos(math.rad(g.spec.smooth))
    for i = 0, 35 do
        local u = math.sin(i*math.pi/72)
        local value, normal = probe(u)
        local v = (value-center)/radius
        assert(math.abs(1-math.sqrt(u*u+v*v)) < tolerance, g.spec.name .. " faceted corner")
        assert(normal and sign*normal[axis] > 0, "Inverted panel")
        if last then
            local dot = normal[1]*last[1]+normal[2]*last[2]+normal[3]*last[3]
            assert(dot > limit, "Crease inside a rounded corner")
        end
        last = normal
    end
end

local function bumper(g, s, endSign, flat, width, join, z, tolerance)
    quarter(g, 3, endSign, join, z-join, tolerance, function(u)
        return g:edge(3,endSign,s*(flat+u*(width-flat)),g.spec.plateY)
    end)
end

return function(g, level)
    local t, tolerance = g.spec, level == 0 and 0.006 or 0.021
    for s = -1, 1, 2 do
        local y, center, radius
        if t == bus then
            bumper(g, s, -1, 0.934,1.165,-3.911,t.frontZ,tolerance)
            bumper(g, s, 1, 0.985,1.165,3.976,t.rearZ,tolerance)
            assert(g:edge(3,-1,s*1.015,1.11) < -4.087, "Square windscreen corner")
            assert(g:edge(3,-1,s*1.015,1.81) > t.seatZ, "Wide windscreen pillar")
            y, center, radius = 2.694, 1.018, 0.145
        else
            bumper(g, s, -1, 0.828,1.067,-3.088,t.frontZ,tolerance)
            y, center, radius = 2.583, 0.936, 0.112
        end
        quarter(g, 1, s, s*center, s*radius, level == 0 and 0.02 or 0.035, function(u)
            return g:edge(1,s,y+u*(t.roofY-y),t.roofZ)
        end)
    end
end
