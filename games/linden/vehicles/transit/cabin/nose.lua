local Ends = require("games.linden.vehicles.coachwork.ends")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Lamps = require("games.linden.vehicles.coachwork.lamps")
local grille = require("games.linden.vehicles.coachwork.grille")
local Bumper = require("games.linden.vehicles.transit.cabin.bumper")
local box, spread, columns, black = Ends.box, Ends.spread, Bumper.columns, Bumper.black
-- The front of a transporter: a short bonnet, with the grille between two tall lamps.
local Nose = {}

-- Heights at which the nose has rows, from the sill to the cowl, with the joint below the bonnet. The side repeats
-- them, so both meet without a gap. A section of plain plastic is "dark".
function Nose.lines(body)
    local s = body.shape
    local bonnet = spread(s.lamp.high, s.cowl, body:steps(8, 2))
    if body.near then
        for k = 4, 2, -1 do table.insert(bonnet, 2, {s.lamp.high + Joint.edge + Joint.full[k][1], sink = Joint.full[k][2]}) end
    end
    local low = spread(s.low, s.plastic, body:steps(5, 1))
    low.dark = true
    return {low, spread(s.plastic, s.lamp.low, body:steps(3, 1)), spread(s.lamp.low, s.lamp.high, body:steps(5, 1)), bonnet}
end

-- The bumper of plain plastic and the painted field above it, with a joint between both.
local function bumper(body)
    local s, lines = body.shape, Nose.lines(body)
    local xs, low, high = columns(body, s.lamp.split), lines[1], lines[2]
    low[#low] = {s.plastic, sink = 1.01*Joint.floor}
    high[1] = {s.plastic, sink = Joint.floor}
    table.insert(low, #low, s.plastic - Joint.edge)
    table.insert(high, 2, s.plastic + Joint.edge)
    Ends.plate(body, -1, xs, low, black)
    Ends.plate(body, -1, xs, high)
end

-- The grille in the middle and the lamps beside it share one band of the nose.
local function face(body)
    local s, g = body.shape, body.shape.nosepiece.grille
    local _, _, side = body.hull:corner(-1)
    local low, high, split = s.lamp.low, s.lamp.high, s.lamp.split
    local corners = {{0,g.low}, {g.foot,g.low}, {g.half,g.high}, {0,g.high}}
    grille(body, Ends.opening(body, -1, box(0, low, split, high), {corners = corners, radius = 0.03}, true))
    Lamps.head(body, box(split, low, side, high))
end

-- The joints of the bonnet run along its upper lamp line and up beside the windscreen.
local function bonnet(body)
    local s, ys = body.shape, Nose.lines(body)[4]
    local from = s.lamp.high
    Ends.plate(body, -1, columns(body, s.bonnet, true), ys)
    if not body.near then Joint.ribbon(body, "wall", {{body.hull:across(-1, 0), from}, {body.hull:across(-1, s.bonnet), from}}, {0, 0.008}) end
end

function Nose.build(body)
    bumper(body)
    face(body)
    bonnet(body)
    Bumper.parts(body)
end

return Nose
