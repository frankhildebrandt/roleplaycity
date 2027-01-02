local Bedding = require("games.linden.klint.homes.dressing.things.bedding")
local Finish = require("games.linden.klint.homes.finish")
local Goods = require("games.linden.klint.homes.dressing.goods")
local P = require("games.linden.scenery.traces.paint")
local shade = require("games.linden.klint.homes.dressing.shade")
-- Who sleeps in the bedrooms of the poorer quarters: what hangs on their walls first, then what stands around. Small rooms leave
-- out whatever finds no place.
local Tenants = {}
local people = {
    arm={
        {name="shift worker",things={"hooks","calendar","shard","heater","boots","crates"}},
        {name="family",things={"drawings","line","toys","airer","cases"}},
        {name="student",things={"poster","cards","shelf","reading","rack","heap"}},
        {name="widow",things={"gallery","mirror","clock","cases","heater","basket"}},
        {name="newcomer",things={"cards","line","notice","bags","crates","cartons"}},
        {name="host",things={"weaving","hooks","poster","mattress","rack","boots"}},
    },
    slum={
        {name="drifter",things={"bare","cards","hooks","crates","cases","empties"}},
        {name="parents",things={"damp","drawings","line","mattress","toys","bucket"}},
        {name="collector",things={"crack","shard","hooks","bags","cartons","papers","heap"}},
        {name="night worker",things={"line","damp","poster","rack","crates","empties"}},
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
    for _,name in ipairs(one.things) do Goods.put(places,dice,name,wall) end
    stains(places,class,dice)
    return true
end

-- Nobody makes the bed here, wherever it stands.
function Tenants.bed(k,id,dice,class)
    if people[class] then Bedding.draw(k,id,dice) end
end

return Tenants
