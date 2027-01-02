-- The places a thing can be moved to without dragging it.
local Goods = require("games.linden.economy.goods")
local Grid = require("games.linden.economy.ui.grid")
local Luggage = require("games.linden.economy.luggage")
local Places = require("games.linden.economy.ui.places")
local follow = require("games.linden.economy.ui.follow")

-- Everywhere this thing could go: free places on the body and every container within reach.
local function destinations(ui, r)
    local e, list = ui.state, {}
    local function offer(name, to, slot)
        local status = Grid.try(ui, r, to, slot)
        if status == "moved" or status == "lifted" then list[#list+1] = {name = name, to = to, slot = slot} end
    end
    local function container(bag, name)
        if bag and bag.key ~= r.kind and bag.key ~= r.key then offer(name or Goods[bag.id].name, bag.key, 0) end
    end
    container(e.pocket, Luggage.pocket.name)
    for slot, place in ipairs(Luggage.places) do
        local thing = e.worn.slots[slot]
        if not thing and r.kind ~= "worn" then offer(Places.names[place], "worn", slot) end
        if thing and thing.slots then container(thing, Goods[thing.id].name .. " · " .. Places.names[place]) end
    end
    if r.kind == "worn" then
        for _, hand in ipairs({"left", "right", "back", "hip"}) do
            local slot = Luggage.places[hand]
            if not e.worn.slots[slot] then offer(Places.names[hand], "worn", slot) end
        end
    end
    if ui.here == "motel" then container(e.locker, Luggage.locker.name) end
    local good = e.ground and Goods[e.ground.id]
    container(e.ground, good and good.name .. " am Boden" or ui.shelf and ui.shelf.name)
    return list
end

local function request(r, place, one)
    if r.kind == "ground" then return ("lift %s %s %d"):format(r.key, place.to, place.slot) end
    return ("drop %s %d %s %d%s"):format(r.kind, r.slot, place.to, place.slot, one and " one" or "")
end

-- Offer the destinations in a second menu.
return function(ui, r, one)
    local places = destinations(ui, r)
    if #places == 0 then ui.note = "Dafür ist gerade nirgends Platz." return end
    local choices = {}
    for i, place in ipairs(places) do
        choices[i] = {name = place.name, action = function() ui:send(request(r, place, one)) end}
    end
    follow(ui, r.id, one and "1 Stück umpacken nach" or "Umpacken nach", choices)
end
