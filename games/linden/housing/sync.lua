local Access = require("games.linden.housing.access")
local Furniture = require("games.linden.housing.furniture")
local Homes = require("games.linden.housing.homes")
local Sync = {}

-- Only the holder receives the expiry or paid price and the grant list. No identity goes on the wire.
function Sync.state(service, player, flat)
    if not service.leases then return service:send(player, "unavailable") end
    local lease = service.leases.records[flat.id]
    local role = Access.role(service, player, flat)
    local items = {}
    for i in ipairs(flat.slots) do items[i] = lease.items[i] or "-" end
    local term = role == "owner" and (lease.expires or "p" .. lease.paid) or 0
    service:send(player, ("state %s %d %s %s %s"):format(flat.id, lease.revision, role, term, table.concat(items, ",")))
    if role == "owner" then
        for _, key in pairs(lease.keys) do
            service:send(player, ("key %s %d %s"):format(flat.id, key.ticket, key.name))
        end
    end
end

local function close(service, flat)
    local door = service.doors[flat.id]
    local sim = service.sim
    if sim.world.open[door.id] then
        sim.world:toggle(door, sim.players, sim.game.radius)
        service:closeSoon(door)
    end
end

-- End grants before re-checking occupants, then publish the same furniture for this world and all peers.
function Sync.changed(service, flat, old)
    local lease = service.leases.records[flat.id]
    local changed = lease.tenant ~= old.tenant
    for peer, visit in pairs(service.bell.visits) do
        if visit.flat == flat and (changed or lease.keys[service.identity(peer)]) then service.bell:cancel(peer) end
    end
    for _, player in pairs(service.sim.players) do
        if Homes.at(player.x, player.z) == flat and (not lease.tenant or Access.restricted(service, player, flat)) then
            Access.exit(service.sim, player, flat)
        end
    end
    if changed then close(service, flat) end
    Furniture.apply(service.sim.world, flat, lease.items)
    for who, player in pairs(service.online) do
        service:state(player, flat)
        if lease.keys[who] and not old.keys[who] then service:note(player, flat, "received")
        elseif old.keys[who] and not lease.keys[who] then service:note(player, flat, "lost") end
    end
end

return Sync
