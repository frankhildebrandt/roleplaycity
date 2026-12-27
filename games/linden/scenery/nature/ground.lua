local Ground = {}
local granite = {0x858784, 0x777b79, 0x928e84, 0x777970}
local shrubs = {0x60824a, 0x809749, 0x547b4b, 0x799456}
local blades = {grass = 0x9cae55, forest = 0x648443, sand = 0xb5b165, field = 0xd4b85e, rock = 0x878d54}

function Ground.boulder(g, x, y, z, rock, detail)
    local w, h, d = rock.w, rock.h, rock.d
    local color = granite[rock.variant % #granite + 1]
    local sides = detail == 0 and 7 or detail == 1 and 6 or 5
    g:oval(x, y + h * 0.26, z, w * 0.57, h * 0.74, d * 0.61, sides, color)
    if detail > 0 then return end
    local a = rock.variant
    g:oval(x + w * 0.32 * math.cos(a), y + h * 0.13, z + d * 0.33 * math.sin(a),
           w * 0.33, h * 0.42, d * 0.38, 6, 0x787970)
end

function Ground.bale(g, x, y, z, bale, detail)
    local a = bale.variant % 2 * math.pi / 2 + (bale.variant % 11 - 5) * 0.065 - 0.17
    local dx, dz = math.cos(a), math.sin(a)
    local function roll(offset, half, radius, color)
        local start, finish = offset - half, offset + half
        g:tube(x + dx * start, y + 0.65, z + dz * start, x + dx * finish, y + 0.65, z + dz * finish,
               radius, radius, detail == 0 and 12 or 6, color)
    end
    roll(0, 0.73, 0.73, 0xd3a656)
    if detail > 0 then return end
    roll(0, 0.74, 0.54, 0xe7be68)
    roll(0, 0.75, 0.32, 0xb98a45)
    roll(0.42, 0.025, 0.74, 0x8c7c53)
    roll(-0.42, 0.025, 0.74, 0x8c7c53)
end

-- Follow continuous field boundaries even when the row crosses a tile edge.
function Ground.hedge(x, z)
    local shift = z * 0.19 + math.sin(z / 133) * 17 + math.sin(z / 23) * 2
    return shift + math.floor((x - shift) / 138 + 0.5) * 138
end

local function bush(g, x, y, z, radius, detail, variant)
    local color = shrubs[math.floor(variant * #shrubs) + 1]
    g:oval(x, y + radius * 0.34, z, radius, radius * 0.75, radius * 1.11, detail == 0 and 6 or 5, color)
    if detail > 0 then return end
    local a = variant * 41
    g:oval(x + radius * 0.48 * math.cos(a), y + radius * 0.53, z + radius * 0.5 * math.sin(a),
           radius * 0.62, radius * 0.66, radius * 0.59, 6, 0x90a757)
end

local function hedge(g, cell, detail, random)
    if math.abs(cell.x - Ground.hedge(cell.x, cell.z)) > 35 then return end
    local terrain, clear = cell.nature.terrain, cell.nature.clear
    for z = cell.z - 23, cell.z + 23, 2 do
        local x = Ground.hedge(cell.x, z)
        local v = random()
        if x >= cell.x - 24 and x < cell.x + 24 and v > 0.07 then
            local _, biome = terrain.sample(x, z)
            if biome == "field" and clear(x, z, 1.6) then
                bush(g, x - cell.x, terrain.height(x, z), z - cell.z, 1.07 + v * 0.48, detail, v)
            end
        end
    end
end

local function grass(g, x, y, z, color, size)
    for i = 1, 7 do
        local a = i * 2.4 + size * 6
        local u, v = math.cos(a), math.sin(a)
        local bx, bz = x + u * i * 0.028, z + v * i * 0.028
        local h = (0.25 + 0.24 * size) * (1 - i * 0.056)
        g:triangle(bx - v * 0.075, y - 0.17, bz + u * 0.075, bx + u * 0.21, y + h, bz + v * 0.21,
                   bx + v * 0.075, y - 0.17, bz - u * 0.075, color)
    end
end

-- Ground cover is generated only when a nearby client mesh is requested.
function Ground.scatter(g, cell, detail, random)
    hedge(g, cell, detail, random)
    local terrain, clear = cell.nature.terrain, cell.nature.clear
    for i = 1, detail == 0 and 52 or 12 do
        local x, z = cell.x + random() * 46 - 23, cell.z + random() * 46 - 23
        local v = random()
        local _, biome = terrain.sample(x, z)
        local color = blades[biome]
        local scrub = i <= 12 and (biome == "forest" or biome == "grass" or (biome == "sand" and v < 0.25))
        if color and (scrub or detail == 0) and clear(x, z, 1.2) then
            local y = terrain.height(x, z)
            local dx, dz = x - cell.x, z - cell.z
            if scrub then
                bush(g, dx, y, dz, 0.46 + 0.58 * v, detail, v)
            elseif biome == "rock" or (biome == "sand" and v < 0.58) then
                local r = 0.1 + v * 0.38
                g:oval(dx, y, dz, r, r * 0.68, r * 0.74, 6, 0xa39f92)
            else
                grass(g, dx, y, dz, color, v)
            end
        end
    end
end

return Ground
