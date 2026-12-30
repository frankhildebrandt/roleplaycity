-- The ground follows the crowns on the actual island, everybody gets the same one, and trunks on it are solid.
local Island = require("games.linden.island")
local Lanes = require("games.linden.island.lanes")
local Terrain = require("games.linden.island.terrain")
local Lawn = require("games.linden.scenery.nature.lawn")
local World = require("engine.world")
local objects = {clear = function() return true end}
local world = World.new({size = 48, extent = 4800, generate = function(cell) Island.populate(cell, objects) end})

local below, logs, firs, broad = Island.floor(objects), 0, 0, 0
local places = {}
for i = -62, -57 do
    for j = -60, -55 do
        for _, plant in ipairs(world.grid:get(i, j).nature) do
            local _, biome = Terrain.sample(plant.x, plant.z)
            if plant.species and biome == "forest" then
                local kind, share = below:below(plant.x, plant.z, biome)
                assert(kind and share > 0.5, "The ground at the foot of a tree is bare")
                if kind == "needles" and plant.kind == "fir" then firs = firs + 1 end
                if kind == "leaves" and plant.kind == "broadleaf" then broad = broad + 1 end
                places[#places + 1] = {plant.x, plant.z, kind, share}
            elseif plant.kind == "log" then
                logs = logs + 1
                assert(Lanes.nearest(plant.x, plant.z) > 1.6)
                for _, t in ipairs({-0.48, 0, 0.48}) do
                    local x, z = plant.x + t * plant.w * plant.cos, plant.z - t * plant.w * plant.sin
                    assert(world:blocked(x, z, 0.32), "Somebody walks through a trunk")
                    assert(plant.y <= Terrain.height(x, z) + 0.6 and plant.y + plant.h >= Terrain.height(x, z))
                end
            end
        end
    end
end
assert(logs >= 2 and logs <= 14, "Trunks lie everywhere or nowhere")
assert(firs > 100 and broad > 100, "Needles and leaves lie below the wrong trees")

-- Somebody who arrives later and from the other side finds the same ground.
local other = Island.floor({clear = objects.clear})
for i = #places, 1, -1 do
    local x, z, kind, share = unpack(places[i])
    local found, much = other:below(x, z, "forest")
    assert(found == kind and much == share)
end
assert(not below:below(places[1][1], places[1][2], "garden") and not below:below(places[1][1], places[1][2], "town"))

-- Less grass grows below crowns than between them.
local cell = world.grid:get(-60, -58)
local lawn = Lawn.new(cell, function() return 0 end)
while not lawn:grow() do end
local sum, count = {open = 0, covered = 0}, {open = 0, covered = 0}
for k = 0, Lawn.rows^2 - 1 do
    local x, z = lawn.x + k % Lawn.rows * 2, lawn.z + math.floor(k / Lawn.rows) * 2
    local _, biome = Terrain.sample(x, z)
    local kind, share = below:below(x, z, biome)
    local place = not kind and "open" or share == 1 and "covered"
    if place and biome == "forest" then
        sum[place], count[place] = sum[place] + 2 * math.abs(lawn.samples[4*k + 2]) - 1, count[place] + 1
    end
end
assert(count.open > 20 and count.covered > 20)
assert(sum.open / count.open > 4 * sum.covered / count.covered, "Grass grows below crowns as between them")

-- Tall grass stands in patches. Tended lawns stay short except along a fence.
local function longest(biome, gardens)
    local flat = {sample = function() return 5, biome end, height = function() return 5 end}
    local field = Lawn.new({x = -2304, z = -1008, gardens = gardens, nature = {terrain = flat, clear = objects.clear}}, function() return 0 end)
    while not field:grow() do end
    local tall, low = 0, 1
    for k = 4, #field.samples, 4 do tall, low = math.max(tall, field.samples[k]), math.min(low, field.samples[k]) end
    return tall, low
end
local tall, low = longest("grass")
assert(tall > 0.4 and low < 0.25, "The meadow has no patches")
assert(longest("garden") <= 0.12, "A tended lawn grows tall")
assert(longest("garden", {{kind = "fence", x = -2304, z = -1008}}) > 0.28, "Somebody mows below the fence")
print(("%d trunks, %d firs, %d broadleaf trees"):format(logs, firs, broad))
