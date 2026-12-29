local sin, cos, pi = math.sin, math.cos, math.pi
local steel, light = 0x82949e, 0xe9f8ff
local gold, shine = 0xc98a3b, 0xffdd85

-- Link both ends of the chain with a sprung wire and a folded catch.
local function pin(mesh, depth)
    local function point(x, y)
        local h = y - x*.12
        return {x, -223+h, -depth[7]-4+h*.38}
    end
    local last = point(-24, -5)
    for i = 1, 12 do
        local a = i*pi/6
        local p = point(-24+5*sin(a), -5*cos(a))
        mesh:tube(last, p, 1.65, light)
        last = p
    end
    mesh:tube(last, point(23, -5), 1.65, steel)
    mesh:tube(point(-24, 5), point(26, 4), 1.45, light)
    mesh:tube(point(23, -5), point(26, 4), 3.2, steel, 5, 8)
    mesh:tube(point(26, 4), point(18, 3), 5, light, 2.8, 8)
    for x = -12, -6, 2 do
        mesh:tube(point(x,-7), point(x+1,-3), 1.4, 0xe02352)
    end
end

-- A small bow shackle hangs below the two turns of whipping on each side.
local function shackle(mesh, depth)
    local function point(x, down)
        return {x, -235-down, -depth[8]-5-.58*down}
    end
    for sign = -1, 1, 2 do
        local endX = 12*sign
        local last = point(endX, 0)
        mesh:tube({endX, -235, -depth[8]}, last, 5.3, 0xf77423)
        mesh:tube(last, point(endX, 14), 3.3, steel)
        for i = 0, 3 do
            mesh:tube(point(endX, 2*i-2), point(endX, 2*i), 5.4, i == 2 and gold or 0xffedc4, nil, 8)
        end
        last = point(endX, 14)
        for i = 1, 6 do
            local a = i*pi/12
            local p = point(endX*cos(a), 14+12*sin(a))
            mesh:tube(last, p, 3.3, light, nil, 8)
            last = p
        end
    end
    mesh:tube(point(-17, 7), point(17, 7), 2.5, gold, nil, 8)
    mesh:tube(point(15, 7), point(19, 7), 4, shine, nil, 6)
end

local function emerald(mesh, depth)
    local function face(drop) return -depth[9] - (drop-257)*.53 - 2 end
    mesh:tube({0,-240,-depth[8]}, {0,-250,face(250)}, 2.6, gold)
    for i, width in ipairs({19, 31, 23}) do
        local y = 239+i*4
        mesh:box(0, -y, face(y), width, 4.1, 5, i == 2 and shine or gold)
    end
    mesh:loft({
        {-278, 0, 0}, {-268, 9, 6, 0x117d70}, {-262, 10.5, 7, 0x44ceb0},
        {-260, 10.5, 7, shine}, {-250, 4, 3, 0x008379}, {-249, 0, 0, light},
    }, 8, function(x,y,z) return {x, y, z+face(-y)} end)
    for x = -13, 13, 26 do mesh:oval(x, -252, face(252), 3.1, 3.1, 3.1, 0xfff9ef, 8) end
end

-- The tapered onyx inset sits proud of the stepped gold fan.
local function fan(mesh, depth)
    local function face(drop) return -depth[7]-4-(drop-222)*.50 end
    local function panel(width, height, out, color)
        mesh:loft({
            {-222-height, 0, 0}, {-222-height*.55, width*.76, 5, color},
            {-218, width, 5, color}, {-213, width-3, 4, color}, {-213, 0, 0, color},
        }, 8, function(x,y,z) return {x, y, z+face(-y)-out} end)
    end
    panel(34, 41, 0, gold)
    panel(27, 33, 3, 0x18172a)
    for i, width in ipairs({58, 44, 30}) do
        local drop = 213 + i*6
        mesh:box(0, -drop, face(drop)-8, width, 2.8, 2.6, shine)
    end
    mesh:tube({0,-241,face(241)-6}, {0,-241,face(241)-10}, 9, shine, 8, 4)
    mesh:tube({0,-241,face(241)-10}, {0,-241,face(241)-13}, 6.7, 0xc32853, 3.5, 4)
end

return {[5] = pin, [6] = shackle, [7] = emerald, [8] = fan}
