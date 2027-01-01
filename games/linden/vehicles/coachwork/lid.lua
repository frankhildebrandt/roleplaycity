local Joint = require("games.linden.vehicles.coachwork.joint")
-- The bonnet or the lid of the boot. It starts in the rounded edge at one end of the car, where its joint lies "outer"
-- metres from the middle, and ends in a joint at "z" before the cabin, where it is "side" wide.
return function(body, columns, outer, side, z)
    local hull, rows = body.hull, {}
    for i, column in ipairs(columns) do
        local _, start = hull:rim(column.edge)
        local x, sign = column.x * side/outer, start[3] < z and -1 or 1
        local row, pieces = {}, body:steps(6, 2)
        for k = 0, pieces do
            local t = k/pieces
            row[k+1] = {start[1] + (x-start[1])*t, start[3] + (z-start[3])*t, sink = column.sink}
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
