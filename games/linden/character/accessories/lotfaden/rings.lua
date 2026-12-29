local leaf = require("games.linden.character.accessories.lotfaden.parts").leaf
local sin, cos, pi = math.sin, math.cos, math.pi
local steel, ice, slate = 0x7d93a3, 0xe9ffff, 0x3f5069
local gold, light, shade = 0xe8a02f, 0xffe68d, 0x9b551c

-- Only the crest rises above the enamel. Both edges and the inside stay circular.
local function wave(mesh, r, h)
    mesh:loft({
        {-1, r-2.6, r-2.6}, {-1, r-.5, r-.5, steel}, {-.87, r, r, ice},
        {-.73, r, r, steel}, {-.16, r, r, 0x084381}, {-.09, r+.4, r+.4, steel},
        {.08, r+.54, r+.54, ice}, {.16, r, r, steel}, {.73, r, r, 0x20cfc7},
        {.87, r, r, steel}, {1, r-.5, r-.5, ice}, {1, r-2.6, r-2.6, steel},
        {-1, r-2.6, r-2.6, slate},
    }, 64, function(x, level, z, a)
        local swell = .45*sin(5*a) - .11*sin(10*a)
        local y = level + (1 - math.abs(level))*swell
        return {x, y*h*1.27, z}
    end)
end

-- Raise each bar from the black band along its own radius.
local function signal(mesh, r, h)
    local ink = 0x1b1b2b
    h = h*1.35
    mesh:loft({
        {-h, r-2.6, r-2.6}, {-h, r-.6, r-.6, slate}, {.65-h, r, r, steel},
        {1-h, r, r, 0x9c6df1}, {h-1, r, r, ink}, {h-.65, r, r, 0x9c6df1},
        {h, r-.6, r-.6, steel}, {h, r-2.6, r-2.6, slate}, {-h, r-2.6, r-2.6, ink},
    }, 48)
    for i, size in ipairs({1, 2, 4, 3, 1, 3, 5, 2, 3, 4, 2, 1, 2}) do
        local a = (i-7)*.15
        local x, z = (r+.12)*sin(a), (r+.12)*cos(a)
        local y = size*h*.12
        local color = i < 6 and 0x40f9e3 or i < 9 and ice or 0xff3593
        mesh:tube({x, -y, z}, {x, y, z}, .54, color, nil, 8)
    end
end

-- A shallow court profile keeps three flush-set stones below the neighbouring fingers.
local function wedding(mesh, r, h)
    h = h*.62
    mesh:loft({
        {-.8*h, r-2.5, r-2.5}, {-h, r-2, r-2, shade}, {-h, r-1, r-1, gold},
        {-.84*h, r-.54, r-.54, light}, {-.58*h, r-.32, r-.32, gold},
        {0, r-.17, r-.17, gold}, {.58*h, r-.32, r-.32, gold},
        {.84*h, r-.54, r-.54, light}, {h, r-1, r-1, gold}, {h, r-2, r-2, shade},
        {.8*h, r-2.5, r-2.5, gold}, {-.8*h, r-2.5, r-2.5, shade},
    }, 48)
    for i = -1, 1 do
        local a, size = i*.38, h*(i == 0 and .84 or .46)
        mesh:loft({
            {r-.72, size, size}, {r, size, size, shade}, {r+.12, size*.85, size*.85, ice},
            {r+.36, size*.47, size*.47, 0xa2e0fa}, {r+.36, 0, 0, ice},
        }, 8, function(x, out, z)
            return {x*cos(a) + out*sin(a), -z, out*cos(a) - x*sin(a)}
        end)
    end
end

-- Roll the stem and its two opposing leaves around the same phalanx, including the glove allowance.
local function sprout(mesh, r, h)
    local function point(x, y, out)
        return {(r+out)*sin(x/r), y, (r+out)*cos(x/r)}
    end
    local previous
    for i = 0, 48 do
        local t, row = i/24-1, {}
        for j = 0, 10 do
            local a = j*pi/5
            row[j+1] = point(t*(pi*r-3)+pi*r, h*.69*t+1.23*sin(a), 1.24*cos(a)-1.2)
        end
        if previous then mesh:strip(previous, row, gold) end
        previous = row
    end
    for sign = -1, 1, 2 do
        local x, y = 3*sign, -.69*h*sign
        local p = point(x, y, -.95)
        mesh:oval(p[1], p[2], p[3], 1.65, 1.65, 1.65, light, 10)
        leaf(mesh, point, x, y, -10*sign, -1.7*sign, 2.45, sign > 0 and 0x117d61 or 0x57b876, light)
    end
end

return {[9] = wave, [10] = signal, [11] = wedding, [12] = sprout}
