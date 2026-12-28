local Panels = require("games.linden.vehicles.utility.panels")
local Curves = require("games.linden.vehicles.utility.curves")
local rubber = 0x202c33

-- Keep the plate and lamp recesses flat, then roll each end back into the wing.
local function section(car, sign, n, z, y, width, inset, radius)
    local face = z-sign*inset
    local points = {{0,y,face}}
    for j = 0, n do
        local t = j*math.pi/(2*n)
        points[#points+1] = {width-radius*(1-math.sin(t)), y, face-sign*radius*(1-math.cos(t))}
    end
    points[#points+1] = {width-0.022,y,sign*(car.bodyZ-0.155)}
    return points
end

local function cap(g, side, sign, row, color)
    local z = row[#row][3]
    for i = 1, #row-1 do
        local a, b = row[i], row[i+1]
        if side == sign then a,b = b,a end
        g:triangle(0,a[2],z, side*a[1],a[2],a[3], side*b[1],b[2],b[3], color)
    end
end

local function bumper(g, car, level, color, sign, z)
    local w,y = car.stripeX, car.plateY
    if level == 2 then
        Panels.bar(g, 1, sign*(car.bodyZ+0.004), color, -w+car.bevel,car.sill, w-car.bevel,y+0.08)
        return
    end
    local n = Curves.segments(car, level)
    local function course(height, width, inset, radius)
        return section(car, sign, n, z, height, width, inset, radius)
    end
    local rows = {course(car.sill-0.011, w-0.052,0.068,0.09)}
    if level == 0 then rows[#rows+1] = course(y-0.118, w-0.002,0.011,0.108) end
    rows[#rows+1] = course(y-0.084,w+0.006,0,0.112)
    local split = #rows
    rows[#rows+1] = course(y+0.077,w+0.006,0,0.112)
    if level == 0 then
        rows[#rows+1] = course(y+0.114,w-0.004,0.009,0.111)
        rows[#rows+1] = course(y+0.135,w-0.025,0.042,0.105)
    end
    for side = -1, 1, 2 do
        cap(g, side, sign, rows[1], rubber)
        for i = 2, #rows do
            local a,b = rows[i-1], rows[i]
            if sign > 0 then a,b = b,a end
            for j = 1, #a-1 do
                Panels.side(g, side, a[j], b[j], b[j+1], a[j+1], i > split and color or rubber)
            end
        end
        cap(g, side, -sign, rows[#rows], color)
    end
end

return function(g, car, level, color)
    bumper(g, car, level, color, -1, car.frontZ)
    bumper(g, car, level, color, 1, car.rearZ)
end
