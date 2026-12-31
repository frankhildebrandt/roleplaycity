local Receiver = require("engine.photos.server")
local Sender = require("engine.photos.client")
local Wire = require("engine.photos.wire")
local Protocol = require("engine.protocol")
if not dedicated then require("tests.photo_camera") end
local f, p, inbox, server = require("tests.admin.fixture")()
local packet = "\255\216" .. ("\0\255abc \n"):rep(3500) .. "\255\217"
local pipe = {count = 0, reset = function(self) self.data = nil end}
function pipe:begin(data)
    assert(not self.data)
    self.count, self.data = self.count + 1, data
    return true
end
function pipe:poll() return self.answer or "" end

local now = 0
local r, s = Receiver.new(pipe), Sender.new()
local client = {id = p.id, inbox = inbox}
function client:action(data)
    assert(#data < 16384 and data:sub(1, 6) == "photo ")
    r:receive(server, p, data:sub(7), now)
end
local received = {}
server.host = {send = function(_, id, channel, reliable, data)
    assert(channel == Protocol.events and id == p.id and reliable)
    received[#received+1] = data
    s:receive(data:sub(7), now)
end}
local function step()
    now, f.sim.tick = now + 0.1, f.sim.tick + 3
    s:update(client, now)
    r:update(server, now)
end

assert(not s:start(client, "png", now) and not r.job)
assert(not s:start(client, packet:rep(70), now) and not r.job)
assert(s:start(client, packet, now))
assert(#received == 1 and received[1] == "photo 1 ack 0")
assert(not s:start(client, packet, now) and pipe.count == 0)
step()
assert(s.sent == Wire.chunk and r.job.received == Wire.chunk)
step()
step()
assert(s.status == "posting" and pipe.data == packet and s.key)
pipe.answer = "sent"
step()
assert(not r.job and not s.key and not s.data and s.status == "sent")
client:action("photo 1 0 " .. packet:sub(1, Wire.chunk))
assert(pipe.count == 1)
assert(s:start(client, packet, now) and not r.job and s.status == "busy")

-- A replacement session, malformed stream or lost grant must never publish.
local function restart()
    now, f.sim.tick = now + 13, f.sim.tick + 390
    assert(s:start(client, packet, now) and r.job)
    step()
    assert(s.status == "upload" and s.acked == Wire.chunk)
end
restart()
client:action("photo " .. s.key .. " 0 wrong")
assert(s.status == "invalid" and not r.job)
restart()
f:roles(p, {team = true})
step()
assert(not r.job and s.status == "refused" and not s.data)
assert(not s:start(client, packet, now))
local replies = #received
client:action("photo 91 start 123")
assert(not r.job and #received == replies)
f:roles(p, {leadership = true})
restart()
step()
server.admissions.records[p.id].roles = {development = true}
step()
assert(not p.admin and not r.job and pipe.count == 1)
f:roles(p, {leadership = true})
restart()
server.sim.players[p.id] = {id = p.id, name = p.name}
r:update(server, now)
assert(not r.job and pipe.count == 1)
server.sim.players[p.id] = p
now = now + 10
step()
assert(s.status == "offline" and not s.key)
restart()
now = now + 31
r:update(server, now)
assert(not r.job and pipe.count == 1)
restart()
pipe.answer = ""
step()
step()
assert(pipe.count == 2 and s.status == "posting")
now = now + 26
step()
assert(not s.key and not r.job and s.status == "unknown" and not pipe.data)
for _, msg in ipairs({"", "0", "7", "1 start", "4 start 0", "8 start 9999999", "8 start 3", "7 0 garbage"}) do
    client:action("photo " .. msg)
    assert(not r.job)
end
assert(pipe.count == 2)

-- A temporary local Unix listener exercises the native pipe. Production
-- paths are deliberately unavailable to this probe.
if arg[3] == "socket" then
    local path = assert(os.getenv("RPC_PICTURE_SOCKET"))
    assert(path:match("^/.+/probe%.sock$") and dedicated)
    local testPipe = assert(net.pictures)()
    assert(testPipe:begin(("AB\0C"):rep(Wire.limit / 4)))
    local endAt = clock.now() + 4
    local result
    repeat
        result = testPipe:poll()
        clock.sleep(1)
    until result ~= "" or clock.now() > endAt
    assert(result == "sent")
    testPipe:reset()
end
