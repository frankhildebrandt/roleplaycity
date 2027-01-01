local Cast = require("games.linden.vehicles.coachwork.cast")
-- Cut a finished top across the car where its bows fold.

local function clip(points, z, sign)
    local result = {}
    for i, a in ipairs(points) do
        local b = points[i % #points + 1]
        local p, q = sign*(a[3]-z), sign*(b[3]-z)
        if p >= 0 then result[#result+1] = a end
        if p*q < 0 then
            local t = p/(p-q)
            result[#result+1] = {a[1] + (b[1]-a[1])*t, a[2] + (b[2]-a[2])*t, z}
        end
    end
    return result
end

local function area(a, b, c)
    local ux, uy, uz, vx, vy, vz = b[1]-a[1], b[2]-a[2], b[3]-a[3], c[1]-a[1], c[2]-a[2], c[3]-a[3]
    return (uy*vz-uz*vy)^2 + (uz*vx-ux*vz)^2 + (ux*vy-uy*vx)^2
end

-- The part between two places along the car. It counts from its "hinge" {y, z}, around which it turns.
return function(cast, from, to, hinge)
    local part, list = Cast.new(), cast.faces
    for i = 1, #list, 10 do
        local points = {{list[i],list[i+1],list[i+2]}, {list[i+3],list[i+4],list[i+5]}, {list[i+6],list[i+7],list[i+8]}}
        points = clip(clip(points, from, 1), to, -1)
        for k = 2, #points-1 do
            local a, b, c = points[1], points[k], points[k+1]
            if area(a, b, c) > 1e-13 then
                part:triangle(a[1],a[2]-hinge[1],a[3]-hinge[2], b[1],b[2]-hinge[1],b[3]-hinge[2],
                              c[1],c[2]-hinge[1],c[3]-hinge[2], list[i+9])
            end
        end
    end
    return part
end
