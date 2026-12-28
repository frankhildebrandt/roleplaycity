local Materials = require("games.linden.scenery.materials")
local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local Streets = require("games.linden.island.streets.plan")
local Buildings = require("games.linden.scenery.buildings")
local skyline = require("games.linden.island.buildings")
local Hedge = require("games.linden.scenery.nature.ground").hedge
local Ground = {}

local palette = {
    grass = 0x879e58, forest = 0x486541, sand = 0xd5c598, rock = 0x88887c,
    town = 0xbeb9ac, sea = 0x628e88, field = 0xcbb15e,
}
local styles = {main = 1, ["local"] = 0, street = -1, trail = -2}

local function color(x, z, biome)
    if biome ~= "field" then return palette[biome] end
    local field = math.floor(Hedge(x, z) / 138 - z * 0.19 / 138 + 0.5) + math.floor(z / 260)
    if field % 5 == 0 then return 0x859e4a end
    return field % 3 == 0 and 0xafae58 or 0xd3b961
end

-- Keep the verge distance continuous at junctions. Signed centre and station drive the paint.
local function pavement(values, i, x, z)
    local edge, segment, t = Lanes.nearest(x, z)
    local offset, station, style = 0, 0, 0
    if segment then
        offset = (x - segment.x) * segment.tz - (z - segment.z) * segment.tx
        station = segment.start + t
        style = styles[segment.road.kind]
        if Streets.contains(segment.road, x, z) then
            -- Tuck the landscape shader's straight shoulder stripe below the rounded pavement.
            edge, station, style = edge - 1.15, 0, -1
        end
    end
    values[i], values[i + 1], values[i + 2], values[i + 3] = edge, offset, station, style
end

local function crown(g, x, y, z, seed, step)
    local pick = math.sin(seed * 1.7943) * 142.37 % 1
    if pick > 0.78 then return end
    local w, h = math.min(step * 0.73, 7.5), 10 + pick * 11
    local u, v = x + w * (pick - 0.5), z + w * ((pick * 3.37) % 1 - 0.5)
    g:tube(u, y - 1.4, v, u, y + h, v, w, 0, 4, Materials.needles + (pick < 0.36 and 0x2d5945 or 0x406342))
end

-- Hide gaps along mismatched resolutions. Only the higher edge is visible from outside.
local function skirt(g, values, n, stride, step, x, z)
    local function join(a, b)
        local ax, az = x + (a % n) * step, z + math.floor(a / n) * step
        local bx, bz = x + (b % n) * step, z + math.floor(b / n) * step
        local ay, by = values[a * stride + 1], values[b * stride + 1]
        local tint = values[a * stride + 2] % 0x1000000
        local bottom = math.min(ay, by) - step
        g:triangle(ax,ay,az, bx,by,bz, bx,bottom,bz, tint)
        g:triangle(ax,ay,az, bx,bottom,bz, ax,bottom,az, tint)
    end
    for i = 0, n - 2 do
        join(i, i + 1)
        join(n * (i + 1) - 1, n * (i + 2) - 1)
        join(n * n - 1 - i, n * n - 2 - i)
        join(n * (i + 1), n * i)
    end
end

function Ground.patch(p)
    local g = Geometry.new()
    local step = p.near and Terrain.step or p.size / 16
    local n = p.size / step + 1
    local detailed = step <= 3
    local stride = detailed and 6 or 2
    local samples, i, dry = {}, 1, false
    for row = 0, n - 1 do
        local z = p.z + row * step
        for col = 0, n - 1 do
            local x = p.x + col * step
            local y, biome = Terrain.sample(x, z)
            local rgb = color(x, z, biome)
            if biome ~= "sea" then dry = true end
            if detailed then
                rgb = rgb + 0x10000000
                pavement(samples, i + 2, x, z)
            elseif step <= 12 and Lanes.nearest(x, z) < 0 then
                rgb = 0x71716b
            end
            samples[i], samples[i + 1] = y, rgb
            i = i + stride
            if not p.near and step <= 24 and biome == "forest" and row < n - 1 and col < n - 1
                and x % 12 == 0 and z % 12 == 0 and Lanes.nearest(x, z) > 5 then
                crown(g, x, y, z, x * 179 + z * 163, math.max(6, step))
            end
        end
    end
    if dry then
        g:grid(p.x, p.z, step, n, samples)
        skirt(g, samples, n, stride, step, p.x, p.z)
    end
    if not p.near then
        for _, b in ipairs(skyline) do
            if b.x >= p.x and b.x < p.x + p.size and b.z >= p.z and b.z < p.z + p.size then
                Buildings.draw(g, b, 3)
            end
        end
    end
    g:upload()
    return g
end

return Ground
