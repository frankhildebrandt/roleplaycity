local meadow = require("tests.world_cache.meadow")
-- Small blocks for tests of the baked world, and a reader that asks until it gets an answer.
local Kiln = {}

-- What the game would build itself.
function Kiln.live(color)
    WorldCache.note(false)
    Geometry.clearPlants()
    return meadow(color):fingerprint()
end

function Kiln.bundle(color)
    WorldCache.note(true)
    Geometry.clearPlants()
    local result = WorldBundle.new()
    result:add(meadow(color), {1.5, -2, 0xffeedd})
    result:skip()
    result:numbers({3, 4, 5})
    WorldCache.note(false)
    return result
end

-- The state of an order once the loader has answered.
function Kiln.settle(job)
    local limit = clock.now() + 10
    while job:state() == "waiting" do
        assert(clock.now() < limit, "The loader does not answer")
        clock.sleep(1)
    end
    return job:state(), job
end

-- Hold on to the reader until then.
function Kiln.read(world, name, block, part)
    local state, job = Kiln.settle(world:request(name, block, part))
    return state, job, world
end

return Kiln
