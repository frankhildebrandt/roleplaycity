-- The house colours of the clinic: one band along the body and the beat of a pulse, as on its uniforms.
local Body = require("games.linden.vehicles.transit.bodywork")
local Coach = require("games.linden.vehicles.coachwork.body")
local Shape = require("games.linden.vehicles.transit.ambulance.shape")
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

-- A band that follows the door of the cab between its joints.
local function door(g, spec, y, height, color)
    local body = Coach.new(g, spec.cab, 1, color, color)
    local d, rows = spec.cab.coach.door, {}
    for i, z in ipairs({d.front + 0.014, d.rear - 0.014}) do
        rows[i] = {{z, y-height/2, sink = -0.002}, {z, y+height/2, sink = -0.002}}
    end
    body:skin("wall", rows, color)
end

-- The beat between both blue lamps on the hood above the cab.
local function brow(g, color)
    local part = Shape.canopy
    local hull = Coach.hull(part)
    Livery.pulse(g, function(u, v)
        local p = hull:at("wall", hull:across(-1, math.abs(u)), 2.78+v, -0.002)
        return {u < 0 and p[1] or -p[1], p[2], p[3]}
    end, 0.055, 0.016, color, 0.5)
end

function Livery.flanks(g, spec, accent)
    door(g, spec, 1.19, 0.12, accent)
    brow(g, accent)
    for s = -1, 1, 2 do
        local x = s*(spec.stripeX+0.002)
        Body.face(g, x,1.19,1.1, 4.55,0.12,accent,s)
        Body.face(g, x,1.575,1.1, 4.55,0.06,coral,s)
        Livery.pulse(g, function(u, v) return {x, 1.86+v, 1.35-s*u} end, 0.16, 0.035, accent, 1.9)
        sign(g, "KLINIK", x,2.37,s < 0 and 0.65 or 1.05, 0.3,accent,s)
    end
end

return Livery
