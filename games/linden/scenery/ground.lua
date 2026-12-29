local Materials = require("games.linden.scenery.materials")
local alleys = require("games.linden.scenery.alleys")
local Terrain = require("games.linden.island.terrain")
local Forecourts = require("games.linden.island.forecourts")
local Lanes = require("games.linden.island.lanes")
local Streets = require("games.linden.island.streets.plan")
local Buildings = require("games.linden.scenery.buildings")
local Cape = require("games.linden.places.cape.world")
local skyline = require("games.linden.island.buildings")
local Dockyards = require("games.linden.places.docks.scenery")
local Sea = require("games.linden.scenery.sea")
local exposure = require("games.linden.island.exposure")
local stations = require("games.linden.island.stations").list
local Stations = require("games.linden.scenery.stations")
local Hedge = require("games.linden.scenery.nature.ground").hedge
local Ground = {}

local palette = {
    grass = 0x879e58, forest = 0x486541, sand = 0xd5c598, rock = 0x88887c,
    town = 0xbeb9ac, garden = 0x728a50, sea = 0xd5c598, field = 0xcbb15e,
}
local styles = {main = 1, ["local"] = 0, street = -1, trail = -2}

local function color(x, z, biome)
    if biome ~= "field" then return palette[biome] end
    local field = math.floor(Hedge(x, z) / 138 - z * 0.19 / 138 + 0.5) + math.floor(z / 260)
    if field % 5 == 0 then return 0x859e4a end
    return field % 3 == 0 and 0xafae58 or 0xd3b961
end

-- Keep the verge distance continuous at junctions. Signed centre and station drive the paint.
local function pavement(values, i, x, z, biome)
    local edge, segment, t = Lanes.nearest(x, z)
    local offset, station, style = 0, 0, 0
    if segment then
        offset = (x - segment.x) * segment.tz - (z - segment.z) * segment.tx
        station = segment.start + t
        style = styles[segment.road.kind]
        if segment.road.bend then
            station = 0
        elseif Streets.contains(segment.road, x, z) then
            -- Tuck the landscape shader's straight shoulder stripe below the rounded pavement.
            edge, station, style = edge - 1.15, 0, -1
        end
    end
    local drive = biome == "town" and Forecourts.verge(x, z)
    if drive and drive < edge then
        if edge > 0 then offset, station, style = 5, 0, -1 end
        edge = drive
    end
    values[i], values[i + 1], values[i + 2], values[i + 3] = edge, offset, station, style
end

-- On bare shore, the two road attributes carry wave exposure and the local still level.
local function surf(values, i, x, z)
    if values[i] > 6 then values[i + 2], values[i + 3] = exposure(x, z), Terrain.level(x, z) end
end

local function crown(g, x, y, z, seed, step)
    local pick = math.sin(seed * 1.7943) * 142.37 % 1
    if pick > 0.78 then return end
    local w, h = math.min(step * 0.73, 7.5), 10 + pick * 11
    local u, v = x + w * (pick - 0.5), z + w * ((pick * 3.37) % 1 - 0.5)
    if not Cape.clear(u, v, w) then return end
    g:tube(u, y - 1.4, v, u, y + h, v, w, 0, 4, Materials.needles + (pick < 0.36 and 0x2d5945 or 0x406342))
end

function Ground.patch(p)
    local g = Geometry.new()
    local step = p.near and Terrain.step or p.size / 16
    local n = p.size / step + 1
    local detailed = step <= 3
    local stride = detailed and 6 or 2
    local samples, i, dry = {}, 1, false
    local beds, shores, count = {}, {}, 0
    for row = 0, n - 1 do
        local z = p.z + row * step
        for col = 0, n - 1 do
            local x = p.x + col * step
            local y, biome, distance = Terrain.sample(x, z)
            count = count + 1
            beds[count], shores[count] = y, distance
            if p.near then y = Terrain.bed(x, z, y) end
            local rgb = color(x, z, biome)
            if biome ~= "sea" then dry = true end
            if detailed then
                rgb = rgb + 0x10000000
                pavement(samples, i + 2, x, z, biome)
                if distance < Sea.inland then surf(samples, i + 2, x, z) end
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
    if dry or p.near then
        if p.near then alleys(g, p, samples, n) end
        g:grid(p.x, p.z, step, n, samples, true)
    end
    Sea.patch(g, p, step, n, beds, shores)
    if not p.near then
        for _, site in ipairs(stations) do
            if site.x >= p.x and site.x < p.x + p.size and site.z >= p.z and site.z < p.z + p.size then
                Stations.draw(g, {x = 0, z = 0}, site, 3)
            end
        end
        Cape.horizon(g, p)
        Dockyards.horizon(g, p)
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
