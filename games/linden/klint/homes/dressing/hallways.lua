local Ceiling = require("games.linden.klint.homes.dressing.ceiling")
local Finish = require("games.linden.klint.homes.finish")
local Floor = require("games.linden.klint.homes.dressing.things.floor")
local Floors = require("games.linden.klint.homes.dressing.floors")
local Goods = require("games.linden.klint.homes.dressing.goods")
local Lodge = require("games.linden.klint.homes.dressing.things.lodge")
local M = require("games.linden.scenery.materials")
local Walls = require("games.linden.klint.homes.walls")
-- Entrances and corridors: equipment of the house first, then what its tenants leave there. Small rooms leave out
-- whatever finds no place.
local Hallways = {}
local carpets = {hotel=M.wool+0x17474e,reich=M.wool+0x5d2f2d,gehoben=M.wool+0x35504c,mittel=M.wool+0x6a4a3a}
local rooms = {
    entrance={
        reich={"bank","mirror","console","gallery","planter","umbrellas"},
        gehoben={"bank","board","console","mirror","meters","radiator","planter"},
        mittel={"bank","board","meters","pram","radiator","umbrellas","notice","planter"},
        arm={"bank","fuses","board","meters","radiator","pram","flyers","notice","crack","cartons"},
        slum={"bank","fuses","board","meters","flyers","wreck","tag","bare","rubbish","tag","damp"},
    },
    lobby={hotel={"routes","clocks","propeller"}},
    lounge={hotel={"porthole","newsstand"}},
    corridor={
        reich={"gallery","planter"},
        gehoben={"extinguisher","gallery","planter","gallery"},
        mittel={"extinguisher","fuses","gallery","planter","notice"},
        arm={"extinguisher","fuses","notice","broom","crack"},
        slum={"extinguisher","fuses","tag","bare","rubbish","tag","damp"},
        hotel={"extinguisher","trolley","porthole","porthole","planter","porthole"},
    },
}
-- What tenants put down beside their own door.
local doorsides = {
    reich={"-"},gehoben={"umbrellas","planter","parcels","-"},mittel={"shoes","scooter","parcels","umbrellas","-"},
    arm={"shoes","empties","scooter","parcels","-"},slum={"rubbish","empties","flyers","-"},
    hotel={"tray","gazette","gazette","-","-"},
}

-- A letter box for every flat, shared out between the entrances.
local function boxes(places)
    local doors = 0
    for _,s in ipairs(places.level.plan.spaces) do if s.kind=="entrance" then doors = doors+1 end end
    return math.ceil(#places.level.building.units/math.max(1,doors))
end

-- Centre of the floor behind a door on this side of the wall, and the turn that faces the room.
local function threshold(places,d,out)
    local e = d.wall
    local side = e and (e.a==places.space and -1 or e.b==places.space and 1)
    if not side or not Walls.indoor(places.space) then return end
    local line,along = e.at+(side<0 and e.near or e.far)+side*out,d.upright and d.z or d.x
    local yaw = (d.upright and math.pi/2 or 0)+(side<0 and math.pi or 0)
    return places:frame(d.upright and line or along,d.upright and along or line,yaw,0.008),side,along
end

local function beside(places,d,side,along,thing,dice)
    for _,s in ipairs(places.room.sides) do
        if (s.upright or false)==(d.upright or false) and s.at==d.wall.at and s.nx+s.nz==side then
            return Goods.beside(places,s,along,(d.wide or d.width)/2,thing,dice)
        end
    end
end

-- A mat in front of every flat on this storey that somebody lives in, and a wide one behind the doors of the house.
function Hallways.mats(places,class,dice)
    for _,d in ipairs(places.level.plan.doors) do
        if d.style=="flat" and d.unit and d.unit.furnished then
            local k,side,along = threshold(places,d,0.26)
            if k then
                if class~="hotel" then Floor.mat(k,dice) end
                beside(places,d,side,along,dice:pick(doorsides[class]),dice)
            end
        elseif d.style=="house" and places.space.kind=="entrance" then
            local k = threshold(places,d,0.62)
            if k then Floor.scraper(k,math.max(1.1,d.width-0.1),class=="slum") end
        end
    end
end

-- The runner comes first, so nothing that stands in a corridor can take its place.
function Hallways.room(places,class,dice)
    local kind = places.space.kind
    local _,wall = Finish.of(places.level.building,places.space)
    if kind=="corridor" and carpets[class] then Floors.runner(places,1,carpets[class]) end
    for _,name in ipairs((rooms[kind] or {})[class] or {}) do Goods.put(places,dice,name,wall,class,name=="bank" and boxes(places)) end
    if kind=="entrance" and class=="hotel" then Floors.emblem(places,Lodge.inlay) end
end

function Hallways.ceiling(k,places,class,dice)
    if class~="arm" and class~="slum" then return end
    Ceiling.pipes(k,places.level,places.space,dice)
    Ceiling.stains(k,places.level,places.space,dice)
end

return Hallways
