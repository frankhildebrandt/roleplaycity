local Panels = require("games.linden.vehicles.utility.panels")
local Curves = require("games.linden.vehicles.utility.curves")
local quad = require("games.linden.vehicles.surfaces").quad
local liner, rubber = 0x141d24, 0x283239

-- Keep the inside wall clear of a tyre even at full steering lock.
local function arch(g, car, side, z, level, paint, radius)
    local steps = level == 0 and car.archSteps or level == 1 and 10 or 6
    local w, r = car.stripeX, car.radius
    local center = {side*0.418, car.sill, z}
    local inner = r+0.058
    local colors = level == 0 and {liner, rubber, rubber, paint} or {liner, rubber}
    local last, top
    for i = -1, steps+1 do
        local angle = math.max(0, math.min(steps, i)) * math.pi / steps
        local u, v = -math.cos(angle), math.sin(angle)
        local y = (i < 0 or i > steps) and car.sill or r
        local function sample(x, d)
            return {x, y+d*v, z+d*u}
        end
        local outer = sample(w, radius)
        local high = {w, car.belt, outer[3]}
        local row = {sample(0.418, inner)}
        if level == 0 then
            row[2] = sample(w+car.flare-0.012, inner)
            row[3] = sample(w+car.flare, inner+0.011)
            row[4] = sample(w+car.flare*0.42, inner+(radius-inner)*0.57)
        else
            row[2] = sample(w+car.flare, inner)
        end
        row[#row+1] = outer
        if last then
            if i > 0 and i <= steps then
                Panels.side(g, side, last[#last], top, high, outer, paint)
            end
            if level < 2 then
                Panels.join(g, side, last, row, colors)
                local a, b = last[1], row[1]
                if side < 0 then a, b = b, a end
                g:triangle(center[1],center[2],center[3], center[1],a[2],a[3], center[1],b[2],b[3], liner)
            end
        end
        last, top = row, high
    end
end

local function panel(g, car, side, start, finish, paint, level)
    local y, h = car.sill, car.belt
    local x,z = unpack(start)
    local u,v = unpack(finish)
    local low = level == 2 and y or y+0.095
    Panels.side(g, side, {x,low,z}, {x,h,z}, {u,h,v}, {u,low,v}, paint)
    if level == 2 then return end
    Panels.side(g, side, {x,y,z}, {x,low,z}, {u,low,v}, {u,y,v}, rubber)
    Panels.side(g, side, {0.42,y,z}, {x,y,z}, {u,y,v}, {0.42,y,v}, liner)
end

local function corners(g, car, side, paint, level)
    local count = Curves.segments(car, level)
    local u,v = Curves.corner(car, 0)
    for i = 1, count do
        local x,z = Curves.corner(car, i/count)
        panel(g, car, side, {u,-v}, {x,-z}, paint, level)
        panel(g, car, side, {x,z}, {u,v}, paint, level)
        u,v = x,z
    end
end

-- Leave four openings in the lower body instead of embedding wheels in a solid box.
return function(g, car, level, paint)
    local w, y, h = car.stripeX, car.sill, car.belt
    local endZ = car.bodyZ - car.bevel
    local radius = car.radius + (level == 2 and 0.076 or car.lip)
    local inner, outer = car.axle-radius, car.axle+radius
    for side = -1, 1, 2 do
        if level == 2 then
            local x = car.track
            Panels.side(g, side, {x,y,-endZ}, {x,h,-endZ}, {x,h,endZ}, {x,y,endZ}, liner)
        end
        corners(g, car, side, paint, level)
        panel(g, car, side, {w,-endZ}, {w,-outer}, paint, level)
        arch(g, car, side, -car.axle, level, paint, radius)
        panel(g, car, side, {w,-inner}, {w,inner}, paint, level)
        arch(g, car, side, car.axle, level, paint, radius)
        panel(g, car, side, {w,outer}, {w,endZ}, paint, level)
        local z, x = side*car.bodyZ, side*(w-car.bevel)
        local low = level == 2 and y or y+0.095
        quad(g, {-x,low,z}, {x,low,z}, {x,h,z}, {-x,h,z}, paint)
        if level < 2 then quad(g, {-x,y,z}, {x,y,z}, {x,low,z}, {-x,low,z}, rubber) end
    end
    if level == 2 then return end
    local floor = car.seatY+0.205
    g:box(0, (floor+y)/2-0.003, 0, 0.84, floor-y-0.006, 2*car.bodyZ-0.01, liner)
    local clear = car.axle-car.radius-0.064
    quad(g, {-w,floor,-clear}, {-w,floor,clear}, {w,floor,clear}, {w,floor,-clear}, rubber)
end
