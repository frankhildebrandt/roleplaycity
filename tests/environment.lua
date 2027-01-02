local Calendar = require("games.linden.environment.calendar")
local Weather = require("games.linden.environment.weather")
local Environment = require("games.linden.environment")
local Shift = require("games.linden.environment.shift")
local Rain = require("games.linden.scenery.rain")
local Clocks = require("games.linden.scenery.clocks")
local Game = require("games.linden")
local World = require("engine.world")
local Atlas = require("games.linden.island.atlas")

local function close(a, b) assert(math.abs(a - b) < 0.0001, ("%f ~= %f"):format(a, b)) end
local function equal(a, b)
    for i = 1, 5 do close(a[i], b[i]) end
end

local midnight = 1735689600
local function date(stamp) return os.date("!%Y-%m-%d %H:%M", stamp) end
local cycle = Calendar.new({mode = "cycle", startHour = 23, startMinute = 59, dayMinutes = 120}, 10, midnight)
local start = cycle:read(10)
assert(start % 86400 == 86340 and cycle:read(15) % 86400 == 0)
assert(cycle:read(7210) - start == 86400)
assert(not pcall(Calendar.new, {mode = "cycle", dayMinutes = 0}, 0, midnight))
assert(not pcall(Calendar.new, {mode = "wrong"}, 0, midnight))

-- Cross midnight and a year boundary without reading the client's time zone.
local west = Calendar.new({mode = "utc", offsetMinutes = -210})
local east = Calendar.new({mode = "utc", offsetMinutes = 345})
assert(date(west:read(0, midnight)) == "2024-12-31 20:30")
assert(date(east:read(0, midnight)) == "2025-01-01 05:45")
local hour, minute = Clocks.angles(east:read(0, midnight))
close(hour, -5.75 * math.pi / 6)
close(minute, -1.5 * math.pi)
for _, stamp in ipairs({midnight, midnight + 43200, midnight + 86400}) do
    hour, minute = Clocks.angles(stamp)
    close(hour, 0)
    close(minute, 0)
end
for _, stamp in ipairs({midnight, midnight + 86399, midnight + 182 * 86400}) do
    local localTime = Calendar.new({mode = "realtime"}):read(0, stamp)
    assert(date(localTime) == os.date("%Y-%m-%d %H:%M", stamp))
    local localEast = Calendar.new({mode = "realtime", offsetMinutes = 120})
    assert(localEast:read(0, stamp + 0.875) == localTime + 7200.875)
end
assert(math.abs(clock.unix() - os.time()) <= 1)
for minute = 0, 1440 do
    local sun = Calendar.sun(minute * 60)
    close(sun[1]^2 + sun[2]^2 + sun[3]^2, 1)
end
assert(Calendar.sun(0)[2] < 0 and Calendar.sun(12*3600)[2] > 0.8)
assert(Calendar.sun(17*3600)[1] < 0 and Calendar.sun(17*3600)[2] < 0.35)
assert(Environment.preview(17).lamps == 0 and Environment.preview(22).lamps == 1)

local weather = Weather.new({sequence = {{"sun", 12}, {"clouds", 9}, {"rain", 10}, {"fog", 15}}, fadeSeconds = 4})
local sun, clouds, rain, fog = weather:read(0), weather:read(12), weather:read(21), weather:read(31)
assert(sun[1] < clouds[1] and rain[2] == 1 and fog[3] == 1 and fog[4] > sun[4])
equal(weather:read(46), sun)
equal(weather:read(10), Weather.mix(sun, clouds, 0.5))
weather:set("rain", 6, 2)
local halfway = weather:read(5)
equal(halfway, Weather.mix(sun, rain, 0.5))
weather:set("fog", 4, 5)
equal(weather:read(5), halfway)
equal(weather:read(9), fog)
weather:set("auto", 2, 9)
equal(weather:read(12), clouds)
assert(not pcall(weather.set, weather, "invalid", 0, 1))

local environment = Environment.new()
local previous = assert(Environment.decode(environment:packet(), nil, 1))
close(previous:at(2).stamp - previous:at(1).stamp, previous.rate)
for _, invalid in ipairs({"", "1 2 3", "0 0 1 1 1 1 1 1", "0 0 1 1 1 1 1 1 1 1", "0 0 1 1 1 1 1 2 0", "0 0 1 1 1 1 1 1 2", "1 2 1 -1 0 0 0", "0 1 2 3 4 5 6", "nan"}) do
    assert(not Environment.decode(invalid, previous, 1))
end

environment:setWeather("storm", 0)
equal(assert(Environment.decode(environment:packet(), nil, 1)):at(1).weather, environment.weather:read(1))

-- A chosen hour lies on top of the calendar. The clock takes the shorter way, also backwards, and never jumps.
local offset = Shift.new()
offset:set(Shift.nearest(20 * 3600, 2 * 3600, 0), 60, 100)
close(offset:read(100), 0)
close(offset:read(160), 6 * 3600)
close(select(2, offset:read(160)), 0)
offset:set(0, 1, 160)
assert(offset:read(170) > 0 and select(2, offset:read(170)) < -Shift.fastest, "A long way takes its time")
close(offset:read(184), 0)
close(Shift.nearest(20 * 3600, 14 * 3600, 0), -6 * 3600)
for hour = 0, 23 do
    for ahead = -86400, 86400, 7200 do
        local goal = Shift.nearest(5000, hour * 3600, ahead)
        close((5000 + goal) % 86400, hour * 3600)
        assert(math.abs(goal - ahead) <= 43200)
    end
end

-- The way stays the short one when the offset grows beyond a day, in both directions. Only the date moves.
for _, ahead in ipairs({23 * 3600, -23 * 3600}) do
    local way = ahead > 0 and 2 * 3600 or -2 * 3600
    local far = Shift.new()
    far:set(ahead, 60, 0)
    far:set(Shift.nearest(0, (ahead + way) % 86400, ahead), 60, 200)
    close((far:read(200) - ahead) % 86400, 0)
    close(far:read(260) - far:read(200), way)
    assert(math.abs(far:read(260)) <= 86400)
end
local real, moment = clock.now, clock.now()
clock.now = function() return moment end
local evening = Environment.new()
evening:setClock({mode = "cycle", startHour = 20, startMinute = 0, dayMinutes = 1440})
evening:setHour(18, 60)
moment = moment + 30
local back = assert(Environment.decode(evening:packet(), nil, moment))
assert(back.rate < 0 and back:at(moment + 1).stamp < back:at(moment).stamp)
moment = moment + 31
close(evening:conditions().stamp % 86400, 18 * 3600 + 1)
evening:setHour(nil, 0)
moment = moment + 60
close(evening:conditions().stamp % 86400, 20 * 3600 + 121)

-- On an island whose day only takes a minute the goal runs as well. Every moment is valid for the clients.
for _, minutes in ipairs({1, 2, 10, 48, 1440}) do
    for hour = 0, 23 do
        local island = Environment.new()
        island:setClock({mode = "cycle", startHour = 12, startMinute = 0, dayMinutes = minutes})
        local seconds = island:setHour(hour, 0)
        for _ = 0, seconds do
            assert(Environment.decode(island:packet(), nil, moment), "A client refuses the clock")
            moment = moment + 1
        end
        moment = moment - 1 + seconds % 1
        local away = (island:conditions().stamp - hour * 3600 + 43200) % 86400 - 43200
        assert(math.abs(away) < 1440 * 2, ("%d minutes, %d o'clock: %.0f seconds away"):format(minutes, hour, away))
    end
end
clock.now = real
assert(not Environment.decode("0 0 -2791 1 1 1 1 1 0", previous, 1))

local front = Weather.new({sequence = {{"rain", 60}, {"storm", 60}}, fadeSeconds = 20})
for second = 0, 119, 0.5 do
    local before, after = front:read(second), front:read(second + 0.5)
    for i = 1, 5 do assert(math.abs(after[i] - before[i]) < 0.05, "The storm breaks in at once") end
end
require("tests.lightning")

local world = World.new(Game.layout)
local sample = world.terrain.sampler()
for _, point in ipairs(Atlas.stops) do
    for i = -10, 10 do
        local x, z = point.x + i / 3, point.z - i * 0.7
        close(sample(x, z), world:height(x, z))
    end
end
for _, point in ipairs(Atlas.venues) do
    local distance = point.distance + 1.6
    local x, z = point.x + distance * math.sin(point.yaw), point.z - distance * math.cos(point.yaw)
    assert(Rain.surface(world, x, z) > world:height(x, z) + 2.1, "Exposed interior at " .. point.id)
    close(Rain.surface(world, point.x, point.z), world:height(point.x, point.z))
end
assert(Rain.surface(world, 0, -2) > 3, "Exposed café")
assert(Rain.surface(world, 1303, -2411) > world:height(1303, -2411) + 6, "Exposed Seehaus")
local shop = Atlas.targets.shop.origin
for _, x in ipairs({2.52, 3.64}) do
    assert(Rain.surface(world, shop.x + x, shop.z + 1.04) > 2.5, "Exposed bench under awning")
    close(Rain.surface(world, shop.x + x, shop.z + 2.25), world:height(shop.x + x, shop.z + 2.25))
end
print("Clock modes, calendar, sun path, weather transitions, overrides and eleven sheltered interiors passed")

-- The lighthouse turns with the shared clock, only at dusk and only for players who can see it.
local Beacon = require("games.linden.scenery.beacon")
local beams = {}
local recorder = {beam = function(_, ...) beams[#beams + 1] = {...} end}
Beacon.light(recorder, {x = -952, z = -6513}, Environment.preview(12, 0))
Beacon.light(recorder, {x = 0, z = 0}, Environment.preview(22, 0))
assert(#beams == 0)
Beacon.light(recorder, {x = -952, z = -6513}, Environment.preview(22, 3))
assert(#beams == 2)
close(beams[1][4], -beams[2][4])
close(beams[1][6], -beams[2][6])
close(Beacon.angle(3), Beacon.angle(3 + Beacon.period))
