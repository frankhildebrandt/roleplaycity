local clearance = require("engine.client.clearance")
local Pose = require("games.linden.pause.pose")
-- Finds the place of a camera that looks the figure in the face without standing in a wall.
local Portrait = {}
local tan, rad = math.tan, math.rad
-- The field of view from afar and close to the figure, and the least distance that still shows a person.
local narrow, wide, nearest = 34, 58, 0.55
-- Headings to try, in radians away from the face, and the metres of room one radian is worth.
local headings, worth = {0.24, -0.24, 0.55, -0.55, 0.9, -0.9, 1.3, -1.3, 1.9, -1.9, 2.6, -2.6, math.pi}, 0.5

-- The room a camera needs around itself.
function Portrait.margin(aspect)
    return math.max(0.19, clearance(wide, aspect))
end

local function search(reach, point, framing, face, pitch)
    local distance, best, score = framing.span / 2 / tan(rad(narrow) / 2), nil, -math.huge
    for _, aside in ipairs(headings) do
        local free = reach:measure(point, Pose.ahead(point, face + aside, pitch, -distance))
        local value = free - worth * math.abs(aside)
        if free >= nearest and value > score then
            best, score = {yaw = face + aside, pitch = pitch, distance = free, span = framing.span}, value
        end
    end
    return best
end

-- The heading and the distance with the best view, or nothing where no camera fits.
function Portrait.find(reach, point, framing, face)
    return search(reach, point, framing, face, framing.pitch)
        or framing.low and search(reach, point, framing, face, framing.low)
end

-- The orbit that shows the point in the middle of the free part of the window, which ends "stage" pixels from the left.
function Portrait.pose(shot, point, width, height, stage)
    local half = math.min(tan(rad(wide) / 2), shot.span / 2 / shot.distance)
    local aside = math.atan((1 - stage / width) * half * width / height)
    local yaw, pitch, distance = shot.yaw + aside, shot.pitch, shot.distance * math.cos(aside)
    local pose = Pose.ahead(Pose.ahead(point, shot.yaw, pitch, -shot.distance), yaw, pitch, distance)
    pose.yaw, pose.pitch, pose.distance, pose.fov = yaw, pitch, distance, math.deg(2 * math.atan(half))
    return pose
end

return Portrait
