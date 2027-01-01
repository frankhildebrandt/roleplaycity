local Pose = require("games.linden.pause.pose")
-- The way around the figure from one view to the other.
local Path = {}
Path.__index = Path
local steps, slope, start = 24, 9, 0.15

local function distance(a, b)
    return math.sqrt((a.x - b.x)^2 + (a.y - b.y)^2 + (a.z - b.z)^2)
end

-- Return how far the camera gets at every step of the way with this turn, and the metres the walls take away.
local function survey(reach, point, from, to, turn)
    local room, lost = {}, 0
    for i = 0, steps do
        local eye = Pose.eye(Pose.blend(from, to, turn, i / steps))
        room[i] = reach:measure(point, eye)
        lost = lost + distance(point, eye) - room[i]
    end
    return room, lost
end

-- Take the side with more room, and the shorter one if both are free.
function Path.new(reach, point, from, to)
    local short = Pose.turn(from.yaw, to.yaw)
    local long = short - (short > 0 and 1 or -1) * 2 * math.pi
    local room, lost = survey(reach, point, from, to, short)
    local other, more = survey(reach, point, from, to, long)
    local detour = more + 0.5 * (math.abs(long) - math.abs(short)) < lost
    return setmetatable({turn = detour and long or short, room = detour and other or room}, Path)
end

-- Keep the chosen side while the view or the figure turns.
function Path:steer(from, to)
    self.turn = self.turn + Pose.turn(from.yaw + self.turn, to.yaw)
    return self.turn
end

-- The distance at this share of the way. The camera comes closer ahead of a wall, not only at it.
function Path:limit(share)
    local limit = math.huge
    for i = 0, steps do limit = math.min(limit, self.room[i] + slope * math.abs(share - i / steps)) end
    return limit
end

-- Pull the eye towards the figure where the way is narrow. The very beginning belongs to the camera of the game.
function Path:clear(reach, point, eye, share)
    local full = distance(point, eye)
    if full < 1e-6 then return end
    local free = math.min(full, self:limit(share), reach:measure(point, eye))
    local part = 1 + (free / full - 1) * math.min(1, share / start)
    for _, axis in ipairs({"x", "y", "z"}) do eye[axis] = point[axis] + (eye[axis] - point[axis]) * part end
end

return Path
