-- Water and dirt on a vehicle follow its two numbers. Rain changes the panels, dirt sits low and leaves lettering
-- readable, the cabin stays clean, and nothing crawls from afar.
local shader = require("engine.client.shader")
local Materials = require("games.linden.scenery.materials")
local Picture = require("tests.picture")
window.open(1600, 800, "Wet and dirty bodywork", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
local teal, paper, ink = 0x12808a, 0xf4efe0, 0x14252a

-- The flank of a van that looks along +X: lacquer on the left, plain paint with a dark bar in the middle, and on the
-- right the inside of the other flank.
local body = Geometry.new()
body:box(0.8, 0.9, -1.4, 0.2, 1.8, 1.3, Materials.lacquer + teal)
body:box(0.8, 0.9, 0, 0.2, 1.8, 1.3, paper)
body:box(0.902, 0.35, 0, 0.004, 0.12, 1.3, ink)
body:box(-0.8, 0.9, 1.4, 0.2, 1.8, 1.3, paper)
body:upload()

local function shot(wet, dirt, speed, time, away)
    renderer:film({hdr = true, polish = true})
    renderer:atmosphere(0.5, 0.8, 0.2, 0, 1, 0, 0, 0)
    window.begin()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(away or 3.2, 0.9, 0, 0, 0.9, 0, 45, 0x8090a0, 0x8090a0, time or 0, 7000)
    renderer:weathered(wet, dirt, speed or 0)
    renderer:draw(body, 0, 0, 0, 0, 0, 0)
    renderer:weathered(0, 0, 0)
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Compare a part of two pictures, given as shares: mean difference and the share of pixels that clearly changed.
local function change(a, b, left, right, top, bottom)
    local sum, clear, count = 0, 0, 0
    for y = math.floor(top * a.height), math.floor(bottom * a.height) - 1 do
        for x = math.floor(left * a.width), math.floor(right * a.width) - 1 do
            local at = 4 * (y * a.width + x) + 2
            local gap = math.abs(a.pixels:byte(at) - b.pixels:byte(at))
            sum, count = sum + gap, count + 1
            if gap > 8 then clear = clear + 1 end
        end
    end
    return sum / count, clear / count
end

local function light(picture, u, v)
    return Picture.tone(picture, u, v)[2]
end

-- The camera looks towards -X, so the tail with the higher z stands on the left.
local lacquer, inside = {0.75, 0.90}, {0.20, 0.30}
shot(0, 0)
local clean = shot(0, 0)
local wet, driving = shot(1, 0), shot(1, 0, 0.99)
local water, drops = change(clean, wet, lacquer[1], lacquer[2], 0.3, 0.7)
local cabin = change(clean, wet, inside[1], inside[2], 0.3, 0.7)
print(("rain changes lacquer by %.1f on %.0f %% of it, the cabin by %.2f"):format(water, 100 * drops, cabin))
assert(water > 3 and drops > 0.1 and cabin < 0.1)
assert(change(wet, driving, lacquer[1], lacquer[2], 0.3, 0.7) > 1.5, "A drive does not turn the water")
assert(change(wet, shot(1, 0), 0, 1, 0, 1) == 0, "Two players see different drops")
local _, running = change(shot(1, 0, 0, 0, 1.9), shot(1, 0, 0, 0.5, 1.9), 0.2, 0.8, 0.2, 0.6)
local _, frozen = change(shot(0.2, 0, 0, 0, 1.9), shot(0.2, 0, 0, 0.5, 1.9), 0.2, 0.8, 0.2, 0.6)
print(("within half a second %.2f %% of a wet panel move and %.2f %% of a drying one"):format(100 * running, 100 * frozen))
assert(running > 0.003 and frozen == 0)

local dirty = shot(0, 1)
local low = change(clean, dirty, lacquer[1], lacquer[2], 0.72, 0.80)
local high = change(clean, dirty, lacquer[1], lacquer[2], 0.20, 0.28)
print(("dirt changes the sill by %.1f and the shoulder by %.1f"):format(low, high))
assert(low > 12 and low > 2 * high and change(clean, dirty, inside[1], inside[2], 0.3, 0.8) < 0.1)

-- The dark bar stays readable on its panel.
local bar, panel = 0.5 + 0.55 / 1.9, 0.5 + 0.35 / 1.9
local function contrast(picture) return light(picture, 0.5, panel) - light(picture, 0.5, bar) end
print(("lettering keeps %.0f of %.0f steps"):format(contrast(dirty), contrast(clean)))
assert(contrast(dirty) > 0.45 * contrast(clean) and contrast(clean) > 60)

-- From afar single drops are gone. Between two moments nothing flickers.
local _, restless = change(shot(1, 0.6, 0.99, 3, 30), shot(1, 0.6, 0.99, 3.2, 30), 0.4, 0.6, 0.4, 0.6)
print(("%.3f %% of the picture change from afar"):format(100 * restless))
assert(restless < 0.001)
print("PASS bodywork")
