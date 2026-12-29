local Parts = require("games.linden.character.accessories.salzgold.parts")
local sin, cos, pi = math.sin, math.cos, math.pi
local gold, light, bronze = 0xd99a48, 0xffe6a3, 0x935027
local black, steel, ice = 0x171820, 0x8497a4, 0xe7f5ff

-- The two cords leave the lapis slide separately, each weighted with its own turned tip.
local function tie(mesh, point, far)
    for sign = -1, 1, 2 do
        local function tail(down)
            return point(sign*(4+down*.103), down, .7)
        end
        local length = 37+sign*3
        mesh:tube(tail(0), tail(length), 2.45, 0x50262a, nil, 10)
        mesh:tube(tail(length-2), tail(length+9), 3.12, gold, 1.84, 10)
        mesh:tube(tail(length+9), tail(length+14), 2.81, light, .34, 10)
        if not far then
            mesh:tube(tail(length), tail(length+2), 3.24, light, nil, 10)
            mesh:tube(tail(length+6), tail(length+7), 2.68, bronze, nil, 10)
        end
    end
    Parts.plate(mesh, point, {
        {-2.6, 0, 0}, {-2.6, 13, 8, bronze}, {2.3, 14, 9.5, gold}, {3.6, 12.7, 8.6, light},
        {3.6, 9.8, 8.25, bronze}, {4.8, 8.3, 8, gold}, {4.8, 0, 0, 0x142966},
    })
    mesh:tube(point(0, 0, 4.75), point(0, 0, 6.55), 7.67, 0x335889, 5.67, 4)
    mesh:tube(point(0, 0, 6.55), point(0, 0, 7), 3.6, light, 1.7, 4)
    if far then return end
    for sign = -1, 1, 2 do
        mesh:tube(point(11*sign, -5, 3.8), point(11*sign, 5, 3.8), .7, light)
    end
end

local function padlock(mesh, point, far)
    local bow = {{-8, 14, 0}}
    for i = 0, 10 do
        local a = i*pi/10
        bow[#bow+1] = {-8*cos(a), 1-8*sin(a), 0}
    end
    bow[#bow+1] = {8, 14, 0}
    Parts.wire(mesh, point, bow, 2.6, ice)
    Parts.plate(mesh, function(x, y, out) return point(x, y+23, out) end, {
        {-4.2, 0, 0}, {-4.2, 13.5, 11.6, black}, {-2.2, 15, 13.1, steel},
        {3.8, 15, 13.1, 0x3e4655}, {5.4, 13.5, 11.6, ice}, {5.4, 0, 0, steel},
    })
    mesh:tube(point(0, 22.8, 5.4), point(0, 22.8, 6.1), 9.25, 0x83182e, 8.4, 8)
    mesh:tube(point(0, 20.7, 6.1), point(0, 20.7, 6.7), 3.2, black, nil, 12)
    mesh:tube(point(0, 21, 6), point(0, 28, 6), .9, black, 2.3)
    if far then return end
    for x = -11, 11, 22 do
        for y = 15, 31, 16 do mesh:tube(point(x, y, 5.4), point(x, y, 6.4), 1.72, ice, 1.32, 8) end
    end
end

-- Cut the deck across its concavity. Both kicks turn away from the protruding trucks.
local function board(mesh, suspend, far)
    local function point(x, down, out)
        return suspend(.96*x+.28*down, .96*down-.28*x, out)
    end
    Parts.eye(mesh, point, 4.45, 1.5, steel, ice)
    local last
    for _, row in ipairs({{4, 3, -.75}, {6, 6, .3}, {10, 7.7, 2.6}, {16, 7.5, 3.7},
                          {35, 7.5, 3.7}, {41, 7.7, 2.6}, {45, 6, .3}, {47, 3, -.75}}) do
        local down, w, out = unpack(row)
        local section = {point(-w, down, out-1), point(0, down, out), point(w, down, out-1),
                         point(w, down, out-3.1), point(0, down, out-2.1), point(-w, down, out-3.1)}
        if last then
            mesh:strip({last[3], last[2], last[1]}, {section[3], section[2], section[1]}, 0xf05a23)
            mesh:strip({last[6], last[5], last[4]}, {section[6], section[5], section[4]}, black)
            mesh:strip({last[1], last[6]}, {section[1], section[6]}, light)
            mesh:strip({last[4], last[3]}, {section[4], section[3]}, light)
        end
        if down == 4 or down == 47 then
            local face, back = {section[1], section[2], section[3]}, {section[6], section[5], section[4]}
            if down == 4 then mesh:strip(face, back, gold) else mesh:strip(back, face, gold) end
        end
        last = section
    end
    for y = 14, 37, 23 do
        mesh:tube(point(0, y, 3), point(0, y, 7.22), 3.25, steel, 1.96, 8)
        mesh:tube(point(-9, y, 7.22), point(9, y, 7.22), 1.32, ice, nil, 8)
        for sign = -1, 1, 2 do
            mesh:tube(point(sign*5, y, 7.22), point(sign*8.6, y, 7.22), 3.58, 0xffefb7, nil, 12)
        end
    end
    if far then return end
    for i = -1, 1 do
        local stripe = {{-6, 27+3*i, 2.93}, {0, 25+3*i, 3.75}, {6, 23+3*i, 2.93}}
        Parts.wire(mesh, point, stripe, .85, i == 0 and ice or 0x16465b)
    end
end

local function anchor(mesh, point, far)
    Parts.eye(mesh, point, 5.4, 1.94, gold, light, 18)
    mesh:tube(point(0, 5, 0), point(0, 39, 0), 2.14, gold, 3.16, 10)
    mesh:tube(point(-13, 12, 0), point(13, 12, 0), 2.13, light, nil, 10)
    for sign = -1, 1, 2 do
        mesh:tube(point(sign*12, 12, 0), point(sign*15, 12, 0), 3.15, gold, 2.5, 10)
        local arm = {{0, 38, 0}}
        for i = 1, 6 do
            local a = i*pi/15
            arm[i+1] = {sign*15*sin(a), 23+15*cos(a), 0}
        end
        Parts.wire(mesh, point, arm, 2.12, gold)
        local tip, heel, barb = point(18*sign, 19, 0), point(18*sign, 30, 0), point(8*sign, 24, 0)
        for side = -1, 1, 2 do
            local p = point(15*sign, 26, side*2.9)
            if sign == side then
                mesh:triangle(tip, heel, p, light)
                mesh:triangle(heel, barb, p, bronze)
                mesh:triangle(barb, tip, p, gold)
            else
                mesh:triangle(heel, tip, p, light)
                mesh:triangle(barb, heel, p, bronze)
                mesh:triangle(tip, barb, p, gold)
            end
        end
    end
    if far then return end
    local rope = {{-12, 0, 12}}
    for i = 0, 32 do
        local a = i*pi/6
        rope[#rope+1] = {-4*cos(a), -4*sin(a), 14+i*.63}
    end
    rope[#rope+1] = {9, 0, 35}
    Parts.wire(mesh, function(x, y, down) return point(x, down, -y) end, rope, 1.6, 0x137272)
end

return {[13] = tie, [14] = padlock, [15] = board, [16] = anchor}
