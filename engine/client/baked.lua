local Shelf = require("engine.client.shelf")
-- The static world from the disk. A process in the background fills it while somebody plays.
local Baked = {}
Baked.__index = Baked
local pause, stride = 5, 48

-- Installed games share one directory beside their releases, so it survives updates. Elsewhere it needs a wish.
local function directory()
    local wish = os.getenv("RPC_WORLD_CACHE")
    if wish then return wish ~= "off" and wish ~= "" and wish or nil end
    local receipt = io.open(".rpc-manifest", "rb")
    if not receipt then return end
    receipt:close()
    return "../world"
end

-- Starting a process costs several frames, so do it before the first one. The baker waits for a place. Without one the
-- game reads what is there and builds the rest itself.
local function hire(path, game)
    local started, baker = pcall(process.start, {"bake", path, "--game", game}, true)
    return started and baker or nil
end

-- Nothing if this game has no plan for a baked world or cannot read one.
function Baked.open(game)
    local path, name = directory(), "games." .. game .. ".baked"
    if not path or not package.searchpath(name, package.path) then return end
    local plan = require(name)
    local works, world = pcall(WorldCache.open, path, plan.index)
    if not works then return end
    return setmetatable({path = path, plan = plan, world = world, baker = hire(path, game)}, Baked)
end

function Baked:shelf(address)
    return Shelf.new(self, address)
end

-- Tell the baker which place the view shows, but give the first one some time to settle. A baker that has gone away is
-- not replaced before the next start of the game.
function Baked:follow(x, z, now)
    self.start = self.start or now + pause
    if not self.baker or now < self.start then return end
    if self.x and (x - self.x)^2 + (z - self.z)^2 < stride^2 then return end
    local works, heard = pcall(self.baker.write, self.baker, ("%d %d\n"):format(x, z))
    if not works or not heard then self.baker = nil end
    self.x, self.z = x, z
end

return Baked
