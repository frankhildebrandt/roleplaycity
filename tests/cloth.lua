-- Flags sink in a calm and stream out in a storm, hems flutter below their edge. What is fastened stays in place, the
-- shadow follows, and everyone sees the same cloth at the same time. Marking a part of a model is all it needs.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local wide, high = 560, 480
window.open(wide, high, "Cloth test", true)
window.limit(0)
local renderer = Renderer.new(2048, shader)
local film = window.backend ~= nil
if film then assert(renderer:effects(shader("post.fs"))) end
local calm, storm = {0, 0, 0, 0, 0}, {1, 1, 0, 0, 1}

local function built(draw)
    local geometry = Geometry.new()
    draw(geometry)
    geometry:upload()
    return geometry
end

local ground = built(function(g) g:box(0, -0.05, 0, 60, 0.1, 60, 0x707070) end)
-- Both sides of a flag of twelve pieces from its pole at the origin.
local function flag(g)
    local first, step = g:vertexCount(), 0.15
    for i = 0, 11 do
        local a, b = 0.05 + i * step, 0.05 + (i + 1) * step
        for _, z in ipairs({0.01, -0.01}) do g:box((a + b) / 2, 3, z, step, 1, 0.004, z > 0 and 0xff2010 or 0x1030ff) end
    end
    g:flag(first, 0.05, 0)
end
local pole = built(function(g) g:tube(0, 0, 0, 0, 4, 0, 0.04, 0.04, 8, 0x20ff20) end)
local banner = built(flag)
local still = built(function(g) g:box(0.95, 3, 0, 1.8, 1, 0.02, 0xff2010) end)
local valance = built(function(g)
    local first = g:vertexCount()
    for i = -9, 9 do g:box(i * 0.1, 2.85, 0, 0.1, 0.3, 0.01, 0xff2010) end
    g:hem(first, 3, 0)
end)
local edge = built(function(g) g:box(0, 3.1, 0, 1.9, 0.2, 0.05, 0x20ff20) end)

local function draw(objects)
    for _, object in ipairs(objects) do
        if object.model then renderer:objects(object.model, 0, {0, 0, 0, 0, 1})
        else renderer:draw(object, 0, 0, 0, 0, 0, 0) end
    end
end

-- Look at the cloth from the front, from above, along its edge or at its shadow on the ground.
local views = {front = {0.9, 2.8, 5, 0.9, 2.8, 0}, above = {0.9, 8, 0.01, 0.9, 3, 0}, ground = {0.9, 5, 3, 0.9, 0, -2.2}, side = {-3.5, 2.8, 0.01, 0, 2.8, 0}}
local function shot(objects, weather, view, now, options)
    options = options or {}
    if film then
        renderer:antialias(options.edges or 0)
        renderer:film({})
    end
    local eye, frames = views[view], options.frames or 2
    for i = 1, frames do
        window.begin()
        renderer:atmosphere(0, 0.8, 0.6, 0, unpack(weather))
        renderer:beginLayer(0, 0, 0, 0, 0, 0.8, 0.6, 40)
        draw(objects)
        renderer:endShadow()
        if film then renderer:beginEffects(0, 0, 2, 0, 1 / 60) end
        renderer:begin(eye[1], eye[2], eye[3], eye[4], eye[5], eye[6], 50, 0x101010, 0x101010, now + (i - frames) / 60, 7000)
        renderer:draw(ground, 0, 0, 0, 0, 0, 0)
        draw(objects)
        renderer:finish()
        if film then renderer:endEffects() end
        if i < frames then window.finish() end
    end
    return Picture.take()
end

local function reddish(r, g, b) return math.max(r, b) > 1.6 * g and math.max(r, b) > 24 end

-- The rows and columns that the cloth covers, and its mask.
local function covered(picture, chosen)
    local seen = {top = high, bottom = -1, left = wide, right = -1, count = 0, mask = {}}
    local width, scale = picture.width, picture.width / wide
    for i = 0, #picture.pixels / 4 - 1 do
        if chosen(picture.pixels:byte(4 * i + 1, 4 * i + 3)) then
            local x, y = i % width / scale, math.floor(i / width) / scale
            seen.top, seen.bottom = math.min(seen.top, y), math.max(seen.bottom, y)
            seen.left, seen.right = math.min(seen.left, x), math.max(seen.right, x)
            seen.count, seen.mask[i] = seen.count + 1, true
        end
    end
    return seen
end

local function moved(a, b)
    local count = 0
    for i in pairs(a.mask) do if not b.mask[i] then count = count + 1 end end
    for i in pairs(b.mask) do if not a.mask[i] then count = count + 1 end end
    return count / math.max(a.count, b.count)
end

local function flown(weather, view, now) return covered(shot({pole, banner}, weather, view, now), reddish) end
local rest = covered(shot({pole, still}, calm, "front", 20), reddish)
local slack, taut = flown(calm, "front", 20), flown(storm, "front", 20)
print(("flag ends at row %.0f at rest, %.0f in a calm, %.0f in a storm, column %.0f, %.0f, %.0f"):format(
    rest.bottom, slack.bottom, taut.bottom, rest.right, slack.right, taut.right))
assert(slack.bottom > taut.bottom + 40, "The flag does not hang down in a calm")
assert(taut.right > slack.right + 15 and taut.right > rest.right - 12, "The flag does not stream out in a storm")
for _, seen in ipairs({slack, taut}) do
    assert(math.abs(seen.left - rest.left) < 4 and math.abs(seen.top - rest.top) < 5, "The flag leaves its pole")
end
local function wave(weather) return moved(flown(weather, "above", 20), flown(weather, "above", 20.3)) end
print(("flag changes within 0.3 s: %.2f in a calm, %.2f in a storm"):format(wave(calm), wave(storm)))
assert(wave(storm) > 0.1, "The flag does not wave")
assert(moved(taut, flown(storm, "front", 20)) == 0, "The same moment shows another flag")

-- From above the cloth keeps close to its plane, so a wall beside it stays clear.
local reach = 0
for step = 0, 7 do
    local seen = flown(storm, "above", 20 + 0.37 * step)
    reach = math.max(reach, high / 2 - seen.top, seen.bottom - high / 2)
end
local metre = high / (2 * 5 * math.tan(math.rad(25)))
print(("flag of 1.8 m reaches %.2f m to the side"):format(reach / metre))
assert(reach / metre < 0.9 and reach / metre > 0.1, "The flag reaches too far")

local function hung(weather, now) return covered(shot({edge, valance}, weather, "side", now), reddish) end
local quiet = hung(calm, 20)
local least, most, change = high, 0, 0
for step = 0, 5 do
    local seen = hung(storm, 20 + 0.29 * step)
    least, most = math.min(least, seen.top), math.max(most, seen.top)
    change = math.max(change, moved(quiet, seen))
end
print(("hem changes by %.2f, its edge by %.1f rows"):format(change, most - least))
assert(change > 0.4, "The hem does not move")
assert(most - least < 3 and math.abs(most - quiet.top) < 3, "The hem leaves its edge")

-- The ground is grey. Leave the cloth itself out.
local function shadow(now)
    local picture = shot({banner}, calm, "ground", now)
    local lit = Picture.tone(picture, 0.1, 0.9)[2]
    return covered(picture, function(r, g, b) return math.abs(r - b) < 0.5 * g and g < 0.7 * lit and g > 0.2 * lit end)
end
local first, second = shadow(20), shadow(20.5)
print(("shadow changes by %.2f"):format(moved(first, second)))
assert(first.count > 200 and moved(first, second) > 0.02, "The shadow does not move")

-- A model only names its loose part. Its pole stands still.
local path = "assets/objects/polizei_flagge/model.glb"
views.model = {0.8, 4, 4, 0.8, 4, 0}
local plain = shot({{model = StaticModel.new(path)}}, storm, "model", 20)
local loose = StaticModel.new(path, {flag = 0.05, low = 3.5})
local function difference(a, b, from, to)
    local count = 0
    for i = 0, #a.pixels / 4 - 1 do
        local u = i % a.width / a.width
        if u >= from and u < to and math.abs(a.pixels:byte(4 * i + 2) - b.pixels:byte(4 * i + 2)) > 12 then count = count + 1 end
    end
    return count
end
local flying = shot({{model = loose}}, storm, "model", 20)
print("model: pixels of the pole and of the flag that changed", difference(plain, flying, 0, 0.27), difference(plain, flying, 0.3, 1))
assert(difference(plain, flying, 0, 0.27) == 0 and difference(plain, flying, 0.3, 1) > 400, "The model moves the wrong part")

-- Seen from above the flag is a thin line. Collected frames follow it, without its motion they would lose most of it.
if film then
    local function blur(edges) return shot({pole, banner}, storm, "above", 21, {edges = edges, frames = 40}) end
    local sharp, collected = covered(blur(0), reddish), covered(blur(3), reddish)
    print(("flag with collected frames differs by %.3f"):format(moved(sharp, collected)))
    assert(moved(sharp, collected) < 0.35, "The flag leaves a trail")
end
print("PASS cloth")
