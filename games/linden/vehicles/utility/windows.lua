local side = require("games.linden.vehicles.utility.panels").side
local quad = require("games.linden.vehicles.surfaces").quad
local rubber, glass = 0x1b282f, 0x153e606e

-- Each pillar has separate feet and shoulders, given as X, Y, Z and depth along Z.
local function post(g, s, bottom, top, color, level)
    local x,y,z,d = unpack(bottom)
    local u,v,w,h = unpack(top)
    local a,b,c,e = {x,y,z}, {u,v,w}, {u,v,w+h}, {x,y,z+d}
    side(g, s, a,b,c,e, color)
    if level == 2 then return end
    local f,k,l,m = {x-0.049,y,z}, {u-0.049,v,w}, {u-0.049,v,w+h}, {x-0.049,y,z+d}
    side(g, s, f,k,b,a, color)
    side(g, s, e,c,l,m, color)
    side(g, s, m,l,k,f, rubber)
end

local function sill(g, s, start, finish, level)
    local x,y,z,d = unpack(start)
    local u,v,w = unpack(finish)
    local a, b = {x,y+0.034,z+d}, {u,v+0.034,w}
    side(g, s, {x,y,z+d}, a,b, {u,v,w}, rubber)
    side(g, s, a, {x-0.073,y+0.034,z+d}, {u-0.073,v+0.034,w}, b, rubber)
    if level > 0 then return end
    side(g, s, {u-0.073,v-0.024,w}, {u-0.073,v+0.034,w},
               {x-0.073,y+0.034,z+d}, {x-0.073,y-0.024,z+d}, rubber)
    side(g, s, {x-0.014,y+0.034,z+d}, {x-0.018,y+0.052,z+d},
               {u-0.018,v+0.052,w}, {u-0.014,v+0.034,w}, glass)
end

-- Keep all driver sight lines open. Only the narrow shaded header is glass.
local function header(g, p, sign)
    local a,b = p[1],p[2]
    local x,y,z = b[1], b[2], b[3]
    if sign > 0 then z = z+b[4] end
    local dz = (a[3]-b[3])*0.09
    local w = sign*(x-0.021)
    quad(g, {-w,y-0.053,z+dz}, {w,y-0.053,z+dz}, {w,y+0.004,z}, {-w,y+0.004,z}, glass)
end

local function distant(g, pillars)
    local first, last = pillars[1], pillars[#pillars]
    local a,b,c,d = first[1], first[2], last[2], last[1]
    for i = 2, #pillars do
        local foot, top = pillars[i-1][1], pillars[i-1][2]
        for s = -1, 1, 2 do
            side(g, s, {foot[1],foot[2],foot[3]+foot[4]}, {top[1],top[2],top[3]+top[4]},
                 pillars[i][2], pillars[i][1], glass)
        end
    end
    quad(g, a, {-a[1],a[2],a[3]}, {-b[1],b[2],b[3]}, b, glass)
    local u,v = d[3]+d[4], c[3]+c[4]
    quad(g, {-d[1],d[2],u}, {d[1],d[2],u}, {c[1],c[2],v}, {-c[1],c[2],v}, glass)
end

return function(g, level, pillars)
    if level == 2 then
        for _, p in ipairs(pillars) do
            local x,y,z,d = unpack(p[2])
            p[2] = {x-0.04,y+0.016,z,d}
        end
    end
    for s = -1, 1, 2 do
        for i, p in ipairs(pillars) do
            post(g, s, p[1], p[2], p[3] or rubber, level)
            if level < 2 and i > 1 then sill(g, s, pillars[i-1][1], p[1], level) end
        end
    end
    if level == 2 then
        distant(g, pillars)
    else
        header(g, pillars[1], -1)
        header(g, pillars[#pillars], 1)
    end
end
