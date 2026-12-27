local Chassis = require("games.linden.vehicles.chassis")
local Interior = require("games.linden.vehicles.interior")
local Lights = require("games.linden.vehicles.lights")
local Wheels = require("games.linden.vehicles.wheels")
local body = require("games.linden.vehicles.body")
local parking = require("games.linden.vehicles.parking")
local plates = require("games.linden.vehicles.plates")
local slope = require("games.linden.vehicles.slope")

local function build(make, ...)
    local mesh = Geometry.new()
    make(mesh, ...)
    mesh:upload()
    return mesh
end

local function markings(g)
    for side = -1, 1, 2 do
        for endSign = -1, 1, 2 do
            g:box(side*1.11, 0, endSign*2.07, 0.074, 0.004, 0.55, 0xf1e9ce)
            g:box(side*0.88, 0, endSign*2.308, 0.386, 0.004, 0.074, 0xf1e9ce)
        end
    end
end

local function bays(fleet, renderer, eye, cache)
    for _, spot in ipairs(parking) do
        if not spot.marked and (eye.x-spot.x)^2 + (eye.z-spot.z)^2 < 40^2 then
            cache.lines = cache.lines or build(markings)
            local y = fleet.world:height(spot.x, spot.z)
            renderer:draw(cache.lines, spot.x, y + 0.018, spot.z, math.rad(spot.yaw), 0, 0)
        end
    end
end

local function draw(fleet, renderer, cache, car, level, shadow, distance2)
    local shapes = cache[level]
    shapes[car.model] = shapes[car.model] or build(body, car.model, level)
    local pitch, roll = slope(fleet, car)
    renderer:draw(shapes[car.model], car.x, car.y, car.z, car.yaw, pitch, roll)
    if car.driver and not shadow then
        local lamps = car.speed < 0 and "reverse" or "headlights"
        cache[lamps] = cache[lamps] or build(Lights.build, car.speed < 0)
        renderer:draw(cache[lamps], car.x, car.y, car.z, car.yaw, pitch, roll)
    end
    if level ~= 0 then return end
    if distance2 < 14^2 then
        cache.plates = cache.plates or {}
        cache.plates[car.id] = cache.plates[car.id] or build(plates, car.id)
        renderer:draw(cache.plates[car.id], car.x, car.y, car.z, car.yaw, pitch, roll)
    end
    if distance2 < 5^2 then
        cache.needle = cache.needle or build(Interior.needle)
        cache.hour = cache.hour or build(Interior.hour)
        local climate = fleet.world.environment
        Interior.gauges(renderer, cache, car, pitch, roll, climate and climate.stamp or 0)
    end
    cache.wheel = cache.wheel or build(Wheels.build)
    Wheels.draw(renderer, cache.wheel, car, pitch, roll)
    cache.steering = cache.steering or build(Interior.steering)
    local x, y, z = Chassis.mount(car, pitch, roll, Chassis.seatX, Chassis.steeringY, Chassis.steeringZ)
    renderer:draw(cache.steering, x, y, z, car.yaw, pitch + Chassis.rake, roll - car.steer * 0.85)
end

-- The detailed mesh is shared by paint, with one wheel mesh for the entire fleet.
return function(fleet, renderer, camera, shadow)
    fleet.meshes = fleet.meshes or {[0] = {}, [1] = {}, [2] = {}}
    local eye = camera.eye
    local sx, sz = math.sin(camera.yaw), -math.cos(camera.yaw)
    local nearest, range = nil, 25^2
    if not shadow and not camera.reflected then bays(fleet, renderer, eye, fleet.meshes) end
    for _, car in ipairs(fleet.list) do
        local dx, dz = car.x - eye.x, car.z - eye.z
        local d2 = dx*dx + dz*dz + (car.y - eye.y)^2
        if shadow or camera.reflected then
            if d2 < 12^2 then Lights.contacts(renderer, car, slope(fleet, car)) end
            if car.driver and d2 < range then nearest, range = car, d2 end
        end
        if shadow then
            if d2 < 52^2 then draw(fleet, renderer, fleet.meshes, car, 1, true) end
        elseif d2 < 84^2 and (camera.overview or dx*sx + dz*sz > -3) then
            local level = d2 > 53^2 and 2 or (camera.reflected or d2 > 25^2) and 1 or 0
            draw(fleet, renderer, fleet.meshes, car, level, false, d2)
        end
    end
    if nearest then Lights.road(renderer, fleet.world, nearest) end
end
