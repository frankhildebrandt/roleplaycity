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
    local record = file:read(23)
    file:close()
    if not record then return end
    local name = record:match("^([A-Za-z0-9_%-]+)\nreset$")
    if name and #name <= 16 then return name, true end
    if #record <= 16 and record:match("^[A-Za-z0-9_%-]+$") then return record, false end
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
        local name, reset = self:name(server.host, id)
        if name ~= player.name then
            server.host:disconnect(id)
            server.sim:leave(id)
        elseif server.characters and player.resetGranted ~= reset then
            player.resetGranted = reset
            server:profile(id, "permission")
        end
    end
end

return Admissions
