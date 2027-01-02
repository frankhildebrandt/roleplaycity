local Ends = require("games.linden.vehicles.coachwork.ends")
local Flank = require("games.linden.vehicles.coachwork.flank")
local Lamps = require("games.linden.vehicles.coachwork.lamps")
local dark, rubber, rib = 0x0d1215, 0x171d20, 0x3d2c373d
-- The low nose of a sports car: one wide mouth above the splitter, and slim lamps in the metal above it. "cut" is the
-- height between both, "split" where the field of the lamps begins. "strakes" are painted posts in the mouth, each
-- given by its four corners. Lamps on the wing leave the field above the mouth plain. All fields and the edge of the
-- bonnet share ten steps across the nose, so no daylight shows between them where it bends.

local function intake(body, s, side)
    local m = s.mouth
    local at = Ends.opening(body, -1, Ends.box(0, body.shape.low, side, s.cut),
        {corners = m.corners, radius = m.round, pieces = {10,2,10,2}, far = {2,1,2,1}}, true)
    Ends.ring(body, -1, {at(0, 0), at(0.006, 0.006), at(0.012, m.depth)}, rubber)
    Ends.patch(body, -1, m.corners, m.depth, dark)
    for _, corners in ipairs(s.strakes) do Ends.lens(body, -1, corners, -0.006, body.paint, m.depth) end
    if not body.near then return end
    for _, y in ipairs(m.ribs) do Ends.rib(body, -1, m.reach, y, 0.004, m.depth, rib) end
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
    intake(body, s, side)
    if body.shape.headlamp.wing then
        brow(body, s, side, flank)
        return Lamps.head(body)
    end
    Ends.plate(body, -1, Ends.spread(0, s.split, body:steps(4, 1)), Ends.spread(s.cut, top, body:steps(3, 1)))
    Lamps.head(body, Ends.box(s.split, s.cut, side, top))
end
