local Bumper = require("games.linden.vehicles.coachwork.bumper")
local Ends = require("games.linden.vehicles.coachwork.ends")
local glass, dark, red = 0x1550707c, 0x12181b, 0xa81f19

local function house(body)
    local hull, cabin = body.hull, {}
    for i, v in ipairs({0, 1, 2, 3, 4, 5}) do cabin[i] = {hull:foot(v), (hull:head(v)), hull:lid(v)} end
    body:grid(cabin, function(i, k) return k == 2 and body.top or i == 2 and (body.shape.canopy or body.paint) or i == 4 and body.paint or glass end)
    body:quad(hull:lid(1), {0, hull:lid(0)[2], hull:lid(0)[3]}, {0, hull:lid(5)[2], hull:lid(5)[3]}, hull:lid(4), body.top)
end

-- The windscreen, and the backrests in a dark opening.
local function open(body)
    local s, hull, spec = body.shape, body.hull, body.spec
    local screen, y = {}, s.belt - 0.06
    for i, v in ipairs({0, 1, 2}) do screen[i] = {hull:foot(v), (hull:head(v))} end
    body:grid(screen, function(i) return i == 1 and glass or s.screen or body.paint end)
    local front, side, rear = hull:foot(1), hull:foot(3), hull:foot(4)
    body:grid({{{0,y,front[3]}, {0,y,rear[3]}}, {{front[1],y,front[3]}, {rear[1],y,rear[3]}}, {{side[1],y,front[3]}, {side[1],y,side[3]}}}, dark)
    local z, from, to = spec.seatZ + 0.2, -spec.seatX - 0.24, -spec.seatX + 0.24
    for _, back in ipairs({false, true}) do
        body:grid({{{from,y,z}, {from,y+0.34,z}}, {{to,y,z}, {to,y+0.34,z}}}, s.seats.leather, back)
    end
end

-- Both bumpers as plain strips around the corners. A painted one with a face of its own keeps the dark band along
-- its upper edge.
local function bumpers(body)
    local b, hull, tone = body.shape.bumper, body.hull, Bumper.color(body.shape, body.paint)
    local band = b.face and tone == body.paint and b.low + 0.67*(b.high-b.low) or b.high
    for sign = -1, 1, 2 do
        local rows = {}
        for i, u in ipairs({hull:across(sign, 0), hull:across(sign, hull.flat), sign < 0 and b.front or b.rear}) do
            rows[i] = {Bumper.at(hull, u, b.low, 0), Bumper.at(hull, u, band, 0), Bumper.at(hull, u, b.high, 0),
                       Bumper.at(hull, u, b.high, i < 3 and b.out or b.side)}
        end
        body:grid(rows, function(_, k) return k == 1 and tone or body.plastic end, sign > 0)
    end
end

-- Wide cladding as a dark edge around the wheels.
local function arches(body)
    local s, hull = body.shape, body.hull
    if not s.cladding or s.cladding.square == 0 then return end
    local r, lip = s.arch.radius, s.arch.radius + s.cladding.lip + s.cladding.square/2
    for sign = -1, 1, 2 do
        local rows = {}
        for i, p in ipairs({{-1,0}, {-0.7,0.75}, {0.7,0.75}, {1,0}}) do
            local function at(reach)
                return hull:at("wall", sign*hull.axle + p[1]*reach, p[2] > 0 and hull.hub + p[2]*reach or s.low, -0.02)
            end
            rows[i] = {at(r), at(lip)}
        end
        body:grid(rows, body.plastic)
    end
end

-- The band of the tail lamps. One that reaches around the bend of the tail needs two pieces.
local function band(body, lid)
    local flat, low, high, finish = body.hull.flat, lid[1][2], lid[4][2], lid[2][1]
    local pieces = finish > flat + 0.05 and {{0, flat}, {flat, finish}} or {{0, finish}}
    for _, x in ipairs(pieces) do Ends.patch(body, 1, Ends.box(x[1], low, x[2], high), -0.02, red) end
end

-- The dark places of a sports car: its open tail with the band of its lamps and the mouth behind the door. A channel with
-- a "tone" of its own is dark over its whole length.
local function openings(body)
    local s, hull = body.shape, body.hull
    local m, half = s.scoop, s.stern.diffuser.half
    Ends.patch(body, 1, s.stern.recess.corners, -0.003, dark)
    Ends.patch(body, 1, s.stern.panel.corners, -0.003, dark)
    Ends.patch(body, 1, Ends.box(0, s.low, half, s.stern.low), -0.003, dark)
    if s.taillamp.lid then band(body, s.taillamp.lid) end
    if not m then return end
    local function at(z, y) return hull:at("wall", z, y, -0.02) end
    local low, high = hull:banks(m.mouth)
    local a, b, from, to = m.mouth - 0.1, m.mouth - 0.06, low, high
    if m.tone then a, b, from, to = m.from, m.from, hull:banks(m.from) end
    body:quad(at(a, from), at(b, to), at(hull:lip(high), high), at(hull:lip(low), low), dark)
end

-- The outline of the car for the far distance: the same hull with few corners and tinted windows. Wide corners of the
-- plan need a place in their middle.
return function(body)
    local s, hull = body.shape, body.hull
    local wide = s.corner > 0.4 and hull.bend/2
    local plan = {{hull:across(-1,0)}, {hull:across(-1,hull.flat)}}
    if wide then plan[#plan+1] = {hull.fore - wide} end
    plan[#plan+1] = {hull.fore}
    for sign = -1, 1, 2 do
        local z, r = sign*hull.axle, s.arch.radius
        for _, p in ipairs({{-r,0}, {-0.7*r,0.95}, {0.7*r,0.95}, {r,0}}) do
            plan[#plan+1] = {z + p[1], p[2] > 0 and hull.hub + 0.75*r or nil}
        end
    end
    plan[#plan+1] = {hull.aft}
    if wide then plan[#plan+1] = {hull.aft + wide} end
    plan[#plan+1] = {hull:across(1,hull.flat)}
    plan[#plan+1] = {hull:across(1,0)}
    local rows = {}
    for i, p in ipairs(plan) do
        local low, high = hull:rim(p[1])
        rows[i] = {hull:wall(p[1], p[2] or s.low), low, high}
    end
    body:grid(rows, body.paint)
    if s.soft then open(body) else house(body) end
    for sign = -1, s.boot and 1 or -1, 2 do
        local v = sign < 0 and 0 or 5
        local _, middle = hull:rim(hull:across(sign, 0))
        local _, corner = hull:rim(hull:across(sign, hull.flat))
        local _, side = hull:rim(sign < 0 and hull.fore or hull.aft)
        local foot, post, door = hull:foot(v), hull:foot(v - sign), hull:foot(v - 2*sign)
        body:grid({{middle, foot}, {corner, post}, {side, door}}, sign > 0 and s.bed and dark or body.paint, sign > 0)
    end
    body.g:box(0, s.low + 0.185, 0, 2*s.width - 0.276, 0.36, 2*math.min(-s.front - 0.15, hull.axle + s.arch.radius), dark)
    local lamp = s.headlamp
    local r = lamp.radius and 0.85*lamp.radius
    local w = lamp.width and 0.85*lamp.width or r
    Ends.patch(body, -1, r and Ends.box(lamp.x-w, lamp.y-r, lamp.x+w, lamp.y+r) or lamp.corners, lamp.wing and -0.02 or -0.004, 0xdde8e7, lamp.wing and "wing")
    Ends.patch(body, 1, Ends.corners(s.taillamp.red), -0.004, red)
    if s.snout then Ends.patch(body, -1, s.snout.mouth.corners, -0.004, dark) end
    if s.stern then openings(body) end
    bumpers(body)
    arches(body)
end
