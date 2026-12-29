local Library = require("engine.packages.library")
local Protocol = require("engine.protocol")
local publish = require("engine.publish")
local Server = {}
Server.__index = Server

local function read(services, path)
    local file, _, code = io.open(path, "rb")
    if not file then
        if code == 2 then return Library.new(services) end
        return nil, "Datei nicht lesbar"
    end
    local data = file:read(Library.limit+1)
    file:close()
    return Library.restore(services, data)
end

function Server.new(services, directory)
    local path = directory .. "/live-packages.txt"
    local live, err = read(services, path)
    if err then io.stderr:write("Live-Pakete gesperrt: " .. err .. "\n") end
    return setmetatable({path = path, live = live, fault = err}, Server)
end

function Server:join(host, id)
    if self.live then host:send(id, Protocol.events, true, "packs " .. self.live:packet()) end
end

function Server:apply(request)
    if self.fault then return nil, "Paketdatei gesperrt" end
    local base, body = request:match("^(%d+) (.+)$")
    if base ~= tostring(self.live.revision) then return nil, "Neuerer Stand. Vorschau erneut laden." end
    local next, err, id = self.live:prepare(body)
    if not next then return nil, err end
    local prior, target = self.live.byID[id], next.byID[id]
    if prior and target and prior.code == target.code then return nil, "Diese Fassung ist bereits aktiv." end
    local packet = next:packet()
    if not publish(self.path, packet) then return nil, "Speichern fehlgeschlagen" end
    self.live = next
    return "packs " .. packet, nil, id
end

-- Only reached after a fresh server-side role check. One reliable frame is one atomic revision.
function Server:receive(server, player, request)
    local packet, err, id = self:apply(request)
    if packet then
        for peer in pairs(server.sim.players) do server.host:send(peer, Protocol.events, true, packet) end
        print(("Live package %s, revision %d, peer %d"):format(id, self.live.revision, player.id))
    end
    server.host:send(player.id, Protocol.events, true, "packreply " .. (err or "ok"))
end

return Server
