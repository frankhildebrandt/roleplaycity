local Ends = require("games.linden.vehicles.coachwork.ends")
local Lamps = require("games.linden.vehicles.coachwork.lamps")
local dark, rubber, rib = 0x0d1215, 0x171d20, 0x3d2c373d
-- The low nose of a sports car: one wide mouth above the splitter, and slim lamps in the metal above it. "cut" is the
-- height between both, "split" where the field of the lamps begins. "strakes" are posts in the mouth, each given by its
-- four corners. They wear the paint, or the accent colour if the snout says so. All fields and the edge of the bonnet
-- share ten steps across the nose, so no daylight shows between them where it bends.

local function intake(body, s, side)
    local m = s.mouth
    local at = Ends.opening(body, -1, Ends.box(0, body.shape.low, side, s.cut),
        {corners = m.corners, radius = m.round, pieces = {10,2,10,2}, far = {2,1,2,1}}, true)
    Ends.ring(body, -1, {at(0, 0), at(0.006, 0.006), at(0.012, m.depth)}, rubber)
    Ends.patch(body, -1, m.corners, m.depth, dark)
    for _, corners in ipairs(s.strakes) do Ends.lens(body, -1, corners, -0.006, s.accent and body.accent or body.paint, m.depth) end
    if not body.near then return end
    for _, y in ipairs(m.ribs) do Ends.rib(body, -1, m.reach, y, 0.004, m.depth, rib) end
end

return function(body)
    local s, hull = body.shape.snout, body.hull
    local side, top = body.shape.bonnet.front, hull.top(body.shape.front)
    intake(body, s, side)
    Ends.plate(body, -1, Ends.spread(0, s.split, body:steps(4, 1)), Ends.spread(s.cut, top, body:steps(3, 1)))
    Lamps.head(body, Ends.box(s.split, s.cut, side, top))
end
