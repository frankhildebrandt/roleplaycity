local Figure = require("tests.animation_figure")
local Look = require("games.linden.character.look")
local Last = require("games.linden.character.animation.soles")
local Poles = require("games.linden.poles")
local Shape = require("games.linden.character.figure")
local sqrt, min = math.sqrt, math.min
local Body = {}

-- A figure beside a pole in the middle of an open floor.
function Body.dancer(body, size, cut, yaw)
    local look = Look.neutral()
    look.body, look.height, look.build = body, size, size
    for _, field in ipairs(Shape.fields) do look[field] = size end
    local f = Figure.new(body, {}, nil, size, cut and Last(body, cut), look)
    f.player.x, f.player.z, f.player.yaw = Poles[1].x + 0.3, Poles[1].z + 0.5, yaw or 2
    return f:run(0.5, 30)
end

-- Distance of a point from the middle of the pole.
function Body.away(f, joint, ...)
    local x, _, z = f:at(joint, ...)
    return sqrt((x - Poles[1].x)^2 + (z - Poles[1].z)^2)
end

-- Distance between the pole and the line from one joint to another, both at the same height.
function Body.clearance(f, from, to)
    local nearest = 9
    local ax, _, az = f:at(from)
    local bx, _, bz = f:at(to)
    for i = 0, 10 do
        local x, z = ax + (bx - ax) * i / 10, az + (bz - az) * i / 10
        nearest = min(nearest, sqrt((x - Poles[1].x)^2 + (z - Poles[1].z)^2))
    end
    return nearest
end

return Body
