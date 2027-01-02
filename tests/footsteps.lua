local Shoes = require("games.linden.sound.shoes")
local Footwear = require("games.linden.character.footwear")
local ground = require("games.linden.sound.ground")
local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local setup = require("tests.sound_scene")
local floors = {"asphalt", "paving", "tile", "wood", "metal"}

-- Every pair in the shop belongs to a kind that has sounds, and typical pairs to the expected one.
local known = {}
for _, kind in ipairs(Shoes.names) do known[kind] = 0 end
local cuts = require("games.linden.editor.cuts.shoes").shoePair
local listed = {}
for _, group in ipairs(cuts) do
    for first, last in group[2]:gmatch("(%d+)%-?(%d*)") do
        for cut = tonumber(first), tonumber(last) or tonumber(first) do listed[cut] = true end
    end
end
for cut, name in pairs(Footwear.names) do
    assert(cut == 1 or listed[cut], name .. " is missing in the shop")
    local kind = Shoes.of({shoeCut = cut})
    known[kind] = known[kind] + 1
end
for _, kind in ipairs(Shoes.names) do assert(known[kind] > 0, "No pair sounds like " .. kind) end
for cut, kind in pairs({[2] = "sneaker", [10] = "leather", [14] = "boot", [22] = "sandal", [28] = "block", [29] = "pin",
                        [35] = "soft", [82] = "pin", [97] = "block", [175] = "sneaker", [205] = "pin", [235] = "boot", [251] = "pin"}) do
    assert(Shoes.of({shoeCut = cut}) == kind, Footwear.names[cut] .. " sounds like " .. Shoes.of({shoeCut = cut}))
end
assert(Shoes.of({shoeCut = 1, shoes = 4}) == "soft" and Shoes.of({shoeCut = 1, shoes = 1}) == "leather")
assert(Shoes.of({shoeCut = 29, shoes = 4, duty = 1}) == "leather")

-- Effective frequency in hertz, milliseconds until 90 % of the energy has passed, and the peak of one sound.
local function measure(name)
    local file = assert(io.open("assets/sounds/" .. name .. ".wav", "rb"))
    local pcm = file:read("*a"):sub(45)
    file:close()
    local energy, slope, peak, last, sum = 0, 0, 0, 0, {}
    for i = 1, #pcm - 1, 2 do
        local a, b = pcm:byte(i, i + 1)
        local value = (a + 256*b + 32768) % 65536 - 32768
        energy, slope = energy + value^2, slope + (value - last)^2
        last, peak = value, math.max(peak, math.abs(value))
        sum[#sum + 1] = energy
    end
    local passed = 1
    while sum[passed] < 0.9 * energy do passed = passed + 1 end
    return 24000 * math.sqrt(slope / energy) / (2 * math.pi), passed / 24, peak
end

local function average(kind)
    local pitch, length = 0, 0
    for i = 1, 5 do
        local p, l, peak = measure(kind .. i)
        assert(peak > 6000 and peak < 26000, kind .. i .. " has a peak of " .. peak)
        pitch, length = pitch + p / 5, length + l / 5
    end
    return pitch, length
end

for _, floor in ipairs(floors) do
    local heard = {}
    for _, kind in ipairs(Shoes.names) do
        local pitch, length = average(kind .. floor)
        print(("%-8s %-8s %5.0f Hz %4.0f ms"):format(floor, kind, pitch, length))
        for other, sound in pairs(heard) do
            local apart = math.max(pitch / sound[1], sound[1] / pitch) - 1 + math.max(length / sound[2], sound[2] / length) - 1
            assert(apart > 0.25, ("%s and %s sound alike on %s, %.2f"):format(kind, other, floor, apart))
        end
        heard[kind] = {pitch, length}
    end
end
for _, loose in ipairs({"sand", "gravel", "snow"}) do average(loose) end

-- Concrete should click distinctly above asphalt. Grass rustles well past either impact.
local _, rustle = average("grass")
for _, shoe in ipairs({"pin", "block"}) do
    local asphalt, rough = average(shoe .. "asphalt")
    local paving, hard = average(shoe .. "paving")
    assert(paving > 1.6 * asphalt, shoe .. " on concrete is too close to asphalt")
    assert(rustle > 3 * math.max(rough, hard), shoe .. " needs a longer rustle on grass")
end

-- Known places in the open and under a roof.
local world = require("engine.simulation").new(require("games.linden")).world
local dry = {snow = 0, moisture = 0}
for _, spot in ipairs({
    {"asphalt", -108, 100}, {"paving", 0, 0}, {"sand", -3825, -1230}, {"gravel", 0, 0, trail = true},
    {"wood", -3551, -716, roof = true}, {"tile", 88, -5, roof = true}, {"tile", -140, -128, roof = true},
    {"metal", 405.8, 3512, level = 3, up = 2}, {"wood", -3596.4, -665, level = 3, up = 2},
    {"asphalt", 408, 11784}, {"paving", 341, 11776}, {"tile", 341, 11768, roof = true}, {"tile", 640, 11830, roof = true},
    {"wood", -226, 11861, roof = true}, {"wood", 571, 12290, roof = true, level = 3}, {"asphalt", -336, 12096, up = 9, level = 1},
    -- Terrace, gravel, pool and lawn of the estate, the sand below it and both parts of a shore stair.
    {"paving", 1145, 12812}, {"paving", 1152, 12812}, {"paving", 1160, 12815}, {"gravel", 1158.5, 12822}, {"wet", 1146, 12820},
    {"grass", 1152, 12832}, {"sand", 1152, 12845}, {"paving", 719.6, 12569.7}, {"wet", 183 + 7 * 0.8988, 11547.4 - 7 * 0.4384},
    -- On top of the quays beside streets, rocks and grass, and a road that crosses one above the concrete.
    {"paving", 177, 11535, quay = true}, {"paving", 176, 11533, quay = true}, {"paving", 254, 13059, quay = true},
    {"asphalt", 714, 11874, quay = true},
}) do
    local kind, x, z = unpack(spot)
    if spot.trail then
        for _, road in ipairs(require("games.linden.island.atlas").roads) do
            local a = road.points[math.floor(#road.points / 2)]
            if road.kind == "trail" and select(2, Lanes.nearest(a.x, a.z)).road == road then x, z = a.x, a.z end
        end
    end
    local y = spot.quay and world:height(x, z) or Terrain.height(x, z) + (spot.up or 0)
    local found = ground(world, x, z, y, spot.level or 0, not spot.roof, dry)
    assert(found == kind, ("%.1f/%.1f is %s instead of %s"):format(x, z, tostring(found), kind))
end
assert(select(2, ground(world, 0, 0, Terrain.height(0, 0), 0, true, {snow = 0, moisture = 0.9})) == true)
assert(ground(world, 0, 0, Terrain.height(0, 0), 0, true, {snow = 1, moisture = 0}) == "snow")

local events = {}
local mixer = {
    load = function(_, path) return path:match("(%w+).wav$") end, clear = function() end, loop = function() end,
    play = function(_, name, gain) events[#events + 1] = {name = name, gain = gain} end,
}

-- Each round uses every recording. Even a sole with two contacts must not repeat the preceding step.
local function variations(bank, name, count)
    local last, before, previous
    for _ = 1, 10 do
        local seen, order = {}, {}
        for i = 1, count do
            bank:play("steps", name, 1)
            local clip = events[#events].name
            assert(not seen[clip] and clip ~= last and clip ~= before, "Repeated " .. clip)
            seen[clip], order[i] = true, clip
            before, last = last, clip
        end
        local sequence = table.concat(order, ",")
        assert(sequence ~= previous, "Fixed step order for " .. name)
        previous = sequence
    end
end
local bank = require("games.linden.sound.bank").new(mixer)
bank.steps = 1
for name, clips in pairs(bank.sounds) do
    if type(clips) == "table" then variations(bank, name, #clips) end
end

-- Count the contacts of a walk: hard soles set down heel and ball, soft ones only once.
events = {}
local _, _, figure, step = setup(mixer)
local me = figure.player
local gains = {}
for cut, contacts in pairs({[29] = 2, [28] = 2, [10] = 2, [14] = 2, [22] = 2, [2] = 1, [35] = 1}) do
    figure.look = {shoeCut = cut}
    for _, speed in ipairs({0.7, 1.55, 3.8}) do
        me.x, me.z, me.speed = -108, 200, speed
        for _ = 1, 60 do step(1/60) end
        events = {}
        local planted, steps = {}, 0
        for i, foot in ipairs(figure.motion.gait.feet) do planted[i] = foot.planted end
        for _ = 1, 360 do
            step(1/60)
            for i, foot in ipairs(figure.motion.gait.feet) do
                if foot.planted and not planted[i] then steps = steps + 1 end
                planted[i] = foot.planted
            end
        end
        assert(steps > 4 and math.abs(#events - contacts * steps) <= 1,
               ("%d sounds for %d steps in cut %d at %.1f m/s"):format(#events, steps, cut, speed))
        local loudest = 0
        for i, event in ipairs(events) do
            loudest = math.max(loudest, event.gain)
            for j = math.max(1, i - contacts), i - 1 do assert(events[j].name ~= event.name, "Repeated " .. event.name) end
        end
        gains[cut * 10 + speed] = loudest
    end
    assert(gains[cut * 10 + 0.7] < gains[cut * 10 + 1.55] and gains[cut * 10 + 1.55] < gains[cut * 10 + 3.8])
end
assert(gains[21.55] < 0.7 * gains[291.55], "Sneakers must be quieter than stilettos")

-- A group in heels must not reach the limiter.
local offline = audio.effects()
local sounds = {}
for i = 1, 5 do sounds[i] = offline:load("assets/sounds/blocktile" .. i .. ".wav") end
for i = 1, 4 do assert(offline:play(sounds[i], 0.56, 0, 1)) end
local pcm = offline:render(4800)
local peak = 0
for i = 1, #pcm, 2 do
    local a, b = pcm:byte(i, i + 1)
    peak = math.max(peak, math.abs((a + 256*b + 32768) % 65536 - 32768))
end
assert(peak < 32000, "Clipped at " .. peak)
print("STEPS", known.pin, known.block, known.leather, known.boot, known.sneaker, known.sandal, known.soft)

require("tests.heel_walk")(arg[4] == "heels" and arg[3])
if arg[3] and arg[4] ~= "heels" then require("tests.footsteps_demo")(arg[3]) end
