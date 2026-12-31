-- Blades grow on open ground and below crowns, but not on roads or below roofs. They keep the colour of the meadow and stand
-- still without wind.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Materials = require("games.linden.scenery.materials")
if not window.backend then
    print("SKIP grass | the OpenGL reference shows the ground only")
    return
end
window.open(640, 480, "Grass test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
renderer:film({hdr = true})
local green, rows, step, size = 0x5f7a45, 25, 2, 48

-- One tile of flat ground. East of the middle runs a road.
local meadow, samples = Geometry.new(), {}
for row = 0, rows - 1 do
    for column = 0, rows - 1 do
        local east = column * step - size / 2
        for _, value in ipairs({0, 0x10000000 + green, east >= 2 and -60 or 1.3, 0, 0, 0}) do samples[#samples + 1] = value end
    end
end
meadow:grid(-size / 2, -size / 2, step, rows, samples, true)
meadow:upload()

local function slab(rgb)
    local geometry = Geometry.new()
    geometry:box(0, 9, 0, 40, 0.4, 40, rgb)
    geometry:upload()
    return geometry
end
local roof, crown = slab(0x909090), slab(Materials.leaves + green)

-- The plan of the game: may anything grow here, and does it say that the place is clear?
local function plant(clear)
    local lawn = {}
    for _ = 1, 24 * 24 do
        for _, value in ipairs({0, clear and 1 or -1, green, 0.24}) do lawn[#lawn + 1] = value end
    end
    renderer:lawn(0, 0, lawn)
end

-- The storm bends the blades. From far away the camera sees the same ground through a narrow angle.
local function shot(shown, above, time, storm, far)
    renderer:showLawn(shown)
    renderer:atmosphere(0.3, 0.9, 0.2, 0, 0, 0, 0, 0, storm or 0)
    window.begin()
    renderer:beginCover(0, 0, 0)
    renderer:draw(meadow, 0, 0, 0, 0, 0, 0)
    if above then renderer:draw(above, 0, 0, 0, 0, 0, 0) end
    renderer:endCover()
    renderer:beginShadow(0, 0, 0.3, 0.9, 0.2, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, far and 6 or 1.7, far or 5, 0, far and 0 or 0.6, 0, far and 12 or 60, 0x8898a8, 0x8898a8, time or 0, 7000)
    renderer:draw(meadow, 0, 0, 0, 0, 0, 0)
    renderer:halos()
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- The share of pixels in a part of the picture that differ, and the largest change of its mean colour.
local function change(a, b, left, right)
    local count, all, sum = 0, 0, {0, 0, 0}
    for y = math.floor(0.55 * a.height), a.height - 1 do
        for x = math.floor(left * a.width), math.floor(right * a.width) - 1 do
            local at, most = 4 * (y * a.width + x), 0
            for i = 1, 3 do
                local difference = b.pixels:byte(at + i) - a.pixels:byte(at + i)
                sum[i], most = sum[i] + difference, math.max(most, math.abs(difference))
            end
            all, count = all + 1, count + (most > 3 and 1 or 0)
        end
    end
    return count / all, math.max(math.abs(sum[1]), math.abs(sum[2]), math.abs(sum[3])) / all
end

local bare = shot(false)
assert(change(bare, shot(true), 0, 1) == 0, "Grass grows without a tile")
plant(false)
for _ = 1, 8 do shot(true) end -- The driver may still replace its first version of a shader, which moves single pixels.
local grown = shot(true)
local meadowShare, tone = change(bare, grown, 0, 0.45)
local roadShare = change(bare, grown, 0.75, 1)
print(("grass covers %.0f %% of the meadow and %.1f %% of the road, the colour moves by %.1f"):format(
    100 * meadowShare, 100 * roadShare, tone))
assert(meadowShare > 0.25, "The meadow stays bare")
assert(tone < 12, "The meadow has another colour than its grass")
assert(roadShare == 0, "Grass grows on the road")
assert(change(grown, shot(true), 0, 1) == 0, "The grass flickers")
assert(change(grown, shot(true, nil, 0.4, 1), 0, 0.45) > 0.2, "The wind does not move the grass")
assert(change(bare, shot(true, roof), 0, 0.35) < 0.02, "Grass grows below a roof")
assert(change(bare, shot(true, crown), 0, 0.35) < 0.02, "Grass grows below a crown where the plan forbids it")
plant(true)
local remote = change(shot(false, nil, 0, 0, 65), shot(true, nil, 0, 0, 65), 0, 0.45)
print(("grass covers %.0f %% of the meadow 45 to 65 metres away"):format(100 * remote))
assert(remote > 0.1, "The grass ends too early")
assert(change(bare, shot(true, crown), 0, 0.35) > 0.25, "The ground below a crown stays bare")
assert(change(bare, shot(true, roof), 0, 0.35) < 0.02, "Grass grows inside a house")
assert(change(bare, shot(false), 0, 1) == 0, "The switch leaves blades behind")
print("PASS grass")
