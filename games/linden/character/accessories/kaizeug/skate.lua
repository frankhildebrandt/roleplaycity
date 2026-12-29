local chin = require("games.linden.character.accessories.kaizeug.chin")
local sin, cos, pi = math.sin, math.cos, math.pi
local foam, rubber, tag = 0x292934, 0x11151e, 0xd8fc52

local function shell(x, y, z, a)
    local hem = 57*math.max(0, cos(a)) - 45*math.max(0, -cos(a)) - 12*sin(2*a)^2
    return {x, y+hem*math.max(0, 1-y/110)^2, z}
end

local function edge(t)
    return math.max(-1, math.min(1, 2-8*math.abs((t+0.5)%1-0.5)))
end

-- Cut a round vent out of the sidewall and return the lip onto a recessed foam plug.
local function vent(mesh, cell, a, step, far, dye, seam)
    local outer, inner, well, n = {}, {}, {}, far and 8 or 16
    for i = 0, n-1 do
        local phi = 2*pi*i/n
        local u, v = cos(phi), sin(phi)
        outer[i+1] = cell(a+step*edge(i/n), 0.5+0.5*edge(i/n-0.25))
        inner[i+1] = cell(a+step*u*0.61, 0.5+0.34*v)
        well[i+1] = cell(a+step*u*0.54, 0.5+0.29*v, 9)
    end
    outer[n+1], inner[n+1], well[n+1] = outer[1], inner[1], well[1]
    mesh:strip(outer, inner, dye)
    mesh:strip(inner, well, seam)
    local center = cell(a, 0.5, 11)
    for i = 1, n do mesh:triangle(center, well[i+1], well[i], rubber) end
end

-- Run a continuous belt of vents between a low nape guard and the round bowl.
return function(mesh, far, dye, shade, seam, contrast, look)
    local n = far and 32 or 64
    mesh:loft({
        {40, 82, 109}, {28, 91, 116, foam}, {21, 97, 122, rubber}, {22, 105, 130, rubber},
        {28, 107, 132, foam}, {31, 108, 133, seam}, {37, 108, 133, dye}, {39, 108, 133, tag},
        {46, 109, 134, dye}, {63, 109, 134, dye},
    }, n, shell)
    local function cell(a, t, recess)
        local w = 109 - 6*t - (recess or 0)
        return shell(w*sin(a), 63+34*t, -(w+25)*cos(a), a)
    end
    local step = pi/16
    for i = 0, 15 do
        local a = i*step*2
        if i%4 == 0 or i%4 == 3 then
            vent(mesh, cell, a+step, step, far, dye, shade)
        else
            local low, high, m = {}, {}, n/16
            for j = 0, m do
                local angle = a+2*step*j/m
                low[j+1], high[j+1] = cell(angle, 0), cell(angle, 1)
            end
            mesh:strip(low, high, dye)
        end
    end
    mesh:loft({
        {97, 103, 128}, {111, 97, 121, dye}, {125, 87, 109, dye}, {138, 72, 91, dye},
        {149, 53, 67, dye}, {156, 31, 39, dye}, {158, 0, 0, dye},
    }, n, shell)
    chin(mesh, look, far, false, foam)
    for sign = -1, 1, 2 do
        for _, z in ipairs({-44, 44}) do
            local y = 52-z*0.18
            mesh:tube({97*sign, y, z}, {106*sign, y, z}, 6.8, rubber, 6, far and 6 or 12)
            if not far then mesh:tube({106*sign, y, z}, {108*sign, y, z}, 3.6, contrast, 3, 10) end
        end
    end
end
