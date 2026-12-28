-- Clip a triangle to the two planes bounding the tyre tread in wheel space.
local function clip(points, sign, width)
    local result, a = {}, points[#points]
    for _, b in ipairs(points) do
        local inside = sign*b[1] <= width
        if inside ~= (sign*a[1] <= width) then
            local t = (sign*width-a[1])/(b[1]-a[1])
            result[#result+1] = {sign*width, a[2]+t*(b[2]-a[2]), a[3]+t*(b[3]-a[3])}
        end
        if inside then result[#result+1] = b end
        a = b
    end
    return result
end

-- A polygon touches the tyre if an edge meets the disc or the polygon encloses its centre.
local function outside(points, radius)
    if #points == 0 then return true end
    local a, clockwise, counter = points[#points], true, true
    for _, b in ipairs(points) do
        local u,v = b[2]-a[2], b[3]-a[3]
        local t = math.max(0, math.min(1, -(a[2]*u+a[3]*v)/math.max(1e-14,u*u+v*v)))
        if (a[2]+t*u)^2+(a[3]+t*v)^2 < radius^2 then return false end
        local cross = a[2]*b[3]-a[3]*b[2]
        clockwise, counter = clockwise and cross < 0, counter and cross > 0
        a = b
    end
    return not clockwise and not counter
end

local function wheel(mesh, x, z, angle)
    local car = mesh.car
    local c,s = math.cos(angle), math.sin(angle)
    local width = car.radius*0.33+0.01
    for _, face in ipairs(mesh.faces) do
        local points = {}
        for i, v in ipairs(face) do
            local dx,dz = v[1]-x,v[3]-z
            points[i] = {dx*c+dz*s, v[2]-car.radius, dz*c-dx*s}
        end
        local strip = clip(clip(points, 1, width), -1, width)
        assert(outside(strip, car.radius+0.01), car.name .. " clips the tyre envelope")
    end
end

-- The near mesh has a tighter steering angle on the inside. Other wheels remain straight.
return function(mesh, level)
    local car = mesh.car
    local steps = level == 0 and 10 or 0
    for side = -1, 1, 2 do
        local x = side*car.track
        wheel(mesh, x, car.axle, 0)
        for i = -steps, steps do
            local tangent = math.tan(0.062*i)
            local angle = math.atan(tangent/(1-x*tangent/(2*car.axle)))
            wheel(mesh, x, -car.axle, angle)
        end
    end
end
