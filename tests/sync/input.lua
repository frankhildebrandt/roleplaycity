local Protocol = require("engine.protocol")
local Session = require("engine.client.session")
local Traffic = require("engine.client.traffic")

-- Cross both byte boundaries, both modifier bits and the receipt wrap without losing an axis step.
for i = -1000, 1000 do
    for flags = 0, 3 do
        local run, control = flags % 2 == 1, flags >= 2
        local z = (i * 193) % 2001 - 1000
        local packet = Protocol.move(i / 1000, z / 1000, run, control)
        local move, ack = Protocol.readMove(packet .. Protocol.receipt(65536 + i))
        local scale = math.max(1000, math.sqrt(i * i + z * z))
        assert(#packet == 3 and move.run == run and move.control == control and ack == i % 65536)
        assert(math.abs(move.x - i / scale) < 1e-8 and math.abs(move.z - z / scale) < 1e-8)
    end
end
for _, data in ipairs({string.char(255, 7, 0), string.char(0, 248, 63), string.rep("a", 7)}) do
    local move, receipt = Protocol.readMove(data)
    assert(not move and not receipt)
end

-- A driver's input names its forecast tick, with and without a receipt.
for _, tail in ipairs({"", Protocol.receipt(513)}) do
    local move, ack, stamp = Protocol.readMove(Protocol.move(1, 0, true) .. string.char(201) .. tail)
    assert(move.x == 1 and move.run and stamp == 201 and ack == (tail ~= "" and 513 or nil))
end

local function drive()
    local sent, host, now = 0, {}, 0
    local command, confirmed
    clock.now = function() return now end
    function host:send(_, channel, reliable, data)
        assert(channel == Protocol.movement and not reliable and #data <= 5)
        command, confirmed = Protocol.readMove(data)
        sent = sent + 1
    end
    function host:poll() return "" end
    local session = setmetatable({host = host, traffic = Traffic.new(host), id = 1, tick = 65539, deadline = 10}, Session)
    for i = 0, 239 do
        now = i / 240
        session:move(math.sin(now), math.cos(now), false, false)
    end
    assert(sent >= 47 and sent <= 61 and confirmed == 3)
    local count = sent
    session:move(-1, 0, false, false)
    assert(command.x == -1 and sent == count + 1)
    session:move(-1, 0, true, true)
    assert(command.run and command.control and sent == count + 2)
    session:move(0, 0, false, false)
    assert(command.x == 0 and not command.run and sent == count + 3)
    now = now + 0.02
    session:move(0, 0, false, false)
    assert(sent == count + 4, "A stop needs a prompt repeat if the first message was lost")
    now = now + 0.02
    session:move(0, 0, false, false)
    assert(sent == count + 5)
    now = now + 0.15
    session:move(0, 0, false, false)
    assert(sent == count + 5)
    session.ackDue = now
    session:poll()
    assert(not command and confirmed == 3 and sent == count + 6)
end

local previous = clock.now
local ok, message = xpcall(drive, debug.traceback)
clock.now = previous
assert(ok, message)
