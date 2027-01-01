-- Soft food from a few outlines that are sewn together. Like the forms it stands along the thumb, +X is its side at the
-- palm and +Z points along the knuckles.
local Food = {}
local paper = 0xf0e9da
local sin, cos, abs, pi, sqrt, min, max = math.sin, math.cos, math.abs, math.pi, math.sqrt, math.min, math.max

-- Sew neighbouring rings of points together and close both ends. Shallow edges get a round shading. "paint" gives the
-- colour between two rings beside one point, and without that point the colour of an end.
local function sew(k, rings, paint)
    local first, count = k.g:triangles(), #rings[1]
    local function fan(ring, index, turned)
        local x, y, z = 0, 0, 0
        for _, p in ipairs(ring) do x, y, z = x + p[1] / count, y + p[2] / count, z + p[3] / count end
        for j = 1, count do
            local a, b = ring[j], ring[j % count + 1]
            if turned then a, b = b, a end
            k:tri(x, y, z, a[1], a[2], a[3], b[1], b[2], b[3], paint(index))
        end
    end
    for i = 1, #rings - 1 do
        for j = 1, count do
            local a, b = rings[i][j], rings[i][j % count + 1]
            local d, c = rings[i + 1][j], rings[i + 1][j % count + 1]
            k:tri(a[1], a[2], a[3], b[1], b[2], b[3], c[1], c[2], c[3], paint(i, j))
            k:tri(a[1], a[2], a[3], c[1], c[2], c[3], d[1], d[2], d[3], paint(i, j))
        end
    end
    fan(rings[1], 0, true)
    fan(rings[#rings], #rings, false)
    k.g:smooth(42, first)
end

-- One layer lies across the palm. Its "rows" name the place on X and the size there. The bite takes what stands above
-- "top" and shows the inner colour.
local function layer(k, outline, top, color, inner, rows, ruffle)
    local rings, count, bitten = {}, 20, {}
    for i, row in ipairs(rows) do
        rings[i] = {}
        for j = 1, count do
            local y, z = outline(2 * pi * j / count)
            local size = row[2] * (1 + (ruffle or 0) * (j % 2))
            y, z = y * size, z * size
            local edge = top + 5 * z * z
            bitten[j] = y > edge
            rings[i][j] = {row[1], min(y, edge), z}
        end
    end
    sew(k, rings, function(_, j) return j and bitten[j] and bitten[j % count + 1] and inner or color end)
end

local function disc(angle) return 0.050 * cos(angle), 0.050 * sin(angle) end

-- A square with round corners.
local function slice(angle)
    local y, z = cos(angle), sin(angle)
    return 0.065 * y / sqrt(abs(y) + 0.02), 0.033 * z / sqrt(abs(z) + 0.02)
end

local function bun(k, top, side)
    layer(k, disc, top, 0xd9964c, 0xf3dfb0,
          side < 0 and {{-0.027, 0.66}, {-0.022, 0.90}, {-0.010, 0.97}} or {{0.009, 0.97}, {0.019, 0.90}, {0.026, 0.62}})
end

-- A burger on its edge, its lower half in paper.
function Food.burgerBitten(k, _, left)
    local top = left < 1 and -0.050 + 0.100 * (0.42 + 0.58 * left) or 1
    bun(k, top, -1)
    bun(k, top, 1)
    layer(k, disc, top, 0x7ea63d, 0x94b84f, {{-0.011, 1.02}, {-0.006, 1.02}}, 0.05)
    layer(k, disc, top, 0x5a2c1d, 0x7a4330, {{-0.006, 0.97}, {0.005, 0.97}})
    layer(k, disc, top, 0xf3b637, 0xf3b637, {{0.005, 1.03}, {0.009, 1.00}})
    layer(k, disc, -0.010, paper, paper, {{-0.030, 0.86}, {-0.024, 1.08}, {0.023, 1.08}, {0.029, 0.84}})
end

function Food.sandwichBitten(k, _, left)
    local top = left < 1 and -0.065 + 0.130 * (0.35 + 0.65 * left) or 1
    layer(k, slice, top, 0xd9a765, 0xf3dfb0, {{-0.022, 0.93}, {-0.019, 1}, {-0.007, 1}})
    layer(k, slice, top, 0xf0c04a, 0xf0c04a, {{-0.007, 1.03}, {-0.002, 1.03}})
    layer(k, slice, top, 0x7ca348, 0x94b84f, {{-0.002, 1.02}, {0.003, 1.02}}, 0.05)
    layer(k, slice, top, 0xd9a765, 0xf3dfb0, {{0.003, 1}, {0.016, 1}, {0.019, 0.93}})
    layer(k, slice, -0.014, paper, paper, {{-0.027, 1.00}, {-0.023, 1.10}, {0.020, 1.10}, {0.024, 1.00}})
end

-- The thick middle sits in the hand, both horns are thin and bend towards the fingers. Every fold swells and ends in a
-- groove.
function Food.croissantBitten(k, _, left)
    local low, folds, sides = -0.064, 9, 12
    local high = low + 0.128 * (0.34 + 0.66 * left)
    local rings, rows = {}, 2 * folds
    for i = 0, rows do
        local y = low + 0.128 * i / rows
        if y > high then break end
        local girth = (0.006 + 0.020 * sqrt(max(0, 1 - (y / 0.068)^2))) * (i % 2 == 0 and 0.965 or 1.03)
        local ring = {}
        for j = 1, sides do
            local angle = -2 * pi * j / sides
            ring[j] = {girth * cos(angle), y, 5 * y * y + girth * sin(angle)}
        end
        rings[#rings + 1] = ring
    end
    local tip = left < 1 and 0xf0d9a0 or 0xb87636
    sew(k, rings, function(ring) return ring == #rings and tip or ring % 2 == 0 and 0xbd7c3a or 0xc98a45 end)
end

return Food
