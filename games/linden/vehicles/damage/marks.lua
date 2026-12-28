local quad = require("games.linden.vehicles.surfaces").quad
local Marks = {}
local dark, steel, edge = 0x182127, 0x677278, 0xc3c7be

local function triangle(g, a, b, c, color)
    g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
end

-- Taper the ends of each scrape. The exposed metal is narrower than the missing paint.
function Marks.scuff(g, point, w, h, depth)
    local function p(u, v)
        return point(u*w, v*h, depth)
    end
    triangle(g, p(-1,-0.05), p(0.23,-0.35), p(0.83,0.44), dark)
    triangle(g, p(-0.88,0.17), p(0.14,0.31), p(-0.32,0.48), steel)
    triangle(g, p(-0.68,-0.58), p(-0.15,-0.63), p(0.94,0.08), steel)
    triangle(g, p(-0.41,0.57), p(0.64,0.67), p(1,0.97), dark)
    triangle(g, p(-0.07,-1), p(0.25,-0.92), p(0.58,-0.51), dark)
    depth = depth + 0.0015
    triangle(g, p(-0.91,-0.05), p(0.13,-0.18), p(0.47,0.23), edge)
    triangle(g, p(-0.49,-0.56), p(-0.12,-0.54), p(0.65,-0.11), edge)
    triangle(g, p(0,0.43), p(0.41,0.4), p(0.77,0.64), edge)
end

-- Irregular glass fragments surround the dark recess of the broken reflector.
function Marks.lamp(g, point, w, h, rear, detail)
    local function p(u, v, d)
        return point(u*w, v*h, d)
    end
    local shard = rear and 0x9f2520 or 0x839da3
    local a, b, c, d = p(-1,-0.42,0.007), p(-0.78,-0.91,0.008), p(0.76,-0.79,0.009), p(1,0.58,0.007)
    local e, f = p(0.47,0.94,0.009), p(-0.92,0.77,0.008)
    quad(g, a,b,c,d, dark)
    quad(g, d,e,f,a, 0x273337)
    if not detail then return end
    triangle(g, a,b,p(-0.04,-0.24,0.016), steel)
    triangle(g, c,d,p(0.55,-0.19,0.015), shard)
    triangle(g, d,e,p(0.52,0.14,0.013), edge)
    triangle(g, e,f,p(-0.42,0.51,0.014), shard)
    triangle(g, f,a,p(-0.63,0.24,0.012), edge)
    triangle(g, b,p(0.32,-0.82,0.011),p(-0.31,-0.53,0.014), shard)
end

-- The outer edges sink into the original panel. Two bent lips meet along a torn seam.
function Marks.fold(g, point, w, h, depth, paint)
    local previous
    local inset = math.min(h/2, 0.035)
    local function section(u, v, rise, gap)
        local x, y, d = u*w, v*h, rise*depth
        local row = {
            point(x, y-0.8*h, -inset),
            point(x, y-0.16*h, d*0.52),
            point(x, y, 0.012),
            point(x, y+gap*h, d),
            point(x, y+h, -inset),
        }
        if previous then
            quad(g, previous[1],row[1],row[2],previous[2], paint)
            quad(g, previous[2],row[2],row[3],previous[3], steel)
            quad(g, previous[3],row[3],row[4],previous[4], dark)
            quad(g, previous[4],row[4],row[5],previous[5], paint)
        end
        previous = row
    end
    section(-1, -0.22, -0.2, 0.03)
    section(-0.64, -0.15, 0.56, 0.08)
    section(-0.24, 0.04, 1, 0.29)
    section(0.07, -0.17, 0.45, 0.13)
    section(0.41, 0.25, 0.79, 0.2)
    section(0.7, 0.14, 0.26, 0.04)
    section(1, 0.36, -0.2, 0.02)
end

return Marks
