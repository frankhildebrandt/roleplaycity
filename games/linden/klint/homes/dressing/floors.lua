local Floor = require("games.linden.klint.homes.dressing.things.floor")
-- Half width, lower and upper edge and depth of what stands close to a wall.
local Floors = {draw=Floor,sizes={}}
for _,name in ipairs({"shoes","basket","papers","empties","bucket","umbrellas"}) do Floors.sizes[name] = {0.36,0,0.5,0.5} end
local wide = {{2.8,1.9},{2.3,1.6},{1.9,1.3},{1.5,1},{1.2,0.75}}
local rugs = {living=wide,bed=wide,study=wide,hall={{3,0.75},{2.2,0.7},{1.5,0.65},{1,0.55}},bath={{0.85,0.5}}}
local beside = {
    hall={"shoes","umbrellas"},bed={"basket","shoes"},bath={"basket"},
}
local poor = {hall={"empties"},living={"empties","papers","bucket"},bath={"bucket"},kitchen={"empties"}}

-- The largest rug that lies flat between the furniture.
function Floors.rug(places,dice)
    local long = math.max(places.room.x2-places.room.x1,places.room.z2-places.room.z1)
    local short = math.min(places.room.x2-places.room.x1,places.room.z2-places.room.z1)
    for _,size in ipairs(rugs[places.space.kind] or {}) do
        local w,d = size[1],size[2]
        if w<long-0.5 and d<short-0.25 then
            local k = places:floor(w+0.14,d+0.06)
            if k then return Floor.rug(k,w,d,dice) end
        end
    end
end

function Floors.runner(places,width,color)
    local room = places.room
    local long,short = math.max(room.x2-room.x1,room.z2-room.z1),math.min(room.x2-room.x1,room.z2-room.z1)
    local d = math.min(width,short-0.3)
    if d<0.5 or long<1.6 then return end
    local k = places:floor(long-0.3,d)
    if k then Floor.runner(k,long-0.3,d,color) end
end

-- A round inlay where the middle of the room is free. Whoever comes in from the street sees it upright.
function Floors.emblem(places,draw)
    local k = places:floor(1.72,1.72)
    if k then draw(places:frame(k.x,k.z,0)) end
end

-- Low things close to a wall, clear of every door.
function Floors.beside(places,class,dice)
    local list = (class=="slum" and poor or beside)[places.space.kind]
    if not list or class=="reich" then return end
    for _,thing in ipairs(list) do
        if dice:chance(65) then
            local k = places:hang(dice,unpack(Floors.sizes[thing]))
            if k then Floor[thing](k,dice) end
        end
    end
end

return Floors
