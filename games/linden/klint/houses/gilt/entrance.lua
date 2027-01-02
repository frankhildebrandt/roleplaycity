-- What marks the street door of a house in Gilt Terrace: a canvas canopy or the lit marquee of a hotel, with clipped box
-- trees beside it.
local M = require("games.linden.scenery.materials")
local Entrance = {}
local brass,iron,bulb = 0xb99358,M.iron+0x252928,0x01ffcb83
local canvas = M.palette(M.wear,{0x1f3d2e,0x4b2029,0x22304b,0x2c2f31})
local leaves = M.palette(M.leaves,{0x3c5a36,0x2f4b30})
local stone = M.concrete+0xb4ab98

-- The height of the vault at this place across the canopy.
local function vault(t) return 2.72+0.42*math.sqrt(math.max(0,1-t*t)) end

local function canopy(k,z,color)
    local half,out = 1.42,z+2.9
    local n = k.detail==0 and 8 or 4
    for i=1,n do
        local a,b = 2*(i-1)/n-1,2*i/n-1
        local l,r,low,high = a*half,b*half,vault(a),vault(b)
        k:tri(l,low,out,r,high,out,r,high,z,color)
        k:tri(l,low,out,r,high,z,l,low,z,color)
        k:tri(l,2.72,out,r,2.72,out,r,high,out,color)
        k:tri(l,2.72,out,r,high,out,l,low,out,color)
    end
    k:box(0,2.69,(z+out)/2,2*half-0.06,0.03,out-z-0.06,iron)
    k:hem(2.74,function()
        k:panel(0,2.6,out+0.01,2*half+0.04,0.27,color)
        for side=-1,1,2 do k:box(side*half,2.6,(z+out)/2,0.02,0.27,out-z,color) end
    end)
    if k.detail>0 then return end
    k:panel(0,2.49,out+0.018,2*half+0.04,0.035,0xd9c9a2)
    for side=-1,1,2 do
        k:tube(side*half,2.72,out-0.1,side*half,3.86,z+0.05,0.022,0.022,5,brass)
        k:box(side*0.6,2.66,z+1.3,0.16,0.05,0.9,bulb)
    end
end

local function marquee(k,z,color)
    k:box(0,3.02,z+1.15,5.2,0.5,2.3,color)
    for s=-1,1,2 do k:box(0,3.02+s*0.25,z+1.15,5.28,0.05,2.38,brass) end
    k:box(0,2.74,z+1.15,5.06,0.02,2.16,0xe9ddc2)
    if k.detail>0 then return end
    for i=-9,9 do k:box(i*0.28,2.73,z+2.24,0.08,0.07,0.08,bulb) end
    for s=-1,1,2 do k:tube(s*2.3,3.27,z+1.9,s*2.3,4.9,z,0.03,0.03,5,brass) end
end

-- House flags on brass poles slant out above the marquee.
local function flags(k,z,color)
    for s=-1,1,2 do
        local x = s*3.1
        k:tube(x,4.75,z,x,6.55,z+1.7,0.035,0.025,5,brass)
        k:hem(6.3,function() k:box(x,5.62,z+1.12,0.03,1.35,0.95,color) end)
        k:box(x,6.62,z+1.76,0.11,0.11,0.11,brass)
    end
end

local function boxTree(k,x,z,seed)
    k:box(x,0.34,z,0.62,0.56,0.62,stone)
    k:box(x,0.6,z,0.7,0.07,0.7,stone)
    k:tube(x,0.6,z,x,0.95,z,0.05,0.05,5,M.bark+0x574133)
    if seed%2==0 then
        k:tube(x,0.84,z,x,1.16,z,0.2,0.4,9,leaves[1])
        k:tube(x,1.16,z,x,1.44,z,0.4,0.36,9,leaves[2])
        k:tube(x,1.44,z,x,1.66,z,0.36,0.1,9,leaves[1])
    else
        k:tube(x,0.72,z,x,0.95,z,0.28,0.37,9,leaves[2])
        k:tube(x,0.95,z,x,1.98,z,0.37,0.04,9,leaves[1])
    end
end

function Entrance.draw(k,b,p)
    local z,seed = b.d/2,p.seed
    local color = canvas[math.floor(seed/7)%#canvas+1]
    if p.kind=="hotel" then
        marquee(k,z,color)
        if k.detail==0 then flags(k,z,color) end
    else canopy(k,z,color) end
    if k.detail>0 then return end
    for s=-1,1,2 do boxTree(k,s*2.75,z+0.5,seed) end
end

return Entrance
