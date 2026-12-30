local Cells = require("games.linden.environment.cells")
local Chassis = require("games.linden.vehicles.chassis")
local Glass = require("games.linden.vehicles.glass")
local shelter = require("games.linden.vehicles.shelter")
-- Two blades turn side by side and clear most of a windscreen. They run while someone drives through rain. Every beat
-- starts on the shared clock, so all players see the same sweep. shaders/pane_rain.glsl repeats the angles.
local Wipers = {period = 1.6, parked = 0.03, sweep = 1.70, drizzle = 0.06, longest = 9}
local carbon, rubber = 0x142127, 0x0e1619
local screens = setmetatable({}, {__mode = "k"})

-- The left pivot, the lean of the pane, the way to the other pivot and the reach of a blade.
local function layout(low, high)
    local rise, back = high[2] - low[2], high[3] - low[3]
    local half, lean = math.min(low[1], high[1]), math.atan2(back, rise)
    local spacing = 0.80 * half
    return {x = -0.74 * half, y = low[2] + 0.03 * math.cos(lean), z = low[3] + 0.03 * math.sin(lean),
            lean = lean, spacing = spacing, reach = math.min(0.90 * math.sqrt(rise^2 + back^2), spacing)}
end

-- Remember the windscreen of a finished body and mark it for the shader.
function Wipers.fit(g)
    local front = Glass.front(g)
    if not front then return end
    local s = layout(front[1], front[2])
    screens[g] = s
    g:windscreen(s.x, s.y, s.z, s.lean, s.spacing, s.reach)
end

local function blade(g, reach)
    g:box(0, 0, -0.014, 0.034, 0.034, 0.026, carbon)
    g:box(0.30 * reach, 0, -0.018, 0.60 * reach, 0.013, 0.008, carbon)
    g:box(0.59 * reach, 0, -0.008, 0.82 * reach, 0.008, 0.012, rubber)
end

local function needed(world, car)
    local climate = world.environment
    return car.driver and climate and climate.weather and not shelter(world, car)
        and Cells.at(climate, car.x, car.z)[2] > Wipers.drizzle or false
end

-- Seconds on the clock of the wipers: the first sweep over a wet pane counts from zero, each later one from one period
-- and the rest after the last one from two. The second value numbers the sweeps from 0 to 3.
function Wipers.advance(world, car)
    local seconds = world.environment and world.environment.seconds or 0
    local beat = seconds / Wipers.period + (car.id or 0) % 4 / 4
    local slot = math.floor(beat)
    local now, state = (beat - slot) * Wipers.period, car.wipers
    if not state then
        state = {slot = slot, running = needed(world, car), last = slot - 9}
        car.wipers = state
    elseif slot ~= state.slot then
        local before = state.running
        state.slot, state.running = slot, needed(world, car)
        state.first = state.running and not before
    end
    if state.running then
        state.last = slot
        return (state.first and 0 or Wipers.period) + now, slot % 4
    end
    return math.min((1 + slot - state.last) * Wipers.period + now, Wipers.longest), state.last % 4
end

-- Pack clock and number in whole thousandths, which leaves the fraction to the speed.
function Wipers.packed(clock, count)
    return 1 + 10000 * count + math.floor(1000 * clock)
end

function Wipers.angle(clock)
    if clock >= 2 * Wipers.period then return Wipers.parked end
    return Wipers.parked + Wipers.sweep * (0.5 - 0.5 * math.cos(2 * math.pi * clock / Wipers.period))
end

-- A blade turns in the plane of its windscreen.
function Wipers.draw(renderer, cache, hull, car, pitch, roll, clock)
    local s = screens[hull]
    if not s then return end
    if not cache.blade then
        cache.blade = Geometry.new()
        blade(cache.blade, s.reach)
        cache.blade:upload()
    end
    for i = 0, 1 do
        local x, y, z = Chassis.mount(car, pitch, roll, s.x + i * s.spacing, s.y, s.z)
        renderer:draw(cache.blade, x, y, z, car.yaw, pitch + s.lean, roll + Wipers.angle(clock))
    end
end

return Wipers
