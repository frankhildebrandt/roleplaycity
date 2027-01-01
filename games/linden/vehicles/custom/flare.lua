local Loft = require("games.linden.vehicles.custom.loft")
local carbon = 0x3d171e24

-- From the body outwards and round the edge into the opening: distance from the tyre, then from the metal, and
-- whether the strip that ends there is dark.
local section = {{0.240,-0.080}, {0.195,-0.014}, {0.150,0.022}, {0.105,0.042}, {0.068,0.046,true}, {0.054,0.036,true}, {0.050,-0.04,true}}

-- A flare around a wheel opening that covers a wider track. It runs down to both sills beside it.
return function(g, x, axle, radius, foot, level, tint)
    local steps, shape, last = level == 0 and 16 or 7, Loft.thin(section, level, {1,3,5,7}), nil
    for i = -1, steps+1 do
        local a = math.pi*math.max(0, math.min(1, i/steps))
        local below = (i < 0 or i > steps) and radius-foot or 0
        local rows = {}
        for j, p in ipairs(shape) do
            local r = radius + p[1]
            rows[j] = {x + p[2], radius + r*math.sin(a) - below, axle - r*math.cos(a), colour = p[3] and carbon or tint}
        end
        if last then Loft.skin(g, last, rows) end
        last = rows
    end
end
