-- The outside of the sick bay: its box with skirts, windows, the sliding door and the step at the back.
local Body = require("games.linden.vehicles.coachwork.body")
local Ends = require("games.linden.vehicles.coachwork.ends")
local Arch = require("games.linden.vehicles.transit.arch")
local Crest = require("games.linden.vehicles.transit.ambulance.crest")
local Shape = require("games.linden.vehicles.transit.ambulance.shape")
local Box = {}
local black, dark, tinted, metal, chrome = 0x1a2023, 0x243138, 0x3d27343a, 0xbac6c6, 0x3dd9dedd
local spread = Ends.spread

-- Level lines around the corner of one end, from the side to the place {x}, or to the middle.
local function bend(body, sign, lines, color, to)
    local _, flat, side = body.hull:corner(sign)
    local xs = spread(flat, side, body:steps(5, 2))
    if to then table.insert(xs, 1, to) end
    Ends.plate(body, sign, xs, lines, color)
end

-- One side between two places along the car.
local function wall(body, from, to, low, high, color)
    local pieces = math.max(1, math.ceil((to-from)/body:steps(0.6, 5)))
    local rows = {}
    for i, z in ipairs(spread(from, to, pieces)) do rows[i] = {{z, low}, {z, high}} end
    body:skin("wall", rows, color or body.paint)
end

-- Panels of plastic cover the chassis between the wheels and behind them.
local function skirts(body)
    local s, hull = body.shape, body.hull
    local from, to = hull:shoulder(-1, 1), hull:shoulder(1, 1)
    for _, part in ipairs({{from, hull.axle-s.arch.radius}, {hull.axle+s.arch.radius, to}}) do
        wall(body, part[1], part[2], s.low, 0.6, black)
        wall(body, part[1], part[2], 0.6, s.skirt)
    end
    Arch.fender(body, 1, s.skirt)
    Arch.well(body, 1)
    Arch.lip(body, 1)
    bend(body, -1, {s.low, 0.6, s.skirt}, dark, 0)
    bend(body, 1, {0.6, s.skirt}, body.paint, 0)
end

local function shell(body, canopy)
    local s, hull = body.shape, body.hull
    local from, to = hull:shoulder(-1, 1), hull:shoulder(1, 1)
    wall(body, from, to, s.skirt, s.skirt + 0.03, metal)
    wall(body, from, to, s.skirt + 0.03, canopy.shape.low)
    wall(body, canopy.hull:shoulder(-1, 2.8), to, canopy.shape.low, s.top)
    bend(body, -1, {s.skirt, canopy.shape.low}, body.paint, 0)
    bend(body, 1, {s.skirt, s.top})
    Ends.plate(body, 1, {0, 1.06}, {2.83, s.top})
end

-- The dark windows are glued on flush. Only the right side has one in its sliding door.
local function windows(body)
    local s = body.shape
    local w = s.window
    for _, place in ipairs(s.windows) do
        local corners = Ends.box(place[1]-w.half, w.low, place[1]+w.half, w.high)
        body:block("wall", corners, 0.07, 0.005, black, nil, nil, place.right)
        body:block("wall", Ends.box(place[1]-w.half+0.025, w.low+0.025, place[1]+w.half-0.025, w.high-0.025), 0.05, 0.008, tinted, nil, nil, place.right)
    end
end

-- The cooler of the sick bay, a vent and the foot of the aerial.
local function fittings(body)
    local g = body.g
    g:box(0, 3.045, 1.75, 0.9, 0.09, 0.72, 0xe4e7e1)
    g:box(0, 3.03, 1.36, 0.8, 0.06, 0.1, dark)
    for i = -3, 3 do g:box(i*0.11, 3.093, 1.75, 0.04, 0.008, 0.6, 0x9aa7a8) end
    g:tube(-0.55, 2.995, 0.4, -0.55, 3.05, 0.4, 0.13, 0.11, 14, metal)
    g:tube(0.6, 2.995, -0.9, 0.6, 3.03, -0.9, 0.035, 0.028, 10, dark)
    g:tube(0.6, 3.03, -0.9, 0.6, 3.14, -0.87, 0.006, 0.004, 5, dark)
end

-- The joint and the grip of the sliding door, and the rail in which it runs to the back.
local function sliding(body)
    local function strip(z1, y1, z2, y2, color, height)
        local rows = {}
        for i, z in ipairs({z1, z2}) do
            rows[i] = {body.hull:at("wall", z, y1, -height), body.hull:at("wall", z, y2, -height)}
        end
        body:grid(rows, color, false, true)
    end
    local front, back, low, high = -1.0, -0.06, 1.075, 2.78
    strip(front-0.006, low, front+0.006, high, black, 0.0015)
    strip(back-0.006, low, back+0.006, high, black, 0.0015)
    strip(front, low-0.006, back, low+0.006, black, 0.0015)
    strip(front, high-0.006, back, high+0.006, black, 0.0015)
    if not body.near then return end
    body:block("wall", Ends.box(0.0, 1.465, 1.05, 1.505), 0.01, 0.012, metal, nil, nil, true)
    body:block("wall", Ends.box(0.01, 1.479, 1.04, 1.491), 0.004, 0.014, black, nil, nil, true)
    body:block("wall", Ends.box(-0.27, 1.64, -0.11, 1.76), 0.02, 0.003, black, nil, nil, true)
    body:block("wall", Ends.box(-0.17, 1.65, -0.14, 1.75), 0.008, 0.022, chrome, nil, nil, true)
end

-- The step at the back is the bumper as well. Lamps stand beside the doors' lower edge.
local function stern(body)
    local g, near = body.g, body.near
    g:box(0, 0.52, 3.42, 2.16, 0.18, 0.18, black)
    g:box(0, 0.617, 3.42, 2.1, 0.014, 0.17, metal)
    if near then for i = -9, 9 do g:box(i*0.11, 0.626, 3.42, 0.06, 0.005, 0.13, 0x8f9a9d) end end
    g:box(0, 0.529, 3.514, 0.54, 0.13, 0.012, 0xfff8de)
    for side = -1, 1, 2 do
        g:box(side*0.945, 0.83, 3.452, 0.215, 0.3, 0.03, black)
        g:box(side*0.945, 0.905, 3.46, 0.18, 0.11, 0.026, 0xa81f19)
        g:box(side*0.945, 0.795, 3.46, 0.18, 0.09, 0.026, 0xe58420)
        g:box(side*0.945, 0.72, 3.46, 0.18, 0.04, 0.026, 0xa81f19)
        g:box(side*0.8, 0.52, 3.512, 0.2, 0.05, 0.01, 0xc7312b)
    end
end

-- Dark rubber joins the cab and the box.
local function bellows(g)
    g:box(0, 1.72, -1.29, 1.9, 1.5, 0.11, dark)
end

function Box.build(g, level, paint, accent)
    local body, canopy = Body.new(g, Shape.box, level, paint, accent), Body.new(g, Shape.canopy, level, paint, accent)
    skirts(body)
    shell(body, canopy)
    windows(body)
    Crest.hood(canopy)
    Crest.beam(Body.new(g, Shape.beam, level, paint, accent))
    sliding(body)
    stern(body)
    bellows(g)
    if body.near then fittings(body) end
end

return Box
