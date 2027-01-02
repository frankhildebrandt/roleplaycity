local Base = require("games.linden.vehicles.coachwork.hull")
local curve = require("games.linden.vehicles.coachwork.curve")
local sin, cos, pi = math.sin, math.cos, math.pi
-- The outer surface of an upright body, such as a cab or the box behind it: a rectangle with rounded corners whose
-- width and ends follow the height. It answers like the hull of a car, so lamps, windows and joints fit on both.
--
-- wall    along the side Z itself, on the nose and the tail a place from "across", and the height
-- around  0 at the middle of the nose over 1 to 2 at its corner, 3 to 4 at the rear one to 5 at the middle of the tail
local Hull = setmetatable({}, {__index = Base})
Hull.__index = Hull
local far = 20

function Hull.new(spec)
    local shape = spec.coach
    local hull = setmetatable({shape = shape, axle = spec.axle, hub = spec.radius}, Hull)
    for _, name in ipairs({"flank", "nose", "tail"}) do hull[name] = curve(shape[name]) end
    return hull
end

-- The place on the nose (-1) or the tail (1) that lies this far from the middle. Beyond the flat part the way counts
-- on around the corner.
function Hull:across(sign, x)
    return sign < 0 and x - far or far - x
end

-- The same count from the middle of the nose for a place on the side.
function Hull:along(z) return z + far end

-- The corner of one end: its radius, where it begins and where the side takes over.
function Hull:corner(sign)
    local s = self.shape
    local r = sign < 0 and s.corner or s.heel
    return r, s.width - r, s.width - r + r*pi/2
end

local function bow(self, sign, share)
    return sign < 0 and (self.shape.bow or 0) * share*share or 0
end

-- A place on one end, moved inwards by an even margin. "turn" is the angle around the corner.
local function finish(self, sign, x, turn, y, inset)
    local r, flat = self:corner(sign)
    local half = self.shape.width - self.flank(y)
    local z = (sign < 0 and self.nose or self.tail)(y)
    local out = (r-inset) * sin(turn)
    return {x*(half-r)/flat + out, y, z - sign*(bow(self, sign, x/flat) + r - (r-inset)*cos(turn))}
end

-- Where the side begins behind the nose (-1) or ends before the tail (1).
function Hull:shoulder(sign, y)
    return finish(self, sign, select(2, self:corner(sign)), pi/2, y, 0)[3]
end

function Hull:wall(u, y)
    if math.abs(u) < far/2 then return {self.shape.width - self.flank(y), y, u} end
    local sign = u < 0 and -1 or 1
    local x = far - math.abs(u)
    local r, flat, side = self:corner(sign)
    if x <= flat then return finish(self, sign, x, 0, y, 0) end
    local p = finish(self, sign, flat, math.min(pi/2, (x-flat)/r), y, 0)
    p[3] = p[3] - sign*math.max(0, x-side)
    return p
end

function Hull:around(v, y, inset)
    local sign = v <= 2.5 and -1 or 1
    local way = sign < 0 and v or 5-v
    local _, flat = self:corner(sign)
    if way <= 1 then return finish(self, sign, way*flat, 0, y, inset) end
    if way <= 2 then return finish(self, sign, flat, (way-1)*pi/2, y, inset) end
    local from, to = self:shoulder(-1, y), self:shoulder(1, y)
    return {self.shape.width - self.flank(y) - inset, y, from + (to-from)*(v-2)}
end

-- Windows lie on the same wall as everything else.
Hull.house = Hull.wall
function Hull:locate(z, y) return z, y end

return Hull
