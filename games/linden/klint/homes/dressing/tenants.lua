local Bedding = require("games.linden.klint.homes.dressing.things.bedding")
local Digs = require("games.linden.klint.homes.dressing.things.digs")
local Finish = require("games.linden.klint.homes.finish")
local Floors = require("games.linden.klint.homes.dressing.floors")
local Hung = require("games.linden.klint.homes.dressing.hung")
local P = require("games.linden.scenery.traces.paint")
local Scraps = require("games.linden.klint.homes.dressing.things.scraps")
local shade = require("games.linden.klint.homes.dressing.shade")
-- Who sleeps in the bedrooms of the poorer quarters: what hangs on their walls and what stands around, the most telling
-- piece first. Small rooms leave out whatever finds no place.
local Tenants = {}
local people = {
    arm={
        {name="shift worker",walls={"hooks","calendar","shard"},floor={"heater","boots","crates"}},
        {name="family",walls={"drawings","line"},floor={"toys","airer","cases"}},
        {name="student",walls={"poster","cards","shelf"},floor={"reading","rack","heap"}},
        {name="widow",walls={"gallery","mirror","clock"},floor={"cases","heater","basket"}},
        {name="newcomer",walls={"cards","line","notice"},floor={"bags","crates","cartons"}},
        {name="host",walls={"weaving","hooks","poster"},floor={"mattress","rack","boots"}},
    },
    slum={
        {name="drifter",walls={"bare","cards","hooks"},floor={"crates","cases","empties"}},
        {name="parents",walls={"damp","drawings","line"},floor={"mattress","toys","bucket"}},
        {name="collector",walls={"crack","shard","hooks"},floor={"bags","cartons","papers","heap"}},
        {name="night worker",walls={"line","damp","poster"},floor={"rack","crates","empties"}},
    },
}
local marks = {arm=1,slum=3}

-- Neighbours have seeds in a row and so never live alike, nor do two bedrooms of one flat.
local function resident(space,class)
    for i,s in ipairs(space.unit.spaces) do
        if s==space then return people[class][(space.unit.seed+i)%#people[class]+1] end
    end
end

-- Spots on the floor that fade into it.
local function stains(places,class,dice)
    local room,floor = places.room,Finish.of(places.level.building,places.space)
    for _=1,marks[class] do
        local r = dice:between(0.18,0.42)
        local x,z = dice:between(room.x1+r,room.x2-r),dice:between(room.z1+r,room.z2-r)
        P.spot(places:frame(0,0,0),x,0.003,z,r,r*0.8,shade(floor,-0.3),{1,0.8,1.1,0.9,1.15,0.75,1,0.9,0.7},floor)
    end
end

-- The bedrooms of other people stay as they are.
function Tenants.room(places,class,dice)
    if places.space.kind~="bed" or not people[class] then return false end
    local one = resident(places.space,class)
    local _,wall = Finish.of(places.level.building,places.space)
    for _,name in ipairs(one.walls) do
        if Scraps[name] then places:fit(dice,Scraps,name,wall) else Hung.one(places,dice,name) end
    end
    for _,name in ipairs(one.floor) do
        if Digs[name] then places:fit(dice,Digs,name) else Floors.low(places,dice,name) end
    end
    stains(places,class,dice)
    return true
end

-- Nobody makes the bed here, wherever it stands.
function Tenants.bed(k,id,class,dice)
    if people[class] then Bedding.draw(k,id,dice) end
end

return Tenants
