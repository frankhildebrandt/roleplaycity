local silver, shadow, gold = 0xe9eff5, 0x9ca6b7, 0xffcb53
local sin, cos, pi = math.sin, math.cos, math.pi

local function star(mesh, x, y, z, width, tint)
    local last = {x, y+width, z}
    for i = 1, 10 do
        local a = i * pi/5
        local r = i%2 == 0 and width or width*0.42
        local next = {x+r*sin(a), y+r*cos(a), z}
        mesh:triangle(last, next, {x, y, z-1.6}, tint)
        mesh:triangle(next, last, {x, y, z+1.6}, shadow)
        last = next
    end
end

-- Each end of the bow follows the measured slope from collarbone to sternum.
local function bow(mesh, cut, sign, depth, far, color)
    local dark = cut == 17
    local length, thick = dark and 48 or 32, dark and 1.65 or 2.45
    local n = far and 8 or 20
    local last
    for i = 0, n do
        local a = 2*pi*i/n
        local x = sign*length*0.5*(1-cos(a))
        local y = -204 + length * (0.23*sin(a) - 0.06*(1-cos(a)))
        local p = {x, y, -depth[5]-8 + 4*(1-cos(a))}
        if last then mesh:tube(last, p, thick, color) end
        last = p
    end
    local reach = dark and 88 or 36
    local endY = -204 - reach + sign*5
    local endZ = -depth[dark and 9 or 8] - 6
    local mid = {sign*8, -222, -depth[7]-6}
    local tip = {sign*(dark and 12 or 16), endY, endZ}
    mesh:tube(last, mid, thick, color)
    mesh:tube(mid, tip, thick, color)
    if dark then
        mesh:tube(tip, {tip[1], endY-6, endZ}, 1.9, gold)
        star(mesh, tip[1], endY-10, endZ, 5, gold)
    end
end

local tints = {[17] = 0x17141c, [21] = gold}
local widths = {[18] = 2.4, [21] = 0.9}

-- A flat eye carries the single bead, so it rests against the skin.
local function bead(mesh, depth)
    local z = -depth[6]-7
    mesh:tube({0, -204, z}, {0, -210, z}, 1.3, gold)
    mesh:oval(0, -214, z, 4.4, 4.4, 3.4, 0xffe6a8)
end

-- A soft cord, two fine pendants and three linked chains share the same neckline.
return function(mesh, look, route, depth, far, strand)
    local cut = look.neck
    local color = tints[cut] or silver
    local layers = cut == 20 and 3 or 1
    for band = 1, layers do
        local drop = (band-1)*18
        for sign = -1, 1, 2 do
            local last, tilt = nil, sign*0.6
            for i = 1, 9 do
                local x, y, z = unpack(route[i])
                if i == 8 then x, y, z = 26, -195-drop*0.5, -depth[5+band] end
                if i == 9 then x, y, z = 0, -204-drop, -depth[5+band]-6 end
                local p = {sign*x, y, z}
                if last then
                    if cut == 20 and not far then tilt = strand(mesh, 5, last, p, tilt)
                    else mesh:tube(last, p, widths[cut] or 1.7, color) end
                end
                last = p
            end
            if cut <= 18 then bow(mesh, cut, sign, depth, far, color) end
        end
    end
    if cut <= 18 then
        mesh:oval(0, -204, -depth[6]-7, 4.5, 4, 4, color)
    elseif cut == 19 then
        mesh:tube({0,-204,-depth[6]-6}, {0,-217,-depth[8]-7}, 1.7, silver)
        star(mesh, 0, -224, -depth[8]-7, 11, silver)
    elseif cut == 21 then
        bead(mesh, depth)
    end
end
