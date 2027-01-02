-- Seize parcels in the police scene, in the hand and inside a backpack.
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Kit = require("tests.luggage")

return function(s)
    local courier, list = s.ida, s.police.exhibits.list
    local parcel = Bags.new("parcel")
    s:face(s.officer, courier)
    s:change(courier, function(e)
        e.worn = Bags.new("worn")
        Kit.wear(e, "left", parcel)
        assert(not Bags.stow(Kit.pack(e, {apple = 1}), Bags.new("parcel")))
    end)
    local pack = Kit.worn(courier.economy, "back").key
    s:accepted(s.officer, "cuff " .. courier.id .. " 2")
    local before = #list
    s:accepted(s.officer, "seize " .. courier.id .. " " .. parcel.key)
    assert(#list == before and not Kit.worn(courier.economy, "left"))
    s:accepted(s.officer, "seize " .. courier.id .. " " .. pack)
    assert(#list == before + 1 and not Kit.worn(courier.economy, "back"))
    local kept = {}
    Bags.each(assert(Codec.decode(list[#list].content)), function(thing) kept[#kept + 1] = thing.id end)
    assert(table.concat(kept, " ") == "apple", table.concat(kept, " "))
end
