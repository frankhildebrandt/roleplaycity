local Admissions = {}
Admissions.__index = Admissions

-- The whitelist is a verified Discord role like the others, although it belongs to players.
local teamRoles = {
    team = true, support = true, moderation = true, development = true, leadership = true, whitelist = true,
}
local maxRecord = 16 + #"\nreset"
for role in pairs(teamRoles) do maxRecord = maxRecord + 1 + #role end

-- A configured gateway must be the only way into this game server.
function Admissions.new(address)
    local directory = os.getenv("RPC_ADMISSIONS")
    if not directory then return end
    assert(directory ~= "" and address == "127.0.0.1", "Gateway requires a directory and loopback binding")
    return setmetatable({directory = directory, nextCheck = 0}, Admissions)
end

-- The optional reset line precedes any team roles. Reject the entire record on malformed input.
function Admissions:name(host, id)
    local port = host:loopbackPort(id)
    if not port then return end
    local file = io.open(self.directory .. "/" .. port, "rb")
    if not file then return end
    local record = file:read(maxRecord + 1)
    file:close()
    if not record or #record > maxRecord then return end
    local name = record:match("^[^\n]+")
    if not name or #name > 16 or not name:match("^[A-Za-z0-9_%-]+$") then return end
    local reset, roles = false, {}
    for flag in record:gmatch("\n([^\n]*)") do
        if flag == "reset" and not reset and not next(roles) then
            reset = true
        elseif teamRoles[flag] and not roles[flag] then
            roles[flag] = true
        else
            return
        end
    end
    return name, reset, roles
end

function Admissions:allows(server, id, name)
    if server.pending[id].name ~= name or self:name(server.host, id) ~= name then return false end
    for _, player in pairs(server.sim.players) do
        if player.name == name and not player.absent then return false end
    end
    return true
end

local function check(self, server, id, player)
    local name, reset, roles = self:name(server.host, id)
    if name ~= player.name then
        server.host:disconnect(id)
        return server.sim:part(id)
    end
    player.teamRoles = roles
    if server.admin then server.admin.sync(server, player) end
    if server.characters and player.resetGranted ~= reset then
        player.resetGranted = reset
        server:profile(id, "permission")
    end
end

-- Drop stale sessions even when the gateway closed before an ENet disconnect.
function Admissions:refresh(server, now)
    if now < self.nextCheck then return end
    self.nextCheck = now + 0.25
    for id, player in pairs(server.sim.players) do
        if not player.absent then check(self, server, id, player) end
    end
end

return Admissions
