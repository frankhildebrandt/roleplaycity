local Acoustics = require("games.linden.acoustics")
local Voice = require("engine.voice")
local Devices = require("tests.devices")
local Signal = require("tests.signal")
local World = require("engine.world")

local function samples(pcm)
    local list = {}
    for i = 1, #pcm, 2 do
        local lo, hi = pcm:byte(i, i + 1)
        list[#list+1] = (lo + hi*256 + 32768) % 65536 - 32768
    end
    return list
end

-- A continuous sine, so that a filter's settled response can be read from the later blocks.
local function sine(frequency, block, level)
    local bytes = {}
    for i = 0, opus.samples - 1 do
        local t = (block * opus.samples + i) / opus.rate
        local value = math.floor((level or 6000) * math.sin(2*math.pi*frequency*t) + 0.5) % 65536
        bytes[#bytes+1] = string.char(value % 256, math.floor(value / 256))
    end
    return table.concat(bytes)
end

-- Gain in decibels after 100 ms.
local function response(frequency, name, amount, level)
    local tone, pcm, dry = audio.tone(), nil, nil
    for block = 0, 5 do
        dry = sine(frequency, block, level)
        pcm = tone:render(dry, name, amount)
    end
    return 20 * math.log10(math.max(1e-6, Signal.energy(pcm) / Signal.energy(dry)))
end

local noise = Signal.frame(83)
assert(audio.tone():render(noise, "room", 0) == noise, "A clear line of sight must stay untouched")
assert(response(300, "room", 0.7) > -1 and response(3000, "room", 0.7) < -10)
assert(response(3000, "room", 1) < response(3000, "room", 0.7) - 8)
for name, band in pairs({phone = {80, 1000, 7000}, radio = {150, 1500, 6000}, speaker = {60, 1000, 12000}}) do
    local low, middle, high = response(band[1], name, 0), response(band[2], name, 0), response(band[3], name, 0)
    assert(middle > -6 and middle < 9 and low < middle - 24 and high < middle - 20, name)
end
local function edge(name) return response(400, name, 0) - response(1500, name, 0) end
assert(edge("phone") > edge("radio") + 4, "The radio must sound narrower than a phone")
assert(edge("speaker") > edge("phone") and response(5000, "speaker", 0) > response(5000, "phone", 0) + 8,
       "A wall loudspeaker carries more of the voice than a phone")
assert(response(1500, "radio", 0, 1500) > response(1500, "radio", 0, 12000) + 6, "The radio evens out the level")
for _, bad in ipairs({{"room", 0/0}, {"tuba", 0}}) do
    assert(not pcall(function() audio.tone():render(noise, bad[1], bad[2]) end))
end

-- Closing and opening a door or switching a device must not click. Compare every step with the sine's own slope.
local tone, last, steepest = audio.tone(), nil, 0
local settings = {{"room", 0}, {"room", 0.7}, {"room", 0.7}, {"room", 0}, {"room", 0}, {"room", 0}, {"room", 0},
                  {"room", 0}, {"room", 0}, {"phone", 0}, {"phone", 0}, {"room", 0}, {"room", 0}}
for block, setting in ipairs(settings) do
    local pcm = tone:render(sine(440, block), setting[1], setting[2])
    for _, value in ipairs(samples(pcm)) do
        if last then steepest = math.max(steepest, math.abs(value - last)) end
        last = value
    end
    if block == #settings then assert(pcm == sine(440, block), "The clear voice never returned") end
end
-- The handset lifts the sine by 5 dB and may arrive in opposite phase. An abrupt switch is at least twice as steep.
assert(steepest < 4 * 6000 * 2*math.pi*440/opus.rate, steepest)

-- One wall along x with a doorway around x = 5, a low shelf and a lone pillar.
local function world(thickness, bounds)
    local wall = {x = -5.5, z = 0, w = 20, d = thickness, y = 0, h = 3, volume = true}
    local east = {x = 8, z = 0, w = 4, d = thickness, y = 0, h = 3, volume = true}
    local leaf = {x = 5.25, z = 0, w = 1.5, d = 0.1, y = 0, h = 2.4, volume = true, id = 7}
    local lining = {x = -11, z = -0.2, w = 6, d = 0.1, y = 0, h = 3, volume = true}
    local shelf = {x = 0, z = 4, w = 3, d = 0.4, y = 0, h = 1.6, volume = true}
    local pillar = {x = -20, z = 0, w = 1, d = 1, y = 0, h = 4, volume = true}
    return World.new({size = 64, extent = 1, generate = function(cell)
        if cell.i ~= 0 or cell.j ~= 0 then return end
        for _, box in ipairs({wall, lining, east, leaf, shelf, pillar}) do cell.solids[#cell.solids+1] = box end
        cell.doors[1] = {id = 7, x = 5.25, z = 0, w = 1.5, d = 0.1, sin = 0, cos = 1, floor = bounds}
    end})
end
local function between(place, x1, z1, x2, z2)
    return Acoustics.path(place, {x = x1, y = 1.6, z = z1}, {x = x2, y = 1.6, z = z2}, 0)
end
local thin, thick = world(0.15), world(0.6)
local extra, muffle = between(thin, 0, 3, 0, 5)
assert(extra == 0 and muffle == 0, "Furniture below the heads must stay open")
extra, muffle = between(thin, -20, 2, -20, -2)
assert(extra < 0.6 and muffle < 0.1, "A pillar must not cut the voice")
local loss, dull = between(thin, -5, 1, -5, -1)
assert(math.abs(loss - Acoustics.wall(0.15)) < 1e-6 and dull > 0.7)
assert(between(thin, -11, 1, -11, -1) == loss, "The lining belongs to its wall")
local solid, dead = between(thick, -5, 1, -5, -1)
assert(solid > loss + 3 and dead > dull)
local shut, damp = between(thin, 5.2, 1, 5.2, -1)
assert(math.abs(shut - Acoustics.door) < 0.05 and damp > 0.5 and damp < dull, "The leaf dampens less than the wall")
assert(between(thin, 4, 1, 4, -1) < loss, "The closed door beside the listener is the easier way")
thin.open = {[7] = true}
extra, muffle = between(thin, 5.2, 1, 5.2, -1)
assert(extra == 0 and muffle == 0)
extra, muffle = between(thin, 3.5, 1, 3.5, -1)
assert(extra > 0.5 and extra < 3 and muffle > 0 and muffle <= 0.35, "The open door must carry the voice around the jamb")
local reverse, same = between(thin, 3.5, -1, 3.5, 1)
assert(math.abs(extra - reverse) < 1e-6 and math.abs(muffle - same) < 1e-6)
assert(between(world(0.15, 1), 5.2, 1, 5.2, -1) > 0)

-- The colour reaches the stream in both playback modes, and a clear voice never creates a filter.
local devices = Devices.new(1)
local voice, packet = Voice.new(devices), opus.Encoder.new():encode(noise)
local function speak(amount, sequence)
    voice:receive({x = 0, z = -2, id = 2}, {x = 0, z = 0}, {yaw = 0}, 0.8, packet, sequence, 0, amount)
    return Signal.energy(devices.stats.samples, 1)
end
local clear = speak(0, 0)
assert(not voice.listeners[2].tone)
assert(speak(0.9, 0) < clear / 2 and voice.listeners[2].tone)
assert(math.abs(speak(0, 0) - clear) < 0.01 and not voice.listeners[2].tone, "A fresh spurt starts clean")
-- A wall loudspeaker replaces the mouth as the place the voice comes from.
local box = {x = 2, z = 0, tone = "speaker"}
voice:receive({x = -2, z = 0, id = 2}, {x = 0, z = 0}, {yaw = 0}, 0.8, packet, 0, 0, 0, box)
assert(voice.listeners[2].tone and devices.stats.right > devices.stats.left)
voice:close()
print("PASS muffling through doors and walls, detours and the phone and radio bands")
