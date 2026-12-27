local Voice = require("engine.voice")
local devices = require("tests.devices").new(43)
local voice = Voice.new(devices)
local queue, packets = {}, {}

-- Supply an exact number of synthetic frames without depending on wall time.
local microphone = devices.microphone
function devices.microphone()
    local mic = microphone()
    function mic:read() return table.remove(queue, 1) end
    function mic:clear() queue = {} end
    return mic
end

local function frame(amplitude)
    local function samples(value)
        return string.rep(string.char(value % 256, math.floor(value / 256) % 256), 24)
    end
    return string.rep(samples(amplitude) .. samples(-amplitude), opus.samples / 48)
end

local function send(packet)
    assert(opus.valid(packet))
    packets[#packets + 1] = packet
end

local function feed(pcm, line)
    queue[#queue + 1] = pcm
    voice:capture(false, send, true, line)
end

local silence, quiet, speech = frame(0), frame(400), require("tests.signal").frame(23)
local requests, status = 0, "pending"
function devices.permission(request)
    if request then requests = requests + 1 end
    return status
end

-- Neither permission alone nor the automatic setting alone may start capture.
voice:capture(false, send, true)
voice:configure("auto")
voice:capture(false, send)
voice:capture(false, send, 1)
voice:capture(false, send, false)
assert(requests == 0 and devices.stats.opens == 0 and voice:transmitting() == false)
voice:capture(false, send, true)
voice:capture(false, send, true)
assert(requests == 1 and voice.pending and not voice.mic)
voice:capture(false, send, false)
status = "granted"
voice:capture(false, send)
assert(not voice.issue and not voice.mic and devices.stats.opens == 0)

-- The default is level three. Reapplying it must not discard the 60 ms pre-roll.
for _ = 1, 50 do feed(silence) end
feed(quiet)
assert(voice.mic and #packets == 0 and not voice:transmitting() and voice:level() == 0)
voice:configure("auto", 3)
feed(speech)
assert(devices.stats.opens == 1 and voice:transmitting() and voice:level() == opus.level(speech))
assert(#packets == 4)
local encoder = opus.Encoder.new()
for i, pcm in ipairs({silence, silence, quiet, speech}) do
    assert(packets[i] == encoder:encode(pcm), "Missing or reordered pre-roll")
end
packets = {}
for _ = 1, 20 do feed(quiet) end
assert(#packets == 20, "Quieter speech did not sustain the gate")
packets = {}
for _ = 1, 60 do feed(silence) end
assert(#packets == 12 and not voice:transmitting(), "Expected only 240 ms of trailing silence")

-- Pressing V overrides the gate without sending any buffered audio.
packets, queue = {}, {silence}
voice:capture(true, send, false)
assert(#packets == 1 and voice:transmitting() == true)
local now = clock.now
clock.now = function() return now() + 1 end
assert(voice:transmitting() == false, "A stalled input left the HUD active")
clock.now = now
voice:capture(false, send, false)
assert(devices.stats.closes == 1 and not voice.mic and not voice:transmitting())

-- Each step must admit a quieter signal than the previous one.
for sensitivity, amplitude in ipairs({1050, 650, 400, 260}) do
    packets = {}
    voice:configure("auto", sensitivity)
    feed(frame(amplitude))
    assert(#packets == 0)
    voice:configure("auto", sensitivity + 1)
    feed(frame(amplitude))
    assert(#packets == 1)
    voice:stop()
end

-- A route change drops queued samples, pre-roll, encoder history and hangover.
packets = {}
voice:configure("auto", 3)
feed(quiet)
feed(speech, "a")
assert(#packets == 0)
feed(speech, "a")
assert(#packets == 1 and voice:transmitting())
feed(speech, "b")
feed(silence, "b")
assert(#packets == 1 and not voice:transmitting())
feed(speech)
feed(speech)
assert(#packets == 2 and packets[2] == packets[1])
voice:capture(false, send, false)
assert(not voice.mic and not voice:transmitting() and voice:level() == 0)

-- The initial burst must fit the server's six-packet allowance.
packets = {}
for _ = 1, 3 do feed(silence) end
queue = {speech, speech, speech, speech}
voice:capture(false, send, true)
assert(#packets == 6)
voice:capture(false, send, true)
assert(#packets == 7)

-- Switching back to push-to-talk closes the input and preserves the two-argument API.
voice:configure("push", 3)
voice:capture(false, send, true)
assert(not voice.mic and not voice:transmitting())
packets, queue = {}, {silence}
voice:capture(true, send)
assert(#packets == 1 and voice:transmitting())
voice:capture(false, send)
assert(not voice:transmitting() and devices.stats.opens == devices.stats.closes)
voice:close()
