local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.clubs.ruby.plan")
local Loft = require("games.linden.klint.clubs.ruby.loft")
local Gallery = require("games.linden.klint.clubs.ruby.gallery")
local Ruby = {stage=Plan.stage,loft=Loft,doors=require("games.linden.klint.clubs.ruby.staff").doors}
local wall,base = M.wear+0x682434,M.planks+0x5c2530
local parts = {}
for i,name in ipairs({
    "lobby","bar","decks","stage","runway","lounge","cabins","dressing","backstage","ceiling","panels","door",
    "staff","stairs","gallery",
}) do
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

function Ruby.ground(x,z) return Loft.ground(x,z) or Plan.ground(x,z) end

-- Furnish the upper floor with its own walls and seats.
function Ruby.storey(solid,seat)
    Gallery.solids(solid)
    Loft.seats(seat)
end

-- Line the weathered street front, so the rooms behind it look cared for.
local function lining(k)
    for s=-1,1,2 do k:box(s*4.62,1.975,-0.155,4.76,3.95,0.04,wall) end
    k:box(0,3.26,-0.155,4.5,0.98,0.04,wall)
end

-- A wall that stands on the floor gets a skirting board.
local function partition(k,floor,x,z,width,depth,height,y)
    k:box(x,y+height/2,z,width,height,depth,wall)
    if y==floor then k:box(x,y+0.105,z,width+0.03,0.2,depth+0.03,base) end
end

function Ruby.draw(k,p)
    lining(k)
    for _,w in ipairs(Plan.walls) do partition(k,0,unpack(w)) end
    for _,w in ipairs(Loft.walls) do partition(k,Loft.y,unpack(w)) end
    each("draw",k,p)
end

function Ruby.lights(lamp) each("lights",lamp) end

return Ruby
