local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Spills = require("games.linden.scenery.traces.models.spills")
local wall = require("games.linden.klint.lanes.profile").wall
local gutter = M.concrete+0x6d6960
local rubber, oil, slab = {M.asphalt+0x55524c,M.asphalt+0x4d4a45}, M.concrete+0x57524a, M.concrete+0x6f6a60
local first, drain, last = wall, wall+0.7, 48
local blot = {1,0.71,1.13,0.82,1.24,0.66,0.97,1.16}
local stains = {Spills.oelhaut,Spills.fassabdruck,Spills.wasserstand,Spills.schlammfahne}

-- The space between the rear wall and the middle of the block. Narrow or rebuilt plots have no alley.
local function depth(cell)
    local least = 24
    for _,b in ipairs(cell.houses) do
        if b.rebuilt or b.levels then return end
        least = math.min(least,24+(b.z-b.facing*b.d/2-cell.z)*cell.sz)
    end
    return least>2.6 and least<12 and least
end

-- A poured slab in front of a back door, with the remains of its loading bay lines.
local function pad(k,x,deep,t,seed)
    local d = math.min(2.6,deep-1.4)
    local z = (deep-d/2)*t
    k:box(x,0.004,z,5.2,0.032,d,slab)
    if k.detail>0 then return end
    for side=-1,1,2 do Paint.sheet(k,x+side*1.16,0.022,z,0.11,d*0.84,M.chalk+0x9d8442) end
    Paint.spot(k,x+0.5-seed%3*0.4,0.023,z-0.2*t,0.66,0.38,oil,blot)
    Repairs.nahtverguss(k:at(x-1.9,0.022,z,90))
end

-- Distances run from the avenue into the block. Each tile wears its own half at random spots.
local function wear(k,s,t,deep,seed)
    for i=0,2 do
        local u,v = first+4+(seed+i*149)%31,deep*(0.35+(seed+i*5)%4*0.12)
        stains[(seed+i)%#stains+1](k:at(-u*s,0.006+i*0.002,v*t,seed*(i+1)%180))
    end
    Repairs.teerflicken(k:at(-(20+seed%19)*s,0.008,deep*0.45*t,seed%90))
end

-- Neighbouring stretches share an edge, so that the rolled gravel reads as one uneven track.
-- It runs out of sight below the paving of set-back walls and the poured slabs.
local function track(k,s,t,seed)
    local x,a,b = first,0.72,1.18
    for i=1,8 do
        local u = first+(last-first)*i/8
        local c,d = 0.68+(seed+i*37)%23*0.011,1.06+(seed+i*53)%29*0.014
        local color = rubber[(seed+i)%2+1]
        local function face(x1,z1,x2,z2,x3,z3)
            if s*t>0 then x2,z2,x3,z3 = x3,z3,x2,z2 end
            k:tri(-x1*s,0.009,z1*t,-x2*s,0.009,z2*t,-x3*s,0.009,z3*t,color)
        end
        face(x,a,x,b,u,d)
        face(x,a,u,d,u,c)
        x,a,b = u,c,d
    end
end

-- Delivery vans polish two tracks beside the runnel in the middle of the alley.
-- The drain slab meets the lowest edge of the apron, and the runnel starts behind it.
return function(g,cell,detail)
    local deep = depth(cell)
    if not deep then return end
    local s,t,seed = cell.sx,cell.sz,cell.variant
    local k = Frame.new(g,cell,{x=cell.x+24*s,y=0,z=cell.z-24*t,yaw=0},detail)
    local length,middle = last-drain,(drain+last)/2
    k:box(-middle*s,0.001,0.2*t,length,0.034,0.4,gutter)
    k:box(-(first+drain)/2*s,0.003,deep/2*t,drain-first,0.034,deep,slab)
    for _,b in ipairs(cell.houses) do pad(k,b.x-cell.x-24*s,deep,t,b.seed) end
    if detail>1 then return end
    track(k,s,t,seed)
    if detail==0 then wear(k,s,t,deep,seed) end
end
