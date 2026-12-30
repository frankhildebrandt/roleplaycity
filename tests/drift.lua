-- Leaves start in the crowns of broadleaf trees, and nothing that drifts passes a wall or lies under a roof.
local Game = require("games.linden")
local World = require("engine.world")
local Rain = require("games.linden.scenery.rain")
local Wind = require("games.linden.environment.wind")
local Terrain = require("games.linden.island.terrain")
local Crowns = require("games.linden.scenery.drift.crowns")
local Drift = require("games.linden.scenery.drift")
local Path = require("games.linden.scenery.drift.path")
local leaf, paper, mote = 1, 2, 3

-- Flat ground with a wall behind 3 m, a kerb behind 3 m or a roof above everything beyond 3 m.
for name, top in pairs({wall = 4, kerb = 0.12, pit = -0.5}) do
    local length = Path.along(function(x) return x < -3 and top or 0 end, 0, 0, 0, 8)
    assert(length > 2 and length <= 3 / -Wind.x, "Something slides through a " .. name)
end
assert(Path.along(function(x) return -0.2 * x end, 0, 0, 0, 8) == 8, "An even slope stops the wind")
assert(not Path.falls(function(x) return x > 0.5 and 9 or 0 end, 0, 0, 0, 6), "A leaf falls through a roof")

-- Record what a tile sends to the renderer, together with the number of frames it takes.
local world = World.new(Game.layout)
local original = Geometry
local function tile(x, z)
    local list = {}
    Geometry = {new = function()
        return {
            vertexCount = function() return 3 * #list end, upload = function() end, release = function() end,
            drift = function(_, ...) list[#list + 1] = {...} end,
        }
    end}
    local cell = world.grid:at(x, z)
    local drift, frames = Drift.new(), 0
    repeat
        drift:update(world, {x = cell.x, z = cell.z})
        frames = frames + 1
    until drift.tiles[cell.id] or not drift.work
    Geometry = original
    local own = {}
    for i, item in ipairs(list) do own[i] = item end
    return own, cell, frames
end

local function near(cell, x, z)
    local best = math.huge
    Crowns(cell, function(u, v, h) best = math.min(best, math.sqrt((u - x)^2 + (v - z)^2) / h) end)
    return best
end

local total = {0, 0, 0}
for _, at in ipairs({{57, 8}, {-3, -60}, {-108, 80}, {-65, -75}, {-2880, 0}, {-1920, 384}, {150, -70},
                      {240, 11808}, {384, 12000}, {144, 12192}}) do
    local list, cell, frames = tile(at[1], at[2])
    assert(frames > 1 or #list == 0, "A tile grows at once")
    for _, item in ipairs(list) do
        local x, y, z, fall, run, rise, _, kind = unpack(item)
        total[kind] = total[kind] + 1
        assert(y > Terrain.level(x, z) and math.abs(y - world:height(x, z)) < 0.3, "Something floats or lies in the water")
        for s = 0, run, 0.5 do
            local u, v, ground = x + Wind.x * s, z + Wind.z * s, y + rise * (run > 0 and s / run or 0)
            assert(math.abs(Rain.surface(world, u, v) - ground) < 0.1, "Something drifts below a roof or into a wall")
            assert(not Game.layout.room(world, {x = u, z = v}), "Something drifts through a shop")
        end
        if kind == leaf then
            local back = Path.lean * fall
            assert(near(cell, x - Wind.x * back, z - Wind.z * back) < 0.3 and fall > 2, "A leaf comes out of nowhere")
        end
    end
    local again = tile(at[1], at[2])
    assert(#again == #list)
    for i, item in ipairs(list) do
        for j, value in ipairs(item) do assert(again[i][j] == value, "Another player sees other leaves") end
    end
end
print(("%d leaves, %d sheets of paper and %d motes"):format(unpack(total)))
assert(total[leaf] > 200 and total[paper] > 3 and total[paper] < 30 and total[mote] > 1000)

-- Conifers and boulders shed nothing.
Crowns({nature = {{kind = "fir", variant = 1}, {kind = "boulder"}}}, function() error("A conifer sheds leaves") end)
