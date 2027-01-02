local Ends = require("games.linden.vehicles.coachwork.ends")
local Joint = require("games.linden.vehicles.coachwork.joint")
local Lamps = require("games.linden.vehicles.coachwork.lamps")
local grille = require("games.linden.vehicles.coachwork.grille")
local black, chrome, fog = 0x1a2023, 0x3dd9dedd, 0x3deef2f4
local box, spread = Ends.box, Ends.spread
local Nose = {}

-- Columns from the middle to the place where the side takes over. They are close around the corner. A "split" between
-- the panels of the middle and the corner may carry a joint.
local function columns(body, split, joint)
    local _, _, side = body.hull:corner(-1)
    local list = spread(0, split, body:steps(5, 1))
    if joint and body.near then
        list[#list] = nil
        for _, step in ipairs(Joint.full) do list[#list+1] = {split + step[1], sink = step[2]} end
        split = split + Joint.edge
    end
    for i, x in ipairs(spread(split, side, body:steps(8, 3))) do if i > 1 then list[#list+1] = x end end
    return list
end

-- Heights at which the nose has rows, from the sill to the cowl, with the joint below the bonnet. The side repeats them, so both meet without a gap.
function Nose.lines(body)
    local s = body.shape
    local bonnet = spread(s.lamp.high, s.cowl, body:steps(8, 2))
    if body.near then
        for k = 4, 2, -1 do table.insert(bonnet, 2, {s.lamp.high + Joint.edge + Joint.full[k][1], sink = Joint.full[k][2]}) end
    end
    return {
        bumper = spread(s.low, s.plastic, body:steps(5, 1)),
        field = spread(s.plastic, s.lamp.low, body:steps(3, 1)),
        lamp = spread(s.lamp.low, s.lamp.high, body:steps(5, 1)),
        bonnet = bonnet,
    }
end

-- The bumper of plain plastic and the painted field above it, with a joint between both.
local function bumper(body)
    local s, lines = body.shape, Nose.lines(body)
    local xs, low, high = columns(body, s.lamp.split), lines.bumper, lines.field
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
    local s, ys = body.shape, Nose.lines(body).bonnet
    local from = s.lamp.high
    Ends.plate(body, -1, columns(body, s.bonnet, true), ys)
    if not body.near then Joint.ribbon(body, "wall", {{body.hull:across(-1, 0), from}, {body.hull:across(-1, s.bonnet), from}}, {0, 0.008}) end
end

-- Slots and lamps in the bumper. They lie in dark frames, as the plastic around them.
local function details(body)
    local s = body.shape
    for _, slot in ipairs(s.slots) do Ends.lens(body, -1, box(unpack(slot)), 0.002, 0x0c1013) end
    local x, y, r = unpack(s.fog)
    body:block("wall", Ends.onto(body, -1, {box(x-1.7*r, y-1.3*r, x+1.7*r, y+1.3*r)})[1], 0.5*r, 0.006, 0x0c1013)
    local p = body.hull:at("wall", body.hull:across(-1, x), y, 0)
    for side = -1, 1, 2 do
        body.g:tube(side*p[1],y,p[3]+0.01, side*p[1],y,p[3]-0.012, r,0.94*r,14,chrome)
        body.g:tube(side*p[1],y,p[3]-0.012, side*p[1],y,p[3]-0.016, 0.86*r,0.6*r,14,fog)
    end
    local eye = box(s.hook-0.04, body.spec.plateY-0.035, s.hook+0.04, body.spec.plateY+0.035)
    body:block("wall", Ends.onto(body, -1, {eye})[1], 0.01, 0.003, 0x2c3438)
end

-- The plate stands upright in front of the bow of the bumper.
local function plate(body)
    local spec = body.spec
    body.g:box(0, spec.plateY, spec.frontZ+0.02, 0.54, 0.136, 0.036, black)
    body.g:box(0, spec.plateY, spec.frontZ+0.004, 0.52, 0.116, 0.008, 0xfff8de)
end

function Nose.build(body)
    bumper(body)
    face(body)
    bonnet(body)
    plate(body)
    if body.near then details(body) end
end

return Nose
