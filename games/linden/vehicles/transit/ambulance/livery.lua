-- The house colours of the clinic: one band along the body and the beat of a pulse, as on its uniforms.
local Body = require("games.linden.vehicles.transit.bodywork")
local quad = require("games.linden.vehicles.surfaces").quad
local sign = require("games.linden.vehicles.transit.signs")
local Livery = {}
local coral = 0xe2593f

-- The beat in units of its height, from left to right.
local beat = {{-5.2,0}, {-1.25,0}, {-0.8,0.45}, {-0.45,-0.35}, {0,1}, {0.5,-0.9}, {0.85,0.2}, {1.1,0}, {5.2,0}}

-- "point" turns the line into the plane of a panel. Every stretch is as thick as the others.
function Livery.pulse(g, point, scale, thick, color, reach)
    for i = 2, #beat do
        local a, b = beat[i-1], beat[i]
        local ax, bx = math.max(-reach, a[1]*scale), math.min(reach, b[1]*scale)
        local ay, by = a[2]*scale, b[2]*scale
        local length = math.sqrt((bx-ax)^2 + (by-ay)^2)
        local u, v = (bx-ax)/length*thick/2, (by-ay)/length*thick/2
        ax, ay, bx, by = ax-u*0.6, ay-v*0.6, bx+u*0.6, by+v*0.6
        quad(g, point(ax+v,ay-u), point(bx+v,by-u), point(bx-v,by+u), point(ax-v,ay+u), color)
    end
end

function Livery.flanks(g, spec, paint, accent, level)
    for s = -1, 1, 2 do
        local x = s*(spec.stripeX+0.002)
        Body.face(g, x,1.19,1.1, 4.5,0.12,accent,s)
        Body.face(g, x,1.575,1.1, 4.5,0.06,coral,s)
        if level == 0 then
            local z = 1.35
            Livery.pulse(g, function(u, v) return {x, 1.86+v, z-s*u} end, 0.16, 0.035, accent, 1.9)
            if s < 0 then sign(g, "KLINIK", x,2.37,0.65, 0.3,accent,s) else sign(g, "KLINIK", x,2.37,1.05, 0.3,accent,s) end
        else
            Body.face(g, x,1.86,1.1, 3.8,0.035,accent,s)
        end
        -- The cab continues the band.
        Body.face(g, s*1.0725,1.19,-2.2, 1.5,0.12,accent,s)
    end
end

return Livery
