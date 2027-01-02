local Calendar = require("games.linden.environment.calendar")
local Shift = require("games.linden.environment.shift")
local Weather = require("games.linden.environment.weather")
local Cells = require("games.linden.environment.cells")
local Fronts = require("games.linden.environment.fronts")
local Winter = require("games.linden.environment.winter")
local Mood = require("games.linden.environment.mood")
local Night = require("games.linden.environment.night")
local defaults = require("games.linden.environment.config")
local clear = Weather.new(defaults.weather):read(0)
-- The island clock never passes more seconds per second: a day in a minute and the steepest part of a run on top.
local Environment = {fastest = 1440 + 1.5 * Shift.fastest}
Environment.__index = Environment

function Environment.new(options)
    options = options or defaults
    local self = setmetatable({origin = clock.now(), weather = Weather.new(options.weather), shift = Shift.new(),
                               winter = Winter.new(options.winter or "never"),
                               fronts = Fronts.new(options.fronts, clock.unix())}, Environment)
    self:setClock(options.time)
    return self
end

function Environment:setClock(rule)
    self.calendar = Calendar.new(rule, clock.now() - self.origin, clock.unix())
end

function Environment:setWeather(name, fadeSeconds)
    self.weather:set(name, fadeSeconds, clock.now() - self.origin)
end

-- "always", "never" or "season". Snow settles or melts within this many seconds.
function Environment:setWinter(mode, seconds)
    local now = clock.now() - self.origin
    self.winter:set(mode, seconds, now, (self:clock(now)))
end

-- What the island clock shows at this moment and how many of its seconds pass in one. It may run backwards.
function Environment:clock(seconds)
    local ahead, pace = self.shift:read(seconds)
    return self.calendar:read(seconds, clock.unix()) + ahead, self.calendar.rate + pace
end

-- Run the clock to this hour of the day within so many seconds, or longer if the way needs it, and return how long that
-- takes. The calendar goes on meanwhile, so a longer run also moves its own goal. That is a day away at most, so the search
-- ends. Without an hour the clock returns to the calendar.
function Environment:setHour(hour, seconds)
    local now = clock.now() - self.origin
    local calendar, offset = self.calendar:read(now, clock.unix()), self.shift:read(now)
    local function goal()
        return hour and Shift.nearest(calendar + seconds * self.calendar.rate, hour * 3600, offset) or 0
    end
    while self.shift:span(goal(), seconds, now) > seconds do seconds = seconds + 1 end
    return self.shift:set(goal(), seconds, now)
end

-- Physics reads the same sky and the same weather cells as the clients, in island seconds.
function Environment:conditions()
    local seconds = clock.now() - self.origin
    local base, stamp, rate = self.weather:read(seconds), self:clock(seconds)
    local snow = self.winter:read(seconds, stamp)
    return {seconds = seconds, stamp = stamp, rate = rate, weather = base, base = base, snow = snow,
            cells = self.fronts:read(seconds, self.weather:share(seconds), snow > 0)}
end

-- Only the server reads the system clock and chooses the weather. All clients receive the same numbers.
function Environment:packet()
    local now = self:conditions()
    local sky = "%.3f %.3f %.6f %.4f %.4f %.4f %.4f %.4f"
    local parts = {sky:format(now.seconds, now.stamp, now.rate, unpack(now.base)) .. (" %.4f"):format(now.snow)}
    for i, cell in ipairs(now.cells) do parts[i + 1] = Cells.encode(cell) end
    return table.concat(parts, " ")
end

-- Add the light of the hour to the weather of a place. It comes from the sun by day and from the moon at night. Both are
-- dark while they change places.
local function frame(climate, stamp, conditions, phase)
    local sun, moon = Calendar.sun(stamp), Calendar.moon(stamp, phase)
    local source = sun[2] >= 0 and sun or moon
    climate.stamp, climate.weather, climate.sun, climate.moon = stamp, conditions, sun, moon
    climate.moonlight = Night.moonlight(moon[2], phase)
    climate.light = {source[1], math.max(0.08, source[2]), source[3]}
    climate.lamps = math.min(1, math.max(0, (0.14 - sun[2]) * 6 + conditions[2] * 0.65))
    return climate
end

-- Offline editors and render tests use a fixed clock, independent of the workstation, and a full moon by default.
function Environment.preview(hour, seconds, conditions, phase, snow)
    return frame({seconds = seconds or 0, snow = snow or 0}, hour * 3600, conditions or clear, phase or 0.5)
end

local Sample = {}
Sample.__index = Sample

function Sample:sky(now)
    return Weather.mix(self.from, self.weather, (now - self.received) / 0.5)
end

-- The climate at this moment, with the weather above the viewer.
function Sample:at(now, viewer)
    local age, sky = math.max(0, now - self.received), self:sky(now)
    local settled = math.min(1, age / 0.5)
    local climate = {seconds = self.seconds + age, weather = sky, base = sky, cells = self.cells,
                     snow = self.fallen + (self.snow - self.fallen) * settled}
    local stamp = self.stamp + age * self.rate
    climate.mood = Mood.at(stamp)
    return frame(climate, stamp, viewer and Cells.at(climate, viewer.x, viewer.z) or sky, Calendar.phase(stamp))
end

local function numbers(data)
    if #data > 1024 or data:find("[^0-9. -]") then return {} end
    local fields = {}
    for token in data:gmatch("%S+") do
        local n = tonumber(token)
        if not n or math.abs(n) > 1e11 then return {} end
        fields[#fields + 1] = n
    end
    return fields
end

local function sky(fields)
    if #fields < 9 or fields[1] < 0 or fields[2] < 0 or math.abs(fields[3]) > Environment.fastest then return end
    local weather = {unpack(fields, 4, 8)}
    for i = 4, 9 do if fields[i] < 0 or fields[i] > 1 then return end end
    return weather
end

function Environment.decode(data, previous, now)
    local fields = numbers(data)
    local weather = sky(fields)
    local cells = weather and Cells.list(fields, 10)
    return cells and setmetatable({
        seconds = fields[1], stamp = fields[2], rate = fields[3], received = now,
        from = previous and previous:sky(now) or weather, weather = weather, cells = cells,
        fallen = previous and previous.snow or fields[9], snow = fields[9],
    }, Sample)
end

return Environment
