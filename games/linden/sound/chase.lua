local backfire = require("games.linden.vehicles.backfire")
local Power = require("games.linden.vehicles.power")
local Setup = require("games.linden.vehicles.dynamics.setup")
local Slide = require("games.linden.vehicles.slide")
local Underfoot = require("games.linden.island.underfoot")
local abs, max, min = math.abs, math.max, math.min
local turbo, bottle, tyres = 37, 38, 38      -- slots of the mixer behind the engines
local Chase = {}

function Chase.parts(car)
    return not car.spec.cycle and Setup.read(car).parts or nil
end

-- A hard stop within one update is a collision, no brake does that. A car that rolls over is heard with every new
-- dent, however far it still slides.
local function crash(bus, car, track, gain, pan)
    local dt, speed = bus.now - (track.heard or bus.now), abs(car.speed)
    local lost = (track.pace or speed) - speed
    if car.tumbling then lost = max(lost, 60 * (car.damage - (track.wear or car.damage))) end
    track.heard, track.pace, track.wear = bus.now, speed, car.damage
    if dt > 0 and dt < 0.26 and lost > (car.tumbling and 0.5 or max(2, 22 * dt)) and bus.now > (track.dented or 0) then
        bus.bank:play("cars", "crash", gain * min(1, 0.25 + lost / 14), pan, 1.18 - min(0.4, lost / 45))
        track.dented = bus.now + 0.3
    end
end

-- The turbo whistles with its pressure and lets it off when the driver lifts the foot.
local function charger(bus, car, track, parts, gain, pan)
    local boost, p = parts.boost > 0 and car.boost or 0, Power.spec(car)
    local turns = min(1, (car.rpm or 0) / p.redline)
    bus.bank:loop(turbo, "cars", "turbo", gain * 0.16 * boost * turns, pan, 0.55 + 0.35 * boost + 0.75 * turns)
    if parts.lag > 0 and (track.boost or 0) - boost > 0.1 and track.boost > 0.5 and bus.now > (track.vented or 0) then
        bus.bank:play("cars", "vent", gain * 0.42 * track.boost, pan, 1.1 - 0.2 * parts.lag)
        track.vented = bus.now + 0.9
    end
    track.boost = boost
end

local function squeal(bus, car, slot, gain, pan)
    local slide = Slide.amount(car)
    local loud = 0
    if slide > 0.05 and not Underfoot.soft(car.x, car.z, car.y) then
        loud = 0.62 * slide * (1 - 0.7 * min(1, bus.weather[4] / 0.5))
    end
    bus.bank:loop(slot, "cars", "squeal", gain * loud, pan, 0.84 + 0.12 * slide + 0.2 * min(1, abs(car.speed) / 45))
end

-- What a chase adds to the engines. Every car keeps the place it has among them.
function Chase.play(bus, tracks, count)
    local own, burning
    for i = 1, count do
        local track = tracks[i]
        local car, gain, pan = track.car, track.gain, track.pan
        local parts = Chase.parts(car)
        crash(bus, car, track, gain, pan)
        squeal(bus, car, tyres + i, gain, pan)
        if parts and Power.spec(car).idle > 0 then
            if backfire(track, car) then bus.bank:play("cars", "pop", gain * 0.7, pan, 0.9 + 0.25 * math.random()) end
            if bus.listener.state.car == car.id then own = true charger(bus, car, track, parts, gain, pan) end
        end
        if car.burning and not burning then burning = track end
    end
    for i = count + 1, bus.squealCount or 0 do bus.bank:loop(tyres + i, "cars", "squeal", 0) end
    bus.squealCount = count
    if not own then bus.bank:loop(turbo, "cars", "turbo", 0) end
    bus.bank:loop(bottle, "cars", "nitro", burning and 0.42 * burning.gain or 0, burning and burning.pan)
end

return Chase
