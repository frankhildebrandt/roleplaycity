-- Winter is one number from 0 to 1, the snow on open ground. Above zero it is cold, so showers bring snow.
-- The server decides it, and every client draws the same depth.
local Winter = {modes = {never = true, season = true, always = true}, melting = 600}
Winter.__index = Winter
local day = 86400
local months = {[12] = true, [1] = true, [2] = true}

function Winter.new(mode)
    assert(Winter.modes[mode], "Unknown winter mode")
    return setmetatable({mode = mode}, Winter)
end

-- The share of the precipitation that falls as snow, as in shaders/flakes.glsl.
function Winter.cold(climate)
    return math.min(1, 12 * (climate and climate.snow or 0))
end

-- Every calendar day lies under its own depth of snow.
local function fallen(mode, number)
    if mode == "never" or mode == "season" and not months[tonumber(os.date("!%m", number * day))] then return 0 end
    return 0.45 + 0.55 * ((math.sin(number * 12.9898) * 43758.5453) % 1)
end

-- The depth changes slowly from the noon of one day to the next, which also covers and clears the ground at the ends
-- of the season.
local function depth(mode, stamp)
    local number, share = math.modf((stamp - day / 2) / day)
    local today = fallen(mode, number)
    return today + (fallen(mode, number + 1) - today) * share * share * (3 - 2 * share)
end

function Winter:read(seconds, stamp)
    local goal, change = depth(self.mode, stamp), self.change
    if not change or seconds >= change.start + change.duration then return goal end
    return change.from + (goal - change.from) * (seconds - change.start) / change.duration
end

-- Bring in or end the winter within this many seconds, from whatever lies on the ground now.
function Winter:set(mode, duration, seconds, stamp)
    duration = duration or Winter.melting
    assert(Winter.modes[mode] and duration >= 0 and duration < math.huge, "Invalid winter")
    self.change = {from = self:read(seconds, stamp), start = seconds, duration = duration}
    self.mode = mode
end

return Winter
