local Chassis = require("games.linden.vehicles.chassis")
local Interior = require("games.linden.vehicles.interior")
local Lenses = require("games.linden.vehicles.lenses")
local Lights = require("games.linden.vehicles.lights")
local Wheels = require("games.linden.vehicles.wheels")
local Moisture = require("games.linden.vehicles.moisture")
local Snowy = require("games.linden.vehicles.snowy")
local Wipers = require("games.linden.vehicles.wipers")
local body = require("games.linden.vehicles.body")
local parking = require("games.linden.vehicles.parking")
local plates = require("games.linden.vehicles.plates")
local slope = require("games.linden.vehicles.slope")

local Parts = require("games.linden.vehicles.articulation")
local Custom = require("games.linden.vehicles.custom")
local Materials = require("games.linden.scenery.materials")
local models = require("games.linden.vehicles.catalog")
local palette = require("games.linden.palette").palette
local build = Parts.mesh
local near2 = 25^2

local function markings(g, spec)
    local u, v = spec.halfWidth+0.075, spec.halfLength+0.268
    local reach = spec.cycle and 0.13 or 0.386
    for side = -1, 1, 2 do
        for endSign = -1, 1, 2 do
            g:box(side*u, 0, endSign*(v-0.238), 0.074, 0.004, 0.55, 0xf1e9ce)
            g:box(side*(u-0.037-reach/2), 0, endSign*v, reach, 0.004, 0.074, 0xf1e9ce)
        end
    end
end

local function bays(fleet, renderer, eye, cache)
    for _, spot in ipairs(parking) do
        if not spot.marked and (eye.x-spot.x)^2 + (eye.z-spot.z)^2 < 40^2 then
            local spec = models[spot.kind or 1]
            cache.lines[spec] = cache.lines[spec] or build(markings, spec)
            local y = fleet.world:height(spot.x, spot.z)
            renderer:draw(cache.lines[spec], spot.x, y + 0.018, spot.z, math.rad(spot.yaw), 0, 0)
        end
    end
end

local function shell(g, car, level, fit, paint, accent, trim, separate)
    local spec = car.spec
    if spec == Chassis then
        body(g, car.model, level, paint, accent, true)
    else
        spec.build(g, level, paint, accent, car.display)
    end
    if g.smooth and level < 2 then g:smooth(spec.smooth or 32) end
    if spec.cycle then return end
    if level ~= 0 and not separate then Wheels.fixed(g, level == 2, spec, trim) end
    if level == 0 and spec ~= Chassis then Interior.dials(g, spec) end
    if level == 0 then Wipers.fit(g) end
    Custom.finish(g, spec, level, fit.wrap+1, fit.service+1, trim or 0xe7dcb7)
end

-- Keep factory paint meshes shared. Retain at most one set of preview meshes per test vehicle.
local function meshes(cache, car, fit)
    if car.code == "000000" then
        local key = car.display or car.kind * 4 + car.model
        cache.custom[car] = nil
        cache.stock[key] = cache.stock[key] or {}
        return cache.stock[key]
    end
    local entry = cache.custom[car]
    if not entry or entry.fit ~= fit then
        entry = {fit = fit}
        cache.custom[car] = entry
    end
    return entry
end

-- Factory colours of the first car stay with its body.
local function lacquer(color)
    return color and Materials.lacquer + color
end

-- Water and dirt belong to the outside of a vehicle. Wheels turn, so nothing runs down on them.
local function weather(renderer, look, spinning)
    if look then renderer:weathered(look.wet, look.dirt, spinning and -1 or look.speed) end
end

local function dry(renderer, look)
    if look then renderer:weathered(0, 0, 0) end
end

-- Below zero the water tells how much of the snow has gone. Without rain and dirt on the body, dirt below zero leaves
-- the drops to the panes.
local function condition(fleet, car, grime)
    local climate = fleet.world.environment
    local snow = climate and (climate.snow or 0) > 0
    local clock, count = Wipers.advance(fleet.world, car)
    local speed = math.min(0.99, math.abs(car.speed) / 14)
    return {wet = snow and -Snowy.bare(fleet.world, car) or Moisture.advance(fleet.world, car),
            dirt = grime and car.dirt or -1, wipers = clock,
            speed = car.spec.cycle and -0.5 or Wipers.packed(clock, count) + speed}
end

local function draw(fleet, renderer, cache, car, level, shadow, distance2, look)
    local fit, spec = car.fit, car.spec
    local parts = meshes(cache, car, fit)
    local stock = car.display or spec
    local paint, accent = lacquer(palette[fit.paint] or stock.paint), lacquer(palette[fit.accent] or stock.accent)
    local trim = palette[fit.trim]
    local separate = level == 1 and not spec.cycle and car.suspension and distance2 <= near2
    local key = separate and "sprung" or level
    local lod = parts[key]
    if not lod then
        lod = {hull = build(shell, car, level, fit, paint, accent, trim, separate)}
        parts[key] = lod
    end
    local pitch, roll = slope(fleet, car)
    local height = Chassis.bodyY(car)
    weather(renderer, look)
    renderer:draw(lod.hull, car.x, height, car.z, car.yaw, pitch, roll)
    if fleet.drawDamage then fleet.drawDamage(renderer, car, pitch, roll, level, shadow) end
    if spec.roof then spec.roof(renderer, lod, car, pitch, roll, level, car.roof, paint, palette[fit.accent]) end
    dry(renderer, look)
    local lamps = car.driver and not shadow and Lenses.read(car, fleet.lit)
    if lamps then
        local lenses = cache.lenses[spec] or {}
        cache.lenses[spec] = lenses
        lenses[lamps.key] = lenses[lamps.key] or build(Lenses.build, spec, lamps)
        renderer:draw(lenses[lamps.key], car.x, height, car.z, car.yaw, pitch, roll)
        if fit.service == 1 and spec.roofY and level < 2 then
            local phase = math.floor(clock.now()*4) % 2 + 1
            parts.beams = parts.beams or {}
            local beams = parts.beams
            beams[phase] = beams[phase] or build(Custom.beacons, spec, phase)
            renderer:draw(beams[phase], car.x, height, car.z, car.yaw, pitch, roll)
        end
    end
    weather(renderer, look, true)
    if spec.cycle then
        Parts.cycle(renderer, lod, car, pitch, roll, level, paint, accent, lamps and lamps.signal)
    elseif separate then
        Parts.wheels(renderer, lod, car, pitch, roll, level, trim or 0xc3cecf)
    end
    dry(renderer, look)
    if spec.cycle or separate then return end
    if level ~= 0 then return end
    if distance2 < 14^2 then
        cache.plates = cache.plates or {}
        cache.plates[car.id] = cache.plates[car.id] or build(plates, car.id, spec)
        renderer:draw(cache.plates[car.id], car.x, height, car.z, car.yaw, pitch, roll)
        Wipers.draw(renderer, parts, lod.hull, car, pitch, roll, look and look.wipers or Wipers.longest)
    end
    if distance2 < 5^2 then
        cache.needle = cache.needle or build(Interior.needle)
        cache.hour = cache.hour or build(Interior.hour)
        local climate = fleet.world.environment
        Interior.gauges(renderer, cache, car, pitch, roll, climate and climate.stamp or 0)
    end
    weather(renderer, look, true)
    if spec == Chassis and fit.rim == 0 and fit.trim == 0 then
        cache.wheel = cache.wheel or build(Wheels.build)
        Wheels.draw(renderer, cache.wheel, car, pitch, roll)
    else
        Parts.wheels(renderer, lod, car, pitch, roll, level, trim or 0xc3cecf)
    end
    dry(renderer, look)
    cache.steering = cache.steering or build(Interior.steering)
    local x, y, z = Chassis.mount(car, pitch, roll, spec.seatX, spec.seatY+0.955, spec.seatZ-0.45)
    renderer:draw(cache.steering, x, y, z, car.yaw, pitch + Chassis.rake, roll - car.steer * 0.85)
end

-- Only the main view owns the previous level. Mirrors and previews cannot switch it.
local function detail(meshes, car, camera, distance2)
    if camera.reflected then return distance2 > 53^2 and 2 or 1 end
    local previous = not camera.overview and meshes.levels[car.id]
    local close = previous == 0 and 28 or 25
    local middle = previous and previous <= 1 and 58 or 53
    local level = distance2 > middle^2 and 2 or distance2 > close^2 and 1 or 0
    if not camera.overview then meshes.levels[car.id] = level end
    return level
end

-- Cull by the chassis extent so the long bus remains visible from the driver’s seat.
return function(fleet, renderer, camera, shadow, lod, grime)
    fleet.meshes = fleet.meshes or {stock = {}, custom = {}, lines = {}, lenses = {}}
    fleet.meshes.levels = fleet.meshes.levels or {}
    local eye = camera.eye
    local sx, sz = math.sin(camera.yaw), -math.cos(camera.yaw)
    if not fleet.studio and not shadow and not camera.reflected then bays(fleet, renderer, eye, fleet.meshes) end
    for _, car in pairs(fleet.list) do
        local dx, dz = car.x - eye.x, car.z - eye.z
        local d2 = dx*dx + dz*dz + (Chassis.bodyY(car) - eye.y)^2
        if (shadow or camera.reflected) and not camera.lamp and d2 < 12^2 then
            Lights.contacts(renderer, car, slope(fleet, car))
        end
        if fleet.studio then
            draw(fleet, renderer, fleet.meshes, car, 0, shadow, 0)
        elseif shadow then
            if d2 < 52^2 then draw(fleet, renderer, fleet.meshes, car, 1, true, d2) end
        elseif d2 < 84^2 and (camera.overview or dx*sx + dz*sz > -car.spec.extent - 0.8) then
            local scaled = d2 / (lod or 1)^2
            local level = detail(fleet.meshes, car, camera, scaled)
            draw(fleet, renderer, fleet.meshes, car, level, false, scaled, condition(fleet, car, grime))
        end
    end
end
