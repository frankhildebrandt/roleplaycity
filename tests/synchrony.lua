local Protocol = require("engine.protocol")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Traffic = require("engine.client.traffic")
local Actors = require("engine.client.actors")
local Crowd = require("tests.sync.crowd")
local Wire = require("tests.sync.wire")
local frame, frames = 0, 60 * 32

-- Use the regular session polling and movement sender with a clock and two in-memory queues.
local function probe(group, loss, visible)
    local down, up = Wire.new(13037, loss), Wire.new(901, loss)
    local sim = Crowd.new(group)
    local server = setmetatable({sim = sim, pending = {}}, Server)
    local me, actors = sim.players[1], Actors.new()
    local inbox = {}
    local host = {}
    function host:send(_, channel, reliable, data)
        assert(channel == Protocol.movement)
        up:send(frame, data, reliable)
    end
    function host:poll()
        if #inbox > 0 then return "data", 1, unpack(table.remove(inbox, 1)) end
        return ""
    end
    local session = setmetatable({host = host, traffic = Traffic.new(host), game = sim.game, tick = -1, id = 1, deadline = 6, nextMove = 0}, Session)
    local errors, age, samples, worst, turns, turnError, updates = {}, 0, 0, 0, 0, 0, 0
    local bytes, sent, upstream, inputs
    local function enqueue(data, reliable)
        inbox[#inbox + 1] = {reliable and Protocol.events or Protocol.movement, data}
    end
    local function deliver(data) server:receive(1, Protocol.movement, data) end
    local function send(data, reliable) down:send(frame, data, reliable) end
    local initial, ready, accepted
    for i = 0, frames - 1 do
        frame = i
        Crowd.step(sim, i)
        up:receive(i, deliver)
        if not initial and me.snapshots.confirmed >= 0 then
            initial, accepted = {sent = down.sent, bytes = down.bytes}, i
        end
        if i % (Protocol.interval or 3) == 0 then me.snapshots:encode(sim, me, Protocol.rows(sim), send) end
        down:receive(i, enqueue)
        local tick = session.tick
        session:poll()
        if not ready and session.tick >= 0 then ready = i end
        local phase = math.floor(i / 90) % 4
        local x = group ~= "idle" and (phase == 1 and 1 or phase == 3 and -1) or 0
        session:move(x, 0, false, false)
        if session.tick >= 0 then actors:update(session.players, 1 / 60, session.tick) end
        if i == 119 then bytes, sent, upstream, inputs = down.bytes, down.sent, up.bytes, up.sent end
        if i >= 120 then
            local seen = 0
            assert(session.tick >= 0 and not session.closed)
            if session.tick > tick then updates = updates + 1 end
            age, worst = age + i - session.tick, math.max(worst, i - session.tick)
            for id, actor in pairs(actors.visible) do
                local p = sim.players[id]
                local d = math.sqrt((p.x - actor.x)^2 + (p.z - actor.z)^2)
                samples, seen = samples + d, seen + 1
                errors[#errors + 1] = d
                if (i + id * 17) % 180 < 12 then turns, turnError = turns + 1, turnError + d end
            end
            assert(seen == visible, "Interest radius changed")
        end
    end
    if group == "dense" then
        print(("join loss=%.0f%% ready=%.1f confirmed=%.1f down=%d/%d"):format(
            loss * 100, ready * 1000 / 60, accepted * 1000 / 60, initial.sent, initial.bytes))
    end
    table.sort(errors)
    if Protocol.version >= 11 and group == "dense" then
        assert(down.sent - sent <= 900 and down.bytes - bytes < 600000)
        assert(up.sent - inputs < 500 and up.bytes - upstream < 2500)
        assert(updates >= 800 and samples / #errors < 0.35 and turnError / turns < 0.31)
        assert(errors[math.ceil(#errors * 0.95)] < 0.75)
    end
    local n = frames - 120
    print(("sync %s loss=%.0f%% frames=%d down=%d/%d up=%d/%d peak=%d updates=%d " ..
           "age=%.2f max=%.2f error=%.2f p95=%.2f turn=%.2f"):format(
        group, loss * 100, n, down.sent - sent, down.bytes - bytes, up.sent - inputs, up.bytes - upstream,
        down.peak, updates, age * 1000 / (60 * n), worst * 1000 / 60,
        samples * 100 / #errors, errors[math.ceil(#errors * 0.95)] * 100, turnError * 100 / turns))
end

local function run()
    if Protocol.version >= 11 then require("tests.sync.acquire")() end
    require("tests.sync.controls")()
    probe("idle", 0.05, 128)
    probe("spread", 0.05, 8)
    probe("mixed", 0.05, 128)
    probe("dense", 0, 128)
    probe("dense", 0.05, 128)
end

local now = clock.now
clock.now = function() return frame / 60 end
local ok, message = xpcall(run, debug.traceback)
clock.now = now
assert(ok, message)
