local models = require("games.linden.vehicles.convertibles")
local Interior = require("games.linden.vehicles.interior")
local Custom = require("games.linden.vehicles.custom")
local Environment = require("games.linden.environment")
window.open(1050, 670, "Lindenholm · Cabrios", true)
require("tests.render_scenes").resize(1050, 670)
assert(not window.visible())
local renderer = Renderer.new(1536, require("engine.client.shader"))
local car = {x = 0, y = 0, z = 0, yaw = 0}

local function make(build, ...)
    local g = Geometry.new()
    build(g, ...)
    g:upload()
    return g
end

local ground = make(function(g)
    g:box(0,-0.05,0, 100,0.1,100,0x959b9e)
end)
local steering = make(Interior.steering)

local function views(name, kind, spec)
    local wheel = make(Custom.wheel, Custom.rim(kind, 1), spec.radius, 0)
    local climate = Environment.preview(13)
    local cache, level = {}, tonumber(arg[3]) or 0
    local shell = make(function(g)
        spec.build(g, level)
        if g.smooth then g:smooth(spec.smooth or 32) end
        if arg[4] then spec.decal(g, level, 0xffdc83) end
        if level == 0 and Interior.dials then Interior.dials(g, spec) end
        for _, z in ipairs({spec.frontZ-0.002, spec.rearZ+0.002}) do
            g:box(0,spec.plateY,z, 0.52,0.116,0.004,0xf5ebd7)
        end
    end)

    local function draw(t)
        renderer:draw(ground, 0, 0, 0, 0, 0, 0)
        renderer:draw(shell, 0, 0, 0, 0, 0, 0)
        spec.roof(renderer, cache, car, 0, 0, level, t)
        renderer:draw(steering, spec.seatX, spec.seatY+0.955, spec.seatZ-0.45, 0, -0.35, 0)
        for side = -1, 1, 2 do
            for axle = -1, 1, 2 do
                renderer:draw(wheel, side*spec.track, spec.radius, axle*spec.axle, side < 0 and math.pi or 0, 0, 0)
            end
        end
    end

    local function capture(view, t, x, y, z, tx, ty, tz, fov)
        local sun, light = climate.sun, climate.light
        window.begin()
        renderer:atmosphere(sun[1], sun[2], sun[3], climate.lamps, unpack(climate.weather))
        renderer:illuminate(x, y, z)
        renderer:beginShadow(0, 0, light[1], light[2], light[3], 12, 4)
        draw(t)
        renderer:endShadow()
        renderer:begin(x, y, z, tx, ty, tz, fov, 0x6ab2de, 0xf6e8d0, 0, 7000)
        draw(t)
        renderer:finish()
        assert(window.screenshot("build/" .. name .. "-" .. view .. ".png"))
        window.finish()
    end

    capture("front", 1, -3.72,1.88,-4.75, 0,0.717,-0.21, 29)
    capture("rear", 0, 3.9,1.66,4.87, 0,0.774,0.18, 28)
    capture("open", 1, -2.94,3.83,4.53, 0,0.665,0.1, 32)
    capture("closed", 0, -6.73,1.1,0, 0,0.77,0, 29)
    capture("fold", 0.43, -6.73,1.1,0, 0,0.89,0, 29)
    capture("side", 1, -6.73,1.1,0, 0,0.77,0, 29)
    capture("cockpit", 0, spec.seatX,spec.seatY+1.28,spec.seatZ, spec.seatX,1.012,-1.5, 68)
    capture("cabin", 1, 0,4.22,0.68, 0,0.61,-0.092, 34)
    climate = Environment.preview(17.25)
    capture("west", 0, -4.02,1.52,4.41, 0,0.789,0.18, 30)
    capture("wing", 1, -2.467,1.213,-3.165, -0.37,0.68,-1.323, 33)
    local distance = ({8, 26, 54})[level+1]
    capture("distance", 0, -0.7*distance,1.7,-0.714*distance, 0,0.77,0, 52)
end

views("roadster", 10, models.roadster)
views("cabrio", 11, models.cabrio)
print("PASS convertible graphics")
