local Calendar = {}
Calendar.__index = Calendar
local day = 86400

-- Express a server-local civil date on a UTC timeline so every client can use os.date("!...").
local function localStamp(unix)
    local whole = math.floor(unix)
    local here, utc = os.date("*t", whole), os.date("!*t", whole)
    local delta = (here.hour - utc.hour) * 3600 + (here.min - utc.min) * 60
    if here.day ~= utc.day then delta = delta + (delta > 0 and -day or day) end
    return unix + delta
end

local function integer(value, low, high)
    assert(type(value) == "number" and value >= low and value <= high and value % 1 == 0, "Invalid clock setting")
    return value
end

function Calendar.new(rule, elapsed, unix)
    local mode = rule.mode
    local offset = integer(rule.offsetMinutes or 0, -1440, 1440) * 60
    local self = setmetatable({mode = mode, offset = offset, anchor = elapsed}, Calendar)
    if mode == "cycle" then
        local hour, minute = integer(rule.startHour or 0, 0, 23), integer(rule.startMinute or 0, 0, 59)
        assert(rule.dayMinutes >= 1 and rule.dayMinutes <= 525600, "Invalid dayMinutes")
        self.rate = 1440 / rule.dayMinutes
        self.start = math.floor(localStamp(unix) / day) * day + hour * 3600 + minute * 60
    else
        assert(mode == "realtime" or mode == "utc", "Unknown time mode")
        self.rate = 1
    end
    return self
end

function Calendar:read(elapsed, unix)
    if self.mode == "cycle" then return self.start + (elapsed - self.anchor) * self.rate end
    return (self.mode == "utc" and unix or localStamp(unix)) + self.offset
end

-- The orbit is tilted towards the south. The western sun lights the quay in late afternoon.
local function orbit(angle, tilt)
    local flat = math.sqrt(1 - tilt * tilt)
    local east, up = math.cos(angle) * flat, math.sin(angle) * flat
    local south = up * 0.6 - tilt * 0.8
    return {east * 0.8660254 + south * 0.5, up * 0.8 + tilt * 0.6, south * 0.8660254 - east * 0.5}
end

local tilt = 0.18

local function turn(stamp)
    return (stamp % day / day - 0.25) * 2 * math.pi
end

function Calendar.sun(stamp)
    return orbit(turn(stamp), tilt)
end

-- The age of the moon as a share of its month: zero is new, a quarter is the first half moon, one half is full. The
-- real new moon of 6 January 2000 and the mean month make it match the calendar to within about a day.
function Calendar.phase(stamp)
    return ((stamp - 947182440) / (29.530588853 * day)) % 1
end

-- The moon falls behind the sun in the course of its month. A new one rises with the sun, a full one stands opposite
-- and takes the high path of winter nights while the sun takes the low one.
function Calendar.moon(stamp, phase)
    local behind = 2 * math.pi * phase
    return orbit(turn(stamp) - behind, tilt * math.cos(behind))
end

return Calendar
