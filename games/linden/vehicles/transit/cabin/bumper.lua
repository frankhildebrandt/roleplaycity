-- What the fronts of all cabs share: the columns of their panels, the number plate and the parts of the bumper.
local Ends = require("games.linden.vehicles.coachwork.ends")
local Joint = require("games.linden.vehicles.coachwork.joint")
local black, chrome, fog = 0x1a2023, 0x3dd9dedd, 0x3deef2f4
local box, spread = Ends.box, Ends.spread
local Bumper = {black = black}

-- Columns from the middle to the place where the side takes over. They are close around the corner. A "split" between
-- the panels of the middle and the corner may carry a joint.
function Bumper.columns(body, split, joint)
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

function Bumper.parts(body)
    plate(body)
    if body.near then details(body) end
end

return Bumper
