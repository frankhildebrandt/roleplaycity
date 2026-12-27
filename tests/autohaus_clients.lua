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
local function towards(peer, u, v)
    local p = peer.players[peer.id]
    local dx, dz = x + u - p.x, z + v - p.z
    local distance = math.sqrt(dx*dx + dz*dz)
    if distance < 0.06 then
        peer:move(0, 0, false)
        return p.speed == 0
    end
    local scale = math.max(0.75, distance)
    peer:move(dx / scale, dz / scale, true)
    return false
end

local function walk(ax, az, bx, bz)
    await(function()
        local left, right = towards(a, ax, az), towards(b, bx, bz)
        return left and right
    end)
end

local function useBoth(matches)
    local sim = server.sim
    await(function()
        return sim.tick >= math.max(sim.players[a.id].nextAction or 0, sim.players[b.id].nextAction or 0)
    end)
    client:action("use")
    b:action("use")
    await(function() return matches(a) and matches(b) end)
end

local function sit(seated)
    useBoth(function(peer)
        return peer.players[a.id].state.sitting == seated and peer.players[b.id].state.sitting == seated
    end)
end

local function doors(open)
    local sim = server.sim
    local office = assert(sim.world:nearDoor(sim.players[a.id], Game.reach))
    local wc = assert(sim.world:nearDoor(sim.players[b.id], Game.reach))
    assert(office.id ~= wc.id and office.object.shape == wc.object.shape)
    useBoth(function(peer)
        return (peer.open[office.id] or false) == open and (peer.open[wc.id] or false) == open
    end)
end

walk(-0.54, -3.1, 0.54, -3.1)
walk(5.65, -3.1, 7.65, -3.1)
sit(true)
assert(a.players[a.id].x < x + 6 and a.players[b.id].x > x + 7)
client:render(clock.now(), arg[2] .. "/sitzprobe.png")
sit(false)
walk(-0.54, -3.1, 0.54, -3.1)
walk(-0.54, -9.83, 0.54, -9.83)
walk(-4.8, -9.83, 3, -9.83)
walk(-4.8, -13.27, 3, -13.27)
walk(-4.8, -15.2, 4.8, -13.27)
walk(-4.8, -15.2, 4.8, -15.2)
doors(true)
walk(-4.8, -16.8, 4.8, -16.8)
doors(false)
walk(-4.18, -18.64, 4.8, -19.18)
walk(-4.18, -18.64, 5.79, -19.18)
sit(true)
assert(math.abs(a.players[b.id].z - (z - 20.044)) < 0.002)
assert(math.abs(b.players[a.id].x - (x - 3.1675)) < 0.002)
sit(false)
client:close()
b:close("OK")
print("PASS Autohaus · 2 Clients · Beratung, Schiebetüren, Büro und WC über Loopback")
