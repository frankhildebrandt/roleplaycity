-- A robbery leaves parcels as they are, with their order. Only the evidence room sends them back to the depot.
local Bags = require("games.linden.economy.bags")
local Codec = require("games.linden.economy.codec")
local Kit = require("tests.luggage")
local Scene = require("tests.robbery.scene")
local s = Scene.new()
local ben, ida = s.ben, s.ida
local held, stowed = Bags.new("parcel"), Bags.new("parcel")
for _, parcel in ipairs({held, stowed}) do
    s.sim.service.errands.open[parcel.key] = {
        goal = require("games.linden.errands.goals")[1], taker = ida.name, ends = math.huge,
    }
end
s:stock(ben, {})
s:stock(ida, {})
s:change(ida, function(e)
    Kit.wear(e, "left", held)
    assert(not Bags.stow(Kit.pack(e, {apple = 1}), stowed))
end)
local pack = Kit.worn(ida.economy, "back")
local code = Codec.encode(pack)
s:surrender(ida)
assert(not s:step(ben, "search " .. ida.id, 5))

-- Both parcels keep the key under which the order knows them.
assert(not s:step(ben, "take " .. ida.id .. " " .. held.key, 3))
assert(Scene.total("parcel", ben) == 1 and Scene.total("parcel", ida) == 1 and Scene.content(ben):find(held.key, 1, true))
assert(not s:step(ben, "take " .. ida.id .. " " .. pack.key, 3))
assert(Codec.encode(Kit.worn(ben.economy, "back")) == code and code:find(stowed.key, 1, true))
assert(Scene.total("parcel", ben) == 2 and Scene.total("parcel", ida) == 0)
s:close()
