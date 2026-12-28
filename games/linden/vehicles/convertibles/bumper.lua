local Panels = require("games.linden.vehicles.convertibles.panels")

-- Sweep a rolled strip from the car's centre around each corner and back into the wing.
return function(g, level, sign, sport, color, insert)
    local x = sport and 0.694 or 0.706
    local y = sport and 0.145 or 0.294
    local z = sport and 1.911 or 2.071
    local radius = sport and 0.142 or 0.161
    local h = sport and 0.034 or 0.048
    local count = level == 0 and 7 or 3
    local function connect(a, b, paint)
        if sign < 0 then Panels.join(g, a, b, paint)
        else Panels.join(g, b, a, paint) end
    end
    local last, strip
    for i = -1, count do
        local a = 2.24*math.max(i,0)/count
        local u, v = math.sin(a), math.cos(a)
        local function point(d, height)
            local r = radius+d
            return {i < 0 and 0 or x+r*u, y+h*height, sign*(z+r*v)}
        end
        local row
        if level == 0 then
            row = {point(-0.078,-1), point(-0.016,-1), point(-0.004,-0.87), point(0,-0.59),
                   point(0,0.59), point(-0.004,0.87), point(-0.016,1), point(-0.078,1)}
        else
            row = {point(-0.064,-1), point(0,-0.85), point(0,0.85), point(-0.064,1)}
        end
        if last then connect(last, row, color) end
        if insert and level == 0 and i < count then
            local band = {point(0.004,-0.32),point(0.004,0.32)}
            if strip then connect(strip, band, insert) end
            strip = band
        end
        last = row
    end
end
