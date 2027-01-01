local Rotation = require("games.linden.character.animation.rotation")
local Limb = {}
Limb.__index = Limb
local sqrt, acos, atan, min, max = math.sqrt, math.acos, math.atan2, math.min, math.max

local function dot(ax, ay, az, bx, by, bz)
    return ax * bx + ay * by + az * bz
end

local function cross(ax, ay, az, bx, by, bz)
    return ay*bz - az*by, az*bx - ax*bz, ax*by - ay*bx
end

local function unit(x, y, z)
    local length = sqrt(x*x + y*y + z*z)
    return x / length, y / length, z / length, length
end
Limb.unit, Limb.cross, Limb.dot = unit, cross, dot

-- Take the part of a vector at right angles to a unit direction.
function Limb.across(x, y, z, dx, dy, dz)
    local along = dot(x, y, z, dx, dy, dz)
    return unit(x - dx * along, y - dy * along, z - dz * along)
end

local arc, twist = Rotation.new(), Rotation.new()

-- Rotate one pair of perpendicular unit vectors onto another.
local function align(out, from, side, bx, by, bz, fx, fy, fz)
    local ax, ay, az = from[1], from[2], from[3]
    arc[1] = 1 + dot(ax, ay, az, bx, by, bz)
    arc[2], arc[3], arc[4] = cross(ax, ay, az, bx, by, bz)
    local length = sqrt(arc[1]^2 + arc[2]^2 + arc[3]^2 + arc[4]^2)
    for i = 1, 4 do arc[i] = arc[i] / length end
    local sx, sy, sz = Rotation.apply(arc, side[1], side[2], side[3])
    local turn = atan(dot(bx, by, bz, cross(sx, sy, sz, fx, fy, fz)), dot(sx, sy, sz, fx, fy, fz))
    return Rotation.multiply(out, Rotation.around(twist, bx, by, bz, turn), arc)
end

-- Describe two bones and an end that keeps its own direction: an arm with its hand or a leg with its foot. All points
-- and directions belong to the bind pose. "along" runs through the end and "facing" stands at right angles to it.
function Limb.new(root, middle, tip, along, facing)
    local ux, uy, uz, upper = unit(middle[1] - root[1], middle[2] - root[2], middle[3] - root[3])
    local fx, fy, fz, lower = unit(tip[1] - middle[1], tip[2] - middle[2], tip[3] - middle[3])
    return setmetatable({
        root = root, upper = upper, lower = lower, first = {ux, uy, uz}, second = {fx, fy, fz},
        hinge = {unit(cross(ux, uy, uz, fx, fy, fz))}, along = along, facing = facing,
        rest = acos(dot(ux, uy, uz, fx, fy, fz)),
    }, Limb)
end

-- Turn the three joints so that the tip reaches its place, seen from the root, with the end pointing along p and
-- facing n, both unit vectors at right angles. The middle joint leans towards o. Write the local rotations to "out".
function Limb:solve(out, dx, dy, dz, px, py, pz, nx, ny, nz, ox, oy, oz)
    local a, b, distance = self.upper, self.lower
    dx, dy, dz, distance = unit(dx, dy, dz)
    distance = min(distance, 0.997 * (a + b))
    ox, oy, oz = Limb.across(ox, oy, oz, dx, dy, dz)
    local along = max(-1, min(1, (a*a + distance*distance - b*b) / (2 * a * distance)))
    local aside = sqrt(1 - along * along)
    local ux, uy, uz = dx * along + ox * aside, dy * along + oy * aside, dz * along + oz * aside
    local fx, fy, fz = unit(dx * distance - ux * a, dy * distance - uy * a, dz * distance - uz * a)
    local hinge, upper, middle, tip = self.hinge, out[1], out[2], out[3]
    align(upper, self.first, hinge, ux, uy, uz, unit(cross(ux, uy, uz, fx, fy, fz)))
    local bend = acos(max(-1, min(1, dot(ux, uy, uz, fx, fy, fz)))) - self.rest
    Rotation.around(middle, hinge[1], hinge[2], hinge[3], bend)
    align(tip, self.along, self.facing, px, py, pz, nx, ny, nz)
    Rotation.multiply(arc, upper, middle)
    Rotation.multiply(tip, Rotation.inverse(arc, arc), tip)
    return out
end

return Limb
