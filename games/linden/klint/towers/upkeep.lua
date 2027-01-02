-- Traces of daily work high up: a cradle of the window cleaners and sashes that somebody opened.
local Edge = require("games.linden.klint.towers.edge")
local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.towers.plan")
local Tones = require("games.linden.klint.towers.tones")
local Upkeep = {}
local steel,cradle = M.iron+0x6d7375,M.iron+0x8c7350
local sash = M.glass+0x66767c

-- A box that lies along one side of a tower, for sides that follow the grid.
local function beam(e,u,y,out,long,high,deep,color)
    local x,z = e:at(u,out)
    local along = math.abs(e.tx)>0.5
    e.k:box(x,y,z,along and long or deep,high,along and deep or long,color)
end

local function longest(plan)
    local found
    for _,side in ipairs(Plan.edges(plan)) do
        local e = {length=math.sqrt((side.b[1]-side.a[1])^2+(side.b[2]-side.a[2])^2),side=side}
        if not found or e.length>found.length+0.1 then found = e end
    end
    return found.side
end

-- Two arms on the roof hold a cradle with a rail in front of the glass. Its ropes are too thin to show from afar.
function Upkeep.cradle(k,plan,top)
    local seed = k.b.seed
    if Tones.share(seed%997,7,3)>0.4 then return end
    local e = Edge.new(k,longest(plan))
    local u = e.length*(0.25+0.5*Tones.share(seed%997,8,3))
    local low = top-9-26*Tones.share(seed%997,9,3)
    beam(e,u,low,0.75,5.2,0.5,0.65,cradle)
    beam(e,u,low+0.65,1.05,5.2,0.08,0.06,steel)
    for s=-1,1,2 do
        beam(e,u+s*2.1,top+1.35,-0.25,0.26,0.26,2.4,steel)
        if k.detail<2 then beam(e,u+s*2.1,(low+top+1.3)/2,0.85,0.035,top+1.3-low,0.035,steel) end
    end
end

-- One old window in sixty stands ajar.
function Upkeep.sash(e,u,v,high,out,floor,bay)
    if e.k.detail>1 or Tones.share(e.k.b.seed%997,floor,bay*3+1)>0.016 then return end
    e:flap(u+0.08,v-0.08,high-0.95,high-0.06,out+0.42,out+0.03,sash)
end

return Upkeep
