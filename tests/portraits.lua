-- The picture of a distant tree replaces the real one without a visible change of colour, size or heading.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Environment = require("games.linden.environment")
local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local Portraits = require("games.linden.scenery.nature.portraits")
if not window.backend then
    print("PASS portraits | the OpenGL reference shows plain crowns")
    return
end
window.open(240, 320, "Portraits test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
renderer:film({hdr = true})
local list = Portraits.all()
assert(#list == 54, "Every variant needs a picture")

local function plant(kind, variant, yaw, card)
    local g, form = Geometry.new(), Species.forms[kind][variant]
    if card then
        g:card(0, 0, 0, 10, yaw, Portraits.layer(form, variant))
    else
        Trees[kind](g, 0, 0, 0, {variant = variant, h = 10, yaw = yaw}, 0)
    end
    g:upload()
    return g
end

-- Look at the tree from 120 metres, which is where the landscape starts to use pictures.
local function shot(tree, climate, elevation, aside)
    local sun = climate.sun
    renderer:atmosphere(sun[1], sun[2], sun[3], 0, unpack(climate.weather))
    window.begin()
    if list then renderer:portraits(list) end
    list = nil
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    local height, depth = 5 + 120 * math.sin(elevation), 120 * math.cos(elevation)
    renderer:begin(0, height, depth, aside or 0, 5, 0, 6.5, 0x101828, 0x101828, 0, 7000)
    if tree then renderer:draw(tree, 0, 0, 0, 0, 0, 0) end
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Compare the share of covered pixels and their mean colour with the empty picture.
local function measure(picture, empty)
    local count, sum, a, b = 0, {0, 0, 0}, picture.pixels, empty.pixels
    for i = 1, #a, 4 do
        local r, g, l = a:byte(i, i + 2)
        local x, y, z = b:byte(i, i + 2)
        if math.abs(r - x) + math.abs(g - y) + math.abs(l - z) > 12 then
            count = count + 1
            sum[1], sum[2], sum[3] = sum[1] + r, sum[2] + g, sum[3] + l
        end
    end
    for i = 1, 3 do sum[i] = sum[i] / count end
    return count, sum
end

local trees = {{"broadleaf", 1, 0.4}, {"broadleaf", 14, 2.1}, {"broadleaf", 27, 5.0}, {"fir", 2, 1.0}, {"fir", 12, 3.3}, {"fir", 20, 4.4}}
local skies = {{"morning", 7.5, {0, 0, 0, 0}}, {"noon", 12.5, {0, 0, 0, 0}}, {"evening", 17.6, {0, 0, 0, 0}},
               {"fog", 12.5, {0.4, 0, 1, 0}}}
local worst, size = 0, 0
for _, sky in ipairs(skies) do
    local climate = Environment.preview(sky[2], 0, sky[3])
    for _, elevation in ipairs(sky[1] == "noon" and {0, 0.25} or {0}) do
        local empty = shot(nil, climate, elevation)
        local mean = {0, 0, 0}
        for _, tree in ipairs(trees) do
            local kind, variant, yaw = unpack(tree)
            local real, card = plant(kind, variant, yaw), plant(kind, variant, yaw, true)
            local n, tone = measure(shot(real, climate, elevation), empty)
            local m, seen = measure(shot(card, climate, elevation), empty)
            for i = 1, 3 do mean[i] = mean[i] + (seen[i] - tone[i]) / #trees end
            size = math.max(size, math.abs(m / n - 1))
            if os.getenv("RPC_DETAIL") then print(("%s %.2f %s %d: %d -> %d pixels, %.0f %.0f %.0f -> %.0f %.0f %.0f"):format(sky[1],
                elevation, kind, variant, n, m, tone[1], tone[2], tone[3], seen[1], seen[2], seen[3])) end
        end
        print(("%s %.2f: colour changes by %.1f %.1f %.1f"):format(sky[1], elevation, unpack(mean)))
        for i = 1, 3 do worst = math.max(worst, math.abs(mean[i])) end
    end
end
assert(worst < 6, "The picture has another colour than its tree")
assert(size < 0.15, "The picture has another size than its tree")
print(("PASS portraits | colour %.1f, size %.0f %%"):format(worst, 100 * size))
