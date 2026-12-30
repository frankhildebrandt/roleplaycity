-- Leaves sink, hop along the ground and stay within the way that is free for them. In the rain they stick to the
-- ground and the air is empty. Motes show against the sun. The clock alone decides, so all players see the same.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local wide, high = 560, 480
window.open(wide, high, "Drift test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
local film = window.backend ~= nil
if film then assert(renderer:effects(shader("post.fs"))) end
local calm, storm, rain = {0, 0, 0, 0, 0}, {1, 0, 0, 0, 1}, {1, 1, 0, 1, 0}
local leaf, paper, mote = 1, 2, 3

local function built(draw)
    local geometry = Geometry.new()
    draw(geometry)
    geometry:upload()
    return geometry
end

local ground = built(function(g) g:box(0, -0.05, 0, 60, 0.1, 60, 0x404040) end)
local function leaves(run)
    return built(function(g)
        for i = 0, 59 do g:drift(1, 0, (i % 7 - 3) * 0.12, 4, run, 0, i / 60, leaf, 0xff2010) end
    end)
end
local free, short = leaves(4), leaves(1)
local sheets = built(function(g)
    for i = 0, 19 do g:drift(1, 0, 0, 0, 2, 0, i / 20, paper, 0xff2010) end
end)
local pollen = built(function(g)
    for i = 0, 399 do g:drift((i * 0.37) % 6 - 3, 0, (i * 0.73) % 6 - 3, 0.3 + (i * 0.61) % 2.5, 1, 0, (i * 0.17) % 1, mote, 0xf2e3a8) end
end)

-- Look from the side, or towards and away from a low sun.
local views = {side = {-1, 1.6, 8, -1, 1.6, 0}, sunward = {0, 1.5, 5, 0, 2.2, 0}, away = {0, 1.5, -5, 0, 2.2, 0}}
local function shot(mesh, weather, now, view)
    local eye = views[view or "side"]
    if film then
        renderer:antialias(0)
        renderer:film({})
    end
    window.begin()
    renderer:atmosphere(0, 0.45, -0.9, 0, unpack(weather))
    renderer:beginLayer(0, 0, 0, 0, 0, 0.45, -0.9, 40)
    renderer:endShadow()
    if film then renderer:beginEffects(0, 0, 2, 0, 1 / 60) end
    renderer:begin(eye[1], eye[2], eye[3], eye[4], eye[5], eye[6], 50, 0x101010, 0x101010, now, 7000)
    renderer:draw(ground, 0, 0, 0, 0, 0, 0)
    if mesh then renderer:particles(mesh) end
    renderer:finish()
    if film then renderer:endEffects() end
    return Picture.take()
end

-- How many pixels are red and the rows and columns between which they lie, counted like those of the window.
local function red(picture)
    local seen = {count = 0, left = wide, right = 0, top = high, bottom = 0}
    local width, scale = picture.width, picture.width / wide
    for i = 0, #picture.pixels / 4 - 1 do
        local r, g, b = picture.pixels:byte(4 * i + 1, 4 * i + 3)
        if r > 1.6 * g and r > 1.6 * b and r > 40 then
            local x, y = i % width / scale, math.floor(i / width) / scale
            seen.count = seen.count + 1
            seen.left, seen.right = math.min(seen.left, x), math.max(seen.right, x)
            seen.top, seen.bottom = math.min(seen.top, y), math.max(seen.bottom, y)
        end
    end
    return seen
end

-- The side view shows this many pixels per metre around the world column x = -1.
local metre = high / (2 * 8 * math.tan(math.rad(25)))
local function place(column) return (column - wide / 2) / metre - 1 end

local function over(mesh, weather)
    local all = {left = wide, right = 0, top = high, bottom = 0, least = math.huge}
    for step = 0, 7 do
        local seen = red(shot(mesh, weather, 100 + 2.3 * step))
        all.left, all.right = math.min(all.left, seen.left), math.max(all.right, seen.right)
        all.top, all.bottom = math.min(all.top, seen.top), math.max(all.bottom, seen.bottom)
        all.least = math.min(all.least, seen.count)
    end
    return all
end
local far, near = over(free, storm), over(short, storm)
print(("leaves cover at least %d pixels, reach x = %.2f with 4 m of free ground and %.2f with 1 m"):format(
    far.least, place(far.left), place(near.left)))
assert(far.least > 40, "Leaves are missing")
assert(place(far.left) < -2 and place(far.left) > -3.7, "Leaves do not use the free ground")
assert(place(near.left) > -0.6, "Leaves leave the free ground")
local falling, wet = over(free, calm), over(free, rain)
print(("highest leaf in row %.0f when dry and %.0f in the rain"):format(falling.top, wet.top))
assert(falling.top < 120, "No leaf falls")
assert(wet.least > 40 and wet.top > high / 2 + 60, "Leaves fly in the rain")

local function same(a, b) return a.pixels == b.pixels end
local moment = shot(free, storm, 50)
assert(same(moment, shot(free, storm, 50)), "The same moment shows other leaves")
assert(not same(moment, shot(free, storm, 50.4)), "The leaves stand still")
local still, later = red(shot(free, rain, 50)), red(shot(free, rain, 51))
assert(still.count == later.count and still.left == later.left, "Wet leaves move")

local paper = over(sheets, storm)
print(("paper covers at least %d pixels up to row %.0f, reaches x = %.2f"):format(paper.least, paper.top, place(paper.left)))
assert(paper.least > 60 and paper.top > high / 2, "Paper does not stay near the ground")
assert(place(paper.left) < -0.3 and place(paper.left) > -1.6, "Paper leaves the free ground")

-- How much light the motes add to the picture.
local function shine(view, weather)
    local with, without, sum = shot(pollen, weather, 50, view), shot(nil, weather, 50, view), 0
    for i = 1, #with.pixels, 4 do sum = sum + math.max(with.pixels:byte(i) - without.pixels:byte(i), 0) end
    return sum
end
local against, along, drowned = shine("sunward", calm), shine("away", calm), shine("sunward", rain)
print(("motes add %d towards the sun, %d away from it, %d in the rain"):format(against, along, drowned))
assert(against > 1000 and against > 4 * along, "Motes do not shine against the sun")
assert(drowned == 0, "Pollen floats in the rain")
print("PASS drift")
