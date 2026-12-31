local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local road = require("games.linden.klint.lanes.profile").road
local Paving = {}
local frequency = {freight=38,mill=24,tenement=19,estate=16,quay=14,loft=11,finance=4,luxury=3,park=3}
local seam = M.asphalt+0x282522
local patches = {Repairs.plattentausch,Repairs.nahtverguss,Repairs.stopfbeton,Repairs.kabelschlitz}

-- A settlement crack starts at a joint and forks into a finer hairline.
function Paving.crack(k,seed)
    local z = 0.19+seed%5*0.073
    Paint.stroke(k,0.005,0.029,seam,{-1,0,-0.65,0.05,-0.37,z,0.04,z-0.07,0.17,z,0.61,z-0.24})
    Paint.stroke(k,0.005,0.015,seam,{-0.37,z,-0.31,z+0.23,-0.12,z+0.31,-0.05,z+0.49})
end

-- Match the existing pothole repairs on the opposite side of the harbour streets.
function Paving.lane(k,p,road)
    local seed = math.floor(p.x*17+p.z*31)
    if seed%13==0 then
        Repairs.nahtverguss(k:at(0,road,-1.68,seed%70-35))
    elseif p.worn and seed%4==0 then
        Paving.crack(k:at(0,road,-1.97,seed%32-16),seed)
    end
end

-- Decorate one full slab or return true to cut the kerb beside it instead.
function Paving.slab(k,s,t,x,step,seed,style)
    local roll = (seed*37+math.floor(x*19))%101
    if roll>=(frequency[style] or 0) then return end
    local center = (x+step)*s
    if style=="luxury" or style=="finance" or style=="park" then
        Paint.sheet(k,center,0.154,(road+1.14)*t,step*2-0.04,1.62,M.flags+0x8c877c)
    elseif seed%3==0 then
        return true
    elseif seed%3==1 then
        Paving.crack(k:at((x+1.01)*s,0.15,(road+1.1)*t,s==1 and 0 or 180),seed)
    else
        local repair = patches[math.floor(seed/7)%#patches+1]
        repair(k:at(center,0.15,(road+0.9+seed%5*0.11)*t,seed%2*180))
    end
end

return Paving
