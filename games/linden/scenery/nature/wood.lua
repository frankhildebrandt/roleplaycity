local Wood = {}
local sin, cos = math.sin, math.cos
-- The same world-space grain as the foliage breaks up large exposed bark facets.
local fir = {0x1246382f, 0x12624a3a, 0x12785947, 0x12886b53}
local oak = {0x12453731, 0x1259483c, 0x126a5847, 0x12826b52}
local lime = {0x124a4234, 0x12655945, 0x12766550, 0x128c785e}
local birch = {0x1251483e, 0x12aba591, 0x12c3bda7, 0x12e0d9c6}

local firLevels = {0.044, 0.19, 0.34}
local leafLevels = {0.044, 0.19, 0.34, 0.52, 0.75}

-- Start the bend above walking height so the foot remains centred on the collider.
function Wood.axis(tree, t)
    local rise = math.max(0, t * tree.h - 2)
    local lean = rise * (tree.kind == "fir" and 0.027 or 0.08)
    return lean * cos(tree.variant), lean * sin(tree.variant)
end

-- Irregular flutes run from the root collar into the thinning stem.
local function stem(g, x, y, z, tree, bark, top)
    local seed, r = tree.variant, tree.w * 0.5
    local sides = 11
    local px, py, pz = x, y - tree.w, z
    for level, t in ipairs(bark == fir and firLevels or leafLevels) do
        local dx, dz = Wood.axis(tree, t)
        local cx, cy, cz = x + dx, y + tree.h * t, z + dz
        local ax, az, bx, bz
        for i = 0, sides do
            local k = i % sides
            local a = seed + k * (2 * math.pi / sides)
            local ridge = sin(seed + k * 17)
            local width = r * (1 + 0.085 * ridge)
            local lower = level == 1 and r * (1.63 + 0.45 * ridge) or width * (1 - (py - y) / tree.h)
            local upper = width * (1 - t)
            local u, v = cos(a), sin(a)
            local lx, lz = px + u * lower, pz + v * lower
            local hx, hz = cx + u * upper, cz + v * upper
            if i > 0 then
                local tone = 2 + (seed + k * 7) % 3
                g:triangle(ax,py,az, bx,cy,bz, hx,cy,hz, bark[tone])
                g:triangle(ax,py,az, hx,cy,hz, lx,py,lz, bark[ridge < -0.5 and 2 or tone])
                if bark == birch and level > 1 and (k + level) % 3 == 0 then
                    local lift = (cy - py) * (0.25 + 0.22 * ridge)
                    local s = lift / (cy - py)
                    local mx, mz = ax + s * (bx - ax) + u * 0.004, az + s * (bz - az) + v * 0.004
                    g:triangle(mx,py+lift,mz, mx,py+lift+0.05,mz,
                               mx+(lx-ax)*0.81,py+lift,mz+(lz-az)*0.81, bark[1])
                end
            end
            ax, az, bx, bz = lx, lz, hx, hz
        end
        px, py, pz = cx, cy, cz
    end
    if bark == fir then
        local dx, dz = Wood.axis(tree, top)
        g:tube(px, py, pz, x + dx, y + tree.h * top, z + dz, r * 0.66, r * 0.06, 7, bark[2])
    end
    for i = 1, 5 do
        local a = seed + i * 1.257
        local length = r * (2.6 + 0.48 * sin(a * 31))
        local collar = y + r * (2.1 + 0.43 * cos(a * 7))
        g:tube(x, collar, z, x + length * cos(a), y - r, z + length * sin(a), r * 0.48, r * 0.19, 4, bark[2])
    end
end

function Wood.trunk(g, x, y, z, tree, detail, species)
    local bark = species == "fir" and fir or species == "birch" and birch or species == "oak" and oak or lime
    local top = species == "fir" and 0.94 or leafLevels[#leafLevels]
    if detail == 0 then
        stem(g, x, y, z, tree, bark, top)
    else
        local r = tree.w * 0.54
        local dx, dz = Wood.axis(tree, top)
        g:tube(x, y - tree.w, z, x + dx, y + tree.h * top, z + dz, r,
               detail == 1 and r * 0.4 or 0, detail == 1 and 4 or 3, bark[3])
    end
    return bark[2]
end

return Wood
