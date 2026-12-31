-- The plan for the grass around the player: what grows where, and that it arrives in small steps.
local Lawn = require("games.linden.scenery.nature.lawn")
local Lawns = require("engine.client.lawns")
local Grid = require("engine.world.grid")

local function cell(biome, allowed, height)
    return {x = 0, z = 0, nature = {
        terrain = {
            sample = function() return height or 5, biome end,
            height = function(x, z) return (x - z) * 0.08 end,
        },
        clear = function() return allowed end,
    }}
end

local function plan(...)
    local lawn, calls = Lawn.new(cell(...), function() return 0x123456 end), 1
    while not lawn:grow() do calls = calls + 1 end
    assert(calls == Lawn.rows and #lawn.samples == 4 * Lawn.rows^2)
    return lawn.samples
end

-- Half the cover means bare, so every kind of meadow lies above it.
for _, biome in ipairs({"grass", "garden", "forest", "field"}) do
    local samples = plan(biome, true)
    for i = 1, #samples, 4 do
        assert(samples[i + 1] > 0.5 and samples[i + 1] <= 1 and samples[i + 2] == 0x123456 and samples[i + 3] > 0.1)
    end
end
local meadow = plan("grass", true)
assert(meadow[1] == 0 and math.abs(meadow[5] - 0.16) < 1e-9, "The first row starts at the corner and runs east")
assert(plan("grass", false)[2] < -0.5, "A reserved place is marked")
for _, biome in ipairs({"sand", "rock", "town", "sea"}) do assert(plan(biome, true)[2] == 0) end
assert(plan("grass", true, -3)[2] == 0, "Grass grows below the sea")

-- The tile below the camera arrives at once, its neighbours follow over the next frames.
local steps, sent = 0, {}
local grid = Grid.new(48, 4800, function() end)
local renderer = {lawn = function(_, x, z, samples) sent[#sent + 1] = {x = x, z = z, samples = samples} end}
local lawns = Lawns.new(function(at)
    if at.x == 48 and at.z == 0 then return end
    return {samples = at, rows = 0, grow = function(self)
        steps, self.rows = steps + 1, self.rows + 1
        return self.rows == 24
    end}
end)
local player = {x = 10, z = -5}
lawns:update(renderer, grid, player)
assert(#sent == 1 and sent[1].x == 0 and sent[1].z == 0)
local most = 0
for _ = 1, 160 do
    local before = steps
    lawns:update(renderer, grid, player)
    most = math.max(most, steps - before)
end
assert(most <= 4, "A frame does too much")
assert(#sent == 24, "Every tile except the empty one arrives once")
player.x = 58
for _ = 1, 160 do lawns:update(renderer, grid, player) end
assert(#sent == 29, "Walking on loads one more column")
lawns:forget()
lawns:update(renderer, grid, player)
assert(#sent == 29, "The camera stands on ground without grass")
player.x = 10
for _ = 1, 160 do lawns:update(renderer, grid, player) end
assert(#sent == 29 + 24, "The tile in work and then all changed ground arrive")
