-- Waves belong to the open coast. Harbours, lakes, buildings and floors stay dry.
local Atlas = require("games.linden.island.atlas")
local Terrain = require("games.linden.island.terrain")
local shore = require("games.linden.island.shore")
local exposure = require("games.linden.island.exposure")
local Sea = require("games.linden.scenery.sea")
local Spray = require("games.linden.scenery.spray")

local function read(name)
    local file = assert(io.open("shaders/" .. name, "rb"))
    local text = file:read("*a")
    file:close()
    return text
end

-- The beach at Oststrand faces the ocean. Both piers and the whole lake lie in calm water.
assert(exposure(3305, -2100) > 0.95 and exposure(-1010, -6840) > 0.95)
for _, p in ipairs(Atlas.lakes[1]) do assert(exposure(p.x, p.z) < 0.1, "Surf on the lake") end
for _, p in ipairs({{-3685, -744}, {-3697, -741}, {473, 3665}, {468, 3677}}) do
    assert(exposure(p[1], p[2]) < 0.2, "Surf at a pier")
end
local previous
for i = 0, 1200 do
    local value = exposure(-3700 + 0.5 * i, -1300 + i)
    assert(value > 0 and value <= 1 and (not previous or math.abs(value - previous) < 0.05), "Sudden change")
    previous = value
end

-- Read the limits from the shader, so louder waves cannot flood a deck unnoticed.
local waves, swash, world = read("sea_waves.glsl"), read("swash.glsl"), read("world.glsl")
assert(tonumber(waves:match("SEA = (%-[%d.]+)")) == Terrain.sea, "The shader uses another sea level")
local crest = 0
local heights = assert(waves:match("trainHeight%[TRAINS%] = (.-);"))
for swell, wind in heights:gmatch("vec2%(([%d.]+), ([%d.]+)%)") do crest = crest + tonumber(swell) + tonumber(wind) end
assert(crest > 1 and crest < 2.4, "Troughs must stay above the distant plane")
local surf = tonumber(waves:match("mix%([%d.]+, ([%d.]+), swell%) %* exposure"))
assert((1.35 * crest + 1.35 * surf) * 0.2 < 0.89, "Harbour waves reach the pier")
local limit = tonumber(world:match("position%.y < secondary%.y %+ ([%d.]+)"))
assert(limit and limit <= 0.8 and waves:find("mix(0.10, 0.58, seaState(air).x) * exposure", 1, true))
assert(swash:find("surfTop(weather, exposure)", 1, true), "The beach knows another highest wave")

-- Only bare terrain below this limit can get wet. No house, plot or arrival may stand there.
local function dry(name, x, z, w, d)
    for _, u in ipairs({-0.5, 0, 0.5}) do
        for _, v in ipairs({-0.5, 0, 0.5}) do
            local px, pz = x + u * w, z + v * d
            assert(Terrain.height(px, pz) > Terrain.level(px, pz) + limit, "Swash below " .. name)
        end
    end
end
for i, b in ipairs(require("games.linden.island.buildings")) do dry(b.name or b.kind .. i, b.x, b.z, b.w, b.d) end
for _, lot in ipairs(Atlas.plots) do dry(lot.id, lot.x, lot.z, lot.w, lot.d) end
for _, group in ipairs({Atlas.stops, Atlas.venues}) do
    for _, stop in ipairs(group) do dry(stop.id, stop.x, stop.z, 2, 2) end
end

-- Record a patch the way Ground.patch asks for it.
local function patch(x, z, size, near)
    local step = near and Terrain.step or size / 16
    local n, beds, shores, sheets = size / step + 1, {}, {}, {}
    for row = 0, n - 1 do
        for col = 0, n - 1 do
            local y, _, distance = Terrain.sample(x + col * step, z + row * step)
            beds[#beds + 1], shores[#shores + 1] = y, distance
        end
    end
    local recorder = {grid = function(_, ...) sheets[#sheets + 1] = {...} end}
    Sea.patch(recorder, {x = x, z = z, size = size, near = near}, step, n, beds, shores)
    return sheets[1], n, step, beds
end

local sheet, n, step, beds = patch(3288, -2136, 48, true)
assert(sheet and sheet[1] == 3288 and sheet[2] == -2136 and sheet[3] == step and sheet[4] == n)
local values, wet, sand = sheet[5], 0, 0
assert(#values == 6 * n * n)
for i = 1, n * n do
    local k = 6 * i - 5
    local x, z = 3288 + (i - 1) % n * step, -2136 + math.floor((i - 1) / n) * step
    assert(values[k] == Terrain.sea and math.floor(values[k + 1] / 0x1000000) == 0x07 and values[k + 3] == beds[i])
    assert(math.abs(values[k + 2] - shore(x, z)) < 1e-6)
    local dx = math.floor(values[k + 1] / 0x10000) % 256 / 127.5 - 1
    local dz = math.floor(values[k + 1] / 0x100) % 256 / 127.5 - 1
    if values[k + 2] < -3 then
        wet = wet + 1
        assert(shore(x + 2 * dx, z + 2 * dz) > values[k + 2] + 1.5, "The surf runs away from the beach")
    elseif values[k + 2] > 0 then
        sand = sand + 1
    end
end
assert(wet > 50 and sand > 50, "The sheet must overlap the beach")
assert(not patch(0, 72, 48, true), "Water below the town")
assert(not patch(-864, -2328, 768, false), "Water below the hills")
assert(patch(4000, -2136, 48, true) and not patch(3864, -3096, 192, false), "Only near patches leave the coast")

-- Record both layers at the water's edge. The wet sand needs the same level as the adjacent waves.
local function edge(x, z)
    local original, sand, water = Geometry
    local function grid(_, _, _, _, _, samples, land)
        if land then sand = samples else water = samples end
    end
    Geometry = {new = function() return {grid=grid, upload=function() end} end}
    require("games.linden.scenery.ground").patch({x=x,z=z,size=8,near=true})
    Geometry = original
    local level = Terrain.level(x,z)
    assert(sand and water and #sand == #water)
    for k=1,#sand,6 do
        assert(water[k] == level and sand[k+5] == level)
    end
    return level
end
assert(edge(3298,-2122) == Terrain.sea and edge(1346,-2360) ~= Terrain.sea)

-- Spray needs wind and an open coast. Its mesh leaves with the player.
local original, made, freed, count = Geometry, 0, 0, 0
Geometry = {new = function()
    made = made + 1
    return {particle = function(_, x, y, z, distance, seed)
        count = count + 1
        assert(y == Terrain.sea and distance < 0 and seed >= 2 and seed % 1 > 0.3)
    end, upload = function() end, release = function() freed = freed + 1 end}
end}
local spray, drawn = Spray.new(), 0
local renderer, island = {particles = function() drawn = drawn + 1 end}, {terrain = Terrain}
local calm, storm = {weather = {0.17, 0, 0.035, 0}}, {weather = {1, 1, 0.44, 1}}
spray:draw(renderer, island, {x = 3300, z = -2100}, calm)
assert(made == 0 and drawn == 0)
spray:draw(renderer, island, {x = 3300, z = -2100}, storm)
spray:draw(renderer, island, {x = 3301, z = -2100}, storm)
assert(made == 1 and drawn == 2 and count > 500 and count < 8000)
spray:draw(renderer, island, {x = 0, z = 0}, storm)
assert(freed == 1 and made == 1 and drawn == 2)
Geometry = original
print("Exposure, sea level, dry floors, shared grid, shore direction and spray passed")
