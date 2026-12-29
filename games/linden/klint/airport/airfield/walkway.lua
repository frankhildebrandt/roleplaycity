local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local white, green = M.chalk+0xe0dcc9, M.chalk+0x32635e

-- Join the three pavement strips at the bisectors so both edges stay continuous.
local turn = math.atan2(19,11)
local function strip(k,r,y,color)
    local m = r*math.tan(turn/2)
    local function span(x,z,u,v,a,b)
        k:tri(x-r,y,z+a, u-r,y,v+b, u+r,y,v-b, color)
        k:tri(x-r,y,z+a, u+r,y,v-b, x+r,y,z-a, color)
    end
    span(0,0,0,14,0,m)
    span(0,14,19,25,m,m)
    span(19,25,19,30,m,0)
end

local function arrow(k)
    Paint.sheet(k,0,0.058,0.29,0.32,1.37,white)
    k:tri(0,0.058,-1.23,-0.83,0.058,-0.37,0.83,0.058,-0.37,white)
end

return function(k)
    if k.detail > 1 then return end
    strip(k,1.74,0.046,M.chalk+0x253437)
    strip(k,1.63,0.05,white)
    strip(k,1.47,0.054,green)
    for i=1,8 do Paint.sheet(k,0,0.058,i*0.73+5.7,2.52,0.36,white) end
    arrow(k:at(0,0,3.15))
    for _, t in ipairs({0.18,0.5,0.82}) do
        arrow(k:at(19*t,0,14+11*t,math.deg(turn)))
    end
    arrow(k:at(19,0,26.8,28))
end
