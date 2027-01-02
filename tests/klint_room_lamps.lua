local Scenery = require("games.linden.scenery")
local Homes = require("games.linden.klint.homes.interior")
local Motors = require("games.linden.klint.motors")
local Parking = require("games.linden.klint.parking")
local lots = require("games.linden.klint.motors.sites")
local garages = require("games.linden.klint.parking.sites")
local bounds = require("games.linden.klint.plan").bounds
local police = require("games.linden.klint.kcpd.site")
local hospital = require("games.linden.klint.hospital.site")
local townhall = require("games.linden.klint.townhall.site")
local abs = math.abs

-- Yards, car parks, the hospital and the Old Town Hall took the place of these houses.
local yards = {Motors,Parking,hospital}
local function cleared(b)
    for _,plot in ipairs(yards) do if plot.replace(b) then return true end end
    return b.address==townhall.house.address
end

local function box(name,x1,x2,z1,z2)
    return {name=name,inside=function(x,z) return x>x1 and x<x2 and z>z1 and z<z2 end}
end

-- Lanterns may stand in the narrow gap between two houses, in the porch and on the terraces of the KCPD and at the entry of a
-- garage.
local function rooms(houses)
    local list = {
        {name="KCPD",inside=function(x,z,y) return police.inside(x,z) and z>police.z+3 and y<police.heights[2] end},
        {name="hospital",inside=hospital.inside}, {name="Old Town Hall",inside=townhall.inside},
        box("airport",48,120,13056,13104), box("bus workshop",996,1018,12096,12144),
    }
    for _,b in ipairs(houses) do
        if not cleared(b) then list[#list+1] = box(b.address,b.x-b.w/2+1.1,b.x+b.w/2-1.1,b.z-b.d/2+1.1,b.z+b.d/2-1.1) end
    end
    for _,p in ipairs(garages) do
        if p.floors then list[#list+1] = box(p.address,p.x-p.w/2,p.x+p.w/2,p.z-p.d/2,p.z+p.d/2-4) end
    end
    for _,p in ipairs(lots) do
        list[#list+1] = {name=p.name,inside=function(x,z)
            local u,v = (x-p.x)*p.c-(z-p.z)*p.s,(z-p.z)*p.c+(x-p.x)*p.s
            return abs(u)<24 and v<p.front and v>p.front-21
        end}
    end
    return list
end

local function homes(renderer)
    local b = {y=0,point=function(_,x,z) return x,z end}
    local level = {lamps={{x=0,y=2,z=0,range=4,space={}}}}
    Homes.lights({rooms={{b=b,level=level,glow={{x=0,y=1,z=0,range=2,gain=0.4}}}}},renderer)
end

-- A lamp in a room that counts as a street lamp shines through the walls and crowds the lamp lists around it.
return function(world)
    local tiles,houses,count = {},{},0
    world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
        tiles[#tiles+1] = {cell=cell,detail=0}
        for _,b in ipairs(cell.houses or {}) do houses[#houses+1] = b end
    end)
    local list = rooms(houses)
    local renderer = setmetatable({},{__index=function() return function() end end})
    function renderer:light(x,y,z,_,_,_,open)
        for _,room in ipairs(list) do
            if room.inside(x,z,y) then
                assert(not open,("%s · street lamp in a room at %.1f / %.1f / %.1f"):format(room.name,x,y,z))
                count = count+1
            end
        end
    end
    Scenery.lights(renderer,tiles,{lamps=1})
    assert(count>800,"Rooms in Klint lost their lamps")
    function renderer:light(_,_,_,_,_,_,open) assert(not open,"Street lamp in a flat") end
    homes(renderer)
    print(("Klint · %d lamps stay in their rooms"):format(count))
end
