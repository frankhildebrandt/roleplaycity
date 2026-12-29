local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Hull = {}
local iron, oxide = M.iron+0x33474b, M.iron+0x9e4431
local ribs = {
    {-12.5,2.13,3.04}, {-9.3,2.86,2.8}, {-3.5,3.25,2.78}, {1.6,3.01,2.96},
    {4.4,2.26,3.44}, {6.5,0.94,3.91}, {7.56,0.08,4.24},
}
local blocks = {-10.9,-7.2,-3.8,0,3.7}

-- Split the taper at the ribs, leaving both shoulder passages open all the way to the stern.
function Hull.build(site)
    for i = 2, #ribs do
        local a, b = ribs[i-1], ribs[i]
        site:box(0,(a[3]-1.5)/2,(a[1]+b[1])/2, (a[2]+b[2])*0.92,a[3]+1.5,b[1]-a[1])
    end
    site:box(0,0.02,-13.17, 2.44,2.5,1.34)
    for _, z in ipairs(blocks) do
        for s = -1, 1, 2 do site:box(s*2.79,-1.36,z, 0.73,0.28,0.65,C.oak,1) end
    end
end

-- Sweep the keel, antifouling paint, waterline and sheer strake along the same stations.
local function side(k, a, b, hand)
    local z, w, h = unpack(a)
    local v, d, t = unpack(b)
    local x, y, u, r = 0, -0.75, 0, -0.75
    local function strip(scale, top, endTop, color)
        local m, n = hand*w*scale, hand*d*scale
        k:tri(x,y,z, m,top,z, n,endTop,v, color)
        if z ~= v or x ~= u then k:tri(x,y,z, n,endTop,v, u,r,v, color) end
        x, y, u, r = m, top, n, endTop
    end
    strip(0.61,0.02,0.02,oxide)
    strip(0.88,1.1,1.1,oxide)
    strip(0.89,1.24,1.24,C.cream)
    strip(1,h,t,iron)
    if k.detail > 1 or z == v then return end
    k:rod(x,h,z, u,t,v, 0.083,C.ochre)
    k:rod(x*0.979,h-0.42,z, u*0.979,t-0.42,v, 0.063,C.cream)
    if k.detail == 0 then
        local a = hand*w*0.941
        k:rod(a,1.95,z, a*1.07,h,z, 0.054,C.rust)
        if w > 2.6 then
            k:rod(a*0.99,2.08,z, a*1.024,2.08,z, 0.267,C.copper,9)
            k:rod(a*1.023,2.08,z, a*1.032,2.08,z, 0.172,C.coal,9)
        end
    end
end

local function screw(k)
    k:rod(0,0,-12.1, 0,0,-13.59, 0.212,C.iron,8)
    k:tube(0,0,-13.25, 0,0,-13.84, 0.338,0.109,9,C.copper)
    for i = 0, 3 do
        local a = i*math.pi/2
        local x, y = math.cos(a), math.sin(a)
        k:rod(0.16*x,0.16*y,-13.35, x-y*0.34,y+x*0.34,-13.45, 0.173,C.ochre,6)
        k:tube(x-y*0.34,y+x*0.34,-13.45, 1.15*x-0.63*y,1.15*y+0.63*x,-13.31, 0.224,0.066,6,C.copper)
    end
end

function Hull.draw(k)
    for i = 2, #ribs do
        local a, b = ribs[i-1], ribs[i]
        side(k,a,b,1)
        side(k,b,a,-1)
        local z, w, h = unpack(a)
        local v, d, t = unpack(b)
        k:tri(-w,h,z, -d,t,v, d,t,v, C.oak)
        k:tri(-w,h,z, d,t,v, w,h,z, C.oak)
    end
    local stern, bow = ribs[1], ribs[#ribs]
    side(k,{stern[1],-stern[2],stern[3]},stern,1)
    side(k,bow,{bow[1],-bow[2],bow[3]},1)
    k:box(0,3.43,-6.23, 3.89,1.14,4.84,M.iron+0xdab97c)
    k:box(0,4.54,-6.23, 3.78,1.08,4.76,M.glass+0x37545a)
    k:box(0,5.19,-6.23, 4.33,0.22,5.08,iron)
    k:post(0,4.88,-7.55, 0.225,3.29,C.cream,0.126,6)
    if k.detail > 1 then return end
    k:box(0,-0.63,-2.16, 0.31,0.28,19.12,oxide)
    screw(k)
    for i = -1, 1 do
        k:box(1.75*i,4.53,-3.828, 0.119,1.08,0.096,C.cream)
        for hand = -1, 1, 2 do k:box(hand*1.907,4.53,-6.23+i*2.28, 0.12,1.08,0.12,C.cream) end
    end
    k:box(0,7.24,-7.55, 4.81,0.126,0.114,C.cream)
    k:rod(0,8.12,-7.55, 0,4.21,7.5, 0.026,C.coal)
    for _, z in ipairs(blocks) do
        k:box(0,-1.11,z, 1.24,0.78,0.96,C.oak)
        for hand = -1, 1, 2 do
            k:rod(hand*2.97,-1.46,z, hand*1.79,0.15,z, 0.123,C.wood)
        end
    end
end

return Hull
