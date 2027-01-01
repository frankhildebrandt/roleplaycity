local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Signal = require("tests.signal")
local Protocol = require("engine.protocol")
local encoder, decoder = opus.Encoder.new(), opus.Decoder.new()
local encoded = encoder:encode(Signal.frame(12))
assert(opus.valid(encoded) and #encoded < 512)
assert(not opus.valid("") and not opus.valid(string.rep("x", 513)))
assert(not decoder:decode(""))
local decoded = decoder:decode(encoded)
assert(#decoded == opus.samples * 2 and Signal.energy(decoded) > 100)
assert(math.abs(opus.level(decoded) * 32768 - Signal.energy(decoded)) < 0.001)
assert(opus.level(string.rep("\0", #decoded)) == 0)
if os.getenv("SDL_AUDIO_DRIVER") == "dummy" then
    local output = audio.speaker()
    assert(output:ready(), audio.error())
    assert(audio.driver() == "dummy")
    output:pause(true)
    assert(output:write(decoded, 0.8, 0.5))
    assert(output:queued() == 1)
    assert(not output:writeStereo(decoded))
    assert(output:writeStereo(audio.binaural():render(decoded, 1, 0, 0)))
    assert(output:queued() == 2)
    output:pause(false)
    local input = audio.microphone()
    assert(input:ready(), audio.error())
    local sample
    local deadline = clock.now() + 1
    repeat
        sample = input:read()
        if not sample then clock.sleep(2) end
    until sample or clock.now() > deadline
    assert(sample and #sample == opus.samples * 2 and Signal.energy(sample) == 0)
    input:close()
    output:close()
    assert(not output:ready())
end

local sim = Simulation.new(Game)
local a, b = sim:join(1, "Anna"), sim:join(2, "Ben")
local function checkEars()
    local positions = {[a.id] = {earY = 4.5}, [b.id] = {earY = 3.25}}
    local gain, rise = Game.voice.gain(sim.world, a, b, positions)
    local reverse, fall = Game.voice.gain(sim.world, b, a, positions)
    assert(rise == 1.25 and fall == -1.25)
    assert(gain == reverse and gain == Game.voice.gain(sim.world, a, b))
    local _, fallback = Game.voice.gain(sim.world, a, b, {})
    assert(type(fallback) == "number")
end
local count = 0
local function receive(id, data)
    assert(id == b.id and data:byte(1) == a.id and data:byte(2) > 0 and data:byte(3) == 0 and data:sub(4) == encoded)
    count = count + 1
end
sim:voice(a, "", receive)
assert(count == 0)
sim:voice(a, encoded, receive)
assert(count == 1)
checkEars()
b.x = 14
sim:voice(a, encoded, receive)
assert(count == 1, "Distant listener received audio")
a.x, a.z, b.x, b.z = 0, -2, 0, 2
sim:voice(a, encoded, receive)
assert(count == 2, "A closed door must only dampen the voice")
local closed = Protocol.snapshot(sim, b)
assert(sim:action(b, "use"))
sim:voice(a, encoded, receive)
assert(count == 3, "No audio across open doorway")
for _ = 1, 100 do sim:voice(a, encoded, receive) end
assert(count == 5 and a.voiceBudget == 0, "Burst limit")

local Voice = require("engine.voice")

-- A voice packet can overtake the separate snapshot that opens the door. It must match the door on screen.
local function checkDoorOrder()
    local devices = require("tests.devices").new(55)
    local session = setmetatable({game = Game, id = b.id, tick = -1, traffic = require("engine.client.traffic").new({})},
        require("engine.client.session"))
    local client = setmetatable({
        game = Game, world = require("engine.world").new(Game.layout), camera = {yaw = 0},
        session = session, actors = require("engine.client.actors").new(), voice = Voice.new(devices), style = {},
    }, require("engine.client"))
    local function deliver(snapshot, expected)
        function session:poll(onVoice)
            self:receive(Protocol.movement, snapshot)
            self:receive(Protocol.voice, string.char(a.id, 255, 0) .. encoded, onVoice)
        end
        client:poll(1 / 60)
        assert(devices.stats.received == expected)
        return devices.stats.left + devices.stats.right
    end
    local shut = deliver(closed, 1)
    sim:step()
    local open = deliver(Protocol.snapshot(sim, b), 2)
    assert(open > 3 * shut and shut > 0, "Voice played out of sync with the visible door")
    assert(sim.world:toggle(sim.world:nearDoor(b, Game.reach), sim.players, Game.radius))
    sim:step()
    assert(deliver(Protocol.snapshot(sim, b), 3) < open / 3)
    -- Keep hearing the door on screen throughout an exposure, then catch up with the live world.
    client.scene, session.inbox = {still={}}, {}
    local frozen = client.world.open
    assert(sim.world:toggle(sim.world:nearDoor(b, Game.reach), sim.players, Game.radius))
    sim:step()
    assert(deliver(Protocol.snapshot(sim, b), 4) < open / 3)
    assert(client.world.open==frozen and session.open~=frozen)
    client.scene.still = nil
    sim:step()
    assert(deliver(Protocol.snapshot(sim, b), 5) > 3 * shut)
    assert(client.world.open==session.open)
    client.voice:close()
end
checkDoorOrder()

local devices = require("tests.devices").new(55)
local voice = Voice.new(devices)
local function send(packet)
    voice:receive({id = 2, x = 1, z = 0}, {x = 0, z = 0}, {yaw = 0}, 0.9, packet)
end
voice:capture(false, send)
assert(devices.stats.opens == 0)
voice:capture(true, send)
assert(voice:level() > 0 and voice:level(2) > 0 and voice:level(3) == 0)
voice:capture(false, send)
assert(voice:level() == 0)
assert(devices.stats.opens == 1 and devices.stats.closes == 1)
assert(devices.stats.received >= 1 and devices.stats.peak > 100)
assert(devices.stats.left < devices.stats.right and voice:playing(2))
local before = devices.stats.received
voice.muted = true
voice:update({[2] = {}})
send(encoded)
assert(devices.stats.received == before and not voice:playing(2) and voice:level(2) == 0)
voice:close()

local requests = 0
local pending = require("tests.devices").new(71)
pending.permission = function(request)
    if request then requests = requests + 1 end
    return "pending"
end
local withheld = Voice.new(pending)
withheld:capture(true, send)
withheld:capture(true, send)
assert(requests == 1 and pending.stats.opens == 0)
withheld:capture(false, send)
pending.permission = function() return "denied" end
withheld:capture(true, send)
assert(withheld.issue and pending.stats.opens == 0)
withheld:close()
