local Ends = require("games.linden.vehicles.coachwork.ends")
local Glass = require("games.linden.vehicles.glass")
local chrome, mirror, rubber = 0x3dd9dedd, 0x3deef2f4, 0x14191c
local tints = {red = 0xa81f19, amber = 0xe58420, white = 0xdcdad2}
local Lamps = {}

-- What a mirrored bowl shows: the sky in its lower half, the road in its upper half and a dark ground around the bulb.
local function mirrored(loop, x, y, w, r)
    for _, p in ipairs(loop) do
        local across, up = (p[1]-x)/w, (p[2]-y)/r
        local out = math.sqrt(across*across + up*up)
        local sky = 0.5 - 0.5*math.sin(math.max(-1, math.min(1, 2.4*up/math.max(out, 0.2))) * math.pi/2)
        local light = math.floor(60 + (40 + 150*sky) * math.min(1, 0.25 + out))
        p.tint = 0x3d000000 + light*0x10000 + light*0x100 + math.min(255, light+5)
    end
    return loop
end

-- The dark barrel of a projector with its lens, in a lamp with corners.
local function projector(body, foot, tip, r)
    for side = -1, 1, 2 do
        local x, y, z = side*foot[1], foot[2], foot[3]
        body.g:tube(x,y,z, side*tip[1],tip[2],tip[3], 0.62*r,0.6*r,16,0x20282c)
        body.g:tube(side*tip[1],tip[2],tip[3]+0.004, side*tip[1],tip[2],tip[3]-0.004, 0.5*r,0.4*r,16,0x3dd3e2e8)
    end
end

-- A headlamp: a chrome ring, a deep mirrored bowl with its bulb, and a domed clear glass in front. It is round unless
-- it has a "width" of its own, half of it like the radius. A lamp may lie in a sunk field of another colour and have
-- a tinted "glass".
function Lamps.head(body, field, lamp, depth, color)
    local s = lamp or body.shape.headlamp
    local x, y, r, w = s.x, s.y, s.radius, s.width or s.radius
    local at = Ends.opening(body, -1, field, {corners = Ends.box(x-w, y-r, x+w, y+r), radius = s.width and 0.24*r or r,
        steps = not s.width and 5 or nil}, false, depth, color)
    local function rings(steps, color)
        local loops = {}
        for i, step in ipairs(steps) do
            loops[i] = at(step[1]*r, step[2])
            if color == mirror then mirrored(loops[i], x, y, w, r) end
        end
        Ends.ring(body, -1, loops, color)
    end
    if not body.near then
        rings({{0,0}, {0.12,0}}, chrome)
        return rings({{0.12,0}, {0.999,0.01}}, s.glass or mirror)
    end
    rings({{0,0}, {0.03,-0.011}, {0.09,-0.012}, {0.13,0.004}}, chrome)
    rings({{0.13,0.004}, {0.2,0.03}, {0.4,0.054}, {0.7,0.068}, {0.999,0.072}}, mirror)
    rings({{0.13,0.003}, {0.45,-0.007}, {0.999,-0.012}}, s.glass or Glass.clear)
    local u = body.hull:across(-1, x)
    local sunk = depth or 0
    local foot, tip = body.hull:at("wall", u, y, sunk + 0.07), body.hull:at("wall", u, y, sunk + 0.03)
    if s.width then return projector(body, foot, tip, r) end
    for side = -1, 1, 2 do
        body.g:tube(side*foot[1],foot[2],foot[3], side*tip[1],tip[2],tip[3], 0.017,0.012,8,0xfff3cf)
    end
end

-- The lamps at the tail lie in a rubber frame. Ribs divide the red part.
function Lamps.tail(body, field)
    local s = body.shape.taillamp
    local function box(b) return Ends.box(b[1], b[2], b[3], b[4]) end
    local at = Ends.opening(body, 1, field, {corners = box(s.frame), radius = 0.016})
    local loops = {at(0,0), at(0.003,-0.004), at(0.009,-0.004), at(0.011,0.003), at(0.08,0.003)}
    if not body.near then loops = {at(0,0), at(0.08,0.002)} end
    Ends.ring(body, 1, loops, rubber)
    local function carry(places)
        local result = {}
        for i, p in ipairs(places) do result[i] = {body.hull:across(1, p[1]), p[2]} end
        return result
    end
    local function lens(b, color) body:block("wall", box(b), 0.005, 0.006, color, carry, true) end
    local r, ribs = s.red, body:steps(4, 1)
    local step = (r[4]-r[2]) / ribs
    for i = 0, ribs-1 do lens({r[1], r[2] + i*step, r[3], r[2] + (i+1)*step - 0.002}, tints.red) end
    lens(s.amber, tints.amber)
    lens(s.white, tints.white)
end

return Lamps
