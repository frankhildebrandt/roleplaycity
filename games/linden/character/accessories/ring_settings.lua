local sin, cos, pi = math.sin, math.cos, math.pi
local steel, light, dark = 0x889da7, 0xe9f9ff, 0x384554
local gold, rim, shadow = 0xe3a04c, 0xffe6a1, 0x9f5426

-- Keep a round bore under the six flats and bevel both lips of the nut.
local function nut(mesh, r, h)
    h = h * 1.34
    mesh:loft({
        {-h, r-2.6, r-2.6}, {-h, r-.7, r-.7, steel}, {1-h, r, r, light},
        {h-1, r, r, steel}, {h, r-.7, r-.7, light}, {h, r-2.6, r-2.6, steel},
        {-h, r-2.6, r-2.6, dark},
    }, 24, function(x, y, z, a)
        local flat = (a+pi/6) % (pi/3) - pi/6
        local factor = math.abs(y) < h and 1/cos(flat) or 1
        return {x*factor, y, z*factor}
    end)
    for x = -2, 2, 2 do mesh:box(x, 0, r, .8, h, .4, dark, .45) end
end

-- Wind one continuous length of salvaged copper and turn its two ends back into beads.
local function wire(mesh, r, h)
    local previous
    for i = 0, 40 do
        local a = pi*.75 + i*pi/9
        local y, row = h*(i/16-1.25), {}
        for j = 0, 6 do
            local t = j*pi/3
            local radius = r-1 + 1.35*cos(t)
            row[j+1] = {radius*sin(a), y+1.35*sin(t), -radius*cos(a)}
        end
        if previous then mesh:strip(row, previous, i%9 == 0 and 0x508780 or 0xda7541) end
        if i == 0 or i == 40 then
            mesh:oval((r-1)*sin(a), y, (1-r)*cos(a), 2.45, 2.45, 2.45, 0xffbe87, 8)
        end
        previous = row
    end
end

-- Widen only the shoulders so adjacent fingers can still curl around the palm.
local function shoulders(mesh, r, h, metal, edge, inside)
    mesh:loft({
        {-h, r-2.6, r-2.6}, {-h, r-.4, r-.4, metal}, {.55-h, r, r, edge},
        {h-.55, r, r, metal}, {h, r-.4, r-.4, edge}, {h, r-2.6, r-2.6, metal},
        {-h, r-2.6, r-2.6, inside},
    }, 16, function(x, y, z, angle)
        return {x, y * (1 + math.max(0, -cos(angle))^4), z}
    end)
end

local function solitaire(mesh, r, h)
    shoulders(mesh, r, .7*h, steel, light, dark)
    mesh:tube({0, 0, r-2}, {0, 0, r+1.4}, 3.2, light, 5.4, 8)
    mesh:tube({0, 0, r+1.4}, {0, 0, r+3.4}, 4.8, 0x008379, 3.2, 8)
    mesh:tube({0, 0, r+3.4}, {0, 0, r+4}, 3.2, 0x83ffdd, 1.5, 4)
    for x = -6, 6, 12 do mesh:oval(x, 0, r-1, 2.3, 2.3, 2.6, light, 8) end
end

local function signet(mesh, r, h)
    shoulders(mesh, r, h, gold, rim, shadow)
    local face = 2.7*h
    mesh:tube({0, 0, r-3}, {0, 0, r+1}, face, gold, face, 8)
    mesh:tube({0, 0, r+1}, {0, 0, r+2}, face, rim, face-.8, 8)
    mesh:tube({0, 0, r+2}, {0, 0, r+2.6}, face-1.6, 0x212034, face-2, 8)
    mesh:box(0, 0, r+2.7, h, h, .5, rim, pi/4)
end

return {[5] = nut, [6] = wire, [7] = solitaire, [8] = signet}
