-- Run via examples/autohaus/spiel.py --test. No hardware microphone or saved character required.
package.path = arg[1] .. "/?.lua;" .. arg[1] .. "/?/init.lua"
local Game = require("games.autohaus")
local server = require("engine.server").new(Game, {host = "127.0.0.1", port = 0})
local config = {host = "127.0.0.1", port = server.host:port(), name = "Mira", hidden = true, slot = 0}
local client = require("engine.client").new(Game, config, require("tests.devices").new(24))
client:connect()
local a = client.session
local b = require("engine.client.session").new(Game, {host = config.host, port = config.port, name = "Frank"})

local function await(condition)
    local deadline = clock.now() + 6
    repeat
        server:poll(1)
        server:update()
        client:poll(1 / 60)
        b:poll()
        assert(not a.closed, a.status)
        assert(not b.closed, b.status)
        if condition() then return end
    until clock.now() >= deadline
    error("Autohaus loopback timed out")
end

await(function() return a.count == 2 and b.count == 2 end)
client:render(clock.now(), arg[2] .. "/spielstart.png")
local x, z = Game.site.x, Game.site.z
local function walk(dx, dz, arrived)
    await(function()
        for _, peer in ipairs({a, b}) do
            if arrived(peer.players[peer.id]) then peer:move(0, 0, false)
            else peer:move(dx, dz, true) end
        end
        return arrived(a.players[a.id]) and arrived(b.players[b.id])
    end)
end

walk(0, -1, function(p) return p.z < z - 2.98 end)
walk(1, 0, function(p) return p.x > x + (p.id == a.id and 5.51 or 7.51) end)
client:action("use")
b:action("use")
await(function()
    return a.players[a.id].state.sitting and b.players[b.id].state.sitting
       and a.players[b.id].state.sitting and b.players[a.id].state.sitting
end)
assert(a.players[a.id].x < x + 6 and a.players[b.id].x > x + 7)
client:render(clock.now(), arg[2] .. "/sitzprobe.png")
await(function()
    return server.sim.tick >= math.max(server.sim.players[a.id].nextAction, server.sim.players[b.id].nextAction)
end)
client:action("use")
b:action("use")
await(function() return not a.players[b.id].state.sitting and not b.players[a.id].state.sitting end)
client:close()
b:close("OK")
print("PASS Autohaus · 2 Clients · Eingang, Sitzplätze und Aufstehen über Loopback")
