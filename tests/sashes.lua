-- Painted window frames stay visible from 20 to 200 metres. They keep their share of the picture, do not change with the
-- level of detail and stay calm while the camera turns within a pixel.
local shader = require("engine.client.shader")
local Kit = require("games.linden.scenery.buildings.kit")
local Materials = require("games.linden.scenery.materials")
local Picture = require("tests.picture")
window.open(640, 400, "Sash test", true)
window.limit(0)
local renderer = Renderer.new(256, shader)

-- A wall full of windows in the colour of their frames, so its own edges do not count. Without the frame the glass fills
-- the same opening.
local function wall(detail, framed)
    local geometry = Geometry.new()
    local kit = Kit.new(geometry, {x = 0, y = 0, z = 0, kind = "house", seed = 3, facing = 1}, detail)
    geometry:box(0, 0, -0.5, 80, 60, 1, Kit.frame)
    for i = -14, 14 do
        for j = -8, 8 do
            local w, h, color = 1.65, 1.55, Kit.glass
            if framed then
                kit:framed(2.7 * i, 2.9 * j, 0.06, w, h, color)
            else
                kit:panel(2.7 * i, 2.9 * j, 0.06, w + 2 * Materials.casing, h + 2 * Materials.casing, color)
            end
        end
    end
    geometry:upload()
    return geometry
end

-- A camera with the usual field of view, turned by a share of a pixel.
local function shot(geometry, distance, turn, night)
    local pixel = 2 * math.tan(math.rad(29)) / 1000
    window.begin()
    renderer:atmosphere(0.3, night and -0.6 or 0.5, 0.8, 0, 0, 0, 0, 0)
    renderer:beginShadow(0, 0, 0.3, 0.5, 0.8, 40)
    renderer:endShadow()
    local width, height = window.renderSize()
    local fov = 2 * math.deg(math.atan(0.5 * height * pixel))
    renderer:begin(0, 1.1, distance, distance * pixel * turn, 1.1 + 0.6 * distance * pixel * turn, 0, fov, 0x4888ba,
                   0xeecf8a, 0, 7000)
    renderer:draw(geometry, 0, 0, 0, 0, 0, 0)
    renderer:finish()
    return Picture.take()
end

-- Look at the middle of the picture, which the wall fills even from 200 metres.
local function each(picture, visit)
    for y = math.floor(0.25 * picture.height), math.floor(0.75 * picture.height) do
        for x = math.floor(0.25 * picture.width), math.floor(0.75 * picture.width) do
            local r, g, b = picture.pixels:byte(4 * (y * picture.width + x) + 1, 4 * (y * picture.width + x) + 3)
            visit(r + g + b, y * picture.width + x)
        end
    end
end

local function mean(picture)
    local sum, count = 0, 0
    each(picture, function(light) sum, count = sum + light, count + 1 end)
    return sum / count
end

local function largest(first, second)
    local lights, change = {}, 0
    each(first, function(light, at) lights[at] = light end)
    each(second, function(light, at) change = math.max(change, math.abs(light - lights[at])) end)
    return change
end

local near, middle, distant, plain = wall(0, true), wall(1, true), wall(2, true), wall(2, false)
local gains = {}
for i, distance in ipairs({20, 40, 80, 200}) do
    local picture = shot(middle, distance, 0)
    gains[i] = mean(picture) - mean(shot(plain, distance, 0))
    local change = math.max(largest(picture, shot(near, distance, 0)), largest(picture, shot(distant, distance, 0)))
    local jitter, last = 0, picture
    for step = 1, 8 do
        local now = shot(distant, distance, step / 8)
        jitter, last = math.max(jitter, largest(last, now)), now
    end
    print(("sashes %3d m: frames add %.1f, levels differ by %d, an eighth of a pixel by %d of 765"):format(
        distance, gains[i], change, jitter))
    assert(gains[i] > 25, "The frames are missing")
    assert(change == 0, "The levels of detail show different windows")
    assert(jitter < 200, "The frames flicker")
end
assert(math.min(unpack(gains)) > 0.7 * math.max(unpack(gains)), "The frames lose their weight with the distance")

local dark = mean(shot(distant, 80, 0, true))
print(("sashes at night: %.1f, by day %.1f"):format(dark, mean(shot(distant, 80, 0))))
assert(dark < 0.5 * mean(shot(distant, 80, 0)), "The frames glow at night")
print("PASS sashes")
