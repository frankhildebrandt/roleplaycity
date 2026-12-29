local strap = require("games.linden.character.accessories.kaizeug.strap")
local pi, cos, sin, abs = math.pi, math.cos, math.sin, math.abs
local plum, ink, gold, pearl = 0x59203c, 0x191727, 0xe9bc70, 0xffedcd

-- Cut both rims from one curved surface. Keep the centre line shared while the cheek tips turn down.
local function surface(look)
    local front = look.body == 1 and 170 or look.profile == 2 and 145 or 156
    local bridge = 9+1.4*(look.depth-4)+look.bridge-4
    local width = 1+0.012*math.max(0, 5-look.shape)
    return function(x, y, lift)
        local nose = math.max(0, 1-abs(x)/23)*(bridge+0.78*math.max(0, -y))
        local depth = front-0.0039*x*x-0.00000059*x^4+nose+lift
        return {x*width, y, -depth}
    end
end

local function rim(mesh, far, at, sign)
    local n, last = far and 24 or 48
    for _, row in ipairs({
        {0, -2}, {0, 0, ink}, {0.11, 0.9, gold}, {0.20, 0.3, ink},
        {0.80, 1.2, sign > 0 and plum or ink}, {0.89, 1.1, gold}, {1, 0, ink}, {1, -2, gold},
    }) do
        local t, lift, color = unpack(row)
        local line = {}
        for i = 0, n do
            local a = sign*2*pi*i/n
            local u, v = cos(a), sin(a)
            local x = (32+22*u)*(1-t)+math.max(0, 31+42*u)*t
            local y = (11.8*v+2*u)*(1-t)+t*((v > 0 and 22 or 29)*v+u*5-6*math.max(0, -v)^12)
            line[i+1] = at(sign*x, y, lift)
        end
        if last then mesh:strip(line, last, color) end
        last = line
    end
end

local function diamond(mesh, at, x, y, w, h, color)
    local a, b = at(x-w, y, 2), at(x+w, y, 2)
    local top, base = at(x, y+h, 2), at(x, y-h, 2)
    local apex = at(x, y, 4)
    mesh:triangle(a, top, apex, color)
    mesh:triangle(top, b, apex, color)
    mesh:triangle(b, base, apex, gold)
    mesh:triangle(base, a, apex, gold)
end

return function(mesh, look, far)
    local at = surface(look)
    strap(mesh, look, far, at(69, 4, 0), at(-69, 4, 0), 12, 4.5, ink, gold)
    for sign = -1, 1, 2 do
        rim(mesh, far, at, sign)
        diamond(mesh, at, 32*sign, -23, 7, 9.5, pearl)
        if not far then
            for _, x in ipairs({19, 45}) do diamond(mesh, at, x*sign, -20, 4, 5.2, plum) end
            diamond(mesh, at, 62*sign, 3, 4, 8, pearl)
        end
    end
    diamond(mesh, at, 0, -3, 6, 10, 0x54ddcd)
end
