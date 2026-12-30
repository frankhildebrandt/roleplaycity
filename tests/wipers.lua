-- The wipers run while somebody drives through rain. Every client shows the same sweep, whenever it saw the car first.
local Wipers = require("games.linden.vehicles.wipers")
local Terrain = require("games.linden.island.terrain")
local models = require("games.linden.vehicles.catalog")
local cell = {shops = {}, solids = {}}
local climate = {seconds = 0, weather = {1, 1, 0, 1}}
local world = {grid = {at = function() return cell end}, open = {}, environment = climate,
               height = function(_, x, z) return Terrain.height(x, z) end}

local function car(id, driver)
    return {id = id, x = 0, z = 0, y = Terrain.height(0, 0), driver = driver}
end

-- Advance a car in steps of a tenth of a second. Returns how far its blades turned and the last clock.
local function watch(it, seconds)
    local highest, clock = 0, nil
    for _ = 1, 10 * seconds do
        climate.seconds = climate.seconds + 0.1
        clock = Wipers.advance(world, it)
        highest = math.max(highest, Wipers.angle(clock))
    end
    return highest, clock
end

local parked, driven = car(1), car(1, 7)
assert(watch(parked, 5) == Wipers.parked, "Wipers of an empty car move")
assert(watch(driven, 5) > Wipers.parked + 0.95 * Wipers.sweep)
local late = car(1, 8)
local a, first = Wipers.advance(world, driven)
local b, second = Wipers.advance(world, late)
assert(math.abs(a - b) < 1e-9 and first == second, "Two players see different sweeps")
assert(Wipers.advance(world, car(2, 7)) ~= a, "All cars wipe in step")

-- The last sweep ends before the blades rest. The first one over a wet pane counts from zero.
climate.weather = {1, 0, 0, 1}
local _, rest = watch(driven, 20)
assert(rest == Wipers.longest and Wipers.angle(rest) == Wipers.parked)
climate.weather = {1, 1, 0, 1}
local lowest = math.huge
for _ = 1, 40 do
    local _, clock = watch(driven, 0.1)
    lowest = math.min(lowest, clock)
end
assert(lowest < 0.2 and watch(driven, 2) > 1)

cell.solids[1] = {x = 0, z = 0, w = 9, d = 9, y = Terrain.height(0, 0) + 3, h = 0.2}
driven.shelter = nil
watch(driven, 20)
assert(watch(driven, 3) == Wipers.parked, "Wipers run below a roof")

-- The packed state and the speed share one float of 32 bits, which leaves steps of 1/256 at this size.
for count = 0, 3 do
    for _, clock in ipairs({0, 0.8, 1.599, 3.2, Wipers.longest}) do
        local float = math.floor(256 * (Wipers.packed(clock, count) + 0.99) + 0.5) / 256
        local state = math.floor(float) - 1
        assert(math.floor(state / 10000) == count and math.abs(state % 10000 / 1000 - clock) < 0.0011)
        assert(float < 65536 and math.abs(float % 1 - 0.99) < 0.005)
    end
end

-- Every vehicle with a cabin has a windscreen, and its blades stay on it.
local GeometryAPI, fitted = Geometry, 0
local probe = {}
for _, name in ipairs({"box", "tube", "oval", "triangle", "upload", "smooth", "sign"}) do probe[name] = function() end end
for kind, spec in ipairs(models) do
    local g = setmetatable({}, {__index = probe})
    function g:windscreen(x, y, z, lean, spacing, reach)
        local front = require("games.linden.vehicles.glass").front(self)
        assert(x - 0.15 * reach > -front[1][1] and x + spacing + reach < front[1][1], "Blades leave the pane of " .. kind)
        assert(y + reach * math.cos(lean) < front[2][2] and lean > 0 and reach > 0.35)
        fitted = fitted + 1
    end
    if kind == 1 then
        require("games.linden.vehicles.body")(g, 1, 0, 1, 2, true)
    else
        spec.build(g, 0, 1, 2)
    end
    Wipers.fit(g)
    assert(spec.cycle or fitted > 0)
end
Geometry = GeometryAPI
print(("Wipers: %d windscreens, one sweep in %.1f s"):format(fitted, Wipers.period))
assert(fitted == 12)
