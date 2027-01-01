local Outline = require("games.linden.vehicles.makers.outline")
local signs = require("games.linden.vehicles.makers.signs")
local lacquer = 0x3d000000
local chrome = lacquer + 0xd9dedd
-- In shares of half the width: the wall behind the sign, its thickness, the rim and the rise towards the middle.
local buried, thick, rim, slope, crown, relief = -0.12, 0.13, 0.045, 0.035, 0.07, 0.03

local function middle(points)
    local x, y = 0, 0
    for _, p in ipairs(points) do x, y = x+p[1]/#points, y+p[2]/#points end
    return {x, y}
end

-- Draw a sign of a maker. "triangle" receives three points {x, y, out} and a colour, where x runs to the right of
-- whoever looks at it. Sizes are half the width of the sign.
return function(name, size, triangle)
    local sign = signs[name]
    local function point(p, depth, arched)
        local rise = arched and crown*(1-p[1]^2-p[2]^2) or 0
        return {size*p[1], size*p[2], size*(depth+rise)}
    end
    local function skirt(outer, inner, low, high, arched, colour)
        for i, p in ipairs(outer) do
            local j = i % #outer + 1
            local a, b = point(p, low, arched), point(outer[j], low, arched)
            local c, d = point(inner[j], high, true), point(inner[i], high, true)
            triangle(a, b, c, colour)
            triangle(a, c, d, colour)
        end
    end
    local function fan(points, centre, depth, colour)
        local m = point(centre or middle(points), depth, true)
        for i, p in ipairs(points) do triangle(m, point(p, depth, true), point(points[i%#points+1], depth, true), colour) end
    end
    local function across(points, depth, colour)
        for i = 1, #points/2-1 do
            local a, b = point(points[i], depth, true), point(points[i+1], depth, true)
            local c, d = point(points[#points-i], depth, true), point(points[#points+1-i], depth, true)
            triangle(a, b, c, colour)
            triangle(a, c, d, colour)
        end
    end
    for _, piece in ipairs(sign) do
        local outline, kind, colour = piece[1], piece[3], lacquer + sign[piece[2]]
        if kind == "inlay" then
            skirt(outline, outline, thick-relief, thick+relief, true, colour)
            fan(outline, nil, thick+relief, colour)
        else
            local face = Outline.inset(outline, rim)
            skirt(outline, outline, buried, thick-slope, false, chrome)
            skirt(outline, face, thick-slope, thick, true, chrome)
            if kind == "band" then across(face, thick, colour) else fan(face, piece[4], thick, colour) end
        end
    end
end
