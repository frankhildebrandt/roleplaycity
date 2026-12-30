-- Spray, dust and exhaust stay where they arose, drift, spread, take the light of lamps and vanish. A roof keeps the
-- road dry, the air right before the camera stays clear and collected frames show no trail.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
if not window.backend then
    print("SKIP puffs | the reference renderer has no film")
    return
end
window.open(560, 420, "Puff test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
local stage = Geometry.new()
stage:box(0, -0.05, 0, 60, 0.1, 60, 0x505050)
stage:upload()
local time = 100
local cloud = {x = 0, y = 0.8, z = 0, life = 1.4, color = 0xe0e0e0, cover = 0.8, size = 0.3, growth = 0.6}

local function frame(view)
    renderer:film({hdr = true, steam = not view.off})
    window.begin()
    renderer:sight(3140)
    renderer:atmosphere(0, view.night and -0.4 or 0.8, 0.5, view.night and 1 or 0, view.rain or 0, view.rain or 0, 0, view.rain or 0)
    if view.lamp then renderer:light(1.5, 2.5, 0.6, 8, 0xffa050, 1.4, true) end
    if view.beam then renderer:spotLight(0, 0.8, view.beam, 0, 0, view.beam < 0 and 1 or -1, 40, 0.62, 0xffffff, 22, {lift = 0.9}) end
    renderer:illuminate(0, 2, 6)
    renderer:beginLayer(0, 0, 0, 0, 0.3, 0.8, 0.5, 40)
    renderer:endShadow()
    renderer:beginEffects(0, 0, 2, 0, 1 / 60)
    local eye = view.eye or 7
    renderer:begin(0, 1.5, eye, 0, 1, eye - 7, 50, 0x101828, 0x101828, time, 200)
    renderer:draw(stage, 0, 0, 0, 0, 0, 0)
    renderer:halos()
    renderer:finish()
    renderer:endEffects()
end

-- Let a cloud arise, then look at it after some seconds.
local function shot(view, after, values)
    renderer:antialias(view.edges or 0)
    time = time + 10
    for _ = 1, view.edges and 60 or 3 do frame(view) window.finish() end
    if values then
        local all = {}
        for key, value in pairs(cloud) do all[key] = value end
        for key, value in pairs(values) do all[key] = value end
        renderer:puff(all)
    end
    local frames = view.edges and math.ceil(after * 60) or 1
    for i = 1, frames do
        time = time + after / frames
        frame(view)
        if i < frames then window.finish() end
    end
    return Picture.take()
end

-- The whole change, its tone and its middle across the picture.
local function change(a, b)
    local sum, across, most, tone = 0, 0, 0, {0, 0, 0}
    for i = 0, #a.pixels / 4 - 1 do
        local here = 0
        for k = 1, 3 do
            local d = b.pixels:byte(4 * i + k) - a.pixels:byte(4 * i + k)
            here, tone[k] = here + math.abs(d), tone[k] + d
        end
        sum, across, most = sum + here, across + here * (i % a.width / a.width - 0.5), math.max(most, here / 3)
    end
    return {sum = sum / 1000, across = across / math.max(1, sum), most = most, warmth = tone[1] / math.max(1, tone[3])}
end

local function seen(view, after, values)
    local off = {off = true}
    for key, value in pairs(view) do off[key] = value end
    return change(shot(off, after), shot(view, after, values or {}))
end

local fresh, late, gone = seen({}, 0.3), seen({}, 1.0), seen({}, 1.5)
print(("puffs: fresh %.0f, late %.0f at %.3f, gone %.0f"):format(fresh.sum, late.sum, late.across, gone.sum))
assert(fresh.most > 25 and late.most < fresh.most and gone.sum == 0, "A cloud has to thin out and vanish")
assert(late.across < fresh.across, "The wind does not carry the cloud west")
local pushed = seen({}, 0.6, {dx = 4})
assert(pushed.across > late.across + 0.05, "A cloud does not leave with the speed it got")

-- Puddles make more spray than the drained road. The pattern repeats, so many places show both.
local least, most = math.huge, 0
for i = 0, 11 do
    local spray = seen({rain = 1}, 0.3, {z = -0.9 * i, puddle = 1, cover = 0.4, life = 0.7}).most
    least, most = math.min(least, spray), math.max(most, spray)
end
print(("puffs spray between %.0f and %.0f"):format(least, most))
assert(least > 3 and most > 1.3 * least, "Puddles do not show in the spray")

local dark, lit = seen({night = true}, 0.4), seen({night = true, lamp = true}, 0.4)
local tail = seen({night = true}, 0.15, {glow = 0xec3225, shine = 1.6})
print(("puffs at night %.0f, beside a lamp %.0f and %.2f, behind tail lamps %.2f"):format(dark.most, lit.most, lit.warmth, tail.warmth))
assert(lit.most > 1.6 * dark.most and lit.warmth > 1.3 * dark.warmth, "The lamp does not light the cloud")
assert(tail.warmth > 2 * dark.warmth, "The tail lamps do not colour the spray")
local before, behind = seen({night = true, beam = 6}, 0.4), seen({night = true, beam = -6}, 0.4)
local beside = seen({night = true, beam = -6}, 0.4, {x = 0, z = -9})
print(("puffs in a headlight %.0f, against it %.0f, behind the car %.0f"):format(before.most, behind.most, beside.most))
assert(before.most > 1.5 * dark.most and behind.most > 1.5 * dark.most, "Headlights do not light the cloud")
assert(beside.most < 1.3 * dark.most, "A headlight shines backwards")

local near = seen({}, 0.4, {z = 6.6, y = 1.5})
print(("puffs right before the camera %.1f"):format(near.most))
assert(near.most < 12, "A cloud blinds the camera")

-- Fill the list several times over. The oldest clouds make room.
for _ = 1, 3000 do renderer:puff(cloud) end
time = time + 0.2
frame({})
window.finish()
local settled = change(shot({off = true, edges = 3}, 2), shot({edges = 3}, 2, {}))
print(("puffs trail with collected frames %.1f"):format(settled.most))
assert(settled.most <= 4, "The cloud leaves a trail")
print("PASS puffs")
