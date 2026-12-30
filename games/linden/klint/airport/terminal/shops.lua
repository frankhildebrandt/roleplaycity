local F = require("games.linden.klint.airport.terminal.fixtures")
local M = require("games.linden.scenery.materials")
local displays = require("games.linden.klint.airport.terminal.displays")
local shops = require("games.linden.klint.airport.concessions")
local Paint = require("games.linden.scenery.traces.paint")
local mark = require("games.linden.klint.houses.marks")
local iron,brass = M.iron+0x2c3333,0xb89668

local function storefront(k,b)
    if k.detail>1 then return end
    local w=b.w
    k:box(0,0.036,-2.46,w,0.017,4.92,M.planks+0x694e40)
    k:box(0,1.735,-4.83,w,3.44,0.27,M.brick+0x875844)
    k:box(0,3.6,-2.37,w,0.29,5.67,iron)
    k:box(0,3.17,0.22,w-0.04,0.97,0.44,b.color)
    k:box(0,2.75,0.45,w-0.07,0.047,0.06,b.ink)
    mark({box=function(_,x,y,z,width,height,depth,color,a)
        Paint.face(k,x,y,z,width,height,color,math.deg(a))
    end},b,-w/2+0.54,3.22,0.48)
    for s=-1,1,2 do
        local x=s*(w/2-0.08)
        k:box(x,1.65,-2.3,0.16,3.29,4.79,M.planks+0x593e32)
        k:box(x,1.38,0.14,0.15,2.76,0.13,brass)
        k:box(0,3.4,-2+s*1.28,w-0.55,0.062,0.18,0x01ffe0ab)
    end
    if b.stock then
        k:box(0,0.53,-1.71,w-0.3,1,0.83,b.color)
        k:box(0,1.025,-1.71,w-0.21,0.11,1.01,0xc0ad8e)
        k:box(0,0.14,-1.29,w-0.34,0.14,0.08,iron)
        for i=-6,6 do k:box(i*0.244,0.59,-1.28,0.033,0.72,0.053,brass) end
        k:box(0.94,1.2,-1.54,0.16,0.27,0.16,iron)
        k:box(0.94,1.39,-1.54,0.54,0.35,0.081,iron)
        k:box(0.94,1.39,-1.49,0.47,0.27,0.025,0x01447369)
    end
    if k.detail==0 then displays[b.kind](k) end
end

return function(site)
    F.sign(site,"DUTY FREE",90.35,4.34,39.84,0,4.24)
    for _,b in ipairs(shops) do
        local o=b.origin
        site.part(storefront,o.x,o.z-13056,o.yaw,b)
        local function solid(u,v,w,d,h,y)
            local x,z=b.point(u,v)
            if math.abs(o.yaw)==90 then w,d=d,w end
            site.solid(x,z,w,d,h,y)
        end
        solid(0,-4.83,b.w,0.27,3.65)
        solid(0,-2.37,b.w,5.67,0.29,3.45)
        for s=-1,1,2 do solid(s*(b.w/2-0.08),-2.38,0.16,5.1,3.5) end
        if b.stock then
            solid(0,-1.71,b.w-0.21,1.01,1.08)
            solid(0,-4.08,3.4,0.98,2.37)
        else
            for s=-1,1,2 do solid(s*1.14,-2.36,0.76,2.61,1.97) end
        end
        local x,z=b.point(0.39,0.51)
        site.sign(b.name,x,3.22,z,o.yaw,math.min(0.45,1.38*(b.w-1.37)/#b.name),b.ink)
        x,z=b.point(0,-1.4)
        site.light(x,3.07,z,5.4,b.kind=="snack" and 0xd5f3ff or 0xffddaa,1.59)
    end
end
