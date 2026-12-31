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

function Baked.open(game)
    local path = directory()
    if not path then return end
    local plan = require("games." .. game .. ".baked")
    return setmetatable({game = game, path = path, plan = plan, world = WorldCache.open(path, plan.index)}, Baked)
end

function Baked:shelf(address)
    return Shelf.new(self, address)
end

-- Start the baker once the player can move, and tell it where the player is.
function Baked:follow(player, now)
    self.start = self.start or now + pause
    if now < self.start then return end
    if self.x and (player.x - self.x)^2 + (player.z - self.z)^2 < stride^2 then return end
    if not self.baker then self.baker = process.start({"bake", self.path, "--game", self.game}, true) end
    self.baker:write(("%d %d\n"):format(player.x, player.z))
    self.x, self.z = player.x, player.z
end

return Baked
