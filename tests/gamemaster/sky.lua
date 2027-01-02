local Environment = require("games.linden.environment")
local Scene = require("tests.gamemaster.scene")
-- Weather and time of day come gently, are the same for everybody and end by themselves.
local now, real = clock.now(), clock.now
clock.now = function() return now end
local s = Scene.new()
local sky = s.sim.environment

local function pass(seconds)
    for _ = 1, seconds do
        now = now + 1
        s:wait(1)
    end
end

local function near(a, b, tolerance) assert(math.abs(a - b) <= (tolerance or 0.01), a .. " ~= " .. b) end
local function weather() return Environment.decode(sky:packet(), nil, now).weather end
local function hour() return sky:conditions().stamp % 86400 / 3600 end
local function usual() return sky.calendar:read(now - sky.origin, clock.unix()) % 86400 / 3600 end

local before = weather()
s:direct("run weather rain 60 2", "started")
pass(30)
local halfway = weather()
assert(halfway[2] > before[2] and halfway[2] < 1, "The rain comes gradually")
pass(31)
near(weather()[2], 1)
assert(s:inbox(1).direction.running[1].key == "weather")

-- A newcomer gets the same packet as everybody else, so the whole sky is the same.
local early = Environment.decode(sky:packet(), Environment.decode(sky:packet(), nil, now - 20), now)
local late = Environment.decode(sky:packet(), nil, now)
for i = 1, 5 do near(early:at(now + 1).weather[i], late:at(now + 1).weather[i]) end

pass(120)
assert(#s:inbox(1).direction.running == 0)
pass(61)
local seconds = now - sky.origin
local plain = require("games.linden.environment.weather").new(require("games.linden.environment.config").weather)
for i, value in ipairs(plain:read(seconds)) do near(weather()[i], value, 0.001) end

-- The clock runs there without a jump, keeps its pace and comes back.
s:direct("run clock 90 60 5", "started")
local last = sky:conditions().stamp
for _ = 1, 61 do
    pass(1)
    local stamp = sky:conditions().stamp
    assert(math.abs(stamp - last) < Environment.new().calendar.rate + 1500, "The sun jumps")
    last = stamp
end
near(hour(), 1.5, 0.05)
s:direct("stop clock", "ended")
assert(#s:inbox(1).direction.running == 0)
pass(120)
near(hour(), usual())

-- A new choice replaces the last one, and only its own end counts.
s:direct("run weather storm 0 1", "started")
s:direct("run weather fog 0 3", "started")
pass(70)
assert(#s:inbox(1).direction.running == 1 and s.tools.sky.active.weather.order.sky == "fog")
near(weather()[3], 1)
s:direct("stop weather", "ended")
s:direct("stop weather", "gone")
pass(31)
for i, value in ipairs(plain:read(now - sky.origin)) do near(weather()[i], value, 0.001) end

-- "At once" still gets to the right time, however far it is, and the change lasts as long as promised from then on.
local goal = math.floor(usual() * 60 + 720) % 1440
s:direct("run clock " .. goal .. " 0 1", "started")
pass(math.ceil((s.tools.sky.active.clock.stop - s.sim.tick) / 60 - 60))
near(hour(), goal / 60, 0.05)
assert(#s:inbox(1).direction.running == 1)
pass(62)
assert(#s:inbox(1).direction.running == 0)
clock.now = real
