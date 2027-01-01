-- Inspect stereo PCM without opening the real playback or capture device.
local mixer = audio.effects()
local function add(name)
    local clip = mixer:load("assets/sounds/" .. name .. ".wav")
    assert(clip > 0, name)
    return clip
end

local function silence(pcm)
    return #pcm > 0 and not pcm:find("[^%z]")
end

local function energy(pcm)
    local function sample(offset)
        local a, b = pcm:byte(offset, offset+1)
        return (a + 256*b + 32768)%65536 - 32768
    end
    local left, right = 0, 0
    for i = 1, #pcm, 4 do
        left = left + sample(i)^2
        right = right + sample(i+2)^2
    end
    return left, right
end

local step, road = add("leatherpaving1"), add("road")
assert(mixer:load("assets/sounds/not-a-clip.wav") == 0)
assert(mixer:render(-1) == "" and mixer:render(48001) == "")
assert(not mixer:play(0, 1, 0, 1) and not mixer:play(step, 0, 0, 1))
assert(not mixer:play(step, 1, 0/0, 1) and not mixer:play(road, 1/0, 0, 1))
assert(not mixer:loop(0, road, 1, 0, 1) and not mixer:loop(52, road, 1, 0, 1))
assert(silence(mixer:render(240)))
for _, pan in ipairs({-1, 0, 1}) do
    assert(mixer:play(step, 0.75, pan, 1))
    local pcm = mixer:render(48000)
    assert(#pcm == 192000 and silence(mixer:render(400)))
    local l, r = energy(pcm)
    assert(l+r > 0 and (l == 0) == (pan == 1) and (r == 0) == (pan == -1))
    if pan == 0 then assert(l == r) end
end
for _ = 1,24 do assert(mixer:play(step, 0.4, 0, 1)) end
assert(not mixer:play(step, 0.1, 0, 1))
assert(mixer:play(step, 0.85, 0, 1))
assert(not silence(mixer:render(4096)))
mixer:clear()

-- Repeated updates and different block sizes must not restart a looping source.
local function loop()
    assert(mixer:loop(50, road, 0.62, 0.6, 1.9))
end
loop()
local reference = mixer:render(48000)
assert(not silence(reference))
mixer:clear()
local buffers = {}
for i=1,60 do
    loop()
    buffers[i] = mixer:render(800)
end
assert(reference == table.concat(buffers))
assert(mixer:loop(50, road, 0, 0, 0.75))
assert(not silence(mixer:render(2400)) and silence(mixer:render(1024)))
if os.getenv("SDL_AUDIO_DRIVER") == "dummy" then
    assert(mixer:start() and mixer:start() and audio.driver() == "dummy")
    assert(mixer:render(1024) == "" and mixer:load("assets/sounds/road.wav") == 0)
    local speaker = audio.speaker()
    assert(speaker:ready())
    assert(mixer:play(step, 1, 0, 1))
    loop()
    clock.sleep(65)
    mixer:close()
    assert(speaker:ready() and silence(mixer:render(480)))
    speaker:close()
end
mixer:close()
