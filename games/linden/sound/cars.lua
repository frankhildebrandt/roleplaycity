local abs, min, max = math.abs, math.min, math.max

-- An occupied car has three independent loops. Cross-fade idle, load and road noise with speed.
local function engine(bank, id, speed, model, gain, pan)
    local v = min(1, speed / 20)
    local blend = min(1, speed / 6)
    local tuning = 0.96 + 0.035 * (model - 1)
    local slot = 3 * id
    bank:loop(slot + 1, "cars", "idle", gain * 0.46 * (1 - blend), pan, tuning + v * 0.52)
    bank:loop(slot + 2, "cars", "engine", gain * blend * (0.32 + v * 0.24), pan, tuning * (0.80 + v * 0.73))
    bank:loop(slot + 3, "cars", "road", gain * 0.32 * v, pan, 0.77 + v * 0.49)
end

local function change(bus, car, track, gain, pan, speed)
    local now = bus.now
    if track.driver ~= car.driver then
        bus.bank:play("cars", "car", gain * 0.88, pan)
        if car.driver then
            bus.bank:play("cars", "start", gain * 0.58, pan, 0.94 + 0.025 * car.model)
            track.start = now
        end
        track.driver = car.driver
    end
    local dt = now - track.time
    if dt >= 0.12 then
        if car.driver and track.speed > 6 and now > track.cooldown and dt < 0.26 and
            track.speed - speed > dt * 6.4 then
            bus.bank:play("cars", "brake", gain * 0.38, pan)
            track.cooldown = now + 1.65
        end
        track.speed, track.time = speed, now
    end
end

return function(bus, vehicles)
    for _, car in ipairs(vehicles.list) do
        local id, speed = car.id, abs(car.speed)
        local gain, pan = bus:locate(car, 58)
        local track = bus.cars[id]
        if gain > 0 then
            if bus.listener.state.car == id then gain, pan = 0.82, 0
            elseif not bus.outside then gain = gain * 0.26 end
            if not track then
                track = {driver = car.driver, speed = speed, start = bus.now - 2, cooldown = bus.now, time = bus.now}
                bus.cars[id] = track
            end
            local wasRunning = track.driver
            change(bus, car, track, gain, pan, speed)
            if car.driver then
                local fade = min(1, max(0, bus.now - track.start - 0.58, speed / 4))
                engine(bus.bank, id, speed, car.model, gain * fade, pan)
            elseif wasRunning then
                engine(bus.bank, id, 0, car.model, 0, 0)
            end
        elseif track then
            engine(bus.bank, id, 0, car.model, 0, 0)
            bus.cars[id] = nil
        end
    end
end
