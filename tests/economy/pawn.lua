local Fixture = require("tests.economy.fixture")
local Kit = require("tests.luggage")
local Goods = require("games.linden.economy.goods")
local Pawn = require("games.linden.economy.pawn")
local Record = require("games.linden.economy.record")
local f = Fixture.new()
local p = f:join(1, "Nora")

f:visit(p, "shop")
f:action(p, "pawn pocket 1", "far")
f:visit(p, "threetides")
f:action(p, "buy pack cash", "bought")
f:action(p, "buy crowbar cash", "bought")

-- A refused sale leaves goods and money exactly as they were. Nobody sells a bag with something in it by accident.
local pack = Kit.worn(p.economy, "back")
f:action(p, "drop " .. Kit.at(p.economy.pocket, "crowbar") .. " " .. pack.key .. " 0", "moved")
local before = Record.encode(p.economy)
for request, status in pairs({
    ["pawn pocket 32"] = "missing", ["pawn locker 1"] = "missing", ["pawn worn 1"] = "filled",
    ["pawn pocket pack"] = "invalid",
}) do
    f:action(p, request, status)
    assert(Record.encode(p.economy) == before, request)
end

local cash = p.economy.cash
f:action(p, "pawn " .. Kit.at(Kit.worn(p.economy, "back"), "crowbar"), "sold")
assert(Kit.count(Kit.worn(p.economy, "back"), "crowbar") == 0 and p.economy.cash == cash + Pawn.price("crowbar"))
f:action(p, "pawn worn 1", "sold")
local earned = p.economy.cash
f.sim:leave(p.id)
p = f:join(1, "Nora")
assert(p.economy.cash == earned and not Kit.worn(p.economy, "back"))

for _, good in ipairs(Goods) do
    local price = Pawn.price(good.id)
    assert(good.price == 0 and price == 0 or price > 0 and price < good.price / 2 and price % 5 == 0, good.id)
end
-- Nobody pays for a prescription, not even nothing.
f:visit(p, "threetides")
p.economy.pocket = Kit.fill("pocket", {painscript = 1})
before = Record.encode(p.economy)
f:action(p, "pawn " .. Kit.at(p.economy.pocket, "painscript"), "invalid")
assert(Record.encode(p.economy) == before)
