-- The house colours of the freight company: a band around the cab and its ship before the sun on both sides of the box.
local Body = require("games.linden.vehicles.transit.bodywork")
local Coach = require("games.linden.vehicles.coachwork.body")
local Shape = require("games.linden.vehicles.transit.truck.shape")
local Side = require("games.linden.vehicles.transit.cabin.side")
local face, quad = Body.face, require("games.linden.vehicles.surfaces").quad
local sign = require("games.linden.vehicles.transit.signs")
local navy = 0x113c50

-- The band leaves the joints of the flap and the doors open.
local function band(body)
    local s, hull = body.shape, body.hull
    local _, _, side = hull:corner(-1)
    local low, high, gap = 1.41, 1.49, body:steps(0.012, 0)
    local function strip(from, to, pieces)
        local rows = {}
        for i = 0, pieces or 1 do
            local function at(y)
                local a, b = from(y), to(y)
                return {a + (b-a)*i/(pieces or 1), y, sink = -0.003}
            end
            rows[i+1] = {at(low), at(high)}
        end
        body:skin("wall", rows, body.accent)
    end
    local function across(x) return function() return hull:across(-1, x) end end
    local function shoulder(y) return hull:shoulder(-1, y) end
    local function post(offset) return function(y) return Side.post(s, y) + offset end end
    local function along(z) return function() return z end end
    strip(across(0), across(s.bonnet-gap), body:steps(5, 1))
    strip(across(s.bonnet+gap), across(side), body:steps(8, 3))
    strip(shoulder, post(-gap))
    strip(post(gap), along(s.door.rear-gap))
    strip(along(s.door.rear+gap), along(s.back))
end

-- The freighter in front of the sun, one metre wide.
local function freighter(g, s, x, y, z, paint, near)
    local function point(u, v, depth) return {x+s*depth, y+v, z-s*u} end
    local function cargo(u, v, w, h, color)
        local p = point(u, v, 0.006)
        face(g, p[1],p[2],p[3], w,h,color,s)
    end
    Body.disc(g, s, x,y,z, 0.536, near and 40 or 14, 0xf3b24a)
    quad(g, point(-0.4,-0.314,0.004), point(0.37,-0.314,0.004), point(0.63,-0.101,0.004), point(-0.576,-0.138,0.004), navy)
    cargo(-0.317,-0.032, 0.195,0.235,navy)
    cargo(-0.064,-0.022, 0.24,0.199,paint)
    cargo(0.223,-0.022, 0.252,0.199,navy)
    if not near then return end
    local p = point(-0.317,0.026,0.009)
    face(g, p[1],p[2],p[3], 0.126,0.05,0xffefc6,s)
    cargo(-0.064,0.144, 0.24,0.11,navy)
end

-- A wave runs along the box below the name.
local function flank(g, s, paint, level)
    local function point(u, y) return {s*1.125, y, 1.1-s*u} end
    freighter(g, s, s*1.125,2.429,1.1+1.51*s, paint, level == 0)
    sign(g, "BODDENGUT", s*1.126,2.36,1.1-s*0.634, 0.365,navy,s)
    local a, b, c
    local steps = level == 0 and 28 or 8
    for i = 0, steps do
        local u = 4.49*(i/steps-0.5)
        local y = 1.805+0.144*math.cos((u+0.84)*1.664)
        local p, q, r = point(u,1.491), point(u,y-0.095), point(u,y)
        if a then
            quad(g, a,p,q,b,navy)
            quad(g, b,q,r,c,paint)
        end
        a, b, c = p, q, r
    end
    face(g, s*1.124,1.15,1.1, 4.49,0.07,paint,s)
end

return function(g, level, paint, accent)
    band(Coach.new(g, Shape.cab, level, paint, accent))
    for s = -1, 1, 2 do
        flank(g, s, paint, level)
        face(g, s*0.538,1.2,3.4745, 1.04,0.1,paint)
    end
    if level == 0 then sign(g, "BODDENGUT", 0.53,2.308,3.4755, 0.074,navy) end
end
