local Klint = require("games.linden.klint.city")
local Canopy = require("games.linden.scenery.nature.canopy")
local roads = require("games.linden.scenery.distant_roads")
local surface = require("games.linden.scenery.patch_height")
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
local Glimmer = require("games.linden.scenery.glimmer")
local Island = require("games.linden.island")
local Meadow = require("games.linden.scenery.nature.meadow")
local Hedge = require("games.linden.scenery.nature.ground").hedge
local Ground = {}

local palette = {
    grass = 0x879e58, forest = 0x486541, sand = 0xd5c598, rock = 0x88887c,
    needles = 0x665140, leaves = 0x735433, meadow = 0x93a650, town = 0xbeb9ac, garden = 0x728a50, sea = 0xd5c598, field = 0xcbb15e,
}
local styles = {main = 1, ["local"] = 0, street = -1, trail = -2}

local function mix(a, b, share)
    local rgb = 0
    for _, unit in ipairs({0x10000, 0x100, 1}) do
        local from, to = math.floor(a / unit) % 256, math.floor(b / unit) % 256
        rgb = rgb + math.floor(from + (to - from) * share + 0.5) * unit
    end
    return rgb
end

local function color(x, z, biome)
    if z > 10000 and biome == "town" then return 0x696761 end
    if biome == "grass" then return mix(palette.grass, palette.meadow, Meadow.patch(x, z)) end
    if biome ~= "field" then return palette[biome] end
    local field = math.floor(Hedge(x, z) / 138 - z * 0.19 / 138 + 0.5) + math.floor(z / 260)
    if field % 5 == 0 then return 0x859e4a end
    return field % 3 == 0 and 0xafae58 or 0xd3b961
end

-- Needles and old leaves colour the ground below the crowns. The shader tells them by their paint.
local function littered(floor, x, z, biome)
    local rgb = color(x, z, biome)
    if not floor or z > 10000 then return rgb end
    local kind, share = floor:below(x, z, biome)
    return kind and mix(rgb, palette[kind], share) or rgb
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

Ground.color = color

function Ground.patch(p, objects)
    p.lamps = Glimmer.new()
    local g = Geometry.new()
    local step = p.near and Terrain.step or p.size / 16
    local n = p.size / step + 1
    local detailed = step <= 3
    local stride = detailed and 6 or 2
    local samples, i, dry = {}, 1, false
    local beds, shores, count = {}, {}, 0
    local height = surface(p, beds, n, step)
    local edge = objects and not p.near and (detailed or p.full and step <= 6)
    local cover = {}
    local floor = detailed and objects and Island.floor(objects)
    for row = 0, n - 1 do
        local z = p.z + row * step
        for col = 0, n - 1 do
            local x = p.x + col * step
            local y, biome, distance = Terrain.sample(x, z)
            count = count + 1
            beds[count], shores[count] = y, distance
            if p.near then y = Terrain.bed(x, z, y) end
            local rgb = littered(floor, x, z, biome)
            if biome ~= "sea" then dry = true end
            if detailed then
                rgb = rgb + 0x10000000
                pavement(samples, i + 2, x, z, biome)
                if distance < Sea.inland then surf(samples, i + 2, x, z) end
            else
                if biome == "field" then rgb = palette.field end
                rgb = rgb + 0x11000000
            end
            samples[i], samples[i + 1] = y, rgb
            i = i + stride
            if not p.near and not edge then cover[count] = biome end
        end
    end
    if dry or p.near then
        if p.near then alleys(g, p, samples, n) end
        g:grid(p.x, p.z, step, n, samples, true)
    end
    Sea.patch(g, p, step, n, beds, shores)
    if not p.near and p.z > 10000 then
        Klint.horizon(g, p)
    elseif not p.near then
        if not detailed and dry then roads(g, p, height, step) end
        if edge then
            Canopy.edge(g, p, objects, height)
        else
            local gap = math.max(12, math.min(step, p.full and 16 or 24))
            for x = 0, p.size - gap, gap do
                for z = 0, p.size - gap, gap do
                    local biome = cover[math.floor(z / step)*n + math.floor(x / step) + 1]
                    Canopy.stand(g, p.x+x, p.z+z, biome, gap, height)
                end
            end
        end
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
