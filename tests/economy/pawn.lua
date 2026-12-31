local Fixture = require("tests.economy.fixture")
local Goods = require("games.linden.economy.goods")
local Pawn = require("games.linden.economy.pawn")
local Record = require("games.linden.economy.record")
local f = Fixture.new()
local p = f:join(1, "Nora")

f:visit(p, "shop")
f:action(p, "pawn pocket water", "far")
f:visit(p, "threetides")
f:action(p, "buy pack cash", "bought")
f:action(p, "buy crowbar cash", "bought")

-- A refused sale leaves goods and money exactly as they were.
local before = Record.encode(p.economy)
for request, status in pairs({
    ["pawn pocket pistol"] = "missing", ["pawn pack water"] = "missing",
    ["pawn locker water"] = "invalid", ["pawn cash water"] = "invalid", ["pawn pocket pack"] = "invalid",
}) do
    f:action(p, request, status)
    assert(Record.encode(p.economy) == before, request)
end

local cash = p.economy.cash
f:action(p, "pawn pack crowbar", "sold")
assert(not p.economy.pack.crowbar and p.economy.cash == cash + Pawn.price("crowbar"))
local earned = p.economy.cash
f.sim:leave(p.id)
p = f:join(1, "Nora")
assert(p.economy.cash == earned and not p.economy.pack.crowbar)

for _, good in ipairs(Goods) do
    local price = Pawn.price(good.id)
    assert(price > 0 and price < good.price / 2 and price % 5 == 0, good.id)
end
