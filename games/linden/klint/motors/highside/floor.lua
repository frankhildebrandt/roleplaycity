local P = require("games.linden.klint.motors.highside.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Spills = require("games.linden.scenery.traces.models.spills")
local Floor = {}

-- Sealed screed inside an orange line, with a drain along the lifts and the marks of daily work.
function Floor.workshop(k,w,d)
    k:box(0,0.0095,0,w,0.007,d,M.concrete+0x5d686c)
    for s=-1,1,2 do
        k:box(s*(w/2-0.12),0.0135,0,0.08,0.003,d-0.16,M.chalk+0xd9561f)
        k:box(0,0.0135,s*(d/2-0.12),w-0.32,0.003,0.08,M.chalk+0xd9561f)
    end
    if k.detail>0 then return end
    k:box(0,0.0135,-1.9,w-1.4,0.003,0.24,P.black)
    for i=0,math.floor((w-1.4)/0.09) do k:box(-(w-1.4)/2+0.045+i*0.09,0.0165,-1.9,0.036,0.004,0.22,P.steel) end
    Spills.oelhaut(k:at(-1.1,0.0135,0.4,20))
    Spills.tropfspur(k:at(2.9,0.0135,-0.7,64))
    Spills.tropfspur(k:at(-3.6,0.0135,-3.4,-20))
    for i=0,2 do Paint.stroke(k,0.0145,0.1,0x3a4143,{-4.6+i*0.3,d/2-0.4,-4.2+i*0.26,2.4,-3.4+i*0.2,0.9}) end
end

-- Oak boards under the machines on show, held by a steel edge.
function Floor.show(k,w,d)
    k:box(0,0.011,0,w,0.01,d,M.planks+0x8d6a48)
    for s=-1,1,2 do
        k:box(s*(w/2+0.02),0.01,0,0.04,0.016,d+0.08,P.iron)
        k:box(0,0.01,s*(d/2+0.02),w,0.016,0.04,P.iron)
    end
end

-- A ribbed rubber mat for standing at the lift.
function Floor.mat(k,w,d)
    k:bevel(0,0.02,0,w,0.02,d,P.rubber,0.01,0.008)
    if k.detail>0 then return end
    for i=1,math.floor(w/0.08)-1 do k:box(-w/2+i*0.08,0.031,0,0.03,0.003,d-0.08,0x30363a) end
end

return Floor
