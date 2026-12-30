local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Paving = require("games.linden.klint.wear.paving")
local cut, filler = M.asphalt+0x35312d, M.concrete+0x89857a
local exposed = M.concrete+0x50493d

-- A saw cut stops at the expansion joint. The opposite slab has lost its edge.
local function joint(k,width)
    Paint.sheet(k,0,0.002,0.35,width,0.7,cut)
    Paint.sheet(k,0,0.004,0.36,width-0.058,0.644,filler)
    k:tri(-0.88,0.002,-0.01,0.12,0.002,-0.01,-0.36,0.002,-0.23,exposed)
    k:tri(-0.32,0.002,-0.01,0.63,0.002,-0.01,0.16,0.002,-0.16,exposed)
    Paint.stroke(k,0.005,0.043,cut,{-0.36,-0.18,-0.52,-0.45,-0.45,-0.53,-0.74,-0.92,-0.78,-1.23})
    for i=-2,2 do
        Paint.sheet(k,i*0.17,0.006,0.51,0.022,0.24,0x776f61,13)
    end
end

-- Keep the crane rails, stacks and tank foundations clear. The central haul route changes at each yard.
return function(k,site)
    local side = site.z%48<24 and 1 or -1
    local x = site.crane and 4.5+side*2 or site.plant and -2 or 2+side*0.5
    joint(k:at(x,0.034,0,side==1 and 0 or 180),site.crane and 2.45 or 1.68)
    if not site.plant then
        Paving.crack(k:at(x-0.9,0.033,side*(4.875-1),90*side),site.z)
        Repairs.nahtverguss(k:at(x,0.034,-side*9.75,9*side))
    else
        Repairs.stopfbeton(k:at(-0.4,0.034,-side*4.875,35))
    end
end
