local Ends = require("games.linden.vehicles.coachwork.ends")
local Glass = require("games.linden.vehicles.glass")
local Outline = require("games.linden.vehicles.coachwork.outline")
local chrome, mirror, rubber, black = 0x3dd9dedd, 0x3deef2f4, 0x14191c, 0x0c1013
local tints = {red = 0xa81f19, amber = 0xe58420, white = 0xdcdad2, smoke = 0x4a1512, clear = 0xd6d3ca}
local Lamps = {}

-- What a mirrored bowl shows: the sky in its lower half, the road in its upper half and a dark ground around the bulb.
local function mirrored(loop, x, y, r, w)
    for _, p in ipairs(loop) do
        local across, up = (p[1]-x)/(w or r), (p[2]-y)/r
        local out = math.sqrt(across*across + up*up)
        local sky = 0.5 - 0.5*math.sin(math.max(-1, math.min(1, 2.4*up/math.max(out, 0.2))) * math.pi/2)
        local light = math.floor(60 + (40 + 150*sky) * math.min(1, 0.25 + out))
        p.tint = 0x3d000000 + light*0x10000 + light*0x100 + math.min(255, light+5)
    end
    return loop
end

-- Rings between loops that "at" provides for a margin and a depth. Margins count in parts of the radius. The
-- last number of a unit is its half width, if that is another one.
local function rings(body, at, unit, steps, color, surface)
    local loops, x, y, r, w = {}, unpack(unit)
    for i, step in ipairs(steps) do
        loops[i] = at(step[1]*r, step[2])
        if color == mirror then mirrored(loops[i], x, y, r, w) end
    end
    Ends.ring(body, -1, loops, color, surface)
end

-- What stands in the middle of a bowl: its bulb, or the dark barrel of a projector with its lens.
local function source(body, s, sunk)
    local u, g, r = body.hull:across(-1, s.x), body.g, s.radius
    local tip, back = body.hull:at("wall", u, s.y, sunk + 0.03), body.hull:at("wall", u, s.y, sunk + 0.072)
    for side = -1, 1, 2 do
        local x, y, z = side*tip[1], s.y, tip[3]
        if s.width then
            g:tube(side*back[1],y,back[3], x,y,z, 0.62*r,0.6*r,16,0x20282c)
            g:tube(x,y,z+0.004, x,y,z-0.004, 0.5*r,0.4*r,16,0x3dd3e2e8)
        else g:tube(side*back[1],y,back[3], x,y,z, 0.018,0.012,8,0x9ba3a5) end
    end
end

-- A lamp with one bowl: a chrome ring, a deep mirror and a domed clear glass in front. It is round unless it has a
-- "width" of its own, half of it like the radius. It may have a tinted "glass" and lie in a sunk field of another colour.
local function single(body, field, s, depth, color)
    local x, y, r, w = s.x, s.y, s.radius, s.width or s.radius
    local unit = {x, y, r, w}
    local hole = {corners = Ends.box(x-w, y-r, x+w, y+r), radius = s.width and 0.24*r or r, steps = not s.width and 6 or nil}
    local at = Ends.opening(body, -1, field, hole, false, depth, color)
    if not body.near then
        rings(body, at, unit, {{0,0}, {0.12,0}}, chrome)
        return rings(body, at, unit, {{0.12,0}, {0.999,0.01}}, s.glass or mirror)
    end
    rings(body, at, unit, {{0,0}, {0.03,-0.011}, {0.09,-0.012}, {0.13,0.004}}, chrome)
    rings(body, at, unit, {{0.13,0.004}, {0.2,0.03}, {0.4,0.054}, {0.7,0.068}, {0.999,0.072}}, mirror)
    rings(body, at, unit, {{0.13,0.003}, {0.45,-0.007}, {0.999,-0.012}}, s.glass or Glass.clear)
    source(body, s, depth or 0)
end

-- A bowl of its own in a dark housing, with a chrome rim.
local function bowl(body, unit, floor, surface, pieces)
    local x, y, r = unpack(unit)
    local function at(margin, depth) return body.sink(Outline.circle(x, y, r-margin, pieces or 16), depth) end
    rings(body, at, unit, {{0,floor}, {0.02,floor-0.03}, {0.12,floor-0.03}}, chrome, surface)
    rings(body, at, unit, {{0.12,floor-0.03}, {0.3,floor-0.008}, {0.62,floor-0.002}, {0.999,floor-0.001}}, mirror, surface)
end

-- The corners of a field, moved inwards.
local function inset(corners, m)
    local a, b, c, d = unpack(corners)
    return {{a[1]+m,a[2]+m}, {b[1]-m,b[2]+m}, {c[1]-m,c[2]-m}, {d[1]+m,d[2]-m}}
end

-- The outline of a lamp on the wing, where a stencil has left the metal open.
local function wing(body)
    local s = body.shape.headlamp
    body.stencil:fill(body)
    body.stencil = nil
    return function(margin, depth)
        return body.sink(Outline.round(s.corners, margin, math.max(0.001, s.round-margin), body:steps(3, 1), body.near and s.pieces or {1,1,1,1}), depth)
    end
end

-- A wide lamp that may reach around the corner of the car: bowls in a dark housing above a bright line, an indicator at
-- the outer end and one clear cover over everything. The "ground" around it is painted unless it has a colour. A lamp on
-- the wing has no field of its own.
local function band(body, field, ground)
    local s, floor = body.shape.headlamp, 0.05
    local surface = s.wing and "wing"
    local at = surface and wing(body) or Ends.opening(body, -1, field, {corners = s.corners, radius = s.round, pieces = s.pieces, far = s.far}, nil, nil, ground)
    local rim = s.dark and rubber or chrome
    local function fill(corners, depth, color) Ends.patch(body, -1, corners, depth, color, surface) end
    local function ring(loops, color) Ends.ring(body, -1, loops, color, surface) end
    if not body.near then
        if not surface then ring({at(0,0), at(0.01,0.004)}, rim) end
        fill(surface and s.corners or inset(s.corners, 0.01), 0.004, black)
        for _, u in ipairs(s.units) do fill(Ends.box(u[1]-0.8*u[3], u[2]-0.8*u[3], u[1]+0.8*u[3], u[2]+0.8*u[3]), 0.001, tints.white) end
        return fill(s.amber, 0.001, tints.clear)
    end
    ring({at(0,0), at(0.002,-0.003), at(0.006,-0.003), at(0.008,0.003)}, rim)
    ring({at(0.008,0.003), at(0.012,floor)}, black)
    fill(inset(s.corners, 0.008), floor, black)
    for _, unit in ipairs(s.units) do bowl(body, unit, floor, surface, s.facets) end
    if s.line then fill(s.line, 0.008, 0x3df4f6f8) end
    fill(s.amber, 0.011, tints.clear)
    Ends.patch(body, -1, inset(s.corners, 0.006), 0.001, Glass.clear, surface, surface and 3)
end

-- A mask has several lamps and names each of them with the depth and the colour of its ground.
function Lamps.head(body, field, lamp, depth, color)
    lamp = lamp or body.shape.headlamp
    if not lamp.radius then return band(body, field, color) end
    return single(body, field, lamp, depth, color)
end

-- The lamps at the tail lie in a rubber frame. Ribs divide the red part, which may go on in a dark panel across the lid of the boot.
function Lamps.tail(body, field)
    local s = body.shape.taillamp
    local frame = Ends.corners(s.frame)
    local at = Ends.opening(body, 1, field, {corners = frame, radius = 0.016})
    local loops = {at(0,0), at(0.003,-0.004), at(0.009,-0.004), at(0.011,0.003)}
    if not body.near then loops = {at(0,0), at(0.008,0.002)} end
    Ends.ring(body, 1, loops, rubber)
    Ends.patch(body, 1, inset(frame, body:steps(0.01, 0.007)), body:steps(0.003, 0.002), rubber)
    local function lens(corners, color) Ends.lens(body, 1, corners, 0.006, color) end
    local r, ribs = Ends.corners(s.red), body:steps(s.ribs or 1, 1)
    local function side(from, to, t) return {from[1] + (to[1]-from[1])*t, from[2] + (to[2]-from[2])*t} end
    for i = 0, ribs-1 do
        local low, high = i/ribs, (i+0.95)/ribs
        lens({side(r[1],r[4],low), side(r[2],r[3],low), side(r[2],r[3],high), side(r[1],r[4],high)}, tints.red)
    end
    lens(Ends.corners(s.amber), s.smoked and tints.smoke or tints.amber)
    lens(Ends.corners(s.white), tints.white)
    if s.lid then
        Ends.lens(body, 1, Ends.corners(s.panel), 0.003, rubber)
        lens(s.lid, tints.red)
    end
end

return Lamps
