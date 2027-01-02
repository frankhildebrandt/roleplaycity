local Floors = require("games.linden.klint.homes.dressing.floors")
local Hung = require("games.linden.klint.homes.dressing.hung")
-- Everything that can hang on a wall or stand before it. Every collection names its things differently from the others.
local Goods = {}
local collections = {
    require("games.linden.klint.homes.dressing.things.scraps"),
    require("games.linden.klint.homes.dressing.things.digs"),
    require("games.linden.klint.homes.dressing.things.hallway"),
    require("games.linden.klint.homes.dressing.things.lodge"),
    Hung,Floors,
}

local known = {}
for _,things in ipairs(collections) do
    for name,size in pairs(things.sizes) do
        assert(not known[name],"Two pieces are called "..name)
        known[name] = {(things.draw or things)[name],unpack(size)}
    end
end

-- Put the named thing where this room has a place for it. What stands on the floor prefers a corner.
function Goods.put(places,dice,name,...)
    local draw,half,low,high,deep = unpack(known[name])
    local k = places:hang(dice,half,low,high,deep,low==0)
    if k then draw(k,dice,...) end
    return k~=nil
end

-- The same beside a door, on whichever side there is wall for it.
function Goods.beside(places,side,along,door,name,dice)
    if name=="-" then return end
    local draw,half,low,high,deep = unpack(known[name])
    local first = dice:chance(50) and 1 or -1
    for turn=1,-1,-2 do
        local k = places:wall(side,along+first*turn*(door+half+0.14),half,low,high,deep)
        if k then return draw(k,dice) end
    end
end

return Goods
