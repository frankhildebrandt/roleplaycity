local M = require("games.linden.scenery.materials")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Parts = require("games.linden.klint.airport.airfield.fleet.parts")
local canvas,brass = M.wear+0x8d3a2c,M.iron+0xa98a4c

-- Turns of hose lie side by side between two pressed discs.
local function reel(k,x,y,z)
    if k.detail>0 then
        k:rod(x,y,z-0.39,x,y,z+0.39,0.25,canvas,7)
        return
    end
    local profile = {{-0.4,0.06},{-0.4,0.3,Parts.zinc},{-0.375,0.3,Parts.steel},{-0.375,0.235,Parts.zinc}}
    local turns = 6
    local width = 0.75/turns
    for i=0,turns-1 do
        local a = -0.375+i*width
        profile[#profile+1] = {a+width/2,0.262,canvas}
        profile[#profile+1] = {a+width,0.235,canvas}
    end
    for _,p in ipairs({{0.375,0.3,Parts.zinc},{0.4,0.3,Parts.steel},{0.4,0.06,Parts.zinc}}) do profile[#profile+1] = p end
    Surface.turn(k,x,y,z,profile,12)
    k:rod(x,y,z-0.5,x,y,z+0.5,0.05,Parts.iron,5)
end

-- The open locker on one side: reel, pump outlets with caps, and the branch pipe in its spring clips.
return function(k,side,z)
    reel(k,side*0.9,2.42,z)
    k:box(side*0.86,1.44,z,0.62,0.03,1.12,Parts.zinc)
    k:box(side*0.6,1.76,z,0.12,0.62,1.1,Parts.zinc)
    if k.detail>0 then return end
    for i=-1,1,2 do
        local f = k:at(side*0.66,1.66,z+i*0.32,side*90)
        f:rod(0,0,0,0,0,0.16,0.075,brass,7)
        f:rod(0,0,0.16,0,0,0.22,0.095,Parts.iron,7)
    end
    local x = side*1.1
    k:cord(0.024,canvas,{side*1.13,2.36,z+0.2, side*1.15,2.1,z+0.2, side*1.13,1.98,z+0.3, x,1.96,z+0.4})
    k:tube(x,1.96,z+0.4,x,1.96,z+0.02,0.03,0.02,6,Parts.dark)
    k:tube(x,1.96,z+0.02,x,1.96,z-0.24,0.018,0.034,6,brass)
    for _,s in ipairs({0.3,-0.06}) do k:box(side*0.86,1.93,z+s,0.44,0.02,0.05,Parts.steel) end
    for i=-1,1,2 do k:rod(side*0.65,1.94,z+i*0.09-0.2,side*0.68,1.94,z+i*0.09-0.2,0.055,Parts.clear,8) end
end
