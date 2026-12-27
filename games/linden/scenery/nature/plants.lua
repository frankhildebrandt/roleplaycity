local Plants = {}
local sin, cos = math.sin, math.cos
local green = {0x496735, 0x658442, 0x87a64d, 0x9ab865}
local blades = {
    grass = {0x617c37, 0x819640, 0xa2b456, 0xb9c16a},
    forest = green,
    field = {0x998331, 0xb69943, 0xd4b85e, 0xe9cc75},
    sand = {0x8c924b, 0xa8aa59, 0xbfba6f, 0xe0ce84},
    rock = {0x737849, 0x808953, 0x9c9b57, 0xb1a760},
}
local petals = {0xf6edd1, 0xe6b33d, 0x8984ce, 0xc36a4c}

-- Bend the blades outwards, leaving the tallest blades upright at the heart.
local function grass(g, x, y, z, seed, size, colors)
    for i = 1, 14 do
        local a = seed * 31 + i * 2.4
        local u, v = cos(a), sin(a)
        local span = size * (0.18 + i * 0.045)
        local h = size * (0.98 - i * 0.036 + 0.15 * sin(a * 5))
        local w = size * 0.086
        local bx, bz = x + span * 0.37 * u, z + span * 0.37 * v
        local mx, my, mz = x + span * 0.56 * u, y + h * 0.61, z + span * 0.56 * v
        local tx, ty, tz = x + span * u, y + h, z + span * v
        g:triangle(bx,y-0.09,bz, mx-v*w,my,mz+u*w, tx,ty,tz, colors[i % 3 + 1])
        g:triangle(bx,y-0.09,bz, tx,ty,tz, mx+v*w,my,mz-u*w, colors[i % 3 + 2])
    end
end

-- Arch each frond from a shared root and taper its paired leaflets towards the tip.
local function fern(g, x, y, z, seed, size)
    for i = 1, 7 do
        local a = seed * 53 + i * 2.4
        local u, v = cos(a) * size, sin(a) * size
        local h = size * (0.72 + sin(a * 7) * 0.21)
        local ax, ay, az = x, y - 0.06, z
        for j = 1, 5 do
            local t = j / 5
            local bx, by, bz = x + u * t, y + h * (2.32 - 1.77 * t) * t, z + v * t
            local w = 0.16 - 0.09 * t
            g:triangle(ax,ay,az, bx-v*w,by-0.05,bz+u*w, bx,by,bz, green[1 + j % 3])
            g:triangle(ax,ay,az, bx,by,bz, bx+v*w,by-0.05,bz-u*w, green[2 + j % 3])
            ax, ay, az = bx, by, bz
        end
    end
end

local function flowers(g, x, y, z, seed, size)
    local color = petals[math.floor(seed * #petals) + 1]
    for i = 1, 4 do
        local a = seed * 63 + i * 2.4
        local u, v = cos(a) * 0.29, sin(a) * 0.29
        local bx, by, bz = x + u, y + size * (0.96 + 0.26 * cos(a * 3)), z + v
        g:tube(x + u * 0.6, y - 0.08, z + v * 0.6, bx, by + 0.02, bz, 0.009, 0.005, 3, 0x587333)
        for j = 1, 6 do
            local b = a + j * math.pi / 3
            local dx, dz = cos(b) * 0.063, sin(b) * 0.063
            local ty = by + 0.022 + 0.019 * cos(b)
            g:triangle(bx,by,bz, bx+dx-dz*0.49,ty,bz+dz+dx*0.49, bx+dx+dz*0.49,ty,bz+dz-dx*0.49, color)
        end
        g:oval(bx, by + 0.012, bz, 0.027, 0.019, 0.027, 4, color == petals[2] and 0x825431 or 0xe6ad35)
    end
end

function Plants.supports(biome)
    return blades[biome] ~= nil
end

function Plants.patch(g, x, y, z, biome, seed)
    local size = 0.37 + 0.19 * sin(seed * 73)
    if biome == "forest" and seed < 0.48 then
        fern(g, x, y, z, seed, 0.46 + seed * 0.59)
        return
    end
    local grain = biome == "sand" or biome == "field"
    grass(g, x, y, z, seed, grain and size + 0.15 or size, blades[biome])
    if grain then
        for i = 1, 3 do
            local a = seed * 39 + i * 2.4
            local bx, by, bz = x + 0.16 * cos(a), y + size + 0.12 + sin(a * 13) * 0.11, z + 0.16 * sin(a)
            g:tube(x, y - 0.08, z, bx, by, bz, 0.014, 0.008, 3, 0xa89046)
            local lean = 0.049 + 0.033 * cos(a)
            g:tube(bx, by, bz, bx + lean, by + 0.13, bz, 0.026, 0.019, 5, 0xd5ad50)
            g:tube(bx + lean, by + 0.13, bz, bx + lean * 1.8, by + 0.23, bz, 0.02, 0, 4, 0xecd083)
        end
    elseif biome == "grass" and sin(seed * 51) > 0.16 then
        flowers(g, x, y, z, seed, size + 0.11)
    end
end

return Plants
