local Materials = require("games.linden.scenery.materials")
local Zones = require("games.linden.vehicles.damage.zones")
local Glow = require("games.linden.vehicles.coachwork.glow")
local Lenses = {}
local stop, amber, white = Materials.signal + 0xff2414, Materials.signal + 0xff8412, 0x01fffbde

-- What the lenses of an occupied vehicle show at this moment. The ignition takes the headlights with it. The key names the mesh that they share.
function Lenses.read(car, lit)
    local sides = car.spec.cycle and {-1, 1} or Zones.lamps(car.dents or 0, Zones.rear)
    local signal = lit and car.signal or 0
    local key = (car.speed < 0 and 1 or 0) + (car.braking and 2 or 0) + 4 * signal + (#sides == 2 and 0 or 16)
        + (car.off and 32 or 0)
    return {reverse = car.speed < 0, off = car.off, braking = car.braking, signal = signal, rear = sides, key = key}
end

local function blinks(signal, side)
    return side < 0 and signal % 2 == 1 or side > 0 and signal >= 2
end

-- The indicators of the chosen sides at one place of the vehicle. Place and size follow the lens underneath.
function Lenses.turn(g, lens, signal, sides)
    local x, y, z, w, h = unpack(lens)
    for _, side in ipairs(sides) do
        if blinks(signal, side) then g:box(side*x, y, z, w, h, 0.006, amber) end
    end
end

local function coached(g, spec, sign, signal, sides)
    for _, side in ipairs(sides) do
        if blinks(signal, side) then Glow.indicator(g, spec, sign, side, amber) end
    end
end

local function headlamp(g, spec, side)
    if spec.coach or spec.cab then return Glow.head(g, spec.cab or spec, side) end
    local x, y, z = side*spec.lightX, spec.lightY, spec.lightZ - 0.002
    g:box(x,y,z, 0.18,0.052,0.004,0x18fff2d6)
    g:box(x,y+0.014,z-0.003, 0.156,0.009,0.003,0x01fffdf0)
end

local function tail(g, spec, side, state)
    local x, y, z = side*spec.tailX, spec.tailY, spec.tailZ + 0.002
    local color = state.braking and stop or 0x18781913
    if spec.coach then return Glow.tail(g, spec, side, color, state.reverse and white) end
    g:box(x,y,z, 0.16,0.06,0.004, color)
    if state.reverse then g:box(x,y-0.017,z+0.003, 0.13,0.021,0.004, white) end
end

-- Only occupied vehicles light their lenses. A dented tail keeps the lamps of one side.
function Lenses.build(g, spec, state)
    if spec.cycle then
        spec.lights(g, state.braking and stop)
    else
        if not state.off then for side = -1, 1, 2 do headlamp(g, spec, side) end end
        for _, side in ipairs(state.rear) do tail(g, spec, side, state) end
    end
    if state.braking and spec.third then
        local y, z, w, h = unpack(spec.third)
        g:box(0, y, z, w, h, 0.006, stop)
    end
    for _, lens in ipairs(spec.indicators or {}) do
        local sides = lens[3] < 0 and {-1, 1} or state.rear
        if spec.coach or spec.cab and lens[3] < 0 then
            coached(g, spec.cab or spec, lens[3] < 0 and -1 or 1, state.signal, sides)
        else Lenses.turn(g, lens, state.signal, sides) end
    end
end

return Lenses
