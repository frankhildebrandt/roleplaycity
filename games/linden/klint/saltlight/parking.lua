local Site = require("games.linden.klint.saltlight.site")
local Planting = require("games.linden.klint.planting")
local Markings = require("games.linden.klint.parking.markings")
local F = require("games.linden.klint.saltlight.finish")
local Parking = {}
local p = Site.parking
local w,d = p.w/2,p.d/2

-- A hedge bank on three sides hides the cars from the road and the neighbour. One gap leads to the footpath.
local function border(b,u1,u2,v1,v2,seed)
    b:wall(u1,u2,v1,v2,-0.3,0.42,F.coping)
    b:box(u1+0.1,u2-0.1,v1+0.1,v2-0.1,0.42,0.44,F.soil)
    local u,v,wide = (u1+u2)/2,(v1+v2)/2,u2-u1>v2-v1
    b:draw(u,v,1,function(k) Planting.border(k:at(u,0.44,v,wide and 0 or 90),(wide and u2-u1 or v2-v1)-0.3,seed,true) end)
end

local function lamp(b,u,v,side)
    b:wall(u-0.06,u+0.06,v-0.06,v+0.06,0,4.3,F.iron)
    b:box(math.min(u,u+side*1.6),math.max(u,u+side*1.6),v-0.05,v+0.05,4.24,4.32,F.iron,2)
    b:box(u+side*1.25-0.38,u+side*1.25+0.38,v-0.13,v+0.13,4.17,4.24,F.glow,2)
    b:light(u+side*1.25,4,v,12,0xffe2b0,1.25,false,true)
end

-- The asphalt ends inside the stone of the banks.
function Parking.build(b)
    b:box(-w+0.01,w-0.01,-d+0.01,d-0.01,-0.3,0,F.asphalt)
    b:box(-3.2,3.2,d-0.01,p.road,-0.3,0,F.asphalt)
    b:draw(0,0,1,function(k)
        Markings.lot(k,p)
        Markings.entry(k,d)
    end)
    border(b,-w,-w+1.1,-d,d,3)
    border(b,w-1.1,w,-d,6,5)
    border(b,w-1.1,w,12,d,8)
    border(b,-w+1.1,w-1.1,-d,-d+0.9,6)
    border(b,-w+1.1,-3.5,d-0.9,d,4)
    border(b,3.5,w-1.1,d-0.9,d,7)
    for s=-1,1,2 do
        for _,v in ipairs({-9,5}) do lamp(b,s*(w-0.55),v,-s) end
    end
end

return Parking
