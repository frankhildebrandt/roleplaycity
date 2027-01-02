local Protocol = require("engine.protocol")
local Journal = require("engine.journal")
local Server = require("engine.server")
local Session = require("engine.client.session")
local Traffic = require("engine.client.traffic")
local Crowd = require("tests.sync.crowd")
local Wire = require("tests.sync.wire")

-- Exercise a real server update with 128 visible slots. Only one observer has simulated transport.
return function()
    local sim = Crowd.new("dense")
    local down, up = Wire.new(175, 0.25), Wire.new(1027, 0.25)
    local frame, reliableParts = 0, 0
    local first, received
    local host, peer = {}, {}
    local server = setmetatable({sim = sim, pending = {}, host = host, journal = Journal.new()}, Server)
    local session = setmetatable({host = peer, traffic = Traffic.new(peer), id = 1, tick = -1, game = sim.game}, Session)
    function sim:step() Crowd.step(self, self.tick + 1) end
    function host:flush() end
    function host:send(id, channel, reliable, data)
        if id ~= 1 then return end
        if reliable then
            assert(channel == Protocol.events and data:sub(1, 2) == "F ")
            assert(not first or first == frame, "Repeated the whole roster before confirmation")
            first, reliableParts = frame, reliableParts + 1
        else
            assert(channel == Protocol.movement and received)
        end
        down:send(frame, data, reliable)
    end
    function peer:send(id, channel, reliable, data)
        assert(id == 1 and channel == Protocol.movement and reliable and #data == 2)
        assert(not received and session.players[128] and session.count == 128)
        received = frame
        up:send(frame, data, true)
    end
    local function confirm(data) server:receive(1, Protocol.movement, data) end
    local function receive(data, reliable)
        session:receive(reliable and Protocol.events or Protocol.movement, data)
    end
    while frame < 60 do
        frame = frame + 1
        up:receive(frame, confirm)
        server.nextTick = clock.now() - 0.001
        server:update()
        down:receive(frame, receive)
        if first and session.tick > first then break end
    end
    assert(reliableParts > 1 and received and received - first > 5)
    assert(sim.players[1].snapshots.confirmed == first and session.tick > first)
end
