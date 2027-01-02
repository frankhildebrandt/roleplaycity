local Ends = require("games.linden.vehicles.coachwork.ends")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Lamps = require("games.linden.vehicles.coachwork.lamps")
local Window = require("games.linden.vehicles.transit.bus.window")
local dark, slat, steel, red = 0x0d1215, 0x3d2c373d, 0x3d8b9698, 0xa81f19
-- The tail from below: a bumper, the lid of the engine between two upright lamps, and the rear window in a black field.
local Tail = {}

local function bumper(body, reach)
    local s = body.shape
    local xs, high = Ends.spread(0, reach, body:steps(14, 5)), s.lid.low
    local rows = {{s.low + 0.012, sink = 0.035}, {s.low, sink = 0.003}, {0.305, sink = 0}}
    Ends.plate(body, 1, xs, rows, body.plastic)
    rows = Ends.spread(0.305, high - body:steps(Joint.edge, 0), body:steps(4, 2))
    Joint.insert(rows, high, body.near, function(y, sink) return {y, sink = sink} end)
    Ends.plate(body, 1, xs, rows)
    if not body.near then return end
    Ends.lens(body, 1, Ends.box(0.62, 0.36, 0.78, 0.4), 0.004, red)
    Ends.lens(body, 1, Ends.box(0, 0.497, 0.27, 0.512), 0.018, steel)
end

-- The lid with its joint, a handle and the grille of the radiator.
local function lid(body)
    local s = body.shape
    local low, high, half = s.lid.low + body:steps(Joint.edge, 0), s.rearlight.from, s.lid.half
    local corners = {{0,0.69}, {0.62,0.69}, {0.66,0.95}, {0,0.95}}
    local at = Ends.opening(body, 1, Ends.box(0, low, half, high), {corners = corners, radius = 0.03, pieces = {5,3,5,3}, far = {2,1,2,1}}, true)
    Ends.ring(body, 1, {at(0, 0), at(0.005, 0.003), at(0.009, 0.035)}, Window.rubber)
    Ends.patch(body, 1, corners, 0.035, dark)
    if not body.near then return end
    for i = 0, 6 do Ends.rib(body, 1, 0.64, 0.715 + i*0.035, 0.008, 0.032, slat) end
    Ends.plate(body, 1, {{half - 0.0075, sink = -0.003}, {half - 0.0015, sink = -0.003}}, Ends.spread(low, high, 4), Joint.color)
    Ends.lens(body, 1, Ends.box(0, 1.0, 0.11, 1.03), 0.012, Window.rubber)
end

local function glass(body, reach)
    local s = body.shape
    local w = s.rearlight
    Window.build(body, {0, w.from, reach, s.band[2]}, {0, w.low, w.x, w.high}, {round = w.round, sign = 1,
        blend = body:steps(3, 2), pieces = body.near and {10,6,10} or {4,2,4}, glass = {10, 3}})
    Ends.lens(body, 1, Ends.box(0, 2.39, 0.25, 2.42), 0.006, red)
end

function Tail.build(body)
    local reach = body.hull.flat + body.hull.bend
    bumper(body, reach)
    lid(body)
    Lamps.tail(body, Ends.box(body.shape.lid.half, body.shape.lid.low + body:steps(Joint.edge, 0), reach, body.shape.rearlight.from))
    glass(body, reach)
end

return Tail
