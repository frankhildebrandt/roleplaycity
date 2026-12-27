local Admissions = {}
Admissions.__index = Admissions

-- A configured gateway must be the only way into this game server.
function Admissions.new(address)
    local directory = os.getenv("RPC_ADMISSIONS")
    if not directory then return end
    assert(directory ~= "" and address == "127.0.0.1", "Gateway requires a directory and loopback binding")
    return setmetatable({directory = directory, nextCheck = 0}, Admissions)
end

-- The gateway owns one UDP source port and one short, exact name per session.
function Admissions:name(host, id)
    local port = host:loopbackPort(id)
    if not port then return end
    local file = io.open(self.directory .. "/" .. port, "rb")
    if not file then return end
    local name = file:read(17)
    file:close()
    if name and #name <= 16 and name:match("^[A-Za-z0-9_%-]+$") then return name end
end

function Admissions:allows(server, id, name)
    if server.pending[id].name ~= name or self:name(server.host, id) ~= name then return false end
    for _, player in pairs(server.sim.players) do
        if player.name == name then return false end
    end
    return true
end

-- Drop stale sessions even when the gateway closed before an ENet disconnect.
function Admissions:refresh(server, now)
    if now < self.nextCheck then return end
    self.nextCheck = now + 0.25
    for id, player in pairs(server.sim.players) do
        if self:name(server.host, id) ~= player.name then
            server.host:disconnect(id)
            server.sim:leave(id)
        end
    end
end

return Admissions
