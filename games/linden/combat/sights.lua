local Grasp = require("games.linden.combat.grasp")
local Sights = {}
Sights.__index = Sights
local floor, max, min, sin, cos = math.floor, math.max, math.min, math.sin, math.cos
local steps, steepest = 8, 0.87

-- Hold a pistol in both hands along a line of sight that starts between the shoulders. The left hand wraps the right.
local function hold(arm, stance, slope)
    local s, c = sin(slope), cos(slope)
    local reach, height, side = stance.reach, stance.height, stance.side
    local at = {side, height + s*reach, c*reach}
    local up, ahead = {0, c, -s}, {0, s, c}
    local right = {nil, at, club = up, lead = ahead, tilt = 0, forward = 0.14}
    local palm = {side - 0.012, at[2] - 0.028*c, at[3] + 0.028*s}
    local left = {nil, palm, club = {0.10, c, -s}, lead = {0.62, 0.78*s, 0.78*c}, tilt = 0.12, forward = 0.20}
    return {r = Grasp.goal(arm, 1, right, 0), l = Grasp.goal(arm, -1, left, 0), tilt = 0, chest = {0.03, 0}, sink = 0.02}
end

function Sights.new(arm, stance)
    local self = setmetatable({}, Sights)
    for n = 0, steps do self[n+1] = hold(arm, stance, steepest * (2*n/steps - 1)) end
    return self
end

function Sights:at(slope)
    local place = max(0, min(steps, steps * (slope / steepest + 1) / 2))
    local n = min(steps - 1, floor(place))
    return self[n+1], self[n+2], place - n
end

return Sights
