-- Run with check3d windows <output> [timing]. The hidden scene never connects to a server.
local Kit = require("games.linden.scenery.buildings.kit")
local Materials = require("games.linden.scenery.materials")
local Buildings = require("games.linden.scenery.buildings")
local Environment = require("games.linden.environment")
local facade = require("games.linden.scenery.facade")
local path = arg[3] or "build"
assert(os.ensureDirectory(path))
window.open(1280, 720, "Fenster", true)
require("tests.render_scenes").resize(1280, 720)
assert(not window.visible())
local width, height = window.renderSize()
assert(width == 1280 and height == 720, "Unexpected test resolution")
local renderer = Renderer.new(1024, require("engine.client.shader"))
local mesh

local function load(draw, ...)
    if mesh then mesh:release() end
    mesh = Geometry.new()
    draw(mesh, ...)
    mesh:upload()
end

local function frame(x, y, z, tx, ty, tz, fov, hour)
    local c = Environment.preview(hour)
    local sun, light = c.sun, c.light
    window.begin()
    renderer:atmosphere(sun[1], sun[2], sun[3], c.lamps, unpack(c.weather))
    renderer:illuminate(x, y, z)
    renderer:beginShadow(0, 0, light[1], light[2], light[3], 40, 5)
    renderer:draw(mesh, 0, 0, 0, 0, 0, 0)
    renderer:endShadow()
    renderer:begin(x, y, z, tx, ty, tz, fov, 0x6ab2de, 0xf6e8d0, 0, 7000)
    renderer:draw(mesh, 0, 0, 0, 0, 0, 0)
    renderer:finish()
end

local function view(name, ...)
    if arg[4] == "timing" then
        local times = {}
        for i = 1, 225 do
            local start = clock.now()
            frame(...)
            window.finish()
            assert(window.syncGPU())
            if i > 45 then times[#times + 1] = (clock.now() - start) * 1000 end
        end
        table.sort(times)
        print(("windows %dx%d %-9s p10 %.3f median %.3f p95 %.3f ms"):format(
            width, height, name, times[18], times[90], times[171]))
    else
        frame(...)
        assert(window.screenshot(path .. "/fenster-" .. name .. ".png"))
        window.finish()
    end
end

local function bays(g)
    g:box(0, 4, -0.5, 35, 12, 1, Materials.plaster + 0xe2d4b8)
    local k = Kit.new(g, {x = 0, y = 0, z = 0, kind = "house", seed = 143, facing = 1}, 0)
    for i = -6, 6 do
        for j = 0, 2 do
            k:window(i * 2.7, 1.64 + 2.9 * j, 0, 1.82, 1.76, k.glass)
        end
    end
end

load(bays)
view("nah", 0, 1.64, 2.4, 0, 1.64, 0, 42, 22)
view("fern", 0, 4.5, 60, 0, 4.5, 0, 18, 22)
if arg[4] ~= "timing" then
    view("tag", 0, 3.8, 12, 0, 3.8, 0, 38, 13)
    view("nacht", 0, 3.8, 12, 0, 3.8, 0, 38, 22)
    view("seite", -3.2, 1.64, 2.8, 0, 1.64, 0, 36, 14)
    view("steil", -1.6, 1.7, 0.5, 0, 1.7, 0, 52, 22)
end
load(Buildings.draw, {kind = "block", x = 0, y = 0, z = -7.395, h = 22, w = 20, d = 17, facing = 1, seed = 143}, 0)
view("block", -3, 1.64, 12, 0, 5, 0, 45, 13)
view("hochparterre", -4, 1.7, 4, -3.3, 1.9, 0, 43, 22)
load(facade, {x = 0, index = 2}, {seed = 34}, 0)
view("kai", -2, 1.71, 10, 0, 7, 0, 44, 22)
if arg[4] == "timing" then return end

-- Keep the pane centred and at equal angular size as the camera moves away.
local file = path .. "/fenster-" .. tostring(clock.now()):gsub("%.", "") .. ".raw"
local function pane(detail, hour, z, dx, color, x)
    x = x or 0
    load(function(g)
        local k = Kit.new(g, {x = 0, y = 0, z = 0, kind = "house", seed = 143, facing = 1}, detail)
        k:panel(x, 1.64, 0, 1.82, 1.76, color or Materials.lit + 0x4b6979)
    end)
    frame(x + (dx or 0), 1.64, z, x, 1.64, 0, math.deg(2 * math.atan(1 / z)), hour)
    assert(window.screenshot(file))
    window.finish()
    local input = assert(io.open(file, "rb"))
    local pixels = input:read("*a")
    input:close()
    assert(os.remove(file))
    assert(#pixels == 4 * width * height, ("raw %d, expected %d"):format(#pixels, 4 * width * height))
    return pixels
end

local function difference(a, b)
    local sum, samples = 0, 0
    for y = math.floor(height * 0.15), math.floor(height * 0.85), 3 do
        for x = math.floor(width * 0.32), math.floor(width * 0.68), 3 do
            local i = 1 + 4 * (y * width + x)
            local r, g, blue = a:byte(i, i + 2)
            local u, v, w = b:byte(i, i + 2)
            sum = sum + math.abs(r - u) + math.abs(g - v) + math.abs(blue - w)
            samples = samples + 3
        end
    end
    return sum / samples
end

-- Sample the centre of a lit pane to distinguish warm and cool bulbs.
local function warmth(pixels)
    local balance = 0
    for y = height / 3, 2 * height / 3, 8 do
        for x = 3 * width / 8, 5 * width / 8, 8 do
            local i = 1 + 4 * (y * width + x)
            balance = balance + pixels:byte(i) - pixels:byte(i + 2)
        end
    end
    return balance
end

local day, night = pane(0, 13, 3), pane(0, 22, 3)
-- The skyline has plain glass.
local close = difference(night, pane(3, 22, 3))
local mid = difference(pane(0, 22, 26), pane(3, 22, 26))
local far = difference(pane(0, 22, 42), pane(3, 22, 42))
local switch = difference(pane(0, 22, 26), pane(2, 22, 26))
local dark = difference(night, pane(0, 22, 3, 0, Kit.glass))
local move = difference(pane(0, 22, 3, -0.56), pane(0, 22, 3, 0.56))
local unlit = difference(day, pane(0, 13, 3, 0, Kit.glass))
local cold = pane(0, 22, 3, 0, nil, -2.7)
local dayView = difference(day, pane(3, 13, 3))
-- A centre on a cell boundary used to select two rooms on the same pane.
local tiny = difference(pane(0, 22, 3, 0.12, nil, 0.49), pane(0, 22, 3, 0.12015, nil, 0.49))
print(("Mean RGB differences near %.2f mid %.2f far %.2f switch %.2f night %.2f day %.2f pan %.2f jitter %.3f")
    :format(close, mid, far, switch, dark, dayView, move, tiny))
assert(close > mid and mid > far and far > 0.1, "Rooms must fade out behind their curtains")
assert(switch == 0, "Panes change with the level of detail")
assert(dark > 10 and unlit < 0.1 and dayView > 2, "Broken room light or daylight")
assert(warmth(night) > 0 and warmth(cold) < 0, "Missing warm or cool apartments")
assert(move > 2 and tiny < 0.5, "Missing parallax or unstable pane")
print("PASS windows")
