local Joint = require("games.linden.vehicles.coachwork.joint")
-- The painted lid over the folded top, from the edge behind the seats to the joint before the boot.
return function(body)
    local s, rows = body.shape.boot, {}
    local gap, start, pieces, count = body:steps(Joint.edge, 0), s.window[2], body:steps(8, 2), body:steps(10, 1)
    local across, along = {}, body.near and {{start,0.03}, {start+0.003,0.004}} or {}
    for i = 0, body:steps(pieces-1, pieces) do across[i+1] = {i/pieces, 0, 0} end
    if body.near then
        for _, step in ipairs(Joint.full) do across[#across+1] = {1, step[1] - gap, step[2]} end
    end
    local from, to = start + body:steps(0.012, 0), s.front - gap
    for i = 0, count do along[#along+1] = {from + (to-from)*i/count, 0} end
    for i, a in ipairs(across) do
        rows[i] = {}
        for k, b in ipairs(along) do
            local wide = s.window[1] + (s.side+gap-s.window[1]) * (b[1]-start)/(s.front-start)
            rows[i][k] = {wide*a[1] + a[2], b[1], sink = math.max(a[3], b[2])}
        end
    end
    body:skin("deck", rows, body.paint)
end
