local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Patina = require("games.linden.scenery.traces.models.patina")
local Posters = require("games.linden.scenery.traces.models.posters")
local Spills = require("games.linden.scenery.traces.models.spills")
local Wrappers = require("games.linden.scenery.traces.models.wrappers")
local iron, zinc = M.iron+0x303437, M.iron+0x565956
local masonry, cement = M.salt+0x5f3b31, M.exterior(M.concrete)+0x757066
local litter = {Wrappers.faltkarton,Wrappers.pizzaschachtel,Wrappers.schmutzbeutel,Wrappers.versandtasche}

local function shutter(k,w,z)
    k:box(0,1.56,z,w+0.3,3.12,0.16,iron)
    k:box(0,3.22,z,w+0.54,0.34,0.46,zinc)
    if k.detail > 1 then return end
    for i = 0,17 do
        k:box(0,i*0.16+0.14,z+0.085,w,0.142,0.072,zinc)
    end
    k:box(0,0.18,z+0.11,w,0.12,0.085,iron)
    k:box(0,0.27,z+0.17,0.16,0.21,0.05,0x927149)
    k:box(0,1.03,z+0.15,0.53,0.08,0.08,iron)
end

-- Water and power lines run along the unlit back of each shuttered bay.
local function conduits(k,w,z)
    local dx = w*0.35
    for i = 1,3 do
        local y = 2.63+i*0.21
        k:rod(-w/2,y,z, w/2,y,z,0.068,i == 1 and M.iron+0x73503e or zinc,6)
    end
    for s = -1,1,2 do
        k:box(s*dx,2.98,z,0.11,0.93,0.18,iron)
        k:box(s*dx,1.16,z,0.135,2.32,0.135,zinc)
        k:box(s*dx,2.42,z,0.54,0.69,0.24,iron)
        k:box(s*dx,2.42,z-0.13,0.43,0.61,0.04,zinc)
    end
    k:box(0,2.23,z,w*0.47,0.47,0.12,iron)
    for i = -2,2 do k:box(0,2.23+0.082*i,z-0.08,w*0.46,0.039,0.082,zinc) end
end

return function(k,b)
    local w,h,z = b.w,b.h,b.d/2-0.2
    local bays = w>9 and 2 or 1
    k:box(0,(h-0.28)/2,0,w-0.04,h-0.28,2*z,bays == 2 and masonry or cement)
    k:box(0,h-0.14,0,w,0.28,b.d+0.08,iron)
    for i = 1,bays do
        shutter(k:at((i-(bays+1)/2)*w/bays,0,0),w/bays-0.97,z)
    end
    if k.detail > 1 then return end
    conduits(k,w,-z-0.05)
    k:box(0,0.21,-z-0.07,w-0.05,0.41,0.16,iron)
    if k.detail > 0 then return end
    local back = k:at(0,0,-z-0.016,180)
    Patina.rostfahne(back:at(0.2,2.02,0))
    Posters.abrisszettel(back:at(-1.04,1.34,0))
    Posters.druckreste(back:at(-0.67,1.36,0.005))
    local seed = math.floor(b.x*7)
    for i = 1,6 do
        local x = (i-3.5)*w/7
        local side = i%2 == 0 and -1 or 1
        local y = 0.051+i*0.001
        Paint.spot(k,x,y,side*(z+0.54),0.57,0.42,M.asphalt+0x242526,{0.94,1.3,0.76,1,1.46,0.89,0.52})
    end
    for s=-1,1,2 do
        litter[(seed+s)%#litter+1](k:at(b.outer*(w/2+0.43),0.041,s*0.78,seed+s*47))
    end
    Spills.oelhaut(k:at(0,0.052,z+0.98,seed%31))
end
