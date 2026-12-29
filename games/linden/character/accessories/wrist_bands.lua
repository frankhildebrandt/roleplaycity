local pi, sin, cos = math.pi, math.sin, math.cos
local silver, light, ink = 0x9caab5, 0xf1f7ee, 0x171a22
local gold, shine = 0xc98a3b, 0xffdd85

local function strap(mesh, r, fit, h, cloth, edge)
    mesh:loft({
        {-h, r-4, r-4}, {-h, r, r, ink}, {2-h, r, r, edge}, {h-2, r, r, cloth},
        {h, r, r, edge}, {h, r-4, r-4, ink}, {-h, r-4, r-4, ink},
    }, 32, fit)
end

-- Stagger the pyramids and seat each corner on the measured sleeve contour.
local function studs(mesh, r, fit, at)
    strap(mesh, r, fit, 15, 0x282534, 0x9c193d)
    local count = math.floor(2*pi*r/13)
    for y = -6, 6, 12 do
        for i = 1, count do
            local a, d = pi + 2*pi*(i + (y < 0 and .5 or 0))/count, .8*pi/count
            local base = {at(a-d, y-5, -.6), at(a-d, y+5, -.6), at(a+d, y+5, -.6), at(a+d, y-5, -.6)}
            local tip = at(a, y, 5.2)
            for j = 1, 4 do
                mesh:triangle(base[j], base[j%4+1], tip, j%2 == 0 and light or silver)
            end
        end
    end
end

-- Twist the two strands in opposite phases. A short whipped loop holds the cleat.
local function mooring(mesh, r, fit, at)
    for sign = -1, 1, 2 do
        local previous
        for i = 0, 64 do
            local a, row = i*pi/32, {}
            for j = 0, 6 do
                local t = j*pi/3
                row[j+1] = at(a, sign*3.1*sin(6*a)+3.1*sin(t), sign*3.1*cos(6*a)+3.1*cos(t))
            end
            if previous then mesh:strip(row, previous, sign > 0 and 0xf56224 or 0x164264) end
            previous = row
        end
    end
    for _, y in ipairs({-9, 9}) do
        mesh:loft({{y-2, r, r}, {y, r+2, r+2, 0xb69b77}, {y+2, r, r, 0xffe6ba},
                   {y, r-2, r-2, 0xb69b77}, {y-2, r, r, 0xb69b77}}, 32, fit)
    end
    for x = -6, 6, 12 do mesh:box(x, 0, r+3, 5, 10, 9, silver) end
    mesh:box(0, 0, r+8, 29, 6, 3.5, light)
    for x = -10, 10, 20 do mesh:box(x, 0, r+6, 3.5, 18, 3, 0xede0c4, -.35) end
end

-- The cracked display is frozen at the end of the shift, 23:17.
local function display(mesh, z)
    local segments = {{0, 5, 4, 1}, {2, 2.5, 1, 5}, {2, -2.5, 1, 5}, {0, -5, 4, 1},
                      {-2, -2.5, 1, 5}, {0, 0, 4, 1}}
    for i, strokes in ipairs({{1, 2, 6, 5, 4}, {1, 2, 3, 4, 6}, {2, 3}, {1, 2, 3}}) do
        for _, j in ipairs(strokes) do
            local x, y, w, h = unpack(segments[j])
            mesh:box((i-2.5)*7 + x, y, z, w, h, .4, ink)
        end
    end
    for y = -2, 2, 4 do mesh:box(0, y, z, 1.2, 1.2, .4, ink) end
    mesh:box(-12, 4, z+.2, .6, 8, .25, light, .5)
    mesh:box(-10, 1, z+.2, .5, 5, .25, light, -.91)
end

local function patched(mesh, r, fit)
    strap(mesh, r, fit, 11, 0x354244, 0xd55e24)
    mesh:box(0, 0, r, 41, 27, 11, ink)
    mesh:box(0, 0, r+5, 35, 22, 4, silver)
    mesh:box(0, 0, r+7, 32, 19, 2, ink)
    mesh:box(0, 0, r+8, 29, 15, 1, 0x9acf96)
    display(mesh, r+8.6)
    mesh:box(8, 13, r, 8, 5, 5, 0xff7830)
    for side = -1, 1, 2 do
        mesh:box(18*side, 0, r+3, 5.8, 30, 7.5, 0xc4ad83, .11)
        mesh:box(18*side, 0, r+7, 1, 30, .6, 0xf0dbaf, .11)
    end
end

-- Give the matte enamel panels a separate polished lip on every link.
local function links(mesh, r, fit, at)
    strap(mesh, r, fit, 11, 0x8e552b, gold)
    local count = math.floor(2*pi*r/10)
    for i = 1, count do
        local a, d = 2*pi*i/count, .87*pi/count
        local function row(y, out)
            return {at(a-d, y, -1), at(a-d, y, out), at(a, y, out+.4), at(a+d, y, out), at(a+d, y, -1)}
        end
        local previous = row(-11, -.6)
        for _, step in ipairs({{-9, 2, shine}, {-5, 2, gold}, {-4, 3, shine}, {4, 3, 0x201e33},
                               {5, 2, shine}, {9, 2, gold}, {11, -.6, shine}}) do
            local nextRow = row(step[1], step[2])
            mesh:strip(previous, nextRow, step[3])
            previous = nextRow
        end
        mesh:tube(at(a, 0, 2.5), at(a, 0, 4), 2.8, shine, 1.9, 4)
    end
end

return {[5] = studs, [6] = mooring, [7] = patched, [8] = links}
