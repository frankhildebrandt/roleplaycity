local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.clubs.ruby.plan")
local couch = require("games.linden.klint.clubs.ruby.couch")
local curtain = require("games.linden.klint.clubs.ruby.cloth")
local Cabins = {}
local velvet,seat = M.velvet+0x56142a,M.velvet+0x8a1c30
local brass = M.lacquer+0xb98a4a
-- Metres from the middle of a cabin. The couch fills the corner opposite the doorway.
local corner = {x=1.225,z=1.115}
local back = {x=0.915,z=0.25,w=0.62,d=1.73}
local side = {x=-0.005,z=0.805,w=1.22,d=0.62}
-- One guest sits on each wing and one in the corner, all turned towards the middle of the cabin.
local places = {{0.845,-0.29,90},{0.765,0.655,45},{-0.24,0.735,0}}
local shelf = {x=0.99,z=-0.88,r=0.2}
local parts = {back,side}

local function each(visit)
    for _,z in ipairs(Plan.cabins) do visit(Plan.cabin.x,z-Plan.cabin.d/2,z) end
end

function Cabins.furnish(site)
    each(function(x,z)
        site:place("kneipe_windlicht",{x=x+shelf.x,z=z+shelf.z,lift=0.56})
        site:place("mode_haus_spiegel",{x=x-0.05,z=z-1.115,lift=0.2})
    end)
    site:place("krankenhaus_gruenpflanze",{x=6.45,z=-24.45,lift=0.01})
end

function Cabins.solids(solid)
    each(function(x,z)
        for _,b in ipairs(parts) do solid(x+b.x,z+b.z,b.w,b.d,0.96) end
        solid(x+shelf.x,z+shelf.z,2*shelf.r,2*shelf.r,0.56)
    end)
end

function Cabins.seats(seat)
    each(function(x,z)
        for _,v in ipairs(places) do seat(x+v[1],z+v[2],v[3]) end
    end)
end

local function cabin(k,x,z,top)
    local f = k:at(x,0,z)
    couch(f:at(corner.x,0,corner.z,180),1.84,1.73,seat)
    local sides = k.detail==0 and 18 or 9
    f:post(shelf.x,0.01,shelf.z,0.13,0.02,brass,nil,sides)
    f:post(shelf.x,0.02,shelf.z,0.022,0.52,brass)
    f:post(shelf.x,0.535,shelf.z,shelf.r,0.025,M.lacquer+0x2a0f18,nil,sides)
    f:post(0.1,3.45,0,0.15,0.3,brass,0.05,sides)
    f:ball(0.1,3.44,0,0.11,0x01d84a38)
    -- Padding covers the outer wall behind the couch.
    f:bevel(1.255,1.75,0,0.05,1.42,2.2,velvet,0.02,0.02)
    curtain(k:at(4.23,0,top-1.66,-90),0.63,1)
    for s=-1,1,2 do k:post(4.235,0,top-1.66+s*0.625,0.024,2.4,brass,nil,8) end
    k:rod(4.235,2.4,top-1.03,4.235,2.4,top-2.29,0.024,brass,8)
end

function Cabins.draw(k)
    each(function(x,z,top) cabin(k,x,z,top) end)
end

function Cabins.lights(lamp)
    each(function(x,z) lamp(x+0.1,3.1,z,2.9,0xff5640,0.85) end)
    for _,z in ipairs({-15.6,-20.4}) do lamp(3.6,2.7,z,4.4,0xff6a4c,0.44) end
    lamp(2.2,2.7,-24.3,4.4,0xff8a5c,0.62)
end

return Cabins
