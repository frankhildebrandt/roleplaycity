local Grasp = require("games.linden.combat.grasp")
local Swing = {}
Swing.__index = Swing
local floor, max, min = math.floor, math.max, math.min
local steps = 24

-- A smooth curve through one number of all keys, with their uneven distances in time.
local function curve(keys, i, t, read)
    local a, b = keys[i], keys[i+1]
    local before, after = keys[max(1, i-1)], keys[min(#keys, i+2)]
    local span = b[1] - a[1]
    local x, p, q = (t - a[1]) / span, read(a), read(b)
    local leave = (q - read(before)) / (b[1] - before[1]) * span
    local arrive = (read(after) - p) / (after[1] - a[1]) * span
    return p + x*(leave + x*(3*(q - p) - 2*leave - arrive + x*(2*(p - q) + leave + arrive)))
end

local function vector(keys, i, t, field)
    local result = {}
    for k = 1, 3 do result[k] = curve(keys, i, t, function(key) return key[field][k] end) end
    return result
end

local function pose(keys, i, t)
    local function number(read) return curve(keys, i, t, read) end
    return {
        t, vector(keys, i, t, 2), club = vector(keys, i, t, "club"), lead = vector(keys, i, t, "lead"),
        tilt = number(function(key) return key.tilt end), sink = number(function(key) return key.sink end),
        chest = {number(function(key) return key.chest[1] end), number(function(key) return key.chest[2] end)},
        guard = keys[i].guard and vector(keys, i, t, "guard"),
    }
end

-- The left hand shares the handle or stays half closed in front of the chest.
local function left(arm, hold, off)
    if off then return Grasp.goal(arm, -1, hold, off) end
    local at = hold.guard
    return arm:reach({"neck_01", at[1], at[2], at[3], fingers = {-0.45, 0.55, 0.70}, palm = {-0.8, -0.2, -0.3}, elbow = {0.5, -1, -0.2}})
end

-- Solve the whole attack once per rig, close enough together that both hands stay on the handle in between.
function Swing.new(arm, stance)
    local keys = stance.keys
    local self = setmetatable({first = keys[1][1], last = keys[#keys][1]}, Swing)
    local i = 1
    for n = 0, steps do
        local t = self.first + (self.last - self.first) * n / steps
        while i < #keys-1 and t > keys[i+1][1] do i = i + 1 end
        local hold = pose(keys, i, t)
        self[n+1] = {r = Grasp.goal(arm, 1, hold, 0), l = left(arm, hold, stance.off),
                     tilt = hold.tilt, chest = hold.chest, sink = hold.sink}
    end
    return self
end

-- The two solved moments around a time and the share between them.
function Swing:at(t)
    local place = max(0, min(steps, steps * (t - self.first) / (self.last - self.first)))
    local n = min(steps - 1, floor(place))
    return self[n+1], self[n+2], place - n
end

return Swing
