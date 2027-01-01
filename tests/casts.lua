-- People and vehicles throw a soft shadow in the light of a lamp that begins at their feet and follows them at once.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(560, 420, "Cast test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
renderer:film({hdr = true})

local function mesh(build)
    local geometry = Geometry.new()
    build(geometry)
    geometry:upload()
    return geometry
end

local floor = mesh(function(g) g:box(0, -0.05, 0, 60, 0.1, 60, 0x909090) end)
local wall = mesh(function(g) g:box(0, 1.5, 0, 0.2, 3, 8, 0x909090) end)
local post = mesh(function(g) g:box(0, 0.85, 0, 0.3, 1.7, 0.3, 0x909090) end)
local lamps = {{0, 3.5, 0}}

local function scenery(barrier)
    renderer:draw(floor, 0, 0, 0, 0, 0, 0)
    if barrier then renderer:draw(wall, 2.2, 0, 0, 0, 0, 0) end
end

-- One frame with a post that moves. The camera looks down from the south.
local function frame(at, barrier)
    renderer:atmosphere(0, -0.4, 0.9, 1, 0, 0, 0, 0)
    window.begin()
    for _, lamp in ipairs(lamps) do renderer:light(lamp[1], lamp[2], lamp[3], 7, 0xffffff, 1.2, true) end
    if renderer:beginMovers(0, 2, 0, 30) then
        if at then renderer:draw(post, at, 0, 0, 0, 0, 0) end
        renderer:endMovers()
    end
    renderer:illuminate(0, 2, 2)
    local _, _, _, reach = renderer:beginLamp()
    if reach > 0 then
        scenery(barrier)
        renderer:endLamp()
    end
    renderer:castMovers()
    renderer:beginLayer(0, 0, 1, 0, 0.2, 0.9, 0.2, 40)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, 7, 5, 0, 0, 0, 60, 0x4888ba, 0xeecf8a, 0, 7000)
    scenery(barrier)
    if at then renderer:draw(post, at, 0, 0, 0, 0, 0) end
    renderer:finish()
    renderer:endEffects()
end

-- Let the shadows fade in and read the brightness of some places on the floor.
local function shot(at, places, options)
    options = options or {}
    renderer:lampShadows(true, options.texels or 128, not options.off)
    for _ = 1, options.frames or 40 do
        frame(at, options.barrier)
        window.finish()
    end
    frame(at, options.barrier)
    local w, h = window.size()
    local uv = {}
    for i, x in ipairs(places) do
        local u, v = renderer:project(x, 0, 0)
        uv[i] = {u / w, v / h}
    end
    local picture, tones = Picture.take(), {}
    for i, place in ipairs(uv) do tones[i] = Picture.tone(picture, place[1], place[2])[1] end
    return tones
end

if not window.backend then return print("PASS casts without moving shadows") end

local places = {1.75, 2.2, -1.5, 2.9}
local night = lamps
lamps = {}
local dark = shot(nil, places)
lamps = night
local free, off, near = shot(nil, places), shot(1.5, places, {off = true}), shot(1.5, places)
for i = 1, 3 do print(("at %.2f m: dark %.0f, lit %.0f, without the option %.0f, behind a person %.0f"):format(places[i], dark[i], free[i], off[i], near[i])) end
assert(math.abs(off[2] - free[2]) <= 2, "Without the option nobody throws a shadow")
local function shaded(i) return near[i] < dark[i] + 0.25 * (free[i] - dark[i]) end
assert(shaded(1) and shaded(2), "A person throws no shadow from its feet on")
assert(math.abs(near[3] - free[3]) <= 2, "The shadow falls toward the lamp")
local fine = shot(1.5, places, {texels = 256})
assert(math.abs(fine[2] - near[2]) <= 4, "Finer cubes change the shadow")

-- The edge of a high shadow is soft: on its way out the floor gets brighter in many small steps.
local edge = {}
for i = 1, 9 do edge[i] = 2.2 + 0.18 * i end
local ramp, steps = shot(1.5, edge), 0
for i = 2, #ramp do
    assert(ramp[i] - ramp[i - 1] < 0.8 * (free[2] - near[2]), "The edge of the shadow is hard")
    if ramp[i] > ramp[i - 1] + 2 then steps = steps + 1 end
end
assert(steps >= 1, "The shadow never ends")

-- It stays in its room.
local behind = {3.2}
local alone, hidden = shot(nil, behind, {barrier = true}), shot(1.5, behind, {barrier = true})
assert(math.abs(alone[1] - hidden[1]) <= 1.5, "A shadow passes through a wall")

-- It moves with the person in the very next frame.
shot(-1.5, places)
local moved = shot(1.5, places, {frames = 0})
assert(math.abs(moved[2] - near[2]) <= 3, "The shadow lags behind")

-- From lamp to lamp no place on the floor changes abruptly when somebody walks by, and collected frames leave no trail.
lamps = {}
for i = -4, 4 do lamps[#lamps + 1] = {5 * i, 3.5, -1} end
local path = {-4.1, -2.6, -1.1, 0.4, 1.9}
local function walk(level)
    renderer:antialias(level)
    shot(-4, path)
    local last, jump, change = nil, 0, 0
    for i = 1, 100 do
        local tones = shot(-4 + 0.05 * i, path, {frames = 0})
        for k, tone in ipairs(last and tones or {}) do
            jump, change = math.max(jump, math.abs(tone - last[k])), math.max(change, math.abs(tone - tones[1]))
        end
        last = tones
    end
    return jump, change, shot(1.05, path, {frames = 0})
end
local jump, change, exact = walk(0)
local collected, _, late = walk(3)
print(("largest step %d of %d, with collected frames %d"):format(jump, change, collected))
assert(math.max(jump, collected) < 0.25 * change, "A shadow jumps between two lamps")
for i, tone in ipairs(late) do assert(math.abs(tone - exact[i]) <= 6, "The collected shadow leaves a trail: " .. tone - exact[i]) end
print("PASS casts")
