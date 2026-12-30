-- The shader and Lua agree on the height of the sea inside and outside a weather cell, for every viewer.
local shader = require("engine.client.shader")
local Picture = require("tests.picture")
local Terrain = require("games.linden.island.terrain")
local Sea = require("games.linden.scenery.sea")
local Cells = require("games.linden.environment.cells")
local View = require("games.linden.environment.view")
local waves = require("games.linden.diving.waves")
window.open(240, 180, "Swell test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)
renderer:antialias(0)
renderer:film({})
renderer:sight(3140)
local plate = Geometry.new()
plate:box(0, -0.01, 0, 0.5, 0.02, 0.5, 0x01ff0000)
plate:upload()

local base = {0.17, 0, 0.035, 0, 0}
-- The middle of the storm has passed the place by this many metres, below zero it is still to come.
local function climate(x, z, away)
    local cell = {kind = 2, born = 0, stop = 900, x = x - 3000 + away, z = z, vx = 10, vz = 0, radius = 700, power = 1}
    return {seconds = 300, weather = base, base = base, cells = {cell}}
end

local function water(x, z)
    local step, n = Terrain.step, 17
    local left, back = math.floor(x / step) * step - 8 * step, math.floor(z / step) * step - 8 * step
    local g, beds, shores = Geometry.new(), {}, {}
    for row = 0, n - 1 do
        for col = 0, n - 1 do
            local y, _, distance = Terrain.sample(left + col * step, back + row * step)
            beds[#beds + 1], shores[#shores + 1] = y, distance
        end
    end
    Sea.patch(g, {x = left, z = back, size = 16 * step, near = true}, step, n, beds, shores)
    g:upload()
    return g, left, back
end

-- Two viewers of the same place. The second one stands aside in a storm and does not show the weather far away.
local viewers = {
    {dx = 0.2, dy = 12, dz = 0, weather = base, shown = true},
    {dx = 38, dy = 45, dz = -30, weather = {1, 1, 0.44, 1, 1}, shown = false},
}

local function covered(sea, x, z, y, now, viewer)
    renderer:atmosphere(0.4, 0.8, 0.45, 0, unpack(viewer.weather))
    renderer:fronts(now.base, View.fronts(now, x + viewer.dx, z + viewer.dz), viewer.shown)
    window.begin()
    renderer:begin(x + viewer.dx, Terrain.sea + viewer.dy, z + viewer.dz, x, y, z, 2, 0x8898a8, 0x8898a8,
                   now.seconds, 7000)
    renderer:draw(sea.mesh, 0, 0, 0, 0, 0, 0)
    renderer:draw(plate, x, y, z, 0, 0, 0)
    renderer:finish()
    local tone = Picture.tone(Picture.take(), 0.5, 0.5)
    return tone[1] < 2 * tone[3]
end

-- A red plate is visible as long as it lies above the water. Halve the range until its level is known.
local function measured(sea, x, z, now, viewer)
    local low, high = Terrain.sea - 3, Terrain.sea + 3
    assert(covered(sea, x, z, low, now, viewer) and not covered(sea, x, z, high, now, viewer), "The plate is unusable")
    for _ = 1, 10 do
        local middle = (low + high) / 2
        if covered(sea, x, z, middle, now, viewer) then low = middle else high = middle end
    end
    return (low + high) / 2 - Terrain.sea
end

local places = {
    {name = "Oststrand", x = 3441, z = -2110}, {name = "offene See", x = 3801, z = -2300},
    {name = "Westhafen", x = -3688, z = -749}, {name = "Nordkap", x = -1010, z = -6841},
}
local worst, change = 0, 0
for _, place in ipairs(places) do
    local x, z = place.x, place.z
    local mesh = water(x, z)
    local sea, calm = {mesh = mesh}, waves(x, z, {seconds = 300, weather = base})
    for _, away in ipairs({0, 420, 1400, -640, -900, -1500}) do
        local now = climate(x, z, away)
        local truth = waves(x, z, now)
        for i, viewer in ipairs(viewers) do
            local seen = measured(sea, x, z, now, viewer)
            worst = math.max(worst, math.abs(seen - truth))
            assert(math.abs(seen - truth) < 0.03, ("%s, cell at %d m, viewer %d: %.3f m instead of %.3f m"):format(
                place.name, away, i, seen, truth))
        end
        change = math.max(change, math.abs(truth - calm))
        if away == -1500 then assert(math.abs(truth - calm) < 1e-6, "The cell reaches too far") end
    end
    mesh:release()
end
print(("swell: shader and Lua differ by at most %.3f m, the storm changes %.2f m"):format(worst, change))
assert(change > 0.25, "The storm leaves the sea as it was")

-- Colour and foam change little by little across the edge of the cell.
local function deck(x, z)
    local mesh = water(x, z)
    local last, most
    for away = -1300, 200, 10 do
        local now = climate(x, z, away)
        renderer:atmosphere(0.4, 0.8, 0.45, 0, unpack(Cells.at(now, x, z)))
        renderer:fronts(now.base, View.fronts(now, x, z), true)
        window.begin()
        renderer:begin(x + 1, Terrain.sea + 40, z, x, Terrain.sea, z, 60, 0x8898a8, 0x8898a8, now.seconds, 7000)
        renderer:draw(mesh, 0, 0, 0, 0, 0, 0)
        renderer:finish()
        local tone = Picture.tone(Picture.take(), 0.5, 0.5)
        if last then for i = 1, 3 do most = math.max(most or 0, math.abs(tone[i] - last[i])) end end
        last = tone
    end
    mesh:release()
    return most
end
local step = deck(3801, -2300)
print(("swell: largest step of the colour over ten metres %.1f"):format(step))
assert(step < 8, "The sea shows the edge of the cell")
print("PASS swell")
