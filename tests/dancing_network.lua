-- Two clients dance together over a real connection: the same moves at the same moment, changes on the beat, partners,
-- own moves and the end.
local Dance = require("games.linden.gestures.dance")
local Emotes = require("games.linden.character.animation.emotes")
local Forms = require("games.linden.dancing.forms")
local Travel = require("games.linden.dancing.travel")
local admit = require("tests.admit")
local server, connect, await = require("tests.loopback")()
local a, b = connect("Nora"), connect("Emil")
local abs = math.abs

await(function() return a.count == 2 and b.count == 2 end, "both clients see each other")
local first, second = admit(server, a, "Nora", 80), admit(server, b, "Emil", 77)
local seen, last = {}, {}

-- Both clients show both dancers in the same move, and every new move begins with the beat that is due.
local function watch()
    for _, client in ipairs({a, b}) do
        local one, two = client.players[first.id].state, client.players[second.id].state
        assert(one.emote == two.emote and one.tempo == two.tempo, "Followers show another move")
        local gap = abs((one.wave or 0) - (two.wave or 0))
        assert(math.min(gap, 2 - gap) < 0.03, "Followers are out of step")
    end
    local dance = first.dance
    if dance.id ~= last.id or dance.from ~= last.from then
        local beat = dance.from * dance.tempo / 60
        assert(abs(beat - math.floor(beat + 0.5)) < 1e-6, "A move begins off the beat")
        last = {id = dance.id, from = dance.from}
    end
    local id = a.players[second.id].state.emote
    if seen[#seen] ~= id then seen[#seen + 1] = id end
end

-- Press a key once the server takes the next action of this player.
local function ask(client, action)
    local player = server.sim.players[client.id]
    await(function() return server.sim.tick >= (player.nextAction or 0) end, "a free moment for " .. action)
    client:action(action)
end

-- What both clients see of one player.
local function shown(player, check)
    return check(a.players[player.id]) and check(b.players[player.id])
end

local function runs(id)
    return function(p) return Dance.current(p.state) == id end
end

ask(a, "emote:133")
await(function() return shown(first, runs(133)) end, "the dance with the highest number")
ask(b, "dance:join:" .. first.id)
await(function() return shown(second, runs(133)) and b.inbox.dance.leader == first.id end, "the follower")
assert(not a.inbox.dance.leader and not a.inbox.dance.partner)

ask(a, "emote:20")
await(function() return a.inbox.dance.coming end, "the announcement of the next move")
assert(first.dance.id == 133, "The change did not wait for the beat")
await(function()
    watch()
    return first.dance.base == 20 and shown(first, runs(20)) and shown(second, runs(20))
end, "the change of both dancers", 12)
local route = Forms.route(Emotes[133].form, Emotes[20].form)
assert(#seen == #route + 2 and seen[1] == 133 and seen[#seen] == 20, table.concat(seen, " "))
for i, id in ipairs(route) do assert(seen[i + 1] == id, table.concat(seen, " ")) end

ask(b, "dance:with:" .. first.id)
await(function() return b.inbox.dance.partner == first.id end, "the partner")
await(function()
    local p, q = a.players[first.id], a.players[second.id]
    return not second.dance.approach and abs(Travel.distance(p, q) - Travel.close) < 0.1
end, "the way to the partner", 8)
ask(b, "dance:own")
await(function() return not b.inbox.dance.leader end, "the own moves")
ask(a, "cancel")
await(function() return shown(first, runs(nil)) end, "the end of the first dance")
assert(second.dance and shown(second, runs(20)), "The other one goes on")
ask(b, "dance:stop")
await(function() return shown(second, runs(nil)) and not b.inbox.dance.partner end, "the end of the second dance")
b:close("Test complete")
a:close("Test complete")
print("PASS dancing network | two clients: number, follower, change on the beat, partner, own moves and end")
