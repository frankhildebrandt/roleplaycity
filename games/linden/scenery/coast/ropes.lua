local Moorings = require("games.linden.scenery.coast.moorings")
-- Each rope runs from a cleat on the boat to a bollard on the pier.
local ends = {{-1.91, 1.16, 1.6, -3.08, 2.09, 3}, {-1.93, 1.08, -3.4, -3.08, 2.09, -4.5}}
local Ropes = {}

local function length(x, y, z) return math.sqrt(x * x + y * y + z * z) end

for i, points in ipairs(ends) do
    local x, y, z, u, v, w = unpack(points)
    -- A rope starts at its bollard and points along Z. It ends a hand behind the cleat, so it still reaches a boat
    -- that has moved away.
    local function draw(k)
        k:tube(0, 0, 0, 0, 0, length(u - x, v - y, w - z) + 0.12, 0.036, 0.036, 4, 0xe7d5a9)
    end
    local function place(site, ride)
        local c, s = math.cos(site.yaw), math.sin(site.yaw)
        local fromX, fromY, fromZ = site.x + u * c + w * s, site.y + v, site.z + w * c - u * s
        local toX, toY, toZ = Moorings.point(ride, x, y, z)
        local dx, dy, dz = toX - fromX, toY - fromY, toZ - fromZ
        return fromX, fromY, fromZ, math.atan2(dx, dz), -math.atan2(dy, length(dx, 0, dz))
    end
    Ropes[i] = {draw = draw, place = place, near = true}
end

return Ropes
