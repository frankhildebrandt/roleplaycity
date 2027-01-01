-- The harmonic mean of both neighbouring slopes never lets a curve swing past its knots.
local function slopes(knots)
    local result = {0}
    for i = 2, #knots-1 do
        local a, b, c = knots[i-1], knots[i], knots[i+1]
        local before, after = (b[2]-a[2]) / (b[1]-a[1]), (c[2]-b[2]) / (c[1]-b[1])
        result[i] = before*after > 0 and 2*before*after / (before+after) or 0
    end
    result[#knots] = 0
    if #knots > 1 then
        result[1] = (knots[2][2]-knots[1][2]) / (knots[2][1]-knots[1][1])
        result[#knots] = (knots[#knots][2]-knots[#knots-1][2]) / (knots[#knots][1]-knots[#knots-1][1])
    end
    return result
end

-- A smooth function through {place, value} knots in rising order. It stays level beyond both ends.
return function(knots)
    local slope, last = slopes(knots), #knots
    return function(x)
        if x <= knots[1][1] then return knots[1][2] end
        if x >= knots[last][1] then return knots[last][2] end
        local i = 1
        while x > knots[i+1][1] do i = i + 1 end
        local a, b = knots[i], knots[i+1]
        local span = b[1] - a[1]
        local t = (x - a[1]) / span
        local u = 1 - t
        return u*u*(1+2*t)*a[2] + t*t*(1+2*u)*b[2] + span*t*u*(u*slope[i] - t*slope[i+1])
    end
end
