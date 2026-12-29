local M = require("games.linden.scenery.materials")
local Fixtures = require("games.linden.places.cape.fixtures")
local rust, iron, dark = M.iron+0x9e4f30, M.iron+0x534b47, 0x292e31
local Headframe = {}
local x, z = -1.25, -2.184

function Headframe.install(site)
    for s = -1, 1, 2 do
        local u = x+2.521*s
        for t = -1, 1, 2 do
            site:box(u,0.294,z+t*1.548, 1.03,0.704,1.061,M.concrete+0x8e8576)
            for i = 0, 2 do
                local a = (i+0.5)/3
                site:box(u-1.11*s*a,2.1+i*3.1,z+t*(1.548-0.73*a), 0.573,3.102,0.535)
            end
        end
    end
    site:box(x,9.792,z, 5.61,0.342,3.57)
    site:box(x,11.52,z+1.183, 3.18,3.18,0.42)
    site:box(x,2.715,z+1.184, 1.419,0.953,1.455)
    site:light(x,9.091,z+1.672, 12.31,0xec9742,1.15,true)
end

local function wheel(k)
    local y, v = 11.59, z+1.18
    local n = ({24,16,12,8})[k.detail+1]
    Fixtures.ring(k,x,y,v+0.16, 1.32,1.62,n,rust,true)
    k:tube(x,y,v-0.43, x,y,v+0.37, 0.25,0.25,8,iron)
    for i = 0, 3 do
        k:box(x,y,v, 3.066,0.129,0.22,iron,i*math.pi/4)
    end
    if k.detail < 2 then
        for i = 1, n do
            local a, b = 2*math.pi*i/n, 2*math.pi*(i-1)/n
            k:tube(x+1.49*math.sin(a),y+1.49*math.cos(a),v, x+1.49*math.sin(b),y+1.49*math.cos(b),v,
                   0.135,0.135,4,rust)
        end
    end
end

function Headframe.draw(k)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            local u, v = x+2.521*s, z+t*1.548
            k:tube(u,0.13,v, u-1.11*s,9.8,z+t*0.818, 0.288,0.224,4,rust)
            if k.detail < 2 then
                for i = 0, 2 do
                    local a, b = 1.537-i*0.241, u-0.37*s*i
                    k:tube(b,0.543+i*3.04,z+t*a, b-0.37*s,3.583+i*3.04,z-t*(a-0.241), 0.092,0.092,4,iron)
                end
            end
        end
        k:tube(x+2.214*s,3.92,z-1.24, x-1.43*s,9.7,z-0.86, 0.112,0.112,4,iron)
        k:tube(x+1.18*s,9.86,z+0.843, x,11.63,z+0.84, 0.113,0.113,4,rust)
    end
    k:box(x,9.804,z, 5.61,0.353,3.57,rust)
    wheel(k)
    if k.detail == 3 then return end
    k:box(x,6.313,z, 3.952,0.28,2.372,iron)
    k:box(x,3.921,z, 4.405,0.242,2.749,rust)
    k:tube(x,9.807,z+1.18, x,3.79,z+1.18, 0.043,0.043,4,dark)
    k:tube(x,2.238,z+1.18, x,3.148,z+1.18, 0.496,0.714,8,iron)
    k:tube(x,3.094,z+1.18, x,3.182,z+1.18, 0.743,0.743,8,rust)
    if k.detail >= 2 then return end
    for s = -1, 1, 2 do
        k:tube(x+s*0.679,3.144,z+1.18, x,3.791,z+1.18, 0.046,0.046,4,dark)
        k:box(x+s*2.479,10.48,z, 0.095,1.176,3.09,iron)
    end
    for i = -3, 3 do k:box(x+i*0.864,10.477,z-1.643, 0.088,1.135,0.084,rust) end
    k:box(x,11.047,z-1.643, 5.348,0.085,0.086,iron)
    k:box(x,9.454,z+1.627, 1.024,0.249,0.343,0x18ffb44c)
end

return Headframe
