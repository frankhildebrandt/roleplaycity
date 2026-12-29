local loft = require("games.linden.character.accessories.hat_loft")
local sin, cos, pi = math.sin, math.cos, math.pi

-- Fold each end around its own centre crease before tapering to a turned point.
local function tail(mesh, far, sign, cloth, seam)
    local count, sides = far and 7 or 15, far and 8 or 16
    local previous
    for i = 0, count do
        local t, row = i/count, {}
        local x = 14+sign*(4+(56-8*sign)*t)
        local y = 84+(30+9*sign)*t+13*sin(pi*t)
        local z = -100+26*t*t+3*sign*t
        local width = (1-t)*7+13*sin(pi*t)
        for j = 0, sides-1 do
            local a = j*2*pi/sides
            local v = width*cos(a)
            local depth = (2.6*sin(a)-3*cos(2*a))*math.min(1, width/6)
            row[j+1] = i == count and row[1] or {x-0.55*sign*v, y+v, z-depth+0.45*v}
        end
        row[sides+1] = row[1]
        if previous then
            if sign > 0 then mesh:strip(previous, row, cloth) else mesh:strip(row, previous, cloth) end
            if not far then mesh:tube(previous[1], row[1], 0.85, seam, 0.7, 5) end
        end
        previous = row
    end
end

-- A gathered cotton band leaves the crown open. Dots follow the cloth around the nape.
return function(mesh, far, cloth, shade, seam, contrast)
    local function wrap(x, y, z, a)
        local front = math.max(0, cos(a))
        local ease = 0.94+0.048*sin(2*a)^2-front*(0.05+0.0017*(y-36))
        return {x*ease, y-z*0.23+2*sin(3*a), z*ease}
    end
    loft(mesh, {
        {37, 68, 89}, {34, 89, 116, shade}, {36, 93, 120, seam},
        {44, 94, 121, cloth}, {49, 92, 119, cloth}, {54, 94, 121, cloth},
        {67, 91, 119, cloth}, {73, 89, 116, cloth}, {75, 87, 114, seam},
        {72, 68, 89, shade}, {37, 68, 89, shade},
    }, far, wrap)
    for sign = -1, 1, 2 do tail(mesh, far, sign, cloth, seam) end
    mesh:oval(14, 84, -100, 17, 14, 11, shade, far and 8 or 16)
    mesh:oval(14, 84, -104, 11, 15, 9, cloth, far and 8 or 16)
    if far then return end
    for i = 0, 41 do
        local a = i*2*pi/42
        local y = i%2 == 0 and 43 or 62
        local function at(r) return wrap((93+r)*sin(a), y, -(120+r)*cos(a), a) end
        mesh:tube(at(-2), at(1.75), 3.3, contrast, 3.1, 12)
    end
end
