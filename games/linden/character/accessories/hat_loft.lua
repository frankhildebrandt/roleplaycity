-- Unit profile tangents, in millimetres. Keep the corner at a folded hem or a flat brim.
local function edge(a, b)
    local y, w, d = b[1]-a[1], b[2]-a[2], b[3]-a[3]
    local length = math.sqrt(y*y + w*w + d*d)
    return {y/length, w/length, d/length, length}
end

local function tangent(span, neighbour)
    if neighbour and span[1]*neighbour[1] + span[2]*neighbour[2] + span[3]*neighbour[3] > 0.6 then
        return neighbour
    end
    return span
end

-- Insert a cubic midpoint on long spans. The mirrored tangent at the pole gives a level crown.
local function refine(rows)
    local arcs, out = {}, {rows[1]}
    for i = 2, #rows do arcs[i] = edge(rows[i-1], rows[i]) end
    for i = 2, #rows do
        local a, b, span = rows[i-1], rows[i], arcs[i]
        if i > 2 and span[4] > 15 then
            local before, after = tangent(span, arcs[i-1]), tangent(span, arcs[i+1])
            if b[2] == 0 then after = {-span[1], span[2], span[3]} end
            local mid = {}
            for k = 1, 3 do
                local offset = (before[k]-after[k])*span[4]/16
                mid[k] = (a[k]+b[k])/2 + (a[k] == b[k] and 0 or offset)
            end
            mid[4] = b[4]
            out[#out+1] = mid
        end
        out[#out+1] = b
    end
    return out
end

-- Return the sampled profile so any sewn trim follows exactly the same curve.
return function(mesh, rows, far, shape, sides)
    if not far then rows = refine(rows) end
    mesh:loft(rows, sides or (far and 28 or 72), shape)
    return rows
end
