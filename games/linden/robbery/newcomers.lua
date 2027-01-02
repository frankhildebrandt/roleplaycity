-- How long each figure has been online, up to the end of its protection. Newcomers cannot be robbed and cannot rob anybody.
-- A server without a database does not know who is new and protects nobody.
local Newcomers = {seconds = 5 * 60 * 60, pause = 60}
Newcomers.__index = Newcomers

function Newcomers.new(sim, database)
    local self = setmetatable({sim = sim, database = database, online = {}}, Newcomers)
    for _, row in ipairs(database and database:read("SELECT person, seconds FROM online_time") or {}) do
        self.online[row[1]] = tonumber(row[2])
    end
    return self
end

local function known(self, number)
    return self.online[number] or self.database and 0 or Newcomers.seconds
end

local function keep(self, number)
    if not self.database or not self.online[number] then return end
    self.database:write([[INSERT INTO online_time (person, seconds) VALUES ($1, $2)
        ON CONFLICT (person) DO UPDATE SET seconds = excluded.seconds]], number, self.online[number])
end

function Newcomers:protected(player)
    return known(self, player.number) < Newcomers.seconds
end

-- Call this once a second. Every minute and at the end of the protection the time is written down.
function Newcomers:update()
    for _, player in pairs(self.sim.players) do
        local number = player.created and not player.absent and player.number
        if number and known(self, number) < Newcomers.seconds then
            self.online[number] = known(self, number) + 1
            if self.online[number] % Newcomers.pause == 0 then keep(self, number) end
        end
    end
end

function Newcomers:leave(player)
    if self:protected(player) then keep(self, player.number) end
end

function Newcomers:purge(number)
    self.online[number] = nil
end

return Newcomers
