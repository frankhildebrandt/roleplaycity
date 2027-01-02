local curve = require("games.linden.vehicles.coachwork.curve")
local ridges = require("games.linden.vehicles.coachwork.ridges")
local Waist = require("games.linden.vehicles.coachwork.waist")
local sin, cos, sqrt, pi = math.sin, math.cos, math.sqrt, math.pi
-- The outer surfaces of a car body, calculated from the curves of one model. Everything describes the right half:
-- +X points to the right, -Z to the front. Each surface takes two coordinates and a depth below the sheet metal.
--
-- wall    along the plan from the middle of the nose around the side to the middle of the tail, and the height
-- crown   the same way along the plan, and 0 to 1 from the top of the wall over its rounded edge
-- deck    X and Z on the bonnet and the boot
-- house   around the cabin from 0 at the windscreen over 2 to 3 at the side to 5 at the rear window, and 0 to 1 upwards
-- brow    the same way around the cabin, and 0 to 1 over the rounded edge of the roof
-- roof    X and Z
-- wing    along the plan, and the metres from the upper edge of the wall: down the wall or, above 0, over the crown
local Hull = {}
Hull.__index = Hull

local curves = {"flank", "nose", "tail", "taper", "crease", "top", "ledge", "hood", "eaves", "camber"}

function Hull.new(spec)
    local shape = spec.coach
    local hull = setmetatable({shape = shape, axle = spec.axle, hub = spec.radius}, Hull)
    for _, name in ipairs(curves) do hull[name] = curve(shape[name]) end
    hull.domes = {}
    for _, lid in ipairs({shape.bonnet, shape.boot}) do hull.domes[lid] = lid.dome and curve(lid.dome) end
    local list = shape.ridges or shape.bonnet.fold and {shape.bonnet.fold}
    hull.relief = list and ridges(list)
    hull.hollow = shape.waist and Waist.new(shape.waist)
    if shape.scoop and shape.scoop.upper then hull.lower, hull.upper = curve(shape.scoop.lower), curve(shape.scoop.upper) end
    hull.flat = shape.width - shape.corner          -- where the corners begin on the nose and the tail
    hull.fore, hull.aft = shape.front + shape.corner, shape.rear - shape.corner
    hull.bend = shape.corner * pi/2
    hull.reach = shape.gate.reach or hull.flat      -- where the flank takes over from the tail
    if shape.boot then hull.heel = shape.boot.heel
    else hull.heel, hull.toe = hull.aft - shape.cabin.heel[1], hull.aft + hull.bend + shape.cabin.heel[2] end
    return hull
end

local function lerp(a, b, t) return a + (b-a)*t end

local function between(a, b, t) return {lerp(a[1],b[1],t), lerp(a[2],b[2],t), lerp(a[3],b[3],t)} end

local function unit(x, y, z)
    local length = sqrt(x*x + y*y + z*z)
    if length < 1e-12 then return 0, 0, 0 end
    return x/length, y/length, z/length
end

-- The outward direction of a surface at one place.
function Hull:normal(surface, a, b)
    local e, place = 0.0005, self[surface]
    local p, q, r, s = place(self,a-e,b), place(self,a+e,b), place(self,a,b-e), place(self,a,b+e)
    local ux, uy, uz = s[1]-r[1], s[2]-r[2], s[3]-r[3]
    local vx, vy, vz = q[1]-p[1], q[2]-p[2], q[3]-p[3]
    return unit(uy*vz - uz*vy, uz*vx - ux*vz, ux*vy - uy*vx)
end

-- A point on a surface, sunk into the body or, with a negative depth, raised above it.
function Hull:at(surface, a, b, depth)
    local p = self[surface](self, a, b)
    if not depth or depth == 0 then return p end
    local x, y, z = self:normal(surface, a, b)
    return {p[1] - depth*x, p[2] - depth*y, p[3] - depth*z}
end

-- Walk along the plan. On the side the way equals Z, around the corners it keeps counting metres.
function Hull:plan(u)
    local s, flat = self.shape, self.flat
    if u >= self.fore and u <= self.aft then return s.width, u, 1, 0 end
    local sign = u < 0 and -1 or 1
    local way = sign < 0 and self.fore - u or u - self.aft
    local finish = sign < 0 and s.front or s.rear
    if way >= self.bend then return flat - (way - self.bend), finish, 0, sign end
    local a = way / s.corner
    return flat + s.corner*cos(a), finish - sign*s.corner*(1 - sin(a)), cos(a), sign*sin(a)
end

-- The place on the way around the plan that lies this far from the middle of the nose (-1) or the tail (1).
function Hull:across(sign, x)
    local way = self.bend + self.flat - x
    return sign < 0 and self.fore - way or self.aft + way
end

-- The wings swell around the wheels and run out within a hand's breadth. "haunch" swells the rear ones by another amount.
function Hull:swell(z, y)
    local s = self.shape.arch
    local away = sqrt((z - (z < 0 and -self.axle or self.axle))^2 + (y - self.hub)^2) - s.radius
    local left = 1 - math.max(0, away) / s.reach
    return left > 0 and (z > 0 and s.haunch or s.flare) * left * left * (3 - 2*left) or 0
end

-- The crease in the side catches the light. Above it the metal turns in towards the windows, below it lies the hollow
-- of a "waist".
function Hull:side(z, y)
    local s, fold = self.shape.shoulder, self.crease(z)
    local above = math.max(0, y - fold)
    return self.flank(math.min(y, fold)) + s.lean*above + s.bend*above*above + (self.hollow and self.hollow(z, fold-y) or 0)
end

-- Where the channel in the side ends at this height. With a "lean" its mouth follows the wheel arch behind it.
function Hull:lip(y)
    local s = self.shape.scoop
    return s.mouth + (s.lean or 0) * (y - self.shape.sill)
end

-- The lower and the upper edge of the channel. It widens evenly towards its mouth, or follows two curves of its own.
function Hull:banks(z)
    if self.upper then return self.lower(z), self.upper(z) end
    local s = self.shape.scoop
    local t = math.max(0, math.min(1, (z-s.from) / (s.mouth-s.from)))
    return lerp(s.start[1], s.low, t), lerp(s.start[2], s.high, t)
end

-- This channel leads the air to the mouth behind the door. It deepens up to there and ends at once. Its bed rises
-- slowly and ends below a sharp upper edge. A "rise" above 1 keeps it shallow in the door and digs in behind it.
function Hull:channel(z, y)
    local s = self.shape.scoop
    if not s or z <= s.from or z > self:lip(y) + 1e-9 then return 0 end
    local low, high = self:banks(z)
    local v = (y-low) / (high-low)
    if v <= 0 or v >= 1 then return 0 end
    local edge, t = math.min(1, v/s.bed, (1-v)/s.lip), (z-s.from) / (self:lip(y)-s.from)
    return s.depth * t^(s.rise or 1) * edge*(2 - edge)
end

function Hull:wall(u, y)
    local x, z, nx, nz = self:plan(u)
    local s, along = self.shape, nx*nx
    local bow = (u < 0 and s.bow.front or s.bow.rear) * (math.min(x, self.flat) / s.width)^2
    local inset = along * (self:side(z, y) + self.taper(z) - self:swell(z, y) + self:channel(z, y))
        + (1-along) * ((u < 0 and self.nose or self.tail)(y) + bow)
    return {x - nx*inset, y, z - nz*inset}
end

local function ledge(hull, u)
    local _, z, nx, nz = hull:plan(u)
    local low, reach = hull:wall(u, hull.top(z)), hull.ledge(z)
    return low, low[1] - nx*reach, low[3] - nz*reach, nx, nz
end

-- The upper edge of the wall, and the edge of the bonnet, the boot or the cabin that the rounded edge leads to. Under
-- the rear pillar of a hatchback it runs in a wider bend than the corner of the wall.
function Hull:rim(u)
    local low, x, z, nx, nz = ledge(self, u)
    if not self.shape.boot and u > self.heel and u < self.toe then
        local a = (u-self.heel) / (self.toe-self.heel) * pi/2
        local _, side, from = ledge(self, self.heel)
        local _, rear, to = ledge(self, self.toe)
        x, z = lerp(rear, side, cos(a)), lerp(from, to, sin(a))
    end
    return low, {x, self:deck(x, z)[2], z}, nx, nz
end

-- Leave the lower edge in its own direction and arrive level from outside, without swelling over a narrow ledge. A
-- "slope" gives the height to arrive from instead, and "low" keeps the curve from rising above its end.
local function roll(from, to, ux, uy, uz, nx, nz, t, slope, low)
    local across, rise = (to[1]-from[1])^2 + (to[3]-from[3])^2, to[2]-from[2]
    local reach = 0.55 * sqrt(across + rise*rise)
    local level = math.min(reach, 0.7*sqrt(across))
    if low then reach = math.min(reach, 0.9 * math.max(0.01, rise) / math.max(0.1, uy)) end
    local b = {from[1] + ux*reach, from[2] + uy*reach, from[3] + uz*reach}
    local c = {to[1] + nx*level, to[2], to[3] + nz*level}
    if slope then c[2] = slope(c[1], c[3]) end
    local p, q = between(from, b, t), between(b, c, t)
    return between(between(p, q, t), between(q, between(c, to, t), t), t)
end

function Hull:crown(u, t)
    local low, high, nx, nz = self:rim(u)
    local below = self:wall(u, low[2] - 0.004)
    local x, y, z = unit(low[1]-below[1], low[2]-below[2], low[3]-below[3])
    return roll(low, high, x, y, z, nx, nz, t, self.shape.dense and function(a, b) return self:deck(a, b)[2] end)
end

-- The upper part of the wall and its rounded edge as one surface, for lamps that lie on both.
function Hull:wing(u, h)
    local _, z = self:plan(u)
    if h <= 0 then return self:wall(u, self.top(z) + h) end
    return self:crown(u, math.min(1, h / self.ledge(z)))
end

-- The bonnet and the boot are crowned across the car. A "dome" says how much of the crown each place along the car gets.
-- The "ridges" of a model rise above that.
function Hull:deck(x, z)
    local front, rear = self.shape.bonnet, self.shape.boot
    local lid = z < front.rear and front or rear and (rear.dome or z > rear.front) and rear or nil
    local y = self.hood(z) + (self.relief and self.relief(x, z) or 0)
    if not lid then return {x, y, z} end
    local dome = self.domes[lid]
    return {x, y + lid.crown * math.max(0, 1 - (x/lid.half)^2) * (dome and dome(z) or 1), z}
end

-- The foot of the rear pillar and the rear window in front of a boot. The pillar leaves the edge of the wall in a bend.
-- "draw" above 1 pulls this bend in, so a slim cabin runs out between wide wings.
local function notch(self, v)
    local foot, draw = self.shape.boot.window, self.shape.boot.draw or 1
    local x, z = (5-v)*foot[1], foot[2]
    if v < 4 then
        local _, side = self:rim(self.heel)
        local a = (v-3) * pi/2
        x, z = lerp(foot[1], side[1], cos(a)^draw), lerp(self.heel, z, sin(a))
    end
    return self:deck(x, z)
end

-- The foot of the cabin. The windscreen stands on a straight line, the rest on the edge of the wall.
function Hull:foot(v)
    local s = self.shape.cabin
    local _, side = self:rim(s.cowl + s.post)
    local x = side[1] - s.post
    if v <= 1 then return {v*x, s.base, s.cowl} end
    if v < 2 then
        local a = (v-1) * pi/2
        return {x + s.post*sin(a), lerp(s.base, side[2], v-1), s.cowl + s.post*(1 - cos(a))}
    end
    if v > 3 and self.shape.boot then return notch(self, v) end
    local u
    if v <= 3 then u = lerp(s.cowl + s.post, self.heel, v-2)
    elseif v <= 4 then u = lerp(self.heel, self.toe, v-3)
    else u = lerp(self.toe, self:across(1, 0), v-4) end
    local _, edge = self:rim(u)
    return edge
end

-- The upper edge of the cabin with its outward direction.
function Hull:head(v)
    local s = self.shape.cabin
    local r, x, z, nx, nz = s.bend, nil, nil, 0, 0
    local flat = s.width - r
    if v <= 1 then x, z, nz = v*flat, s.front, -1
    elseif v <= 2 then
        local a = (v-1) * pi/2
        nx, nz = sin(a), -cos(a)
        x, z = flat + r*nx, s.front + r*(1+nz)
    elseif v <= 3 then x, z, nx = s.width, lerp(s.front+r, s.rear-r, v-2), 1
    elseif v <= 4 then
        local a = (v-3) * pi/2
        nx, nz = cos(a), sin(a)
        x, z = flat + r*nx, s.rear - r*(1-nz)
    else x, z, nz = (5-v)*flat, s.rear, 1 end
    return {x, self.eaves(z), z}, nx, nz
end

-- The side and the tail of the cabin bulge a little, the windscreen stays flat for its wipers. An "arc" lifts the
-- middle of the rear window, so the roof runs out into the tail in one bow.
function Hull:house(v, t)
    local low, high, nx, nz = self:foot(v), self:head(v)
    local p, bulge = between(low, high, t), 4 * self.shape.cabin.bulge * t * (1-t)
    local share = nz < 0 and nx*nx or 1 - nz*nz/2
    local rise = 4 * (self.shape.cabin.arc or 0) * math.max(0, nz) * t * (1-t)
    return {p[1] + bulge*share*nx, p[2] + rise, p[3] + bulge*share*nz}
end

-- The upper edge of the doors. With a "rail" it keeps this distance below the edge of the roof.
function Hull:lintel(z)
    local s = self.shape
    return s.rail and self.eaves(z) - s.rail or s.lintel
end

-- Bend a height above the belt with the upper edge of the doors.
local function bent(self, z, y)
    local s, top, edge = self.shape, self:lintel(z), self.eaves(z)
    if y <= s.belt or top == s.lintel then return y end
    if y <= s.lintel then return lerp(s.belt, top, (y-s.belt) / (s.lintel-s.belt)) end
    return lerp(top, edge, (y-s.lintel) / (edge-s.lintel))
end

-- Where a place on the side of the cabin, given by Z and the height, lies on its way around.
function Hull:locate(z, y)
    local s, v = self.shape.cabin, 2.5
    y = bent(self, z, y)
    local from, to = s.cowl + s.post, self.heel
    local first, last = s.front + s.bend, s.rear - s.bend
    local t
    for _ = 1, 8 do
        local low, high = self:foot(v)[2], self:head(v)[2]
        t = (y-low) / (high-low)
        v = 2 + math.max(0, math.min(1, (z - lerp(from, first, t)) / lerp(to-from, last-first, t)))
    end
    return v, t
end

-- The same for a place on the windscreen (-1) or the rear window (1), given by X and the height.
function Hull:pane(sign, x, y)
    local v = sign < 0 and 1 or 4
    local low, high = self:foot(v), self:head(v)
    local t = (y-low[2]) / (high[2]-low[2])
    local share = x / lerp(low[1], high[1], t)
    return sign < 0 and share or 5 - share, t
end

function Hull:roof(x, z)
    local s = self.shape.roof
    return {x, s.height - self.camber(z) - s.crown*(x/self.shape.cabin.width)^2, z}
end

-- The edge at which the level part of the roof begins. A "flush" roof arrives there with its own slope.
function Hull:lid(v)
    local edge, nx, nz = self:head(v)
    local rim = self.shape.roof.rim
    return self:roof(edge[1] - nx*rim, edge[3] - nz*rim)
end

function Hull:brow(v, t)
    local low, nx, nz = self:head(v)
    local below = self:house(v, 0.99)
    local x, y, z = unit(low[1]-below[1], low[2]-below[2], low[3]-below[3])
    local flush = self.shape.roof.flush
    return roll(low, self:lid(v), x, y, z, nx, nz, t, flush and function(a, b) return self:roof(a, b)[2] end, flush)
end

return Hull
