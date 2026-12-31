local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local white, green = M.chalk+0xe0dcc9, M.chalk+0x32635e
local rubber, faded = M.wear+0x244d4b, M.chalk+0x49716a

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

-- Match the two wheels of the cabin case on the baggage belt.
local function wheels(k,points)
    for s=-1,1,2 do
        Paint.stroke(k:at(s*0.143,0,0),0.056,0.029,rubber,points)
    end
end

-- Shoes cut the inside corners. The short wheel marks end before each arrow or crossing.
local function wear(k)
    wheels(k:at(19,0,25),{0.87,3.38, 0.82,1.66, 0.72,1.05, 0.46,0.52})
    Paint.spot(k:at(18.47,0,24.98,32),0,0.056,0,0.27,0.63,faded,{1,0.7,1,0.85,0.94,1.2,0.82,0.64})
    local diagonal = k:at(0,0,14,math.deg(turn))
    wheels(diagonal,{-0.41,16.3, -0.48,15.2, -0.44,13.3})
    wheels(diagonal,{0.55,9.43, 0.57,8.91, 0.54,7.23})
    Paint.spot(k:at(0.27,0,14.01,42),0,0.056,0,0.29,0.58,faded,{0.76,1,1.14,0.75,1,0.86,1,0.61})
    wheels(k,{1.32,14.21, 0.69,13.68, 0.54,13.2, 0.51,12.02})
    wheels(k,{0.54,1.52, 0.62,0.64, 0.59,0.08})
end

return function(k)
    if k.detail > 1 then return end
    strip(k,1.74,0.046,M.chalk+0x253437)
    strip(k,1.63,0.05,white)
    strip(k,1.47,0.054,green)
    if k.detail==0 then wear(k) end
    for i=1,8 do Paint.sheet(k,0,0.058,i*0.73+5.7,2.52,0.36,white) end
    arrow(k:at(0,0,3.15))
    for _, t in ipairs({0.18,0.5,0.82}) do
        arrow(k:at(19*t,0,14+11*t,math.deg(turn)))
    end
    arrow(k:at(19,0,26.8,28))
end
