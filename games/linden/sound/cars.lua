local Blinkers = require("games.linden.vehicles.blinkers")
local Chase = require("games.linden.sound.chase")
local Doors = require("games.linden.vehicles.doors")
local Power = require("games.linden.vehicles.power")
local Toppled = require("games.linden.scenery.toppled")
local abs, min, max = math.abs, math.min, math.max

-- Engine pitch follows the shaft through shifts. Road noise stays coupled to wheel speed.
local function engine(bank, id, car, gain, pan)
    local p, speed = Power.spec(car), abs(car.speed)
    local v, blend = min(1, speed / 20), min(1, speed / 6)
    local tuning = car.spec.cycle and 1.18 or car.spec.height > 2 and 0.86 or 0.96 + 0.035 * (car.model - 1)
    local rpm = max(0, ((car.rpm or 0) - p.idle) / (p.redline - p.idle))
    local slot, parts = 3 * id, Chase.parts(car)
    local power = gain * (1 + (parts and parts.loud or 0))
    if p.kind == "pedal" or Power.silent(car) or car.damage == 1 then power = 0 end
    if p.kind == "electric" then
        bank:loop(slot + 1, "cars", "idle", 0, pan)
        bank:loop(slot + 2, "cars", "electric", power * min(1, speed / 3) * 0.17, pan, 0.59 + rpm * 1.34)
    else
        bank:loop(slot + 1, "cars", "idle", power * 0.46 * (1 - blend), pan, tuning + rpm * 0.38)
        bank:loop(slot + 2, "cars", "engine", power * blend * (0.32 + rpm * 0.24), pan, tuning * (0.77 + rpm * 0.90))
    end
    bank:loop(slot + 3, "cars", "road", gain * 0.32 * v, pan, 0.77 + v * 0.49)
end

-- The latch when a door opens, the thud when it falls shut and the bang when it is torn off.
local function doors(bus, car, track, gain, pan)
    local now, last = car.doors or 0, track.doors or car.doors or 0
    track.doors = now
    if now == last then return end
    for id = 1, #Doors.of(car.spec) do
        local before, after = Doors.read({doors = last}, id), Doors.read(car, id)
        if before ~= after then
            if after == Doors.open then bus.bank:play("cars", "car", gain * 0.45, pan, 1.32)
            elseif after == Doors.gone then bus.bank:play("cars", "crash", gain * 0.5, pan, 1.35)
            elseif before == Doors.open and after == Doors.shut then bus.bank:play("cars", "car", gain * 0.88, pan) end
        end
    end
end

local function change(bus, car, track, gain, pan, speed, quiet)
    local now = bus.now
    local running = car.driver ~= nil and not car.off
    if track.running ~= running then
        if running and not quiet then
            bus.bank:play("cars", "start", gain * 0.58, pan, 0.94 + 0.025 * car.model)
            track.start = now
        end
        track.running = running
    end
    if (track.locked or false) ~= (car.locked or false) then
        bus.bank:play("cars", "tap", gain * 0.7, pan, car.locked and 0.8 or 1.05)
        track.locked = car.locked
    end
    local dt = now - track.time
    if dt >= 0.12 then
        if car.driver and not car.spec.crank and track.speed > 6 and now > track.cooldown and dt < 0.26 and
            track.speed - speed > dt * 6.4 then
            bus.bank:play("cars", "brake", gain * 0.38, pan)
            track.cooldown = now + 1.65
        end
        track.speed, track.time = speed, now
    end
end

-- The relay ticks in the own vehicle whenever its indicators change.
local function relay(bus, vehicles)
    local car = vehicles.list[bus.listener.state.car]
    local lit = car and (car.signal or 0) > 0 and Blinkers.lit(vehicles.world.environment)
    if lit ~= bus.relay and car and car.signal ~= 0 then
        bus.bank:play("cars", "tap", 0.16, 0, lit and 1.6 or 1.3)
    end
    bus.relay = lit
end

-- Sheet metal and splinters when a car sweeps something off the pavement. The heavier it is, the deeper it sounds.
local function clatter(bus, world)
    Toppled.noise(world, function(place, mass)
        local gain, pan = bus:locate(place, 58)
        if gain > 0 then bus.bank:play("cars", "crash", gain * 0.42, pan, 1.55 - min(0.5, mass / 300)) end
    end)
end

local hornSlot = 49       -- of the mixer, behind the tyres of all engines

-- The horns of the closest ambulance carry much farther than its engine.
local function horns(bus, vehicles)
    local loudest, side = 0, 0
    for _, car in pairs(vehicles.list) do
        if car.horn == 2 then
            local gain, pan = bus:locate(car, 190)
            if bus.listener.state.car == car.id then gain, pan = 0.5, 0
            elseif not bus.outside then gain = gain * 0.4 end
            if gain > loudest then loudest, side = gain, pan end
        end
    end
    bus.bank:loop(hornSlot, "cars", "horn", loudest * 0.6, side)
end

return function(bus, vehicles)
    relay(bus, vehicles)
    horns(bus, vehicles)
    clatter(bus, vehicles.world)
    -- Keep eleven three-loop voices, even when every demonstration bay is occupied.
    local audible = {}
    for _, car in pairs(vehicles.list) do
        local id, speed = car.id, abs(car.speed)
        local gain, pan = bus:locate(car, 58)
        local track = bus.cars[id]
        if gain > 0 then
            if bus.listener.state.car == id then gain, pan = 0.82, 0
            elseif not bus.outside then gain = gain * 0.26 end
            if not track then
                track = {running = car.driver ~= nil and not car.off, locked = car.locked, speed = speed, start = bus.now - 2, cooldown = bus.now, time = bus.now}
                bus.cars[id] = track
            end
            local quiet = Power.spec(car).idle == 0 or Power.silent(car) or car.damage == 1
            change(bus, car, track, gain, pan, speed, quiet)
            doors(bus, car, track, gain, pan)
            if car.driver then
                track.priority = bus.listener.state.car == id and 2 or gain
                track.pan, track.gain, track.car = pan, gain, car
                audible[#audible+1] = track
            end
        elseif track then
            bus.cars[id] = nil
        end
    end
    if #audible > 11 then
        table.sort(audible, function(a, b) return a.priority > b.priority end)
    end
    local count = min(11, #audible)
    for i = 1, count do
        local track = audible[i]
        local car = track.car
        local speed = abs(car.speed)
        local fade = min(1, max(0, bus.now - track.start - 0.58, speed / 4))
        engine(bus.bank, i, car, track.gain * fade, track.pan)
    end
    for i = count+1, bus.motorCount or 0 do
        for offset, name in ipairs({"idle", "engine", "road"}) do bus.bank:loop(3*i + offset, "cars", name, 0, 0) end
    end
    bus.motorCount = count
    Chase.play(bus, audible, count)
end
