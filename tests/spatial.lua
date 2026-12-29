local Protocol = require("engine.protocol")
local Voice = require("engine.voice")
local Input = require("engine.voice.input")
local Signal = require("tests.signal")
local Devices = require("tests.devices")
local block = opus.samples * 2
local impulse = string.char(0, 80) .. string.rep("\0", block-2)
local silent = string.rep("\0", block)
local quarter = math.pi / 2

local function response(angle, elevation)
    return assert(audio.binaural()):render(impulse, 1, angle, elevation or 0)
end

local function peak(data, channel)
    local level, index = 0, nil
    for i = 0, opus.samples - 1 do
        local at = i*4 + channel*2 + 1
        local a, b = data:byte(at, at+1)
        local value = math.abs((a + b*256 + 32768) % 65536 - 32768)
        if value > level then level, index = value, i end
    end
    return level, index
end

-- A right-hand impulse arrives earlier and stronger at the right ear. Mirroring keeps the delays.
local left, right, ahead = response(-quarter), response(quarter), response(0)
local near, arrival = peak(right, 1)
local far, delayed = peak(right, 0)
assert(near > 3*far and delayed - arrival > 25)
for i = 1, #right, 4 do
    assert(left:sub(i,i+1) == right:sub(i+2,i+3) and left:sub(i+2,i+3) == right:sub(i,i+1))
    assert(ahead:sub(i,i+1) == ahead:sub(i+2,i+3))
end
assert(ahead ~= response(math.pi) and response(0, 0.6) ~= response(0, -0.6))
assert(response(-math.pi) == response(math.pi), "rear seam")
assert(response(0, quarter) == response(1, quarter), "zenith")
assert(response(0, -quarter) == response(0, math.rad(-40)))
local filter = assert(audio.binaural())
assert(filter:render(silent:sub(3) .. impulse:sub(1,2), 1, quarter, 0):sub(1,-5) == silent .. silent:sub(5))
local tail = filter:render(silent, 1, -quarter, 0)
assert(tail:sub(1,-5) == right:sub(5) and filter:render(silent, 1, 0, 0) == silent .. silent)
assert(not pcall(filter.render, filter, silent, 1, 0/0, 0))

-- Turning a loaded filter never removes the previous impulse response mid-frame.
local constant = string.rep(string.char(0, 12), opus.samples)
local blend = audio.binaural()
blend:render(constant, 1, 0, 0)
local faded = blend:render(constant, 0, quarter, 0)
local afterTail = (240 + 139)*4 + 1
assert(Signal.energy(faded:sub(1, 240), 1) > 0)
assert(faded:sub(afterTail) == string.rep("\0", #faded - afterTail + 1))

local source = Signal.frame(41)
local packet = opus.Encoder.new():encode(source)
local decoder = opus.Decoder.new()
assert(decoder:decode(packet))
local repaired = decoder:conceal()
assert(#repaired == block and Signal.energy(repaired) > 0)
local toc = packet:byte()
assert(not opus.valid(string.char(toc + 4) .. packet:sub(2)), "Stereo packet on the mono voice channel")
for _, n in ipairs({0, 1, 32, 255}) do
    local bytes, call, sequence = Protocol.readAudio(Protocol.audio(packet, "123", n))
    assert(bytes == packet and call == "123" and sequence == n)
    bytes, call, sequence = Protocol.readAudio(Protocol.audio(packet, nil, n))
    assert(bytes == packet and not call and sequence == n)
end
assert(not Protocol.readAudio("\0" .. "123 \0") and not Protocol.readAudio("\1\2"))

local input = Input.new(nil)
local ids = {}
local function count(_, sequence) ids[#ids+1] = sequence end
for _ = 1, 257 do input:emit(source, count) end
input:buffer(silent)
input:send(source, 1, count)
assert(ids[1] == 0 and ids[256] == 255 and ids[257] == 1 and ids[258] == 0 and ids[259] == 1)

local devices = Devices.new(1)
local voice = Voice.new(devices)
local function speak(seq, yaw, pitch, rise)
    voice:receive({x = 0, z = -2, id = 2}, {x = 0, z = 0}, {yaw = yaw or 0, pitch = pitch},
                  0.8, packet, seq, rise)
end

-- The camera, listener height and phone routing all affect the final stream.
local stats = devices.stats
speak(0, -quarter)
assert(stats.right > stats.left)
speak(0, quarter)
assert(stats.left > stats.right)
speak(0)
local front = stats.samples
-- The same Opus frame must retain the direction and phone routing at independent playback levels.
voice.nearVolume = 0.5
speak(0)
for channel = 1, 2 do
    local ratio = Signal.energy(stats.samples, channel) / Signal.energy(front, channel)
    assert(math.abs(ratio - 0.5) < 0.002)
end
voice.nearVolume = 0
speak(0)
assert(stats.left == 0 and stats.right == 0 and voice:level(2) > 0)
voice:direct("567", packet, 0)
assert(stats.left == 0.85 and stats.right == 0.85)
voice.callVolume = 0.25
voice:direct("567", packet, 1)
assert(stats.left == 0.85 * 0.25 and stats.left == stats.right)
voice.callVolume, voice.nearVolume = 0, 1
voice:direct("567", packet, 2)
assert(stats.left == 0 and stats.right == 0)
speak(0)
assert(stats.samples == front and stats.opens == 0)
voice.callVolume = 1
speak(0, math.pi)
assert(stats.samples ~= front)
speak(0, 0, math.pi/4)
local above = stats.samples
speak(0, 0, 0, 2)
assert(above ~= front and above == stats.samples)
voice.headphones = false
speak(1, quarter)
assert(not stats.samples and stats.left > stats.right)
local left, right = stats.left, stats.right
voice.nearVolume = 0.5
speak(2, quarter)
assert(stats.left == left * 0.5 and stats.right == right * 0.5)
voice.nearVolume = 1
voice.headphones = true
voice:direct("567", packet, 0)
assert(not stats.samples and stats.left == stats.right and not voice.listeners[0].filter)
voice:update({[2] = true})
assert(not voice.listeners[0])

-- Never synthesize across a fresh spurt, a long outage, or a switch to another call.
local function expect(seq, frames)
    local before = stats.received
    speak(seq)
    assert(stats.received == before + frames, seq)
end
expect(0, 1)
expect(2, 2)
expect(2, 0)
expect(5, 3)
expect(10, 1)
expect(0, 1)
expect(254, 1)
expect(1, 2)
voice.listeners[2].last = clock.now() - 0.4
expect(3, 1)
local stream = voice.listeners[2].stream
stream.queued = function() return 4 end
expect(6, 1)
local before = stats.received
voice:direct("678", packet, 1)
voice:direct("789", packet, 3)
assert(stats.received == before + 2)
voice:close()

-- A missing measurement file must still leave usable stereo and a centred phone.
devices.binaural = function() return nil end
speak(0, -quarter)
assert(not stats.samples and stats.right > stats.left)
voice:close()
if arg[3] == "sample" then require("tests.voice_sample") end
print("PASS positional speech, head rotation, interpolation, spurt boundaries and packet loss")
