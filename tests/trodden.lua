-- Grass lies flat below feet and wheels, so no blade covers a shoe. It stands up again, tracks last longer, bushes give way
-- and trees do not. Nothing jumps at the border of the map and nothing trails behind with temporal smoothing.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Model = require("games.linden.scenery.nature.model")
local Materials = require("games.linden.scenery.materials")
if not window.backend then
    print("SKIP trodden | the OpenGL reference has no grass")
    return
end
window.open(640, 480, "Trodden test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
assert(renderer:effects(shader("post.fs")))
renderer:film({hdr = true})
local green, rows, step, size, time = 0x5f7a45, 25, 2, 48, 100

local meadow, samples, lawn = Geometry.new(), {}, {}
for _ = 1, rows * rows do
    for _, value in ipairs({0, 0x10000000 + green, 1.3, 0, 0, 0}) do samples[#samples + 1] = value end
end
for _ = 1, 24 * 24 do
    for _, value in ipairs({0, 1, green, 0.24}) do lawn[#lawn + 1] = value end
end
meadow:grid(-size / 2, -size / 2, step, rows, samples, true)
meadow:upload()
renderer:lawn(0, 0, lawn)

local function leaves(model)
    for i = 0, 40 do
        local a, y = i * 2.4, 0.15 + 0.02 * i
        local x, z = 0.35 * math.cos(a), 0.35 * math.sin(a)
        model:triangle(x, y, z, x + 0.12, y, z, x, y + 0.12, z, Materials.leaves + 0x902020)
    end
end
local function plant(height)
    local geometry = Geometry.new()
    Model.draw(geometry, 0, 0, 0, height, 0, 0, 0, leaves, nil, 1, 0)
    geometry:upload()
    return geometry
end
local bush, tree, shoe = plant(1), plant(4), Geometry.new()
shoe:box(0, 0.05, 0, 0.12, 0.1, 0.3, 0x2040ff)
shoe:upload()

local function shot(view)
    renderer:showLawn(not view.off)
    renderer:atmosphere(0.3, 0.9, 0.2, time, 0, 0, 0, 0)
    if view.tread then renderer:tread(view.tread) end
    window.begin()
    renderer:beginCover(0, 0, 0)
    renderer:draw(meadow, 0, 0, 0, 0, 0, 0)
    renderer:endCover()
    renderer:beginShadow(0, 0, 0.3, 0.9, 0.2, 16)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    renderer:begin(0, view.height or 1.2, view.z or 1.6, 0, view.look or 0, 0, view.angle or 60, 0x8898a8, 0x8898a8, time, 7000)
    renderer:draw(meadow, 0, 0, 0, 0, 0, 0)
    if view.what then renderer:draw(view.what, 0, 0, 0, 0, 0, 0) end
    renderer:halos()
    renderer:finish()
    renderer:endEffects()
    return Picture.take()
end

local function differing(a, b)
    local count = 0
    for i = 0, #a.pixels - 4, 4 do
        local most = 0
        for c = 1, 3 do most = math.max(most, math.abs(a.pixels:byte(i + c) - b.pixels:byte(i + c))) end
        if most > 4 then count = count + 1 end
    end
    return count
end

local function blue(picture)
    local count = 0
    for i = 1, #picture.pixels, 4 do
        if picture.pixels:byte(i + 2) > 1.6 * picture.pixels:byte(i) + 20 then count = count + 1 end
    end
    return count
end

local foot = {0, 0.12, 0, -0.12, 0.35, 1, 0}
renderer:antialias(0)
for _ = 1, 3 do shot({}) end

-- From just above the ground the shoe shows as well as on a bare floor.
local low = {height = 0.12, z = 1, what = shoe, angle = 40}
local function low_view(changes)
    for key, value in pairs(low) do changes[key] = changes[key] or value end
    return blue(shot(changes))
end
local naked, hidden = low_view({off = true}), low_view({})
local free = low_view({tread = {0, 1, 0, -0.12, 0.6, 1, 0}})
print(("trodden shoe %d pixels, %d in the grass, %d on trodden grass"):format(naked, hidden, free))
assert(naked > 500 and hidden < 0.8 * naked, "The grass has to be high enough for this check")
assert(free > 0.97 * naked, "Blades cover the shoe")

-- Whoever leaves takes nothing with them. A trace fades within its time, and the switch hides it at once.
local still = shot({})
local pressed = differing(still, shot({tread = foot}))
assert(pressed > 1500, "The foot leaves the grass as it is")
assert(differing(still, shot({})) == 0, "Grass stays down without a trace")
local function at(seconds, off)
    time = 100 + seconds
    return shot({off = off})
end
local bare, later, last = at(0, true), at(7), at(11)
at(0)
renderer:tread({0, 0.12, 0, -0.12, 0.35, 1, 10})
local fresh = differing(still, at(0))
assert(differing(bare, at(0, true)) == 0, "The switch leaves a trace behind")
local late, gone = differing(later, at(7)), differing(last, at(11))
print(("trodden foot %d, trace %d, seven seconds later %d, gone %d"):format(pressed, fresh, late, gone))
assert(fresh > 0.8 * pressed and late > 100 and late < fresh and gone == 0, "The grass has to rise within its time")

-- A bush moves away from whoever brushes it. A tree keeps every leaf where it is.
local brush = {-0.45, 0.3, -0.45, -0.3, 0.6, 0.25, 0}
local function moved(what)
    return differing(shot({what = what, off = false}), shot({what = what, tread = brush})) - differing(shot({}), shot({tread = brush}))
end
local soft, firm = moved(bush), moved(tree)
print(("trodden bush %d, tree %d"):format(soft, firm))
assert(soft > 400, "The bush does not give way")
assert(firm < 0.25 * soft, "A tree gives way")

-- The map ends 32 metres from the camera. A wide track loses itself before.
local function along(from, to)
    return {0, from, 0, to, 3, 1, 0}
end
local far = {z = 23, height = 6, look = 0.25, angle = 25}
local function farther(from, to)
    local before = shot(far)
    far.tread = along(from, to)
    local after = shot(far)
    far.tread = nil
    return differing(before, after)
end
local near, edge, beyond = farther(0, -2), farther(-8.2, -8.4), farther(-12, -14)
print(("trodden near %d, at the border %d, beyond %d"):format(near, edge, beyond))
assert(near > 1000 and edge < 0.05 * near and beyond == 0, "The map ends with a jump")

-- With temporal smoothing a foot that has gone leaves no ghost in the picture.
renderer:antialias(3)
local function settle(frames, tread)
    local picture
    for i = 1, frames do picture = shot({tread = tread and tread(i)}) end
    return picture
end
settle(40)
local calm = settle(16)
local noise = differing(calm, settle(16))
settle(40, function(i) return {-0.8 + 0.04 * i, 0.12, -0.8 + 0.04 * i, -0.12, 0.35, 1, 0} end)
settle(16)
local ghost = differing(calm, settle(16))
print(("trodden ghost %d, without a foot %d"):format(ghost, noise))
assert(ghost <= noise + 60, "The foot trails behind")
print("PASS trodden")
