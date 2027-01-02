local Ends = require("games.linden.vehicles.coachwork.ends")
local Flank = require("games.linden.vehicles.coachwork.flank")
local Lamps = require("games.linden.vehicles.coachwork.lamps")
local dark, rubber, rib = 0x0d1215, 0x171d20, 0x3d2c373d
-- The low nose of a sports car: one wide mouth above the splitter, and slim lamps in the metal above it. "cut" is the
-- height between both, "split" where the field of the lamps begins. "strakes" are painted posts in the mouth, each
-- given by its four corners. Lamps on the wing leave the field above the mouth plain. All fields and the edge of the
-- bonnet share ten steps across the nose, so no daylight shows between them where it bends.

-- One opening of the apron between "from" and "to", whose field takes this many of the ten steps.
local function intake(body, s, m, from, to, steps)
    local at = Ends.opening(body, -1, Ends.box(from, body.shape.low, to, s.cut),
        {corners = m.corners, radius = m.round, pieces = {steps,2,steps,2}, far = {math.ceil(steps/5),1,math.ceil(steps/5),1}}, from == 0)
    Ends.ring(body, -1, {at(0, 0), at(0.006, 0.006), at(0.012, m.depth)}, rubber)
    Ends.patch(body, -1, m.corners, m.depth, dark)
    if not body.near then return end
    for _, y in ipairs(m.ribs or {}) do Ends.rib(body, -1, m.reach, y, 0.004, m.depth, rib) end
end

-- The wide mouth, and a second opening on each side where the model names an "aside" one.
local function apron(body, s, side)
    if s.aside then
        intake(body, s, s.mouth, 0, 0.6*side, 6)
        intake(body, s, s.aside, 0.6*side, side, 4)
    else intake(body, s, s.mouth, 0, side, 10) end
    for _, corners in ipairs(s.strakes or {}) do Ends.lens(body, -1, corners, -0.006, body.paint, s.mouth.depth) end
end

-- The metal above the mouth follows the edge of the wall, which already rises towards the wings. It shares its columns
-- with the edge of the bonnet and its lines with the first column of the flank.
local function brow(body, s, side, flank)
    local hull, rows, shares = body.hull, {}, {0}
    local lines, high = Flank.heights(body, flank[1])
    for _, line in ipairs(lines) do
        if line[1] > s.cut + 0.01 then shares[#shares+1] = (line[1]-s.cut) / (high-s.cut) end
    end
    for i, x in ipairs(Ends.spread(0, side, body:steps(10, 3))) do
        local u = hull:across(-1, x)
        local top = hull.top(select(2, hull:plan(u)))
        rows[i] = {}
        for k, share in ipairs(shares) do rows[i][k] = {u, s.cut + (top-s.cut)*share} end
    end
    body:skin("wall", rows, body.paint)
end

return function(body, flank)
    local s, hull = body.shape.snout, body.hull
    local side, top = body.shape.bonnet.front, hull.top(body.shape.front)
    apron(body, s, side)
    if body.shape.headlamp.wing then
        brow(body, s, side, flank)
        return Lamps.head(body)
    end
    Ends.plate(body, -1, Ends.spread(0, s.split, body:steps(4, 1)), Ends.spread(s.cut, top, body:steps(3, 1)))
    Lamps.head(body, Ends.box(s.split, s.cut, side, top))
end
