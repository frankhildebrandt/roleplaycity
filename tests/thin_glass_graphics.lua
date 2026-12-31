-- Two sky colours isolate the constant transmission from the object's own lighting.
local Picture = require("tests.picture")
local path = arg[3] or "build"
assert(os.ensureDirectory(path))
window.open(960, 600, "Thin glass", true)
window.limit(0)
local shader = require("engine.client.shader")
local renderer = Renderer.new(512, shader)
local tumbler = StaticModel.new("assets/objects/kneipe_wasserglas/model.glb")
local goblet = StaticModel.new("assets/objects/restaurant_glas/model.glb")
local used = StaticModel.new("assets/objects/kneipe_wasserglas_benutzt/model.glb")
local glasses = {
    {model = tumbler, transmission = .76, opening = .98},
    {model = goblet, transmission = .78, opening = 1.51},
    {model = used, transmission = .76, opening = .98},
}
local blocker = Geometry.new()
blocker:box(0, .86, 1, .32, .36, .12, 0x2065b4)
blocker:upload()
renderer:atmosphere(.75, .76, .35, 0, 0, 0, 0, 0)
renderer:illuminate(0, .86, 5)

local hdr = false
local function shot(sky, draw, halos, opening)
    window.begin()
    if hdr then renderer:beginEffects(0, 0, 2, 0, 1 / 60) end
    local y = opening or .86
    renderer:begin(0, opening and y + 5 or y, 5, 0, y, 0, 28, sky, sky, 0, 7000)
    if draw then draw() end
    if halos then renderer:halos() end
    renderer:finish()
    if hdr then renderer:endEffects() end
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
for i, glass in ipairs(glasses) do
    local function draw() place(glass.model, 0) end
    local transmission = (center(shot(light, draw)) - center(shot(dark, draw, true))) / contrast
    print(("glass %d transmission %.3f"):format(i, transmission))
    assert(math.abs(transmission - glass.transmission) < .025)
end

local function front()
    renderer:draw(blocker, 0, 0, 0, 0, 0, 0)
end
local hidden = shot(light, function() place(tumbler, 0) front() end)
assert(center(hidden) == center(shot(light, front)), "Glass leaked through the foreground")

local function behind()
    renderer:draw(blocker, 0, 0, -2, 0, 0, 0)
end
local background = center(shot(light)) - center(shot(light, behind))
local clear = center(shot(light, function() place(tumbler, 0) end))
local visible = center(shot(light, function() place(tumbler, 0) behind() end))
assert(math.abs((clear - visible) / background - .76) < .025, "Object hidden behind glass")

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
for _, glass in ipairs(glasses) do
    local batches = ObjectGroups.new()
    batches:select({batches:add(1, 2, -1, 0, 0, 1, 100, 16, 56, 0, 0, 0, 0, 10)})
    batches:bind(1, glass.model)
    local function fade(x, now, sky)
        return shot(sky or light, function()
            batches:collect(0, x, 0, -1, -1, false, now, 1)
            assert(renderer:group(batches) == 0)
        end)
    end
    -- Coarse facets change the lighting. Subtract it before checking the two masks pixel by pixel.
    local function check(eye, now)
        local frame, shade = fade(eye, now), fade(eye, now, dark)
        for y = -10, 10 do
            for x = -24, 24 do
                local k = 4 * ((frame.height / 2 + y) * frame.width + frame.width / 2 + x) + 1
                local transmission = (frame.pixels:byte(k) - shade.pixels:byte(k)) / contrast
                assert(math.abs(transmission - glass.transmission) < .025, "Hole or extra wall in LOD fade")
            end
        end
        return frame
    end
    local high = fade(12, 0)
    unchanged(high, fade(20, 1))
    unchanged(check(20, 1.5), fade(12, 1.5))
    unchanged(high, fade(12, 2.5))
    fade(20, 3)
    check(20, 4)
    fade(64, 5)
    check(64, 5.5)
    check(64, 6)
end

local dim, bright = 0x161616, 0xc0c0c0

-- Neutral backgrounds add the same light to every channel. Invert the brightest one exactly
-- as in tone.glsl. The exposure cancels when comparing the two differences.
local function lightLevel(r, g, b)
    local peak = math.max(r, g, b) / 255
    return -math.log(1 - peak * peak), peak
end

local function measure(draw, opening)
    local function level(sky)
        return lightLevel(unpack(Picture.tone(shot(sky, draw, false, opening), .5, .5)))
    end
    local low, darkPeak = level(dim)
    return level(bright) - low, darkPeak
end

-- At the eye's height the beer ends at 35.0 mm and the glass at 37.2 mm. Through the 28 degree
-- lens their midpoint projects 0.145 picture heights from the centre on either side.
local function checkPils(range)
    local pils = StaticModel.new("assets/objects/kneipe_pils/model.glb")
    local function draw() place(pils, 0) end
    local low, high = shot(dim, draw), shot(bright, draw)
    local function wall(side)
        local x = math.floor(low.width / 2 + side * .145 * low.height)
        local y, sum = math.floor(low.height / 2), 0
        for row = y - 2, y + 2 do
            local k = 4 * (row * low.width + x) + 1
            sum = sum + lightLevel(high.pixels:byte(k, k + 2)) - lightLevel(low.pixels:byte(k, k + 2))
        end
        return sum / (5 * range)
    end
    local left, right = wall(-1), wall(1)
    local beer, foam = Picture.tone(low, .5, .63), Picture.tone(low, .5, .2)
    local ink, sail = Picture.tone(low, .535, .45), Picture.tone(low, .485, .47)
    local drift = math.abs(beer[1] - Picture.tone(high, .5, .63)[1])
    local function rgb(c) return ("%.0f/%.0f/%.0f"):format(unpack(c)) end
    print(("HDR Pils walls %.3f/%.3f beer %s red drift %.1f foam %s ink %s sail %s"):format(
        left, right, rgb(beer), drift, rgb(foam), rgb(ink), rgb(sail)))
    assert(math.abs(left - .84) < .03 and math.abs(right - .84) < .03, "Incorrect Pils wall transmission")
    assert(drift < 3, "Background leaking through beer")
    assert(beer[1] > 1.25 * beer[2] and beer[2] > 1.35 * beer[3], "Missing amber beer")
    assert(foam[3] > beer[3] + 40 and foam[3] > .65 * foam[1], "Missing pale foam")
    assert(ink[3] > ink[1] + 8 and sail[2] > ink[2] + 40, "Missing cutter print")
end

-- The reference renderer always writes display values. SDL GPU also blends before the film.
if window.backend then
    assert(renderer:effects(shader("post.fs")))
    renderer:antialias(0)
    renderer:film({hdr = true, polish = true})
    renderer:atmosphere(.75, .76, .35, 0, 1, 0, 0, 0)
    hdr = true
    local range, black = measure()
    for i, glass in ipairs(glasses) do
        local function draw() place(glass.model, 0) end
        local side, through = measure(draw)
        local inside = measure(draw, glass.opening)
        print(("HDR glass %d side %.3f opening %.3f dark lift %.1f"):format(
            i, side / range, inside / range, 255 * (through - black)))
        assert(math.abs(side / range - glass.transmission) < .03, "Incorrect HDR transmission")
        assert(math.abs(inside / range - math.sqrt(glass.transmission)) < .03, "Missing inner wall")
        assert(through - black < .16, "Milky glass over a dark background")
    end
    checkPils(range)
end
print("PASS thin glass")
