-- Prints lie on the ground and on treads, but not on walls or on what stands on them. Dents get their light from the sun,
-- wet steps dry up, and the surf washes the beach clean.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Kinds = require("games.linden.scenery.marks.kinds")
if not window.backend then
    print("SKIP tracks | the reference renderer has no film")
    return
end
window.open(640, 480, "Track test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
local grey, time = 0xb0a48c, 100

local function solid(...)
    local geometry = Geometry.new()
    for _, box in ipairs({...}) do geometry:box(unpack(box)) end
    geometry:upload()
    return geometry
end
local floor = solid({0, -0.5, 0, 40, 1, 40, grey})
local stairs = solid({0, -0.5, 0, 40, 1, 40, grey}, {0, 0.1, -1, 3, 0.2, 2, grey})
local block = solid({0, -0.5, 0, 40, 1, 40, grey}, {0, 0.3, 0, 0.12, 0.6, 0.12, grey})

local function shot(geometry, shown, weather)
    renderer:film({hdr = true, tracks = shown ~= false})
    renderer:atmosphere(0.7, 0.6, 0.1, 0, unpack(weather or {0, 0, 0, 0}))
    window.begin()
    renderer:beginShadow(0, 0, 0.7, 0.6, 0.1, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, 1.5, 0.5, 0, 0, -0.1, 40, 0x8898a8, 0x8898a8, time, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- The next frame is a new place in time, so older marks have gone.
local function later(seconds, geometry, weather)
    time = time + seconds
    return shot(geometry or floor, true, weather)
end

local function change(a, b)
    local darker, brighter = 0, 0
    for i = 2, #a.pixels, 4 do
        local difference = b.pixels:byte(i) - a.pixels:byte(i)
        if difference < -4 then darker = darker + 1 elseif difference > 4 then brighter = brighter + 1 end
    end
    return darker, brighter
end

local function mark(shape, matter, values)
    local all = {x = 0, y = 0, z = 0, yaw = 0.3, length = 0.29, width = 0.11, strength = 1, life = 60,
                 shape = Kinds.shape[shape], matter = Kinds.matter[matter]}
    for key, value in pairs(values or {}) do all[key] = value end
    renderer:mark(all)
end

local bare = shot(floor)
mark("sole", "dent")
local dented = later(0.5)
local dark, light = change(bare, dented)
print(("tracks dent %d darker, %d brighter"):format(dark, light))
assert(dark > 400 and light > 60, "A print in sand has a shaded and a sunny side")
assert(change(bare, shot(floor, false)) == 0, "The switch leaves prints behind")
assert(change(bare, later(70)) == 0, "Old prints stay")

mark("foot", "wet", {open = 1})
local wet = change(bare, later(0.5))
local dry = change(bare, later(45))
print(("tracks wet %d, almost dry %d"):format(wet, dry))
assert(wet > 400 and dry < 0.8 * wet, "Wet steps do not dry up")
mark("foot", "wet", {open = 1})
time = time + 0.5
local rain = {1, 1, 0, 1}
assert(change(shot(floor, false, rain), shot(floor, true, rain)) == 0, "Rain leaves wet steps")
later(70)

mark("tyre", "rubber", {length = 1.6, width = 0.2, yaw = 0})
assert(change(bare, later(0.5)) > 1500, "Skid marks are missing")
later(70)

-- A step covers the print half. Its riser and a post on the print stay clean.
local clean = shot(stairs)
mark("sole", "wet")
time = time + 0.5
local below = change(clean, shot(stairs))
later(70)
mark("sole", "wet", {y = 0.2, z = -0.2})
time = time + 0.5
local above = change(clean, shot(stairs))
print(("tracks on the ground beside a step %d, on the step %d"):format(below, above))
assert(below > 100 and below < 0.75 * wet and above > 300, "A print does not follow the stairs")
later(70)
local post = shot(block)
mark("sole", "wet", {length = 0.6, width = 0.4})
time = time + 0.5
local after = shot(block)
local u, v = 0.5, 0.35
assert(math.abs(Picture.tone(post, u, v)[2] - Picture.tone(after, u, v)[2]) < 2, "The print climbs the post")
later(70)

-- The same beach after a minute of waves: a print close to the water has gone, a higher one is still there.
mark("sole", "dent", {above = 0.02, exposure = 1})
assert(change(bare, later(0.2)) > 200, "A fresh print on the beach is missing")
assert(change(bare, later(40)) == 0, "The surf does not wash the print away")
mark("sole", "dent", {above = 2, exposure = 1})
assert(change(bare, later(40)) > 200, "The surf reaches the dunes")

-- The buffer keeps the latest marks only.
for i = 1, 3000 do mark("sole", "dent", {x = 0.001 * (i % 7), life = 5}) end
assert(change(bare, later(0.2)) > 200)
print("PASS tracks")
