-- An open store in front of somebody takes no part in a handover: nothing leaves it and nothing gets in, only what both
-- carry counts.
local Containers = require("games.linden.tenancy.containers")
local Kit = require("tests.luggage")
local Scene = require("tests.robbery.scene")
local s = Scene.new()
local sim, ben, ida, unit = s.sim, s.ben, s.ida, Containers[1].units[1]
local store = sim.profiles.store

for _, player in ipairs({ben, ida}) do
    local own = Containers[1].units[player == ben and 1 or 2]
    sim.world.leases:sign(player.name .. ":0", own, math.floor(clock.unix()))
    sim.service.tenancy:tell(player)
    s:stock(player, {apple = 3, haze = 2})
end

local function stand(player, place)
    s:put(player, place.x + place.nx, place.z)
end

local function look(player) return s.f:action(player, "view cupboard-1", "ready").ground end

-- Both put an apple away.
local keys = {}
for i, player in ipairs({ben, ida}) do
    stand(player, Containers[1].units[i])
    keys[player] = look(player).key
    local state = s.f.inbox[player.id].economy.state
    s.f:action(player, ("drop %s %s 1"):format(Kit.at(player.economy.pocket, "apple"), keys[player]), "moved",
        state.revision .. "." .. state.groundRevision)
    assert(Kit.count(look(player), "apple") == 1)
end
local stored = {store:read("&Ben"), store:read("&Ida")}
assert(#stored == 2)

-- Ben stands at his open store, and Ida comes to him.
stand(ben, unit)
s:put(ida, ben.x + unit.nx, ben.z)
look(ben)

local function ask(player, message)
    s:run(0.6)
    s.f.sent = {}
    sim.service:receive(player, message)
end

ask(ben, "trade ask " .. ida.id)
ask(ida, "trade accept")
assert(ben.trade and ben.trade.sides, s:heard(ben, "refused", "trade"))
for _, key in ipairs({keys[ben], keys[ida], "cupboard-1", "cupboard", "ground", "locker"}) do
    ask(ben, ("trade put %s 1 0"):format(key))
    assert(s:heard(ben, "refused", "trade") == "changed", key)
end
ask(ida, ("trade put %s 0"):format(Kit.at(ida.economy.pocket, "haze")))
s:run(1)
ask(ben, "trade confirm " .. ben.trade.stamp)
ask(ida, "trade confirm " .. ida.trade.stamp)
assert(s:heard(ben, "end", "trade") == "done" and Kit.count(ben.economy.pocket, "haze") == 4)
s:run(3)
for _, key in ipairs({keys[ben], keys[ida], "cupboard-1"}) do
    ask(ben, ("slip %d %s 1 0 apple"):format(ida.id, key))
    assert(s:heard(ben, "refused", "slip") == "changed", key)
end
s:run(1)
ask(ida, ("slip %d %s 0 apple"):format(ben.id, Kit.at(ida.economy.pocket, "apple")))
assert(s:heard(ida, "done", "slip") and Kit.count(ben.economy.pocket, "apple") + Kit.count(ida.economy.pocket, "apple") == 4)
assert(store:read("&Ben") == stored[1] and store:read("&Ida") == stored[2] and Kit.count(look(ben), "apple") == 1)
s:close()
