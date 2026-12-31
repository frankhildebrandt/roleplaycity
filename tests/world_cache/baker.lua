local Baked = require("engine.client.baked")
local Folder = require("tests.world_cache.folder")
-- A real process hears every place. A game that believes otherwise lets go of its baker, and the collector ends it.
local folder = Folder.new()
local child = process.start({"bake", folder.path, "--game", "linden"}, true)
for x = 1, 3 do assert(child:write(x .. " 0\n") and not child:status(), "The baker does not hear the game") end
child = process.start({"--help"}, true)
local limit = clock.now() + 10
while not child:status() do
    assert(clock.now() < limit, "The process does not end")
    clock.sleep(5)
end
assert(not child:write("1 0\n"), "Nobody is left to hear this")
child = nil
collectgarbage()
collectgarbage()

-- The game never depends on the process that bakes, whether it does not start or ends early.
local start, getenv, open = process.start, os.getenv, WorldCache.open
os.getenv = function(name) return name == "RPC_WORLD_CACHE" and "nowhere" or getenv(name) end
WorldCache.open = function() return {} end

process.start = function() error("No such program") end
local alone = Baked.open("linden")
assert(alone and alone.world and not alone.baker)
alone:follow(0, 0, 0)
alone:follow(0, 0, 10)

-- Report a place once, then only after a longer way. The first view has time to settle.
local heard, alive = {}, true
local baker = {write = function(_, text)
    heard[#heard + 1] = text
    return alive
end}
process.start = function() return baker end
local baked = Baked.open("linden")
baked:follow(10, 20, 0)
assert(#heard == 0)
baked:follow(10, 20, 6)
baked:follow(20, 20, 7)
assert(#heard == 1 and heard[1] == "10 20\n")
alive = false
baked:follow(100, 20, 8)
baked:follow(500, 20, 9)
assert(#heard == 2 and not baked.baker, "The game keeps talking to a baker that has gone")
baker.write = function() error("Broken pipe") end
baked = Baked.open("linden")
baked:follow(0, 0, 0)
baked:follow(0, 0, 6)
assert(not baked.baker)

-- Other games inherit much from Lindenholm, but not its baked world.
for _, game in ipairs({"shop", "polizei", "autohaus"}) do assert(not Baked.open(game)) end

-- Without a reader there is no use for a baker either.
WorldCache.open = function() error("No thread left") end
process.start = function() error("Nobody can read what it bakes") end
assert(not Baked.open("linden"))
process.start, os.getenv, WorldCache.open = start, getenv, open
