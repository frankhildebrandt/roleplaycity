local Body = require("games.linden.vehicles.transit.bodywork")
local quad = require("games.linden.vehicles.surfaces").quad
local trim, glass, rail = 0x152832, 0x395969, 0xffb526

-- Glazed pairs of folding leaves, with the clear opening continued below the handrail.
local function door(g, first, last, near)
    local center = (first+last)/2
    local depth = last-first
    for _, z in ipairs({first, center, last}) do
        g:box(1.126,1.3,z, 0.091,2.139,0.071,trim)
    end
    g:box(1.13,0.341,center, 0.08,0.193,depth,trim)
    g:box(1.136,1.114,center, 0.065,0.068,depth,trim)
    g:box(1.131,2.277,center, 0.064,0.163,depth,glass)
    if not near then return end
    g:box(1.075,0.399,center, 0.142,0.025,depth,rail)
    g:box(1.176,1.236,center, 0.018,1.961,0.014,0x596c74)
    for s = -1, 1, 2 do
        local z = center+s*depth*0.25
        g:box(1.066,1.101,z, 0.04,0.039,depth*0.43,rail)
        g:box(1.062,1.382,z+s*depth*0.205, 0.04,0.611,0.039,rail)
        g:box(1.078,1.686,z+s*depth*0.205, 0.106,0.036,0.032,trim)
        g:box(1.14,0.565,z, 0.043,0.274,depth*0.5-0.053,glass)
        Body.face(g, 1.174,1.382,z, depth*0.379,0.031,0xc0e2d9,1)
    end
    g:tube(1.17,1.253,last, 1.196,1.253,last, 0.058,0.053,8,rail)
    Body.disc(g, 1, 1.201, 1.253, last, 0.035, 10, 0x157c6e)
end

local function panel(g, s, from, to, paint, near)
    local depth, z = to-from, (from+to)/2
    g:box(s*1.12,0.637,z, 0.09,0.786,depth,paint)
    if near then
        Body.face(g, s*1.17,0.292,z, depth,0.089,trim,s)
        Body.face(g, s*1.18,0.392,from+0.144, 0.109,0.058,trim,s)
        Body.face(g, s*1.184,0.392,from+0.144, 0.09,0.036,0xe89c31,s)
    end
end

local function belt(g, s, from, to, accent)
    local depth, z = to-from, (from+to)/2
    g:box(s*1.122,1.067,z, 0.091,0.074,depth,trim)
    Body.face(g, s*1.17,0.987,z, depth,0.048,accent,s)
end

-- A ribbon dipping between the arches keeps the chassis clear of the service stripe.
local function dunes(g, s, accent, from, to)
    local a, b, c
    for _, row in ipairs({{0,0.445}, {0.12,0.518}, {0.23,0.56}, {0.37,0.574},
                           {0.59,0.541}, {0.81,0.46}, {0.91,0.443}, {1,0.445}}) do
        local z, y, x = from+(to-from)*row[1], row[2], s*1.176
        local p, q, r = {x,0.337,z}, {x,y-0.04,z}, {x,y,z}
        if a then
            if s > 0 then
                quad(g, a,b,q,p,accent)
                quad(g, b,c,r,q,0xf5a639)
            else
                quad(g, p,q,b,a,accent)
                quad(g, q,r,c,b,0xf5a639)
            end
        end
        a, b, c = p, q, r
    end
end

local function windows(g, s, paint, near)
    g:box(s*1.123,1.716,3.876, 0.084,1.297,0.421,paint)
    g:box(s*1.122,1.718,3.647, 0.087,1.291,0.062,trim)
    g:box(s*1.129,1.719,2.73, 0.072,1.253,0.095,trim)
    g:box(s*1.129,1.719,-1.642, 0.072,1.253,0.082,trim)
    g:box(s*1.125,2.273,0.423, 0.068,0.173,6.544,glass)
    if s < 0 then
        for _, z in ipairs({-2.833, -0.035, 1.546}) do
            g:box(-1.133,1.721,z, 0.068,1.28,0.084,trim)
        end
    end
    if not near then return end
    g:box(s*1.133,2.177,0.421, 0.062,0.034,6.55,trim)
    for _, z in ipairs({-2.274, -0.542, 1.568, 3.346}) do
        Body.face(g, s*1.169,2.209,z, 0.128,0.029,0x819ca1,s)
    end
    for i = 0, 4 do
        Body.face(g, s*1.171,1.487+i*0.092,3.872, 0.301,0.048,trim,s)
    end
end

return function(g, bus, s, paint, accent, level)
    local near = level == 0
    for a = -1, 1, 2 do Body.arch(g, bus, s, a*bus.axle, 1.165, 0.244, 1.03, paint, level) end
    if s > 0 then
        door(g, -3.933, -2.732, near)
        door(g, 0.171, 1.617, near)
        panel(g, s, -1.665, 0.171, paint, near)
        panel(g, s, 1.617, 1.665, paint, false)
        belt(g, s, -2.732, 0.171, accent)
        belt(g, s, 1.617, 4.087, accent)
    else
        panel(g, s, -3.968, -2.695, paint, near)
        panel(g, s, -1.665, 1.665, paint, near)
        belt(g, s, -3.968, 4.087, accent)
    end
    panel(g, s, 2.695, 4.087, paint, near)
    windows(g, s, paint, near)
    if near then
        dunes(g, s, accent, -1.664, s > 0 and 0.133 or 1.664)
        Body.disc(g, s, s*1.17, 0.632, 3.592, 0.185, 16, 0xffb526)
        dunes(g, s, accent, 2.696, 4.078)
    end
end
