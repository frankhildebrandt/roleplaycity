local shader = require("engine.client.shader")
-- The OpenGL reference only knows its own multisampling.
if not window.backend then return print("SKIP antialias") end
local wide, high, fine = 560, 420, 3
local levels = {off = 0, fxaa = 1, smaa = 2, taa = 3}
window.open(wide, high, "Antialias test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:film({hdr = true})
renderer:atmosphere(0.9, 1, 0.25, 0, 0, 0, 0, 0)
window.begin()
renderer:beginShadow(0, -4, 0.9, 1, 0.25, 16)
renderer:endShadow()
window.finish()

-- Slanted bars on a wall and a block in front of it. The wall has a pattern, so a trail would show on it. The bars
-- are flat, because a side that turns into view looks like a shifted edge.
local wall, block = Geometry.new(), Geometry.new()
wall:box(0, 1, -8.2, 30, 16, 0.1, 0xb0a890)
for i = -12, 12 do wall:box(0.9 * i, 1, -8.148, 0.3, 16, 0.004, 0x3f5a78) end
wall:upload()
for i = -2, 2 do block:box(0.2 * i, 0, -0.048, 0.1, 1.2, 0.004, 0xe8e0d0) end
block:box(0, 0, -0.1, 1.2, 1.2, 0.1, 0x802018)
block:upload()

local file = (arg[3] or "build") .. "/antialias-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
local time = 0

local function render(view, shot, cover)
    time = time + 1 / 60
    window.begin()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(view.eye, 1, 0, view.eye + view.turn, 1, -1, 60, 0x4888ba, 0xeecf8a, time, 7000)
    renderer:draw(wall, 0, 0, 0, 0, 0, 0.06)
    if cover then renderer:draw(cover, 0, 0, 0, 0, 0, 0) end
    renderer:draw(block, view.block, 1, -4, 0, 0, 0.2 + view.spin)
    renderer:finish()
    renderer:endEffects()
    if view.studio then
        renderer:studio(2, 1.3, 60, 320, 240)
        renderer:finish()
    end
    if shot then assert(window.screenshot(file)) end
    window.finish()
end

local function picture(view, cover)
    render(view, true, cover)
    local width, height = window.renderSize()
    local stream = assert(io.open(file, "rb"))
    local pixels = assert(stream:read("*a"))
    stream:close()
    assert(os.remove(file))
    return {width = width, height = height, pixels = pixels}
end

-- Average many samples per pixel. No filter knows more about the scene.
local function truth(view)
    renderer:antialias(levels.off)
    window.resize(fine * wide, fine * high)
    render(view)
    local large = picture(view)
    window.resize(wide, high)
    render(view)
    local width, height = large.width / fine, large.height / fine
    assert(width == window.renderSize(), "The large picture has another shape")
    local tones = {}
    for y = 0, height - 1 do
        for x = 0, width - 1 do
            local sum = 0
            for i = 0, fine * fine - 1 do
                local column, row = fine * x + i % fine, fine * y + math.floor(i / fine)
                sum = sum + large.pixels:byte(4 * (row * large.width + column) + 1)
            end
            tones[y * width + x] = sum / (fine * fine)
        end
    end
    return tones
end

-- Return the mean distance to the exact picture, leaving out the rim of the window.
local function distance(shot, exact)
    local total, count = 0, 0
    for y = 8, shot.height - 9 do
        for x = 8, shot.width - 9 do
            local i = y * shot.width + x
            total, count = total + math.abs(shot.pixels:byte(4 * i + 1) - exact[i]), count + 1
        end
    end
    return total / count
end

-- Play a path that ends at the same view for every level, and compare that last frame.
local function measure(name, path, steps)
    local exact, result = truth(path(0)), {}
    for level, value in pairs(levels) do
        renderer:antialias(value)
        for i = steps, 1, -1 do render(path(i)) end
        result[level] = distance(picture(path(0)), exact)
    end
    print(("antialias %-8s off=%.2f fxaa=%.2f smaa=%.2f taa=%.2f"):format(name, result.off, result.fxaa, result.smaa,
                                                                      result.taa))
    return result
end

local function at(eye, turn, position, spin)
    return {eye = eye, turn = turn, block = position, spin = spin}
end

local rest = measure("rest", function() return at(0, 0, 0, 0) end, 32)
assert(rest.smaa < rest.off, "SMAA left the edges as they were")
assert(rest.taa < 0.6 * rest.off, "Collected frames miss the exact edges")
local framed = measure("studio", function()
    local view = at(0, 0, 0, 0)
    view.studio = true
    return view
end, 32)
assert(framed.taa < 1.1 * rest.taa, "A person in front of the world stops the collecting")
local paths = {
    drive = function(i) return at(0, 0, -0.05 * i, 0) end,
    spin = function(i) return at(0, 0, 0, 0.03 * i) end,
    walk = function(i) return at(-0.04 * i, 0, 0, 0) end,
    pan = function(i) return at(0, 0.012 * i, 0, 0) end,
}
for name, path in pairs(paths) do
    local moving = measure(name, path, 24)
    assert(moving.taa < moving.off, "Collected frames smear during " .. name)
end
-- A resting wall takes over at once where something quick moved on.
local trail = measure("trail", function(i) return at(0, 0, 1.5 - 0.15 * i, 0) end, 24)
assert(trail.taa < trail.fxaa, "A quick block leaves a trail")
-- With fewer pixels a single frame loses detail that several frames together still find.
renderer:resolution(0.67)
local small = measure("67 %", function() return at(0, 0, 0, 0) end, 40)
assert(small.off > 1.2 * rest.off, "The scene ignores its resolution")
assert(small.taa < 0.6 * small.off and small.taa < small.fxaa, "Collected frames do not restore the lost detail")
renderer:resolution(1.5)
local large = measure("150 %", function() return at(0, 0, 0, 0) end, 24)
assert(large.off < rest.off, "More pixels should come closer to the exact picture")
renderer:resolution(1)
-- A cut shows a new place. Nothing of the old one may remain.
local cut = measure("cut", function(i) return at(i > 0 and 20 or 0, 0, 0, 0) end, 24)
assert(cut.taa < 1.3 * cut.off, "The old place shines through after a cut")
-- A shadow that falls on a resting wall shows within ten frames, although nothing moved.
local shade = Geometry.new()
shade:box(0, 1, -7, 30, 16, 0.1, 0x8a8470)
shade:upload()
local function shadow(level)
    renderer:antialias(level)
    for _ = 1, 24 do render(at(0, 0, 0, 0)) end
    local bright = picture(at(0, 0, 0, 0))
    for _ = 1, 9 do render(at(0, 0, 0, 0), false, shade) end
    return bright, picture(at(0, 0, 0, 0), shade)
end
local _, exact = shadow(levels.off)
local bright, late = shadow(levels.taa)
local corner = 4 * (20 * late.width + 20) + 1
local wanted, seen, old = exact.pixels:byte(corner), late.pixels:byte(corner), bright.pixels:byte(corner)
print("antialias shadow", old, seen, wanted)
assert(math.abs(seen - wanted) < 0.1 * math.abs(old - wanted), "The history hides a new shadow")
print("PASS antialias")
