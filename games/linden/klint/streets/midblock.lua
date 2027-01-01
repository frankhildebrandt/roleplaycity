local Belt = require("games.linden.klint.expressway.belt")
local Plan = require("games.linden.klint.plan")
local Routes = require("games.linden.klint.transit.routes")
local Walk = require("games.linden.klint.sidewalk")
local doorstep = require("games.linden.klint.homes.doorstep")
local kerb = require("games.linden.klint.lanes.profile").lamp
local abs = math.abs
local along, size = 36.5, 0.38

local function near(points,x,z,gap)
    for _,p in ipairs(points) do
        if abs(x-p.x)<gap and abs(z-p.z)<gap then return true end
    end
end

-- Diagonal quadrants of a junction stagger the lamps on both sides of an avenue.
-- Ramps, driveways, doors and stops keep their kerb, and the decks bring their own light.
return function(cell)
    if cell.sx~=cell.sz or not cell.northSouth then return end
    local x,z = cell.x+(24-kerb)*cell.sx,cell.z+(24-along)*cell.sz
    for step = -2,2 do
        if Walk.lift(x,z+step)<0.149 then return end
    end
    if Belt.height(x,z) or Belt.height(x+6*cell.sx,z) or doorstep(x,z,size,size) then return end
    if near(Plan.stops,x,z,2.5) or near(Routes.points,x,z,5) then return end
    return {x=x,z=z,w=size,d=size,h=6.6}
end
