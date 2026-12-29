local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local spills = require("games.linden.scenery.traces.models.spills")
local terminal = require("games.linden.klint.rental.terminal")
local stations = require("games.linden.klint.rental.stations")
local yellow,cream = M.chalk+0xd09b43,M.chalk+0xe2d6b1

-- The apron runs from the curb cut to the back of a 3.6 by 6.6 metre return bay.
local function bay(k,p)
    if k.detail==3 then return end
    local a = p.apron
    local centre = math.abs(a.x-p.x)
    k:box(0,a.y-0.045,centre,a.d,0.09,a.w,M.asphalt+0x424443)
    for s=-1,1,2 do
        Paint.sheet(k,s*1.8,0.04,0,0.117,6.6,yellow)
        Paint.sheet(k,s*1.373,0.04,3.3,0.971,0.117,yellow)
    end
    Paint.sheet(k,0,0.04,-3.3,3.72,0.117,yellow)
    if k.detail>1 then return end
    for i=-4,4 do Paint.sheet(k,-2.446,0.041,i*0.651,0.998,0.112,yellow,-36) end
    Paint.sheet(k,0,0.038,5.69,0.22,1.68,cream)
    k:tri(-0.659,0.038,4.87,0.659,0.038,4.87,0,0.038,4.03,cream)
    if k.detail>0 then return end
    spills.oelhaut(k:at(0.13,0.03,-1.34,p.x))
    spills.tropfspur(k:at(-0.176,0.03,-0.44,78))
    spills.reifenbogen(k:at(0.88,0.03,5.28,82))
end

return function(site)
    for _,p in ipairs(stations) do
        local x,z,angle = p.terminalX,p.terminalZ,math.deg(p.yaw)
        local side = math.sin(p.yaw)
        site.part(bay,p.x,p.z,angle,p)
        site.part(terminal,x,z,angle)
        site.solid(x,z,0.844,0.61,1.91,0,angle+30)
        site.sign("CAR RETURN",x+side*0.033,3.072,z-side*1.499,angle,0.295,0xffedcb)
        site.light(x+side*0.25,2.67,z-side*1.35,5.9,0xffde9d,1.31)
    end
end
