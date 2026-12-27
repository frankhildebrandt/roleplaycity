local Materials = require("games.linden.scenery.materials")
local Wood = require("games.linden.scenery.nature.wood")
local Plants = {}
local sin, cos = math.sin, math.cos
local blades = Materials.palette(Materials.leaves, {
    grass = {0x617c37, 0x819640, 0xa2b456, 0xb9c16a},
    forest = {0x496735, 0x658442, 0x87a64d, 0x9ab865},
    field = {0x998331, 0xb69943, 0xd4b85e, 0xe9cc75},
    sand = {0x8c924b, 0xa8aa59, 0xbfba6f, 0xe0ce84},
    rock = {0x737849, 0x808953, 0x9c9b57, 0xb1a760},
})
local petals = {0xf6edd1, 0xe6b33d, 0x8984ce, 0xc36a4c}

-- Bend individual blades away from a shared crown at the terrain height.
local function grass(g, x, y, z, seed, size, colors, n)
    for i = 0, n - 1 do
        local a = seed * 31 + i * 2.4
        local u, v = cos(a), sin(a)
        local span = size * (0.18 + i * 0.069)
        local h = size * (1 - i * (0.051 + 0.022 * sin(a * 5)))
        local w = size * (n < 6 and 0.095 or 0.06) * (1 + 0.22 * sin(a))
        local bx, bz = x + span * 0.27 * u, z + span * 0.27 * v
        local mx, my, mz = x + span * 0.53 * u, y + h * 0.61, z + span * 0.53 * v
        local tx, ty, tz = x + span * u, y + h, z + span * v
        g:triangle(bx,y-0.09,bz, mx-v*w,my,mz+u*w, tx,ty,tz, colors[i % 3 + 1])
        g:triangle(bx,y-0.09,bz, tx,ty,tz, mx+v*w,my,mz-u*w, colors[i % 3 + 2])
    end
end

-- Sweep paired leaflets over a curved spine and taper each frond towards its tip.
local function fern(g, x, y, z, seed, h)
    local green = blades.forest
    for i = 0, 5 do
        local a = seed * 53 + i * 2.4
        local u, v = cos(a) * h * 1.42, sin(a) * h * 1.42
        local lift = h * (1 - 0.07 * i)
        local ax, ay, az = x, y - 0.06, z
        for j = 1, 6 do
            local t = j / 6
            local bx, by, bz = x + u * t, y + lift * (3 - 2*t) * t * 0.9, z + v * t
            local w = 0.19 - 0.13 * t
            g:triangle(ax,ay,az, bx-v*w,by-h*0.09,bz+u*w, bx,by,bz, green[1 + j % 3])
            g:triangle(ax,ay,az, bx,by,bz, bx+v*w,by-h*0.09,bz-u*w, green[2 + j % 3])
            ax, ay, az = bx, by, bz
        end
    end
end

-- Give seed heads a silhouette even when viewed along the stem.
local function grain(g, x, y, z, seed, h, colors)
    for i = 0, 2 do
        local a = seed * 37 + i * 2.4
        local u, v = cos(a)*h, sin(a)*h
        local bx, by, bz = x+0.24*u, y+h*(0.78-i*0.09), z+0.24*v
        local tx, ty, tz = bx+0.084*u, by+h*0.22, bz+0.084*v
        Wood.branch(g, x,y-0.06,z, bx,by,bz, h*0.019, colors[2])
        Wood.branch(g, bx,by,bz, tx,ty,tz, h*0.043, colors[4])
    end
end

local function flowers(g, x, y, z, seed, h, color)
    for i = 0, 2 do
        local a = seed * 63 + i * 2.4
        local u, v = cos(a) * h, sin(a) * h
        local bx, by, bz = x+u*0.42, y+h*(0.94-i*0.13), z+v*0.42
        Wood.branch(g, x,y-0.07,z, bx,by,bz, h*0.019, blades.grass[1])
        for j = 1, 5 do
            local b = a + j * 2 * math.pi / 5
            local dx, dz = cos(b) * h * 0.12, sin(b) * h * 0.12
            local ty = by + h*0.06
            g:triangle(bx,by,bz, bx+dx-dz*0.49,ty,bz+dz+dx*0.49, bx+dx+dz*0.49,ty,bz+dz-dx*0.49, color)
        end
        local r = h*0.044
        g:triangle(bx-r,by+r,bz-r, bx,by+r,bz+r, bx+r,by+r,bz-r, color == petals[2] and 0x825431 or 0xe6ad35)
    end
end

-- Scatter short shoots between the clumps with independently anchored feet.
function Plants.sprig(g, x, y, z, biome, seed)
    local h = (biome == "sand" or biome == "field") and 0.43 or 0.24
    h = h * (0.74 + 0.67 * seed)
    g:plant(x, y, z, h, 4)
    grass(g, x, y, z, seed, h, blades[biome], 5)
    g:still()
end

-- Hand-placed plants use the full detail level by default.
function Plants.patch(g, x, y, z, biome, seed, detail, patch)
    local grainHead = biome == "sand" or biome == "field"
    local fronds = biome == "forest" and seed < 0.53
    local flower = biome == "grass" and seed < 0.29
    local h = 0.34 + 0.16 * sin(seed * 73)
    if fronds then h = 0.33 + seed * 0.39 end
    if grainHead then h = h + 0.29 end
    if flower then h = h + 0.12 end
    local colors = blades[biome]
    g:plant(x, y, z, h, fronds and 2.5 or 4)
    if detail == 1 then
        grass(g, x, y, z, seed, h, colors, 4)
    elseif fronds then
        fern(g, x, y, z, seed, h)
    elseif grainHead then
        grass(g, x, y, z, seed, h*0.76, colors, 9)
        grain(g, x, y, z, seed, h, colors)
    elseif flower then
        grass(g, x, y, z, seed, h*0.63, colors, 7)
        flowers(g, x, y, z, seed, h, petals[math.floor((patch or seed) * #petals) % #petals + 1])
    else
        grass(g, x, y, z, seed, h, colors, 10)
    end
    g:still()
end

return Plants
