-- Only the leadership sets amounts or sees the economy. Everybody else gets no answer, also right
-- after the role ended.
local Rates = require("games.linden.treasury.rates")
local Scene = require("tests.treasury.rates_scene")
local s = Scene.new()
s:grant(50000)
s:ask("set basic 10000 12000", "done")
local city, log = s:city().revision, #s.service.treasury.settings.log.list

local function requests()
    return {"view", "log", "log 5", "book", "book 5", "set basic 12000 13000", "set basic 12000 90000 sure", "undo 1",
            ("grant %d 100"):format(city), ("grant %d -100"):format(city), "nonsense", ""}
end

-- Nothing about the money reaches this player, and nothing has happened.
local function shut(player, more)
    for _, request in ipairs(requests()) do
        local heard = s:heard(player, function() s:send(player, request) end)
        assert(#heard == (more or 0) and (not more or heard[1] == "admin off"), request .. ": " .. tostring(heard[1]))
        more = nil
    end
    assert(Rates.byID.basic.place.salary == 12000 and s:city().revision == city and s:city().balance == 50000)
    assert(#s.service.treasury.settings.log.list == log)
end

shut(s:join(2, "Cem"))
for i, entry in ipairs({{"Tea", "team"}, {"Sue", "support"}, {"Mona", "moderation"}, {"Dev", "development"},
    {"Willi", "whitelist"}}) do
    shut(s:join(2 + i, entry[1], {[entry[2]] = true}))
end
shut(s:join(8, "Alle", {team = true, support = true, moderation = true, development = true, whitelist = true}))

-- Without a registered figure the role does not count yet.
shut(s:join(9, "Neu", {leadership = true}, true))

-- The gateway takes the role away between two requests. Nobody has told the player object about it.
local nora = s:join(10, "Nora", {leadership = true})
assert(#s:page("view", nora) > 1)
s.records[nora.id].roles = {team = true}
assert(nora.admin and nora.teamRoles.leadership)
shut(nora, 1)
assert(not nora.admin)

-- A connection that now belongs to another account has no role either, and one without a record neither.
local emil = s:join(11, "Emil", {leadership = true})
s.records[emil.id].name = "Emilia"
shut(emil, 1)
local otto = s:join(12, "Otto", {leadership = true})
s.records[otto.id] = nil
shut(otto, 1)

-- The phone is no way around the check.
local cem = s.sim.players[2]
for _, request in ipairs({"money set basic 12000 13000", "admin money view", "money view", "treasury view"}) do
    for _, text in ipairs(s:heard(cem, function() s.f:send(cem, request) end)) do assert(not text:find("^money")) end
end
assert(Rates.byID.basic.place.salary == 12000)

-- Every client learns the amounts at the start, but who changed them or what the city owns stays with the leadership.
for _, entry in ipairs(s.f.sent) do
    local player = s.sim.players[entry[1]]
    if entry[2]:sub(1, 5) == "money" then assert(player == s.lead or player == nora, entry[2]) end
end
