local Signal = require("tests.signal")
local Devices = {}

local function ready() return true end
local function empty() return 0 end

-- The real voice pipeline reads and writes PCM, but never opens a physical device.
function Devices.new(seed)
    local stats = {received = 0, captured = 0, opens = 0, closes = 0, peak = 0}
    local frame = Signal.frame(seed)
    local devices = {stats = stats, permission = function() return "granted" end}
    function devices.microphone()
        stats.opens = stats.opens + 1
        local due = clock.now()
        local function read()
            if clock.now() < due then return end
            due = due + 0.020
            stats.captured = stats.captured + 1
            return frame
        end
        local function close() stats.closes = stats.closes + 1 end
        return {ready = ready, read = read, clear = function() due = clock.now() + 0.020 end, close = close}
    end
    function devices.speaker()
        local function write(_, pcm, left, right)
            assert(left >= 0 and left <= 1 and right >= 0 and right <= 1)
            assert(#pcm == 2 * opus.samples)
            stats.received = stats.received + 1
            stats.left, stats.right = left, right
            stats.peak = math.max(stats.peak, Signal.energy(pcm) * math.max(left, right))
            return true
        end
        return {ready = ready, queued = empty, write = write, close = empty, clear = empty, pause = empty}
    end
    return devices
end

return Devices
