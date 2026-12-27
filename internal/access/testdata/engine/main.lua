-- Drive two real ENet clients and synthetic Opus frames without a window or microphone.
package.path = arg[1] .. "/?.lua;" .. arg[1] .. "/?/init.lua"
local Session = require("engine.client.session")
local Game = require("games.linden")
local Signal = require("tests.signal")

local function client(port, name)
    return Session.new(Game, {host = "127.0.0.1", port = tonumber(port), name = name})
end

local a, b = client(arg[2], arg[3]), client(arg[4], arg[5])
local sentA = opus.Encoder.new():encode(Signal.frame(18))
local sentB = opus.Encoder.new():encode(Signal.frame(71))
local heardA, heardB = false, false
local function await(condition)
    local deadline = clock.now() + 5
    repeat
        a:poll(function(id, gain, bytes)
            assert(id == b.id and gain > 0 and bytes == sentB)
            heardA = true
        end)
        b:poll(function(id, gain, bytes)
            assert(id == a.id and gain > 0 and bytes == sentA)
            heardB = true
        end)
        assert(not a.closed, a.status)
        assert(not b.closed, b.status)
        if condition() then return end
        clock.sleep(1)
    until clock.now() > deadline
    error("ENet round-trip timeout")
end

await(function() return a.count == 2 and b.count == 2 and a.profile and b.profile end)
assert(not a.profile.created and not b.profile.created)
a:action("start 28 " .. a.profile.code .. " Anna Meier")
b:action("start 43 " .. b.profile.code .. " Luca Weiß")
await(function() return a.profile.created and b.profile.created end)
assert(a.profile.name == "Anna Meier" and b.profile.name == "Luca Weiß")
assert(a.players[b.id].name == arg[5] and b.players[a.id].name == arg[3])
a:voice(sentA)
b:voice(sentB)
a:action("wave")
await(function() return heardA and heardB and b.players[a.id].state.wave > 0 end)
a:close()
b:close()
print("Two WSS sessions, ENet snapshots, wave and two-way Opus passed")
