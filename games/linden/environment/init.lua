local Calendar = require("games.linden.environment.calendar")
local Weather = require("games.linden.environment.weather")
local defaults = require("games.linden.environment.config")
local clear = Weather.new(defaults.weather):read(0)
local Environment = {}
Environment.__index = Environment

function Environment.new(options)
    options = options or defaults
    local self = setmetatable({origin = clock.now(), weather = Weather.new(options.weather, clock.unix())}, Environment)
    self:setClock(options.time)
    return self
end

function Environment:setClock(rule)
    self.calendar = Calendar.new(rule, clock.now() - self.origin, clock.unix())
end

function Environment:setWeather(name, fadeSeconds)
    self.weather:set(name, fadeSeconds, clock.now() - self.origin)
end

-- Physics reads the same moving weather front as the clients, in island seconds.
function Environment:conditions()
    local seconds = clock.now() - self.origin
    return {seconds = seconds, weather = self.weather:read(seconds)}
end

-- Only the server reads the system clock and chooses the next weather front. A thunderstorm adds an eighth number, so
-- clients that do not know it keep every other weather.
function Environment:packet()
    local seconds = clock.now() - self.origin
    local stamp = self.calendar:read(seconds, clock.unix())
    local weather = self.weather:read(seconds)
    local packet = ("%.3f %.3f %.6f %.4f %.4f %.4f %.4f"):format(seconds, stamp, self.calendar.rate, unpack(weather))
    return weather[5] > 0 and ("%s %.4f"):format(packet, weather[5]) or packet
end

local function frame(seconds, stamp, conditions)
    local sun = Calendar.sun(stamp)
    local sign = sun[2] >= 0 and 1 or -1
    local light = {sun[1] * sign, math.max(0.08, math.abs(sun[2])), sun[3] * sign}
    local lamps = math.min(1, math.max(0, (0.14 - sun[2]) * 6 + conditions[2] * 0.65))
    return {seconds = seconds, stamp = stamp, weather = conditions, sun = sun, light = light, lamps = lamps}
end

-- Offline editors and render tests use a fixed clock, independent of the workstation.
function Environment.preview(hour, seconds, conditions)
    return frame(seconds or 0, hour * 3600, conditions or clear)
end

local Sample = {}
Sample.__index = Sample

function Sample:at(now)
    local age = math.max(0, now - self.received)
    local conditions = Weather.mix(self.from, self.weather, age / 0.5)
    return frame(self.seconds + age, self.stamp + age * self.rate, conditions)
end

function Environment.decode(data, previous, now)
    if #data > 110 or data:find("[^0-9. ]") then return end
    local fields = {}
    for token in data:gmatch("%S+") do
        local n = tonumber(token)
        if not n or n < 0 or n > 1e11 then return end
        fields[#fields + 1] = n
    end
    if #fields < 7 or #fields > 8 or fields[3] > 1440 or fields[3] <= 0 then return end
    local weather = {fields[4], fields[5], fields[6], fields[7], fields[8] or 0}
    for _, intensity in ipairs(weather) do if intensity > 1 then return end end
    return setmetatable({
        seconds = fields[1], stamp = fields[2], rate = fields[3], received = now,
        from = previous and previous:at(now).weather or weather, weather = weather,
    }, Sample)
end

return Environment
