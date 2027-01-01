local Models = require("games.linden.vehicles.catalog")
local M = require("games.linden.scenery.materials")
local iron,steel = M.iron+0x293133,M.iron+0xb8bec0
local Vehicles = {}

-- Vehicle meshes supply radians and may tilt the part around either horizontal axis.
local function box(k,x,y,z,w,h,d,color,yaw,pitch,roll)
    k.g:box(k.x+k.c*x+k.s*z,k.y+y,k.z-k.s*x+k.c*z,w,h,d,color,k.yaw+(yaw or 0),pitch,roll)
end

-- Stripped shells rest on steel beams. Leave the axles bare for the salvage stacks.
local function shells(k,x,z,turn,color)
    if k.detail>2 then return end
    for level=0,1 do
        local a = k:at(x,0.026+level*1.67,z,turn+level*176)
        a.triangle,a.box = a.tri,box
        Models[2+level].build(a,2,level==0 and M.iron+0x814933 or M.iron+color,0x44332e)
        for s=-1,1,2 do
            a:box(0,0.085,s*1.12,2.24,0.17,0.25,iron)
            for t=-1,1,2 do a:box(s*1.12,0.82,t*1.12,0.13,1.65,0.15,M.iron+0x55403a) end
            if k.detail<2 then
                a:box(s*1.19,0.58,0,0.039,0.109,2.32,0x926642)
                a:box(s*1.19,1.32,0,0.039,0.117,2.32,0x75513a)
            end
        end
    end
end

function Vehicles.stack(b,x,z,turn,color)
    b:part(shells,x,z,turn,color)
    b:solid(x,1.64,z,2.47,3.28,4.76,turn)
end

return Vehicles
