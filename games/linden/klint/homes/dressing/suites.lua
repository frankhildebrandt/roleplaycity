local Goods = require("games.linden.klint.homes.dressing.goods")
local Lodge = require("games.linden.klint.homes.dressing.things.lodge")
-- The suites of The Layover share one look. What differs is the view from the cabin windows and the luggage of the guests.
local Suites = {}
local rooms = {living={"porthole","porthole"},bed={"porthole","robe","stand"},hall={"mirror"},bath={"towel","cabinet"}}
-- Half width of the mattress.
local beds = {eigenheim_sprossenbett=0.915,eigenheim_polsterbett=0.955,eigenheim_kojenbett=0.555}

function Suites.room(places,_,dice)
    for _,name in ipairs(rooms[places.space.kind] or {}) do Goods.put(places,dice,name) end
    return true
end

function Suites.bed(k,id,dice)
    if beds[id] then Lodge.throw(k,beds[id],dice) end
end

return Suites
