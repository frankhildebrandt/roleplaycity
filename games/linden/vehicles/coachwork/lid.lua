local Joint = require("games.linden.vehicles.coachwork.joint")
-- The bonnet or the lid of the boot. It starts in the rounded edge at one end of the car, where its joint lies "outer"
-- metres from the middle, and ends in a joint at "z" before the cabin, where it is "side" wide. "shares" names the
-- places along its length where the metal beside it has corners.
return function(body, columns, outer, side, z, shares)
    local hull, rows, pieces = body.hull, {}, body:steps(6, 2)
    if not shares then
        shares = {}
        for k = 0, pieces do shares[k+1] = k/pieces end
    end
    for i, column in ipairs(columns) do
        local _, start = hull:rim(column.edge)
        local x, sign = column.x * side/outer, start[3] < z and -1 or 1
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
