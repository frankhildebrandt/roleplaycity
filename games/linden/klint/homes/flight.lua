local Stairs = require("games.linden.klint.homes.stairs")
local M = require("games.linden.scenery.materials")
-- The lamp of a half landing: its distance from the end of the spine and its height above the steps.
local Flight = {bracket=0.2,lamp=1.95}
local spine = 0.09
local stone,steel,wood = M.concrete+0x99958a,M.iron+0x3b4243,M.planks+0x6e4d35

local function frame(f)
    return function(u,v) return f.x+u*f.side,f.z-v*f.side end
end

local function tone(f,outside)
    return outside and steel or f.unit and wood or stone
end

-- Treads of both lanes and the half landing between them.
function Flight.draw(put,b,f,outside)
    local at,low = frame(f),b.heights[f.lower]
    local count,run = Stairs.count(b,f),Stairs.run
    local rise,tread = (b.heights[f.upper]-low)/(2*count),run/count
    local color = tone(f,outside)
    local thick = outside and 0.05 or 0.2
    for lane=-1,1,2 do
        for i=1,count do
            local y = low+(lane>0 and i or 2*count-i+1)*rise
            local x,z = at(lane*f.half/2,(i-0.5)*tread)
            put(x,y-thick/2,z,f.half-0.05,thick,tread+0.02,color)
        end
    end
    local x,z = at(0,(run+f.length)/2)
    put(x,low+count*rise-0.1,z,2*f.half,0.2,f.length-run,color)
    local wall = outside and steel or f.unit and 0xd9d0bd or 0xb9b29c
    if outside then
        for i=0,6 do
            local px,pz = at(0,i*run/6)
            put(px,low+count*rise+0.5,pz,0.05,2*count*rise+1,0.05,wall)
        end
    else
        x,z = at(0,run/2)
        put(x,low+count*rise+0.45,z,spine,2*count*rise+0.9,run,wall)
    end
end

-- The spine separates the lanes. Locked lanes have a gate below and a balustrade above.
function Flight.solids(put,b,f)
    local at,low,high = frame(f),b.heights[f.lower],b.heights[f.upper]
    local x,z = at(0,Stairs.run/2)
    put(x,low,z,spine,high-low+1,Stairs.run)
end

-- A gate across one lane ends at the face of the spine. Inside it both would share their front.
local function lane(f,side,put,y,h,color)
    local x,z = frame(f)(side*(f.half+spine/2)/2,0.04)
    put(x,y+h/2,z,f.half-spine/2,h,0.08,color)
end

-- Close the lane that leads nowhere on the last storey and below outer stairs. Inner stairs have storage there.
function Flight.ends(put,b,plan)
    local y = b.heights[plan.level]
    for _,f in ipairs(plan.flights) do
        if b.exterior[f] and not Stairs.paired(b.arrivals[plan.level],f) then lane(f,-1,put,y,2.1,steel) end
    end
    for _,f in ipairs(b.arrivals[plan.level]) do
        if not Stairs.paired(plan.flights,f) then lane(f,1,put,y,1.05,f.unit and wood or steel) end
    end
end

return Flight
