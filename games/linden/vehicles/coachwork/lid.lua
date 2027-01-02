local Joint = require("games.linden.vehicles.coachwork.joint")
-- Where a column of the nose ends at the cabin, as a share of the width there. The sharp "fold" of a bonnet draws the
-- columns with it, so its edge always lies on one of them.
local function carried(bonnet, x, outer, side)
    if not bonnet.fold then return x * side/outer end
    local from, to = bonnet.fold.at[1][2], bonnet.fold.at[2][2]
    if x <= from then return x * to/from end
    return to + (x-from) * (side-to)/(outer-from)
end

-- The bonnet or the lid of the boot. It starts in the rounded edge at one end of the car, where its joint lies "outer"
-- metres from the middle, and ends in a joint at "z" before the cabin, where it is "side" wide. "shares" names the
-- places along its length where the metal beside it has corners.
return function(body, columns, outer, side, z, shares)
    local hull, rows = body.hull, {}
    if not shares then
        local pieces = body:steps(6, body.shape.bonnet.fold and z == body.shape.bonnet.rear and 3 or 2)
        shares = {}
        for k = 0, pieces do shares[k+1] = k/pieces end
    end
    for i, column in ipairs(columns) do
        local _, start = hull:rim(column.edge)
        local sign = start[3] < z and -1 or 1
        local x = sign < 0 and carried(body.shape.bonnet, column.x, outer, side) or column.x * side/outer
        local row = {}
        for k, t in ipairs(shares) do
            row[k] = {start[1] + (x-start[1])*t, start[3] + (z-start[3])*t, sink = column.sink}
        end
        if body.near then
            row[#row] = {x, z + sign*Joint.edge, sink = column.sink}
            for _, step in ipairs(Joint.full) do
                row[#row+1] = {x, z - sign*step[1], sink = math.max(step[2], column.sink)}
            end
        end
        rows[i] = row
    end
    body:skin("deck", rows, body.paint)
end
