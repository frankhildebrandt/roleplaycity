local Ends = require("games.linden.vehicles.coachwork.ends")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Lamps = require("games.linden.vehicles.coachwork.lamps")
local grille = require("games.linden.vehicles.coachwork.grille")
local Bumper = require("games.linden.vehicles.transit.cabin.bumper")
local box, spread, black = Ends.box, Ends.spread, Bumper.black
-- The upright front of a truck: a tall bumper of dark plastic with the lamps in it, and a painted flap with the grille
-- between the bumper and the windscreen.
local Forward = {}

-- Heights at which the front has rows, from the sill to the cowl, with the joint above the flap. The side repeats them,
-- so both meet without a gap. A section of plain plastic is "dark".
function Forward.lines(body)
    local s = body.shape
    local flap = spread(s.nosepiece.top, s.flap - body:steps(Joint.edge, 0), body:steps(3, 1))
    if body.near then for i = 2, 4 do flap[#flap+1] = {s.flap + Joint.full[i][1], sink = Joint.full[i][2]} end end
    flap[#flap+1] = s.cowl
    local low = spread(s.low, s.lamp.low, body:steps(4, 1))
    local lamp, high = spread(s.lamp.low, s.lamp.high, body:steps(5, 1)), spread(s.lamp.high, s.plastic, body:steps(3, 1))
    low.dark, lamp.dark, high.dark = true, true, true
    return {low, lamp, high, spread(s.plastic, s.nosepiece.top, body:steps(5, 1)), flap}
end

local function bumper(body, lines)
    local s = body.shape
    local _, _, side = body.hull:corner(-1)
    local xs = Bumper.columns(body, s.lamp.split)
    Ends.plate(body, -1, xs, lines[1], black)
    Ends.plate(body, -1, spread(0, s.lamp.split, body:steps(5, 1)), lines[2], black)
    Lamps.head(body, box(s.lamp.split, s.lamp.low, side, s.lamp.high), nil, nil, black)
    Ends.plate(body, -1, xs, lines[3], black)
end

-- The joint beside the flap runs on from the grille to the cowl.
local function flap(body, lines)
    local s, g = body.shape, body.shape.nosepiece.grille
    local split, beside = s.lamp.split, {}
    local corners = {{0,g.low}, {g.foot,g.low}, {g.half,g.high}, {0,g.high}}
    grille(body, Ends.opening(body, -1, box(0, s.plastic, split, s.nosepiece.top), {corners = corners, radius = 0.03}, true))
    local all = Bumper.columns(body, s.bonnet, true)
    for _, x in ipairs(all) do
        if (type(x) == "table" and x[1] or x) > split then beside[#beside+1] = x end
    end
    table.insert(beside, 1, split)
    Ends.plate(body, -1, beside, lines[4])
    Ends.plate(body, -1, all, lines[5])
    if body.near then return end
    local function at(x, y) return {body.hull:across(-1, x), y} end
    Joint.ribbon(body, "wall", {at(0, s.flap), at(s.bonnet, s.flap)}, {0, 0.008})
end

function Forward.build(body)
    local lines = Forward.lines(body)
    bumper(body, lines)
    flap(body, lines)
    Bumper.parts(body)
end

return Forward
