-- The places of a curved field between four corners {x, y}, given from the lower left one counterclockwise. "place" carries
-- x and y over to the surface that the field lies on.
return function(corners, columns, lines, place)
    local a, b, c, d = unpack(corners)
    local rows = {}
    for i = 0, columns do
        local t = i/columns
        rows[i+1] = {}
        for k = 0, lines do
            local u = k/lines
            local function at(n) return (1-u)*((1-t)*a[n] + t*b[n]) + u*((1-t)*d[n] + t*c[n]) end
            rows[i+1][k+1] = place(at(1), at(2))
        end
    end
    return rows
end
