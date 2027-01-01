local Ends = require("games.linden.vehicles.coachwork.ends")
local Glass = require("games.linden.vehicles.glass")
local Outline = require("games.linden.vehicles.coachwork.outline")
local chrome, mirror, rubber, black = 0x3dd9dedd, 0x3deef2f4, 0x14191c, 0x0c1013
local tints = {red = 0xa81f19, amber = 0xe58420, white = 0xdcdad2, smoke = 0x4a1512, clear = 0x9a8f80}
local Lamps = {}

-- What a mirrored bowl shows: the sky in its lower half, the road in its upper half and a dark ground around the bulb.
local function mirrored(loop, x, y, r)
    for _, p in ipairs(loop) do
        local across, up = (p[1]-x)/r, (p[2]-y)/r
        local out = math.sqrt(across*across + up*up)
        local sky = 0.5 - 0.5*math.sin(math.max(-1, math.min(1, 2.4*up/math.max(out, 0.2))) * math.pi/2)
        local light = math.floor(60 + (40 + 150*sky) * math.min(1, 0.25 + out))
        p.tint = 0x3d000000 + light*0x10000 + light*0x100 + math.min(255, light+5)
    end
    return loop
end

-- Rings between loops that "at" provides for a margin and a depth. Margins count in parts of the radius.
local function rings(body, at, unit, steps, color)
    local loops, x, y, r = {}, unpack(unit)
    for i, step in ipairs(steps) do
        loops[i] = at(step[1]*r, step[2])
        if color == mirror then mirrored(loops[i], x, y, r) end
    end
    Ends.ring(body, -1, loops, color)
end

-- A round lamp: a chrome ring, a deep mirrored bowl with its bulb, and a domed clear glass in front.
local function round(body, field)
    local s = body.shape.headlamp
    local x, y, r = s.x, s.y, s.radius
    local unit = {x, y, r}
    local at = Ends.opening(body, -1, field, {corners = Ends.box(x-r, y-r, x+r, y+r), radius = r, steps = 6})
    if not body.near then
        rings(body, at, unit, {{0,0}, {0.12,0}}, chrome)
        return rings(body, at, unit, {{0.12,0}, {0.999,0.01}}, mirror)
    end
    rings(body, at, unit, {{0,0}, {0.03,-0.011}, {0.09,-0.012}, {0.13,0.004}}, chrome)
    rings(body, at, unit, {{0.13,0.004}, {0.2,0.03}, {0.4,0.054}, {0.7,0.068}, {0.999,0.072}}, mirror)
    rings(body, at, unit, {{0.13,0.003}, {0.45,-0.007}, {0.999,-0.012}}, Glass.clear)
    local u = body.hull:across(-1, x)
    local bulb, back = body.hull:at("wall", u, y, 0.03), body.hull:at("wall", u, y, 0.072)
    for side = -1, 1, 2 do
        body.g:tube(side*back[1],y,back[3], side*bulb[1],y,bulb[3], 0.018,0.012,8,0x9ba3a5)
    end
end

-- A bowl of its own in a dark housing, with a chrome rim.
local function bowl(body, unit, floor)
    local x, y, r = unpack(unit)
    local function at(margin, depth) return body.sink(Outline.circle(x, y, r-margin, 16), depth) end
    rings(body, at, unit, {{0,floor}, {0.02,floor-0.03}, {0.12,floor-0.03}}, chrome)
    rings(body, at, unit, {{0.12,floor-0.03}, {0.3,floor-0.008}, {0.62,floor-0.002}, {0.999,floor-0.001}}, mirror)
end

-- The corners of a field, moved inwards.
local function inset(corners, m)
    local a, b, c, d = unpack(corners)
    return {{a[1]+m,a[2]+m}, {b[1]-m,b[2]+m}, {c[1]-m,c[2]-m}, {d[1]+m,d[2]-m}}
end

-- A wide lamp that may reach around the corner of the car: bowls in a dark housing above a bright line, an indicator at
-- the outer end and one clear cover over everything.
local function band(body, field)
    local s, floor = body.shape.headlamp, 0.05
    local at = Ends.opening(body, -1, field, {corners = s.corners, radius = s.round})
    local function fill(corners, depth, color) Ends.patch(body, -1, corners, depth, color) end
    if not body.near then
        Ends.ring(body, -1, {at(0,0), at(0.01,0.004)}, chrome)
        fill(inset(s.corners, 0.01), 0.004, black)
        for _, u in ipairs(s.units) do fill(Ends.box(u[1]-0.8*u[3], u[2]-0.8*u[3], u[1]+0.8*u[3], u[2]+0.8*u[3]), 0.001, tints.white) end
        return fill(s.amber, 0.001, tints.clear)
    end
    Ends.ring(body, -1, {at(0,0), at(0.002,-0.003), at(0.006,-0.003), at(0.008,0.003)}, chrome)
    Ends.ring(body, -1, {at(0.008,0.003), at(0.012,floor)}, black)
    fill(inset(s.corners, 0.008), floor, black)
    for _, unit in ipairs(s.units) do bowl(body, unit, floor) end
    fill(s.line, 0.008, 0x3df4f6f8)
    fill(s.amber, 0.011, tints.clear)
    fill(inset(s.corners, 0.006), 0.001, Glass.clear)
end

function Lamps.head(body, field)
    return (body.shape.headlamp.radius and round or band)(body, field)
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
