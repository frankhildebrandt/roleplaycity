local Client = require("engine.client")
local Devices = require("tests.devices")
local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Session = require("engine.client.session")
local Simulation = require("engine.simulation")
local Voice = require("engine.voice")
local packet = opus.Encoder.new():encode(require("tests.signal").frame(61))
local sim = Simulation.new(Game)
local inbox = {}
local service = Game.service.new(sim, function(id, data) inbox[id]:receive(data) end)
sim.service = service
local function join(id, name, x, z)
    local player = sim:join(id, name)
    inbox[id] = Game.inbox.new()
    service:join(player)
    player.x, player.z = x, z
    sim.interest:update(player)
    return player
end

-- Mira stands at the quay with two people around. Jo is somewhere else on the island.
local mira, jo = join(1, "Mira", 0, 8), join(2, "Jo", -3825, -1230)
local near, far = join(3, "Nora", 2, 8), join(4, "Paul", 9, 8)
local function send(player, data)
    sim.tick = sim.tick + 30
    service:receive(player, data)
end
send(jo, "call " .. mira.number)
local key = inbox[1].call.key
send(mira, "pick " .. key)
local frames
local function speak(player)
    frames, player.voiceBudget = {}, 6
    sim:voice(player, packet, function(id, data) frames[id] = frames[id] or {} table.insert(frames[id], data) end, key, 5)
end

speak(jo)
assert(#frames[1] == 1 and not frames[3] and not frames[4], "A handset stays private")
speak(mira)
assert(#frames[2] == 1 and not frames[3] and not frames[4])

-- On loudspeaker the room hears both, the phone less far than the voice.
send(mira, "speaker 1")
speak(jo)
assert(#frames[1] == 1 and #frames[3] == 1 and not frames[4] and not frames[2])
local heard = frames[3][1]
assert(heard:byte(1) == 254 and heard:byte(2) == mira.id and heard:byte(4) == 5 and heard:sub(5) == packet)
speak(mira)
assert(#frames[2] == 1 and #frames[3] == 1 and #frames[4] == 1 and frames[3][1]:byte(1) == mira.id)

-- If both ends stand together, the partner keeps a single clean line.
jo.x, jo.z = 1, 9
sim.interest:update(jo)
speak(mira)
assert(#frames[2] == 1 and frames[2][1]:byte(1) == 0)
speak(jo)
assert(#frames[1] == 1 and #frames[3] == 1 and not frames[2])
mira.state.floor = 1
speak(jo)
assert(not frames[3], "Another floor must stay quiet")
mira.state.floor = 0
send(mira, "speaker 0")
speak(jo)
assert(not frames[3])

-- The listener plays the far end at the place of the phone, next to the voice of its owner.
local devices = Devices.new(67)
local voice = Voice.new(devices)
local client = setmetatable({game = Game, world = sim.world, actors = {visible = {}}, camera = {yaw = 0}, voice = voice,
                             session = {open = {}}}, Client)
local got
local session = setmetatable({id = 3, players = sim.players}, Session)
session:receive(Protocol.voice, heard, function(...) got = {...} end)
assert(got[1] == mira.id and got[4] == Protocol.phone and got[5] == 5 and got[3] == packet)
session.id = mira.id
got = nil
session:receive(Protocol.voice, heard, function(...) got = {...} end)
assert(not got, "The owner already hears the line")
client:overhear(mira, near, 1, packet, 0)
assert(devices.stats.received == 1 and voice:playing(Voice.phones + mira.id) and not voice:playing(mira.id))
assert(devices.stats.left > devices.stats.right, "Mira stands to the left of Nora")
voice:update(sim.players)
assert(voice:playing(Voice.phones + mira.id))
voice:update({})
assert(not voice:playing(Voice.phones + mira.id))
client:overhear(mira, far, 1, packet, 0)
assert(devices.stats.received == 1)
-- A ringing phone can change the mix while the photographer still sees the same doors.
local frozen = client.world.open
client.scene, client.session.open = {still = {}}, {}
client:overhear(mira, near, 1, packet, 1)
assert(devices.stats.received == 2 and client.world.open == frozen)
client.scene.still = nil
client:overhear(mira, near, 1, packet, 2)
assert(devices.stats.received == 3 and client.world.open == client.session.open)
print("Handset, loudspeaker, range, floors and playback position passed")
