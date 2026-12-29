-- Steam rises from its source, takes the light of day and of nearby lamps, drifts with the wind and leaves neither a
-- hard edge at walls nor a trail behind.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local width, height = 560, 420
window.open(width, height, "Steam test", true)
window.limit(0)
local renderer = Renderer.new(1024, shader)
assert(renderer:effects(shader("post.fs")))
if not window.backend then
    print("SKIP steam | the reference renderer has no film")
    return
end
local stage = Geometry.new()
stage:box(0, -0.05, 0, 60, 0.1, 60, 0x505050)
stage:box(0, 3, -1.3, 60, 6, 0.1, 0x505050)
stage:upload()
local source = {0, 0, 0, 0xffffff, 0.7, 0.6}
local lamp = {1.5, 3.5, 0.6, 8, 0xffa050, 1.4, true}

-- Settle for a while and let the clock run on, the way the game does.
local function shot(view)
    renderer:antialias(view.edges or 0)
    renderer:film({hdr = true, steam = not view.off})
    local frames = view.frames or 90
    for i = 1, frames do
        renderer:steam(view.gone and i > frames - view.gone and {} or view.source or source)
        window.begin()
        renderer:sight(view.sight or 3140)
        renderer:atmosphere(0, view.night and -0.4 or 0.8, 0.5, view.night and 1 or 0, view.rain or 0, view.rain or 0, 0, 0)
        if view.lamp then renderer:light(unpack(view.lamp)) end
        renderer:illuminate(0, 2, 6)
        renderer:beginLayer(0, 0, 0, 0, 0.3, 0.8, 0.5, 40)
        renderer:endShadow()
        renderer:beginEffects(0, 0, 2, 0, 1 / 60)
        renderer:begin(0, 2, 7, 0, 2, 0, 50, 0x101828, 0x101828, 20 + (i - frames) / 60, 200)
        renderer:draw(stage, 0, 0, 0, 0, 0, 0)
        renderer:halos()
        renderer:finish()
        renderer:endEffects()
        if i < frames then window.finish() end
    end
    return Picture.take()
end

-- The largest change, the mean change of each colour, its middle across the picture and its steepest step.
local function change(a, b)
    local most, steepest, sum, across = 0, 0, {0, 0, 0}, 0
    local before = 0
    for i = 0, #a.pixels / 4 - 1 do
        local here = 0
        for k = 1, 3 do
            local d = b.pixels:byte(4 * i + k) - a.pixels:byte(4 * i + k)
            sum[k], here = sum[k] + d, here + math.abs(d)
        end
        most = math.max(most, here / 3)
        if i % a.width > 0 then steepest = math.max(steepest, math.abs(here - before) / 3) end
        across, before = across + here * (i % a.width / a.width - 0.5), here
    end
    local all = math.abs(sum[1]) + math.abs(sum[2]) + math.abs(sum[3])
    return {most = most, steepest = steepest, tone = sum, across = across / math.max(all, 1)}
end

local clear = shot({off = true})
local day = change(clear, shot({}))
print(("steam by day: most %.0f, steepest step %.0f, middle %.2f"):format(day.most, day.steepest, day.across))
assert(day.most > 25, "The steam does not show")
assert(day.steepest < 0.45 * day.most, "A wall or the ground cuts the steam")
assert(day.across < -0.005, "The steam does not follow the wind to the west")

local wet = change(shot({off = true, rain = 1}), shot({rain = 1}))
print(("steam in rain: most %.0f, middle %.2f"):format(wet.most, wet.across))
assert(wet.across < day.across - 0.02, "Stronger wind does not carry the steam farther")

local dark = change(shot({off = true, night = true}), shot({night = true}))
local lit = change(shot({off = true, night = true, lamp = lamp}), shot({night = true, lamp = lamp}))
local function warmth(seen) return seen.tone[1] / seen.tone[3] end
print(("steam at night: most %.0f, warmth %.2f, beside a lamp %.0f and %.2f"):format(dark.most, warmth(dark),
    lit.most, warmth(lit)))
assert(lit.most > 1.6 * dark.most and warmth(lit) > 1.3 * warmth(dark), "The lamp does not light the steam")

shot({source = {}})
local first = change(clear, shot({frames = 1, source = {0.01, 0, 0, 0xffffff, 0.7, 0.6}}))
assert(first.most < 0.3 * day.most, "New steam appears at once")
local trail = change(shot({off = true, edges = 3, frames = 200}), shot({edges = 3, frames = 200, gone = 110}))
print(("steam trail with collected frames: %.1f"):format(trail.most))
-- The collected frames differ by up to three steps on their own.
assert(trail.most <= 4, "The steam leaves a trail")
assert(change(shot({off = true, sight = -30}), shot({sight = -30})).most == 0, "Steam under water")
print("PASS steam")
