local Ends = require("games.linden.vehicles.coachwork.ends")
local Glass = require("games.linden.vehicles.glass")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Lamps = require("games.linden.vehicles.coachwork.lamps")
local Window = require("games.linden.vehicles.transit.bus.window")
local dark, rib, white = 0x0d1215, 0x3d2c373d, 0x3dd8dcd8
-- The face of the bus: a bumper with two intakes, the bright panel with the lamps and the tall windscreen, which bends
-- around both corners and covers the board of the line.
local Nose = {}

-- The same body with another colour for its panels.
local function tinted(body, color)
    return setmetatable({paint = color}, {__index = body, __newindex = body})
end

local function bumper(body, reach)
    local s = body.shape
    local low, high, from, to = 0.305, s.bumper.high, 0.36, 0.9
    Ends.plate(body, -1, Ends.spread(0, reach, body:steps(12, 5)),
        {{s.low + 0.012, sink = 0.035}, {s.low, sink = 0.003}, {low, sink = 0}}, body.plastic)
    local top = high - body:steps(Joint.edge, 0)
    local function plain(a, b, steps) Ends.plate(body, -1, Ends.spread(a, b, steps), Ends.spread(low, top, body:steps(4, 2))) end
    plain(0, from, body:steps(3, 1))
    plain(to, reach, body:steps(6, 2))
    local corners = {{0.4,0.345}, {0.85,0.345}, {0.82,0.47}, {0.44,0.47}}
    local at = Ends.opening(body, -1, Ends.box(from, low, to, top), {corners = corners, radius = 0.025, pieces = {4,4,4,4}, far = {1,2,1,2}})
    Ends.ring(body, -1, {at(0, 0), at(0.006, 0.003), at(0.01, 0.04)}, Window.rubber)
    Ends.patch(body, -1, corners, 0.04, dark)
    if body.near then
        for i = 0, 2 do Ends.lens(body, -1, Ends.box(0.43, 0.372 + i*0.032, 0.83, 0.381 + i*0.032), -0.02, rib, 0.03) end
        Ends.lens(body, -1, Ends.box(0.98, 0.39, 1.13, 0.43), 0.004, white)
        Ends.plate(body, -1, Ends.spread(0, reach, 12), {{top, sink = 0}, {high - 0.003, sink = Joint.floor}, {high + 0.003, sink = Joint.floor},
            {high + Joint.edge, sink = 0}})
    end
end

local function face(body, reach)
    local s = body.shape
    local low, high, split = s.bumper.high + body:steps(Joint.edge, 0), s.windscreen.from, 0.45
    Ends.plate(body, -1, Ends.spread(0, split, body:steps(4, 1)), Ends.spread(low, high, 3))
    Lamps.head(body, Ends.box(split, low, 1.2, high))
    Ends.plate(body, -1, Ends.spread(1.2, reach, body:steps(3, 1)), Ends.spread(low, high, 3))
end

-- The black sheet below the windscreen ends at both sides in the frame of the glass.
local function windscreen(body, reach)
    local s, hull = body.shape, body.hull
    local w = s.windscreen
    Window.build(body, {0, w.from, reach, s.band[2]}, {0, w.low, w.x, w.high}, {round = w.round, sign = -1,
        blend = body:steps(3, 2), pieces = body.near and {10,6,10} or {4,2,4}, glass = {12, 5}, lining = 0x3a4549})
    local u = hull:across(-1, 0.45)
    local low, high = hull:at("wall", u, w.low + 0.01, -0.004), hull:at("wall", u, w.high, -0.004)
    Glass.screen(body.g, {0.93, low[2], low[3]}, {0.93, high[2], high[3]})
end

function Nose.build(body)
    local reach = body.hull.flat + body.hull.bend
    bumper(body, reach)
    face(tinted(body, body.accent), reach)
    windscreen(body, reach)
end

return Nose
