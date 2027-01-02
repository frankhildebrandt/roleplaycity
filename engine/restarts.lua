local publish = require("engine.publish")
-- The notice before a planned restart. The publisher reads how many people play and names the time of the restart, both
-- through files that only services on this machine can write. No message from the network leads here.
local Restarts = {}
Restarts.__index = Restarts
-- A time further ahead, or one that passed without a restart, is a mistake.
local longest, overdue = 600, 60

local function read(path)
    local file = io.open(path, "rb")
    if not file then return end
    local text = file:read(16)
    file:close()
    return text and tonumber(text:match("^%d+\n?$"))
end

-- A time that is already there at the start belongs to the server before this one.
function Restarts.new(players, plan)
    return setmetatable({players = players, plan = plan, stale = read(plan), nextCheck = 0}, Restarts)
end

function Restarts.configured()
    local players, plan = os.getenv("RPC_PLAYERS_FILE"), os.getenv("RPC_RESTART_FILE")
    return players and plan and Restarts.new(players, plan) or nil
end

-- Seconds until the restart, or nothing without a plan.
local function remaining(at)
    local left = at and at - os.time()
    return left and left <= longest and left >= -overdue and math.max(0, left) or nil
end

-- Somebody who joins later hears the same news.
function Restarts:packet()
    local left = remaining(self.at)
    return left and ("restart %d"):format(left) or "restart"
end

-- Renew the player count and pass on a new or withdrawn time. "send" reaches everybody in the game. The first player to
-- join and the last one to leave count at once, because the publisher waits for nobody in an empty game.
function Restarts:update(count, now, send)
    local empty = count == 0
    if now < self.nextCheck and empty == self.empty then return end
    self.nextCheck, self.empty = now + 1, empty
    publish(self.players, ("%d %d\n"):format(count, os.time()))
    local at = read(self.plan)
    if at == self.stale or not remaining(at) then at = nil end
    if at == self.at then return end
    self.at = at
    send(self:packet())
end

return Restarts
