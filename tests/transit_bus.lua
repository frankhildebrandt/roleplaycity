local Body = require("games.linden.vehicles.coachwork.body")
local abs = math.abs

-- The outermost face seen from one side has to show its front and to lie on the hull.
local function closed(g, axis, sign, u, v, place, slack)
    local out, normal = g:edge(axis, sign, u, v)
    assert(normal and sign*normal[axis] > 0, ("A hole at axis %d, %.3f %.3f"):format(axis, u, v))
    assert(abs(out-place) < slack, ("The skin is off by %.3f m at axis %d, %.3f %.3f"):format(out-place, axis, u, v))
end

-- Clear panes do not count, so the rays keep to the sheets around the windows. At both ends lamps and grilles lie deeper. Uneven steps miss the corners of the mesh.
local function skin(g, hull, shape, slack)
    for y = shape.low + 0.0163, shape.band[1], 0.0531 do
        for z = hull.fore + 0.021, hull.aft, 0.0717 do
            local wheel = math.sqrt((abs(z)-hull.axle)^2 + math.max(0, y-hull.hub)^2)
            for side = -1, 1, 2 do
                if wheel > shape.arch.radius + 0.045 and not (side > 0 and y > shape.leaf[1] - 0.01) then
                    closed(g, 1, side, y, z, side*hull:wall(z, y)[1], slack)
                end
            end
        end
        for x = 0.0131, 1.09, 0.0473 do
            for sign = -1, 1, 2 do closed(g, 3, sign, x, y, hull:wall(hull:across(sign, x), y)[3], slack + 0.06) end
        end
    end
    for z = -3.7, -1.1, 0.171 do
        for x = 0.4131, 0.8, 0.0473 do
            closed(g, 2, 1, z, x, hull:deck(x, z)[2], slack)
            closed(g, 2, 1, z, -x, hull:deck(x, z)[2], slack)
        end
    end
end

local function mounts(g, t, slack)
    for s = -1, 1, 2 do
        for i = -2, 2 do
            closed(g, 3, s, i*0.12, s < 0 and t.plateY or t.plateRear, s < 0 and t.frontZ or t.rearZ, 0.02)
            closed(g, 1, s, t.stripeY, t.stripeZ + i*0.19, s*t.stripeX, slack)
        end
        closed(g, 2, 1, t.roofZ, s*0.49, t.roofY, slack)
        for i, lamp in ipairs(t.indicators) do closed(g, 3, i == 1 and -1 or 1, s*lamp[1], lamp[2], lamp[3], 0.03) end
    end
end

-- The bus has a hull of its own with a closed skin, lamps and plates that follow it.
return function(g, level)
    local t = g.spec
    skin(g, Body.hull(t), t.coach, level == 0 and 0.016 or 0.05)
    mounts(g, t, level == 0 and 0.006 or 0.02)
end
