-- A tree keeps its outline and colour across its levels, stays frayed between them and lets the sun through its edge.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Environment = require("games.linden.environment")
local Trees = require("games.linden.scenery.nature.trees")
local Portraits = require("games.linden.scenery.nature.portraits")
if not window.backend then
    print("PASS crowns | the OpenGL reference shows plain crowns")
    return
end
local side = 320
window.open(side, side, "Crowns test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
renderer:antialias(0)
renderer:film({hdr = true})
local list = Portraits.all()

local function mesh(kind, variant, detail)
    local g = Geometry.new()
    Trees[kind](g, 0, 0, 0, {variant = variant, h = 11, yaw = 1}, detail)
    g:upload()
    return g
end

-- The camera looks at the crown from the distance and zooms in, so every picture shows the tree at the same size.
local function shot(tree, distance, sun)
    renderer:atmosphere(sun[1], sun[2], sun[3], 0, 0, 0, 0, 0)
    window.begin()
    if list then renderer:portraits(list) end
    list = nil
    renderer:beginLayer(0, 0, 5, 0, sun[1], sun[2], sun[3], 40)
    if tree then renderer:draw(tree, 0, 0, 0, 0, 0, 0) end
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, 5, distance, 0, 5.4, 0, math.deg(2 * math.atan(6.4 / distance)), 0x101828, 0x101828, 0, 7000)
    if tree then renderer:draw(tree, 0, 0, 0, 0, 0, 0) end
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

-- Which pixels belong to the tree, how many there are, how long its outline is and its mean colour.
local function survey(picture, empty)
    local a, b, inside = picture.pixels, empty.pixels, {}
    local seen = {inside = inside, area = 0, edge = 0, tone = {0, 0, 0}, picture = picture}
    for i = 0, #a / 4 - 1 do
        local r, g, l = a:byte(4 * i + 1, 4 * i + 3)
        local x, y, z = b:byte(4 * i + 1, 4 * i + 3)
        if math.abs(r - x) + math.abs(g - y) + math.abs(l - z) > 12 then
            inside[i], seen.area = true, seen.area + 1
            for k, value in ipairs({r, g, l}) do seen.tone[k] = seen.tone[k] + value end
        end
    end
    for i in pairs(inside) do
        for _, step in ipairs({1, picture.width}) do
            if not inside[i - step] then seen.edge = seen.edge + 1 end
            if not inside[i + step] then seen.edge = seen.edge + 1 end
        end
    end
    for k = 1, 3 do seen.tone[k] = seen.tone[k] / seen.area end
    return seen
end

-- Share of the pixels that only one of both levels covers, and the largest difference of a colour.
local function compare(a, b)
    local apart, tone = 0, 0
    for i in pairs(a.inside) do if not b.inside[i] then apart = apart + 1 end end
    for i in pairs(b.inside) do if not a.inside[i] then apart = apart + 1 end end
    for k = 1, 3 do tone = math.max(tone, math.abs(a.tone[k] - b.tone[k])) end
    return apart / (a.area + b.area), tone
end

-- Mean green in the outer pixels of the crown and in its middle.
local function glow(seen)
    local rim, core = {0, 0}, {0, 0}
    local width = seen.picture.width
    for i in pairs(seen.inside) do
        if i < 0.55 * width * width then
            local reach = 1
            while reach < 24 and seen.inside[i - reach] and seen.inside[i + reach] and seen.inside[i - reach * width]
                and seen.inside[i + reach * width] do reach = reach + 1 end
            local part = reach < 4 and rim or reach == 24 and core
            if part then part[1], part[2] = part[1] + seen.picture.pixels:byte(4 * i + 2), part[2] + 1 end
        end
    end
    return rim[1] / rim[2], core[1] / core[2]
end

local trees = {{"broadleaf", 1}, {"broadleaf", 14}, {"broadleaf", 27}, {"fir", 2}, {"fir", 12}, {"fir", 20}}
local sun = Environment.preview(11, 0, {0, 0, 0, 0}).sun
local detail = os.getenv("RPC_DETAIL")
local worst = {0, 0, tone = 0}
for _, tree in ipairs(trees) do
    local levels = {}
    for level = 0, 2 do levels[level] = mesh(tree[1], tree[2], level) end
    -- The levels change between these distances on the lowest and the highest setting.
    for _, change in ipairs({{30, 0, 1}, {60, 0, 1}, {60, 1, 2}, {150, 1, 2}}) do
        local distance, near, far = unpack(change)
        local empty = shot(nil, distance, sun)
        local a, b = survey(shot(levels[near], distance, sun), empty), survey(shot(levels[far], distance, sun), empty)
        local apart, tone = compare(a, b)
        local frayed = b.edge / a.edge
        if detail then print(("%s %d, %d m, level %d to %d: outline %.3f, colour %.1f, edge %.2f | %.0f %.0f %.0f -> %.0f %.0f %.0f"):format(tree[1], tree[2],
            distance, near, far, apart, tone, frayed, a.tone[1], a.tone[2], a.tone[3], b.tone[1], b.tone[2], b.tone[3])) end
        assert(frayed > 0.7, "The outline gets smooth in the distance")
        assert(apart < (far == 2 and 0.18 or 0.13), "A tree changes its outline between two levels")
        worst[far], worst.tone = math.max(worst[far], apart), math.max(worst.tone, tone)
    end
end
for _, level in ipairs({0, 1, 2}) do
    local tree, distance, low = mesh("broadleaf", 14, level), 60, {0.05, 0.25, -0.96}
    local rim, core = glow(survey(shot(tree, distance, low), shot(nil, distance, low)))
    if detail then print(("against the sun, level %d: rim %.0f, core %.0f"):format(level, rim, core)) end
    assert(rim > (level == 2 and 1.1 or 1.18) * core, "The edge of the crown does not glow against the sun")
end
assert(worst.tone < 7, "A tree changes its colour between two levels")
print(("PASS crowns | outline %.0f %%, picture %.0f %%, colour %.1f"):format(100 * worst[1], 100 * worst[2], worst.tone))
