local Cladding = require("games.linden.klint.breakers.cladding")
local Kit = require("games.linden.scenery.buildings.kit")
local Rooms = require("games.linden.klint.window_rooms")
local low,storey = 3.52,2.96

-- Tall narrow windows with a metal frame, as {distance along the wall, height, distance from it}. Inhabited houses show the
-- closed wall of the real room instead. From afar the glass is plain.
local function slits(k,b,places,seed)
    if b.residents then return end
    local rooms = {}
    k.b,k.panel = b,Kit.panel
    for i,p in ipairs(places) do
        local x,y,z = unpack(p)
        k:box(x,y,z,0.86,2.26,0.08,b.palette.metal)
        if k.detail>1 then k:box(x,y,z+0.03,0.7,2.1,0.05,b.palette.glass)
        else k:panel(x,y,z+0.045,0.7,2.1,Rooms.tint(Rooms.plan(b),seed+i,rooms)) end
    end
end

local Flank = {}

-- Two tall windows divide the closed block beside a gable. Far off it stays plain.
function Flank.block(k,b,m)
    if k.detail>1 then return end
    local s = m.x<0 and -1 or 1
    local own = k:at(m.x+s*m.w/2,0,m.z,s*90)
    slits(own,b,{{-m.d*0.24,5.1,0.02},{m.d*0.24,5.1,0.02}},b.seed+s*7)
end

-- The closed sides of the framed villas carry a timber field upstairs and narrow windows on both floors.
function Flank.sides(k,b)
    local depth,upper = b.d-0.32,low+storey/2
    local w = depth*0.56
    for s=-1,1,2 do
        local own = k:at(s*(b.w/2-0.2),0,0,s*90)
        local x = s*(depth/2-w/2-0.5)
        own:box(x,upper,0.01,w,storey,0.06,b.palette.wood)
        Cladding.battens(own,x,upper,0.02,w,storey,b.palette.wood)
        slits(own,b,{{x-w*0.28,upper,0.05},{x+w*0.28,upper,0.05},{-s*depth*0.27,upper,0.02}},b.seed+s*5)
        slits(own,b,{{s*depth*0.3,1.5,0.02},{s*depth*0.08,1.5,0.02}},b.seed+s*3)
    end
end

return Flank
