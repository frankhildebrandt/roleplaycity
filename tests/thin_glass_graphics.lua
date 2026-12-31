-- Two sky colours isolate the constant transmission from the object's own lighting.
local Picture = require("tests.picture")
local path = arg[3] or "build"
assert(os.ensureDirectory(path))
window.open(960, 600, "Thin glass", true)
window.limit(0)
local renderer = Renderer.new(512, require("engine.client.shader"))
local tumbler = StaticModel.new("assets/objects/kneipe_wasserglas/model.glb")
local goblet = StaticModel.new("assets/objects/restaurant_glas/model.glb")
local used = StaticModel.new("assets/objects/kneipe_wasserglas_benutzt/model.glb")
local glasses = {tumbler, goblet, used}
local blocker = Geometry.new()
blocker:box(0, .86, 1, .32, .36, .12, 0x2065b4)
blocker:upload()
renderer:atmosphere(.75, .76, .35, 0, 0, 0, 0, 0)
renderer:illuminate(0, .86, 5)

local function shot(sky, draw, halos)
    window.begin()
    renderer:begin(0, .86, 5, 0, .86, 0, 28, sky, sky, 0, 7000)
    if draw then draw() end
    if halos then renderer:halos() end
    renderer:finish()
    return Picture.take(path)
end

local function place(model, level, z)
    renderer:objects(model, level, {0, 0, z or 0, 0, 10})
    renderer:submit()
end

local function center(frame)
    return Picture.tone(frame, .5, .5)[1]
end

local dark, light = 0x152536, 0xe9f3ff
local contrast = center(shot(light)) - center(shot(dark))
assert(contrast > 100)
for i, model in ipairs(glasses) do
    local function draw() place(model, 0) end
    local transmission = (center(shot(light, draw)) - center(shot(dark, draw, true))) / contrast
    print(("glass %d transmission %.3f"):format(i, transmission))
    assert(math.abs(transmission - (i == 2 and .78 or .76)) < .025)
end

local function front()
    renderer:draw(blocker, 0, 0, 0, 0, 0, 0)
end
local hidden = shot(light, function() place(tumbler, 0) front() end)
assert(center(hidden) == center(shot(light, front)), "Glass leaked through the foreground")

-- The first submit must keep the placement until the second object has been sorted.
local a = shot(dark, function() place(tumbler, 0, 1) place(goblet, 0) end, true)
local b = shot(dark, function() place(goblet, 0) place(tumbler, 0, 1) end)
assert(a.pixels == b.pixels, "Glass order depends on submission")
local c = shot(light, function() place(goblet, 0) place(tumbler, 0, 1) end)
assert(math.abs((center(c) - center(a)) / contrast - .76 * .78) < .025, "Missing or double wall")

-- A transition pipeline can round the filtered rim texture by a couple of channel values.
local function unchanged(a, b)
    if a.pixels == b.pixels then return end
    for i = 1, #a.pixels do
        assert(math.abs(a.pixels:byte(i) - b.pixels:byte(i)) <= 3, "Jump at the LOD boundary")
    end
end

-- Move just the eye used to classify distance. At a half fade the complementary masks must cover every pixel.
for _, model in ipairs(glasses) do
    local batches = ObjectGroups.new()
    batches:select({batches:add(1, 2, -1, 0, 0, 1, 100, 16, 56, 0, 0, 0, 0, 10)})
    batches:bind(1, model)
    local function fade(x, now)
        return shot(dark, function()
            batches:collect(0, x, 0, -1, -1, false, now, 1)
            assert(renderer:group(batches) == 0)
        end)
    end
    local high = fade(12, 0)
    unchanged(high, fade(20, 1))
    local half = fade(20, 1.5)
    unchanged(half, fade(12, 1.5))
    unchanged(high, fade(12, 2.5))
    local function check(frame)
        for y = -10, 10 do
            for x = -24, 24 do
                local k = 4 * ((frame.height / 2 + y) * frame.width + frame.width / 2 + x) + 1
                assert(math.abs(frame.pixels:byte(k) - high.pixels:byte(k)) < 7, "Hole or extra wall in LOD fade")
            end
        end
    end
    check(half)
    fade(20, 3)
    check(fade(20, 4))
    fade(64, 5)
    check(fade(64, 5.5))
    check(fade(64, 6))
end
print("PASS thin glass")
