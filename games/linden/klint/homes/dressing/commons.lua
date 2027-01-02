local Finish = require("games.linden.klint.homes.finish")
local Flight = require("games.linden.klint.homes.flight")
local M = require("games.linden.scenery.materials")
local Stairs = require("games.linden.klint.homes.stairs")
local Walls = require("games.linden.klint.homes.walls")
local Hallway = require("games.linden.klint.homes.dressing.things.hallway")
local Hung = require("games.linden.klint.homes.dressing.things.wall")
local Floor = require("games.linden.klint.homes.dressing.things.floor")
local Lodge = require("games.linden.klint.homes.dressing.things.lodge")
local Scraps = require("games.linden.klint.homes.dressing.things.scraps")
local Commons = {}
local spine,rail,iron = 0.045,M.planks+0x6b4429,M.iron+0x2f3637
-- What hangs beside the steps and what stands in the corners of the half landing.
local climbing = {hotel={Lodge.porthole},reich={Hung.print},gehoben={Hung.print},mittel={Hung.print,Scraps.notice},arm={Scraps.notice,Scraps.crack},slum={Hung.tag,Scraps.bare}}
local corners = {hotel={Hallway.planter},reich={Hallway.planter},gehoben={Hallway.planter},mittel={Hallway.planter,Hallway.broom},arm={Hallway.broom,Floor.empties},
    slum={Hallway.rubbish,Floor.empties}}

-- A sloping band on one side of the spine.
local function slab(k,x,low,high,z,far,rise,color,face)
    local a,b = {x,low,z},{x,low+rise,far}
    local c,d = {x,high+rise,far},{x,high,z}
    if face<0 then b,d = d,b end
    k:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],color)
    k:tri(a[1],a[2],a[3],c[1],c[2],c[3],d[1],d[2],d[3],color)
end

-- How far the wall beside a lane lies from the spine, unless a window interrupts it.
local function beside(places,f,lane)
    local plan,space = places.level.plan,places.space
    local line = lane*f.side>0 and space.x2 or space.x1
    for _,o in ipairs(plan.openings) do
        if o.upright and math.abs(o.line-line)<0.01 and o.at>space.z1 and o.at<space.z2 then return end
    end
    return math.abs(line-f.x)-Walls.depth(plan,space,true,line,f.z-f.side*0.25-0.2,f.z-f.side*0.25+0.2)
end

local function lantern(k,y)
    local z = -Stairs.run
    k:box(0,y,z-0.015,0.1,0.3,0.03,iron)
    k:rod(0,y-0.06,z-0.02,0,y-0.06,z-0.12,0.012,iron,6)
    k:post(0,y-0.08,z-0.13,0.07,0.17,0x01fff0d2,0.085,10)
    k:post(0,y+0.09,z-0.13,0.095,0.025,iron,0.06,10)
end

-- Two things on the wall beside a lane, each at eye level above its own step.
local function wayside(k,wall,lane,from,rise,class,dice)
    for _,t in ipairs({0.28,0.74}) do
        if dice:chance(70) then dice:pick(climbing[class])(k:at(lane*wall,from+t*rise,-t*Stairs.run,-lane*90),dice) end
    end
end

-- The dado climbs along both sides of each lane and goes on beside the half landing. A handrail follows the spine.
function Commons.flight(places,f,class,dice)
    local b = places.level.building
    local low,half = b.heights[f.lower],(b.heights[f.upper]-b.heights[f.lower])/2
    local k = places:frame(f.x,f.z,f.side>0 and 0 or math.pi,low-places.level.y)
    local _,wall,trim,dado = Finish.of(b,{kind=f.unit and "hall" or "stair",unit=f.unit})
    lantern(k,half+Flight.lamp)
    for lane=-1,1,2 do
        local from,rise = lane>0 and 0 or 2*half,lane>0 and half or -half
        local face,hold = lane*(spine+0.004),lane*(spine+0.06)
        slab(k,face,from+0.02,from+1.2,0,-Stairs.run,rise,dado or wall,lane)
        slab(k,face+lane*0.004,from+1.2,from+1.235,0,-Stairs.run,rise,trim,lane)
        local wide = beside(places,f,lane)
        if wide then
            local outer = lane*(wide-0.012)
            slab(k,outer,from+0.02,from+1.2,0,-Stairs.run,rise,dado or wall,-lane)
            slab(k,outer-lane*0.004,from+1.2,from+1.235,0,-Stairs.run,rise,trim,-lane)
            slab(k,outer,half+0.02,half+1.2,-Stairs.run,-f.length,0,dado or wall,-lane)
            slab(k,outer-lane*0.004,half+1.2,half+1.235,-Stairs.run,-f.length,0,trim,-lane)
            wayside(k,wide-0.01,lane,from,rise,class,dice)
            if wide>1.2 and dice:chance(55) then dice:pick(corners[class])(k:at(lane*(wide-0.34),half,-f.length+0.02),dice) end
        end
        k:rod(hold,from+0.96,-0.02,hold,from+0.96+rise,-Stairs.run+0.02,0.024,rail,8)
        for i=0,3 do
            local t = (i+0.3)/3.6
            k:rod(lane*spine,from+0.88+t*rise,-t*Stairs.run,hold,from+0.94+t*rise,-t*Stairs.run,0.009,iron,5)
        end
    end
end

return Commons
