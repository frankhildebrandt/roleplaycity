local Parts = require("games.linden.character.accessories.lotfaden.parts")
local bead, leaf = Parts.bead, Parts.leaf
local diver = require("games.linden.character.accessories.lotfaden.diver")
local sin, cos, pi = math.sin, math.cos, math.pi
local black, purple, mint, pink = 0x141128, 0x723fb7, 0x3dfae6, 0xfe388a
local gold, light, pearl = 0xc98d55, 0xffca69, 0xfff8e9

-- Follow the radial samples with both ends of each piece of contrasting tape.
local function pass(mesh, r, fit, at)
    mesh:loft({
        {-12, r-2.8, r-2.8}, {-12, r-.7, r-.7, black}, {-11, r, r, pink},
        {-9, r, r, black}, {9, r, r, purple}, {11, r, r, black},
        {12, r-.7, r-.7, mint}, {12, r-2.8, r-2.8, black}, {-12, r-2.8, r-2.8, black},
    }, 64, fit)
    for i = 0, 15 do
        local a = i*pi/8
        local function row(y, shift)
            return {at(a+shift, y, .5), at(a+shift+.098, y, .5)}
        end
        local mid = row(0, .14)
        mesh:strip(row(-9, 0), mid, i%2 == 0 and mint or black)
        mesh:strip(mid, row(9, 0), i%2 == 0 and black or pink)
    end
    mesh:box(0, 0, r+1, 29, 22, 6, 0x302442)
    mesh:box(0, 0, r+4, 26, 19, 2, black)
    for sign = -1, 1, 2 do
        mesh:box(0, 11*sign, r+3, 29, 1.7, 3.5, sign < 0 and pink or mint)
    end
    local last
    for i, y in ipairs({0, 0, 3, -6.5, 6.5, -2, 0, 0}) do
        local p = {(i-4.5)*3, y, r+5.25}
        local color = i <= 4 and mint or i == 5 and pearl or pink
        if last then mesh:tube(last, p, 1, color, nil, 8) end
        bead(mesh, p, 1, color, 8)
        last = p
    end
end

local function flower(mesh, r)
    local function point(x, y, out) return {x, y, r+6+out} end
    for i = 1, 3 do
        local a = i*2*pi/3 + .24
        leaf(mesh, point, 0, 0, 23*cos(a), 23*sin(a), 6.8, 0x13684f, light)
    end
    for i = 1, 5 do
        local a = i*2*pi/5
        local function petal(x, t, out)
            local y = 16*t
            return point(x*cos(a)+y*sin(a), y*cos(a)-x*sin(a), out+3+5*t*t+.06*x*x)
        end
        mesh:loft({
            {0, 0, 0}, {.27, 4.8, 2, 0xe9938d}, {.57, 6.5, 2.4, 0xffc7ba},
            {.83, 5.6, 1.95, 0xffede0}, {.96, 3.4, 1.35, pearl}, {1, 0, 0, pearl},
        }, 16, petal)
        bead(mesh, point(3*cos(a), 3*sin(a), 6.4), 1.72, light, 10)
    end
    mesh:tube(point(0, 0, -6), point(0, 0, 6), 5, gold, 3.5, 12)
    bead(mesh, point(0, 0, 7), 2.56, 0xff9a27, 12)
end

local function corsage(mesh, r, fit, at)
    local count = math.floor(2*pi*r/8)
    for sign = -1, 1, 2 do
        local y = sign*4.2
        mesh:loft({
            {y-1.6, r, r}, {y, r+2, r+2, gold}, {y+1.6, r, r, light},
            {y, r-2, r-2, gold}, {y-1.6, r, r, gold},
        }, 32, fit)
        for i = 1, count do
            local a = 2*pi*i/count
            bead(mesh, at(a, y, 1.4), 4.32, i%5 == 0 and 0xffd0bf or pearl, 10)
        end
    end
    flower(mesh, r)
end

-- Roll each ivory lip inwards over a dark aperture. The teeth follow the curve of the shell.
local function shell(mesh, r, at, a)
    local function point(x, y, out) return at(a-x/r, y, 3+out) end
    mesh:loft({
        {-12, 0, 0}, {-10, 5, 3, 0xce8043}, {-6, 7, 5.2, 0xffc788},
        {0, 7.8, 6, 0xffecc5}, {6, 7, 5.2, pearl}, {10, 5, 3, 0xffddaa}, {12, 0, 0, 0xd89056},
    }, 16, function(y, x, out) return point(x, -y, out) end)
    local last
    for i = -5, 5 do
        local x, z = 1.85*i, 6.1-.025*(1.85*i)^2
        local gap = .68*sin(x*.32)
        local p = point(x, gap, z)
        if last then mesh:tube(last, p, 1.1, 0x713720, nil, 8) end
        for sign = -1, 1, 2 do
            local y = gap + sign*.82
            mesh:tube(point(x, y, z+.6), point(x, y+sign*3.4, z-1.5), .7, pearl, .94, 8)
        end
        last = p
    end
end

local function surf(mesh, r, fit, at)
    for y = -3.2, 3.2, 6.4 do
        mesh:loft({
            {y-2, r, r}, {y, r+2, r+2, 0xead7ab}, {y+2, r, r, 0xf6bc7e},
            {y, r-2, r-2, gold}, {y-2, r, r, gold},
        }, 32, fit)
    end
    local colors = {0x006f91, 0x26c5b2, 0xffce88, 0x41e0d2, 0x009ea8}
    for i = -1, 1 do
        local a = pi + i*2*pi/3
        shell(mesh, r, at, a)
        local span = 2*pi/3-24/r
        local count = math.floor(span*r/6+.5)
        for j = 1, count do
            local t = a+12/r+(j-.5)*span/count
            bead(mesh, at(t, 0, 1.5), 4.65, colors[(j-1)%5+1], 10)
        end
    end
end

return {[9] = diver, [10] = pass, [11] = corsage, [12] = surf}
