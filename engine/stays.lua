-- Reports who comes into the game and who leaves it, with the reason as far as the server knows it. The gateway knows
-- more about a connection it has closed itself and completes "gone".
local Stays = {reasons = {"quit", "unheard", "broken"}}
Stays.__index = Stays

function Stays.new(journal)
    return setmetatable({journal = journal, list = {}, serial = 0, started = math.floor(clock.unix())}, Stays)
end

local function person(player)
    return {account = player.name, figure = player.characterName}
end

function Stays:arrive(player)
    self.serial = self.serial + 1
    local stay = {session = ("%d-%d-%d"):format(self.started, self.serial, math.random(1e6)), at = math.floor(clock.unix())}
    self.list[player.id] = stay
    self.journal:post({kind = "login", at = stay.at, session = stay.session, person = person(player)})
end

-- A connection reports the code of its client. None means that the client went silent.
function Stays:depart(player, reason)
    local stay = player and self.list[player.id]
    if not stay then return end
    self.list[player.id] = nil
    local now = math.floor(clock.unix())
    self.journal:post({kind = "logout", at = now, session = stay.session, person = person(player),
                       seconds = math.max(0, now - stay.at), reason = Stays.reasons[reason] or reason == 0 and "timeout" or reason})
end

return Stays
