-- The shader and Lua agree on the weather of a place, a shower hangs below its cloud, and driving into it shows no edge.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Cells = require("games.linden.environment.cells")
local View = require("games.linden.environment.view")
local Materials = require("games.linden.scenery.materials")
window.open(480, 360, "Front test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
local film = window.backend ~= nil and renderer:effects(shader("post.fs"))
renderer:antialias(0)
renderer:film({hdr = film, billows = film})
local street = Geometry.new()
street:box(0, -0.5, 0, 400, 1, 400, Materials.flags + 0x8a8a8a)
street:upload()
-- Two walls of sky. They face both ways, because only one side of a triangle is visible.
local sky = Geometry.new()
for _, x in ipairs({-900, 900}) do
    sky:triangle(x, 0, -4000, x, 0, 4000, x, 4000, 0, 0x08ffffff)
    sky:triangle(x, 0, 4000, x, 0, -4000, x, 4000, 0, 0x08ffffff)
end
sky:upload()

local base = {0.17, 0, 0.035, 0, 0}
local function climate(kind, seconds)
    local cell = {kind = kind, born = 0, stop = 900, x = -3000, z = 0, vx = 10, vz = 0, radius = 800, power = 1}
    return {seconds = seconds, weather = base, base = base, cells = {cell}}
end

-- Look from a place along a direction. The street lies below the viewer wherever they are.
local function shot(place, ray, weather, now, frames)
    for i = 1, frames or 1 do
        renderer:atmosphere(0.4, 0.8, 0.45, 0, unpack(weather))
        if now then renderer:fronts(now.base, View.fronts(now, place, 0)) end
        window.begin()
        if film then renderer:beginEffects(0, 0, 2, 0, 1 / 60) end
        renderer:begin(place, 1.7, 0, place + ray[1], 1.7 + ray[2], ray[3], 60, 0x8898a8, 0x8898a8, 12, 7000)
        renderer:draw(street, place, 0, 0, 0, 0, 0)
        renderer:draw(sky, place, 0, 0, 0, 0, 0)
        renderer:finish()
        if film then renderer:endEffects() end
        if i < (frames or 1) then window.finish() end
    end
    return Picture.take()
end

local function gap(a, b)
    local most = 0
    for i = 1, 3 do most = math.max(most, math.abs(a[i] - b[i])) end
    return most
end

-- The ground right below the viewer looks as if its weather ruled everywhere, although the viewer passes for dry.
local function agrees(kind, name, seconds)
    local now, down = climate(kind, seconds), {0.02, -1, 0}
    local least, most = 255, 0
    for _, away in ipairs({-2600, -1500, -900, -700, -560, -300, 0, 300, 560, 700, 900, 1200, 1500}) do
        local place = -3000 + 10 * seconds + away
        local mine = Picture.tone(shot(place, down, base, now, 2), 0.5, 0.5)
        local truth = Picture.tone(shot(place, down, Cells.at(now, place, 0), nil, 2), 0.5, 0.5)
        least, most = math.min(least, mine[2]), math.max(most, mine[2])
        assert(gap(mine, truth) < 6, ("%s at %d m: %.0f %.0f %.0f instead of %.0f %.0f %.0f"):format(
            name, away, mine[1], mine[2], mine[3], unpack(truth)))
    end
    print(("fronts %s, ground from %.0f to %.0f"):format(name, least, most))
    assert(most > least + 15, name .. " changes nothing")
end

-- From the sun the shower is a dark curtain ahead, and the sky beside it stays as it was.
local function curtain()
    local now, clear = climate(1, 300), base
    local ahead, back = {1, 0.16, 0}, {-1, 0.16, 0}
    local seen = Picture.tone(shot(-2200, ahead, clear, now, 40), 0.5, 0.5)
    local free = Picture.tone(shot(-2200, ahead, clear, nil, 40), 0.5, 0.5)
    local behind = Picture.tone(shot(-2200, back, clear, now, 40), 0.5, 0.5)
    local open = Picture.tone(shot(-2200, back, clear, nil, 40), 0.5, 0.5)
    print(("fronts curtain %.0f instead of %.0f, away from it %.0f and %.0f"):format(seen[3], free[3], behind[3], open[3]))
    assert(seen[3] < free[3] - 25, "The shower is invisible")
    assert(gap(behind, open) < 2, "The shower changes the sky on the other side")
end

-- Let the shower pass in steps of ten metres. The street and the sky ahead change little by little.
local function pass()
    local last, most = nil, 0
    for seconds = 120, 480 do
        local now = climate(1, seconds)
        local picture = shot(0, {1, 0.05, 0}, Cells.at(now, 0, 0), now)
        local tones = {Picture.tone(picture, 0.3, 0.2), Picture.tone(picture, 0.3, 0.9)}
        for i, tone in ipairs(last or {}) do most = math.max(most, gap(tone, tones[i])) end
        last = tones
    end
    print(("fronts passing shower, largest step %.1f"):format(most))
    assert(most < 8, "The weather has an edge")
end

agrees(1, "rain", 300)
agrees(2, "storm", 300)
agrees(3, "fog", 300)
agrees(1, "trail", 960)
curtain()
pass()
print("PASS fronts")
