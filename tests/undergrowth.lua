-- Needles, moss, old leaves and flowers on flat ground, seen from the height of a person.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
window.open(480, 360, "Undergrowth test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
renderer:film({hdr = true})
local rows, step, size = 25, 2, 48

local function ground(rgb)
    local g, samples = Geometry.new(), {}
    for _ = 1, rows * rows do
        for _, value in ipairs({0, 0x10000000 + rgb, 9, 0, 0, 0}) do samples[#samples + 1] = value end
    end
    g:grid(-size / 2, -size / 2, step, rows, samples, true)
    g:upload()
    return g
end

local function grow(rgb, length)
    local lawn = {}
    for _ = 1, 24 * 24 do
        for _, value in ipairs({0, 1, rgb, length}) do lawn[#lawn + 1] = value end
    end
    renderer:lawn(0, 0, lawn)
end

local function shot(mesh, grass)
    renderer:showLawn(grass or false)
    renderer:atmosphere(0.3, 0.9, 0.2, 0, 0, 0, 0, 0)
    window.begin()
    renderer:beginCover(0, 0, 0)
    renderer:draw(mesh, 0, 0, 0, 0, 0, 0)
    renderer:endCover()
    renderer:beginShadow(0, 0, 0.3, 0.9, 0.2, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, 1.7, 5, 0, 0, 0, 60, 0x8898a8, 0x8898a8, 0, 7000)
    renderer:draw(mesh, 0, 0, 0, 0, 0, 0)
    renderer:halos()
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Shares of the lower half that are green, brown and as bright or colourful as a petal.
local function shares(picture)
    local green, brown, petal, all = 0, 0, 0, 0
    for at = 4 * picture.width * math.floor(picture.height / 2), #picture.pixels - 4, 4 do
        local r, g, b = picture.pixels:byte(at + 1, at + 3)
        all = all + 1
        if g > 1.08 * r then green = green + 1 elseif r > 1.12 * g and g > b then brown = brown + 1 end
        if r > 150 and r > 1.25 * g or r > 200 and b > 170 then petal = petal + 1 end
    end
    return green / all, brown / all, petal / all
end

local meadow, needles, leaves = ground(0x879e58), ground(0x665140), ground(0x735433)
local _, mossy = nil, shares(shot(needles))
local _, needled = shares(shot(needles))
local plain, leafy = shares(shot(leaves))
print(("needles: %.2f moss, %.2f brown | leaves: %.2f green, %.2f brown"):format(mossy, needled, plain, leafy))
assert(mossy > 0.03 and mossy < 0.6 and needled > 0.3, "Moss and needles do not share the ground")
assert(leafy > 0.8 and plain < 0.02, "Old leaves are not brown")
if window.backend then
    local _, _, bare = shares(shot(meadow))
    grow(0x879e58, 0.12)
    shot(meadow, true)
    local _, _, short = shares(shot(meadow, true))
    grow(0x879e58, 0.46)
    local tall = shot(meadow, true)
    local _, _, bloom = shares(tall)
    print(("petals: %.4f bare, %.4f in short grass, %.4f in tall grass"):format(bare, short, bloom))
    assert(short <= bare + 0.0002, "Flowers grow in a tended lawn")
    assert(bloom > short + 0.0008, "No flowers in the tall grass")
    assert(shot(meadow, true).pixels == tall.pixels, "The flowers flicker")
end
print("PASS undergrowth")
