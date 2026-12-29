local M = require("games.linden.scenery.materials")
local red, cream, iron = M.iron+0xb84932, M.iron+0xe2dfc9, 0x384949

local function tower(k)
    local x, z = -8.4, -1.6
    for i = 0, 6 do
        local color = i%2 == 0 and red or cream
        local r, y = 1.21-i*0.14, 0.6+i*2.7
        if k.detail == 3 then
            k:tube(x,y,z, x,y+2.7,z, r*0.82,r*0.82-0.11,4,color)
        else
            for corner = 0, 2 do
                local a, b = 2*math.pi*corner/3, 2*math.pi*(corner+1)/3
                local u, v = x+r*math.sin(a), z+r*math.cos(a)
                local p, q = x+(r-0.14)*math.sin(a), z+(r-0.14)*math.cos(a)
                k:tube(u,y,v, p,y+2.7,q, 0.103,0.09,k.detail == 2 and 3 or 4,color)
                if k.detail < 2 then
                    k:tube(x+r*math.sin(b),y,z+r*math.cos(b), p,y+2.7,q, 0.057,0.057,4,color)
                end
                if k.detail == 0 then
                    k:tube(u,y,v, x+r*math.sin(b),y,z+r*math.cos(b), 0.067,0.067,4,color)
                end
            end
        end
    end
    k:box(x,19.53,z, 0.71,0.16,0.71,iron)
    k:tube(x,19.6,z, x,22.58,z, 0.092,0.056,5,cream)
    k:box(x,22.72,z, 0.24,0.32,0.24,0x18ff3e22)
    k:box(x,15.72,z, 4.42,0.18,0.22,red)
    if k.detail == 3 then return end
    for s = -1, 1, 2 do
        k:box(x+2.1*s,15.74,z, 0.105,3.54,0.105,cream)
        k:tube(x,14.4,z, x+2.04*s,15.69,z, 0.055,0.055,4,iron)
    end
    if k.detail > 1 then return end
    k:box(x,20.86,z, 3.46,0.08,0.09,iron)
    for j = -2, 2 do
        k:box(x+j*0.8,20.86,z, 0.061,0.058,1.52-0.24*j,cream)
    end
end

-- A dipole hangs in the catenary between the tower and the smaller timber pole.
local function dipole(k)
    local x, z = -8.4, -1.6
    local u, v, w = x, 12.38, z
    for j = 1, 10 do
        local t = j/10
        local a, b, c = x+(10.46-x)*t, 12.38-2.56*t-8.5*t*(1-t), z-3.04*t
        k:tube(u,v,w, a,b,c, 0.027,0.027,4,iron)
        if j == 5 then k:tube(a,b,c, -1.78,4.29,-2.14, 0.031,0.031,4,iron) end
        u, v, w = a, b, c
    end
end

-- A shallow reflector with an open, dished face and three arms supporting the feed.
local function dish(k)
    local n = ({18, 12, 9, 6})[k.detail+1]
    local function point(i)
        local a = 2*math.pi*i/n
        return 7.97+1.97*math.cos(a), 6.47+1.74*math.sin(a), 0.86-0.924*math.sin(a)
    end
    k:tube(7.97,0.46,0, 7.97,6.11,0, 0.265,0.178,6,iron)
    local u, v, w = point(0)
    for i = 1, n do
        local x, y, z = point(i)
        k:tri(7.97,6.08,0.12, u,v,w, x,y,z, i%3 == 0 and 0xcacdbc or 0xe7e2cd)
        k:tri(7.97,5.97,-0.17, x,y,z, u,v,w, 0x648282)
        if k.detail == 0 then k:tube(x,y,z, u,v,w, 0.042,0.042,4,iron) end
        if i%(n/3) == 0 then k:tube(x,y,z, 7.97,7.045,1.92, 0.037,0.037,4,iron) end
        u, v, w = x, y, z
    end
    k:tube(7.97,6.88,1.61, 7.97,7.13,2.1, 0.19,0.13,6,red)
end

return function(k)
    tower(k)
    if k.detail < 2 then dipole(k) end
    dish(k)
    k:tube(10.46,-0.24,-4.64, 10.46,10.22,-4.64, 0.167,0.097,5,M.planks+0x68513e)
    k:box(10.46,9.81,-4.64, 2.6,0.13,0.14,iron)
end
