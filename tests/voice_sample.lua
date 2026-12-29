-- Offline comparison for tests/voice_sample.py. Neither runner creates a microphone.
local directory = assert(opus and arg[4] or arg[1])
local function read(path)
    local f = assert(io.open(path, "rb"))
    local data = assert(f:read("*a"))
    f:close()
    return data
end

local function save(name, blocks)
    local f = assert(io.open(directory .. "/" .. name .. ".pcm", "wb"))
    assert(f:write(table.concat(blocks)))
    assert(f:close())
end

local source = read(directory .. "/speech.pcm")
local frames = {}
for i = 1, #source, 1920 do frames[#frames+1] = source:sub(i, i + 1919) end
assert(#frames > 0 and #frames[#frames] == 1920)

-- The standalone LuaJIT reference convolves exactly the same +90 degree response.
local function reference()
    local ffi = require("ffi")
    local bank = read("assets/sounds/kemar.bin")
    local kernel = ffi.new("float[280]")
    assert(bank:sub(1,8) == "KEMAR48\n" and #bank == 290088)
    local taps = ffi.cast("const int16_t*", bank) + 4 + (4*37+18)*280
    for j = 0, 279 do kernel[j] = taps[j] * 0.85/32768 end
    local buffer, stereo = ffi.new("float[2198]"), ffi.new("int16_t[1920]")
    return function(frame)
        ffi.copy(buffer, buffer + 1920, 278*4)
        ffi.fill(buffer + 278, 1920*4)
        local samples = ffi.cast("const int16_t*", frame)
        for i = 0, 959 do
            local x = samples[i]
            for j = 0, 279 do buffer[i*2+j] = buffer[i*2+j]+kernel[j]*x end
        end
        for i = 0, 1919 do stereo[i] = math.max(-32768, math.min(32767, buffer[i])) end
        return ffi.string(stereo, 3840)
    end
end

local function native()
    local filter = assert(audio.binaural())
    return function(frame) return filter:render(frame, 1, math.pi/2, 0) end
end

local name, output = opus and "native" or "reference", {}
for _ = 1, 3 do
    local render = opus and native() or reference()
    local start = os.clock()
    for i, frame in ipairs(frames) do output[i] = render(frame) end
    print(("%s | %.2f us per frame"):format(name, (os.clock()-start)*1e6/#frames))
end
save(name, output)
if not opus then return end

-- Compare the normal decoder with one lost frame per 20 and render a turn around the player.
local encoder = opus.Encoder.new()
local intact, lost = opus.Decoder.new(), opus.Decoder.new()
local mono, repaired, moving = {}, {}, {}
local filter = assert(audio.binaural())
local bytes, peak = 0, 0
for i, frame in ipairs(frames) do
    local packet = encoder:encode(frame)
    bytes, peak = bytes + #packet, math.max(peak, #packet)
    mono[i] = assert(intact:decode(packet))
    if i % 20 == 0 then repaired[i] = assert(lost:conceal())
    else repaired[i] = assert(lost:decode(packet)) end
    local az = -math.pi/2 + (i-1)/#frames * 2*math.pi
    moving[i] = filter:render(mono[i], 0.9, math.atan2(math.sin(az), math.cos(az)), 0.48*math.sin(az*2))
end
print(("%d frames | %d bytes | %.2f kbit/s | peak %d bytes"):format(#frames, bytes, bytes*8/#frames/20, peak))
save("mono", mono)
save("loss", repaired)
save("moving", moving)
