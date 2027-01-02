local Ceiling = require("games.linden.klint.homes.dressing.ceiling")
local Commons = require("games.linden.klint.homes.dressing.commons")
local Dice = require("games.linden.klint.homes.dressing.dice")
local Floors = require("games.linden.klint.homes.dressing.floors")
local Hanging = require("games.linden.klint.homes.hanging")
local Hallways = require("games.linden.klint.homes.dressing.hallways")
local Hung = require("games.linden.klint.homes.dressing.hung")
local Kinds = require("games.linden.klint.homes.kinds")
local Layouts = require("games.linden.klint.homes.layouts")
local Places = require("games.linden.klint.homes.dressing.places")
local styles = require("games.linden.klint.homes.dressing.styles")
local Suites = require("games.linden.klint.homes.dressing.suites")
local Tenants = require("games.linden.klint.homes.dressing.tenants")
local Tops = require("games.linden.klint.homes.dressing.tops")
local tubs = require("games.linden.klint.homes.dressing.tubs")
local Walls = require("games.linden.klint.homes.walls")
local Cladding = require("games.linden.klint.homes.dressing.walls")
local Windows = require("games.linden.klint.homes.dressing.windows")
-- Joinery, curtains and the belongings of the tenants. All of it is only for the eye: no colliders, no seats, and
-- nothing that the server needs to know. Every choice follows from the seed of the flat, so all players see the same.
local Dressing = {}
local grand = {reich=true,gehoben=true}
local tiles = {0xd9d3c4,0xb9c9c2,0xd8c7a6,0xc3cdd2}

-- One set of choices for all rooms of a flat or of the house itself.
local function look(class,seed)
    local style,dice = styles[class],Dice.new(seed*17+5)
    return {curtain=dice:pick(style.curtains),walls=dice:pick(style.walls),cloth=dice:pick(style.cloth),tile=dice:pick(tiles)}
end

local function hotel(b) return b.site.facade=="layover" end

-- The hotel at the airport has a house style of its own, everybody else furnishes according to their means.
local function manner(b,unit) return hotel(b) and "hotel" or unit and unit.category or b.category end

local function laid(places,items,class,dice)
    for _,item in ipairs(items) do
        if item.room==places.space then Tops.draw(places,item,class,dice) end
    end
end

-- Linen on the beds and whatever the people who sleep here hang up or put down.
local function belongings(places,items,class,dice)
    local residents = class=="hotel" and Suites or Tenants
    laid(places,items,class,dice)
    for _,item in ipairs(items) do
        if item.room==places.space then residents.bed(places:model(item),item.shape.id,dice,class) end
    end
    if not residents.room(places,class,dice) then
        Hung.room(places,class,dice)
        Floors.beside(places,class,dice)
    end
    if class~="slum" and class~="hotel" then Floors.rug(places,dice) end
end

local function ceiling(k,level,space,class,dice)
    local kind = space.kind
    if class=="arm" or class=="slum" then
        if kind=="kitchen" or kind=="bath" then Ceiling.pipes(k,level,space,dice) end
        if class=="slum" or dice:chance(30) then Ceiling.stains(k,level,space,dice) end
    elseif level.building.type=="loft" and (kind=="living" or kind=="bed") then Ceiling.beams(k,level,space)
    elseif grand[class] and (kind=="living" or kind=="bed") then Ceiling.rose(k,level,space) end
end

local function flat(places,k,faces,items,objects,dice)
    local level,space,unit = places.level,places.space,places.space.unit
    local class = manner(level.building,unit)
    local style = look(class,unit.seed)
    Cladding.draw(places.mesh,level,faces,unit,style,class)
    Ceiling.cornice(places.mesh,level,faces,styles[class].cornice)
    ceiling(k,level,space,class,dice)
    Windows.draw(places,style,class,dice)
    Windows.doors(places,style,class,dice)
    Hung.electric(places,class,dice)
    if unit.furnished and not Layouts.of(objects,unit.id) then belongings(places,items,class,dice) end
end

-- Residences and villas bring their own joinery and glass fronts. Only the bathroom gets tiles and the floor its rugs.
local function residence(places,faces,items,objects,dice)
    local space = places.space
    if space.kind=="bath" then Cladding.draw(places.mesh,places.level,faces,space.unit,look("reich",space.unit.seed),"reich") end
    if space.unit.furnished and not Layouts.of(objects,space.unit.id) then belongings(places,items,"reich",dice) end
end

local function house(places,k,faces,items,dice)
    local level,class = places.level,manner(places.level.building)
    if places.space.kind=="stair" then
        for _,f in ipairs(level.plan.flights) do
            if not level.building.exterior[f] then Commons.flight(places,f,class,dice) end
        end
    else
        Ceiling.cornice(places.mesh,level,faces,styles[class].cornice)
        Hallways.ceiling(k,places,class,dice)
    end
    Windows.draw(places,look(class,level.building.seed),class,dice)
    laid(places,items,class,dice)
    Hallways.room(places,class,dice)
    Hallways.mats(places,class,dice)
end

-- Dress one storey in the frame of its house. Faces are the rectangles of wall from its visible shape.
function Dressing.draw(mesh,level,faces,objects,pause)
    local b = level.building
    local extents,walls = {},{}
    for i,item in ipairs(level.items) do
        extents[i] = Hanging.extent(level,item)
        extents[i].item = item
    end
    for _,f in ipairs(faces) do
        walls[f.space] = walls[f.space] or {}
        table.insert(walls[f.space],f)
    end
    for index,space in ipairs(level.plan.spaces) do
        if Walls.indoor(space) and space.kind~="lift" then
            local seed = (space.unit and space.unit.seed or b.seed)*31+index*101+level.number*7
            local places,dice = Places.new(mesh,level,space,extents),Dice.new(seed)
            local k = places:frame(0,0,0)
            if b.decor and not hotel(b) then
                if space.unit then residence(places,walls[space] or {},level.items,objects,dice) end
            elseif space.unit then flat(places,k,walls[space] or {},level.items,objects,dice)
            else house(places,k,walls[space] or {},level.items,dice) end
            pause()
        end
    end
    if b.fitout then b.fitout(mesh,level,pause) end
    tubs(mesh,level)
end

return Dressing
