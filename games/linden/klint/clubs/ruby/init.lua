local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.clubs.ruby.plan")
local Ruby = {stage=Plan.stage,ground=Plan.ground}
local wall,base = M.wear+0x4a1a27,M.planks+0x471920
local parts = {}
for i,name in ipairs({"lobby","bar","decks","stage","runway","lounge","cabins","dressing","backstage","ceiling","panels","door"}) do
    parts[i] = require("games.linden.klint.clubs.ruby."..name)
end

-- Pass the same arguments to every area that takes part.
local function each(task,...)
    for _,part in ipairs(parts) do
        if part[task] then part[task](...) end
    end
end

function Ruby.furnish(site) each("furnish",site) end

function Ruby.solids(solid)
    for _,w in ipairs(Plan.walls) do solid(unpack(w)) end
    each("solids",solid)
end

function Ruby.seats(seat) each("seats",seat) end

-- Line the weathered street front, so the rooms behind it look cared for.
local function lining(k)
    for s=-1,1,2 do k:box(s*4.62,1.875,-0.155,4.76,3.75,0.04,wall) end
    k:box(0,3.26,-0.155,4.5,0.98,0.04,wall)
end

function Ruby.draw(k,p)
    lining(k)
    for _,w in ipairs(Plan.walls) do
        local x,z,width,depth,height,y = unpack(w)
        k:box(x,y+height/2,z,width,height,depth,wall)
        if y==0 then k:box(x,0.11,z,width+0.03,0.2,depth+0.03,base) end
    end
    each("draw",k,p)
end

function Ruby.lights(lamp) each("lights",lamp) end

return Ruby
