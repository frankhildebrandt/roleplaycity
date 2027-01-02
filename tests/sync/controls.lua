local Protocol = require("engine.protocol")
local Journal = require("engine.journal")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Traffic = require("engine.client.traffic")
local Snapshots = require("engine.snapshots")
local Simulation = require("engine.simulation")
local Actors = require("engine.client.actors")
local Game = require("games.linden")
local Wire = require("tests.sync.wire")

-- Run the real input, simulation, server send, receive and playback path, replacing only the two hosts and time.
return function()
    local frame, now = 0, clock.now
    clock.now = function() return frame / 60 end
    local up, down = Wire.new(901, 0.05), Wire.new(13037, 0.05)
    local sim, actors = Simulation.new(Game), Actors.new()
    local p = assert(sim:join(1, "Pilot"))
    p.x, p.z, p.snapshots = 42.4, 16, Snapshots.new()
    sim.interest:update(p)
    local inbox = {}
    local function host(wire)
        return {
            send = function(_, id, channel, reliable, data)
                assert(id == 1 and channel == Protocol.movement and not reliable)
                wire:send(frame, data)
            end,
            flush = function() end,
            poll = function()
                if #inbox > 0 then return "data", 1, Protocol.movement, table.remove(inbox, 1) end
                return ""
            end,
        }
    end
    local server = setmetatable({sim = sim, pending = {}, nextTick = 0, host = host(down), journal = Journal.new()}, Server)
    local session = setmetatable({id = 1, host = host(up), traffic = Traffic.new({}), nextMove = 0, tick = -1, game = Game, deadline = 6}, Session)
    local function deliver(data) server:receive(1, Protocol.movement, data) end
    local function enqueue(data) inbox[#inbox + 1] = data end
    local route = {1, 0, -1, 1, -1, 0}
    local pending, previous, latency, error = nil, nil, {}, 0
    local steps = #route * 10
    for i = 0, 60 + steps * 45 - 1 do
        frame = i
        up:receive(i, deliver)
        server:update()
        down:receive(i, enqueue)
        session:poll()
        local index = math.floor((i - 60) / 45)
        local x = index < 0 and 0 or route[index % #route + 1]
        session:move(x, 0, false, false)
        if session.tick >= 0 then
            actors:update(session.players, 1 / 60, session.tick)
            local actor = actors.visible[1]
            if index >= 0 then
                if (i - 60) % 45 == 0 then
                    assert(not pending, "A turn or stop failed to appear")
                    pending = i
                end
                local dx = actor.x - previous
                if pending and (x == 0 and math.abs(dx) < 0.001 or dx * x > 0.001) then
                    latency[#latency + 1] = i - pending
                    pending = nil
                end
                error = error + math.abs(p.x - actor.x)
            end
            previous = actor.x
        end
    end
    clock.now = now
    table.sort(latency)
    local total = 0
    for _, ticks in ipairs(latency) do total = total + ticks end
    assert(#latency == steps and not session.closed)
    if Protocol.version >= 11 then
        assert(total / steps <= 9 and latency[math.ceil(steps * 0.95)] <= 12)
        assert(up.sent + down.sent < 2000 and up.bytes + down.bytes < 20000)
        assert(error / (steps * 45) < 0.105)
    end
    print(("controls turns=%d delay=%.2f p95=%.2f max=%.2f error=%.2f sent=%d/%d"):format(
        steps, total * 1000 / (steps * 60), latency[math.ceil(steps * 0.95)] * 1000 / 60,
        latency[steps] * 1000 / 60, 100 * error / (steps * 45), up.sent + down.sent, up.bytes + down.bytes))
end
