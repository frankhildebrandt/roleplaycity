local Homes = require("games.linden.housing.homes")
local place = require("games.linden.character.position")
local arrival = require("games.linden.island.arrival")
local Atlas = require("games.linden.island.atlas")
local Access = {}

-- A revoked key, a character reset or a new tenancy can invalidate a saved seat or bed.
function Access.exit(sim, player, flat)
    local world, state = sim.world, player.state
    if world.props then world.props:leave(player) end
    if state.car then world.vehicles:leave(player) end
    state.sitting, state.bed, player.seatObject, player.standing = false, nil, nil, nil
    player.speed, player.move, player.vertical, state.lift = 0, nil, nil, nil
    state.activity, state.remaining, state.wave, state.emote = nil, nil, 0, nil

    local others = {}
    for id, peer in pairs(sim.players) do
        if peer ~= player then others[id] = peer end
    end
    local x, z = Homes.point(flat.site, flat.exit.x, flat.exit.z)
    local hall = {x = x, z = z, yaw = player.yaw}
    if not place(world, player, others, 0, hall, nil, sim.game.radius) or Homes.at(player.x, player.z) then
        local site = Atlas.targets[flat.site.venue]
        local u, v = arrival(world, site, player, others, sim.game.radius)
        if u and not Homes.at(u, v) then player.x, player.z = u, v
        else place(world, player, others, 0, sim.game.spawn(player.id, player.name), nil, sim.game.radius) end
    end
    if world.occupants then world.occupants:update(player) end
    sim.interest:update(player)
end

function Access.role(service, player, flat)
    if not service.leases then return "locked" end
    local lease = service.leases.records[flat.id]
    if not lease.tenant then return "free" end
    if service.retired[lease.tenant] then return "occupied" end
    if player.created then
        local who = service.identity(player)
        if lease.tenant == who then return "owner" end
        if lease.keys[who] then return "key" end
        if service.bell:admitted(player, flat) then return "guest" end
    end
    return "occupied"
end

-- Movement must check the person at the threshold even if someone else has already opened the door.
function Access.restricted(service, player, flat)
    local role = Access.role(service, player, flat)
    return role == "occupied" or role == "locked"
end

function Access.bind(service)
    local world, doors = service.sim.world, {}
    for _, door in ipairs(world.objects.slidingDoors) do
        if door.home then doors[door.home] = door end
    end
    world.restricted = function(player, x, z)
        local flat = Homes.at(x, z)
        local visit = service.bell.visits[player]
        if not flat and not visit then return false end
        local current = Homes.at(player.x, player.z)
        if visit and visit.accepted and current == visit.flat then visit.inside = true end
        return flat and current ~= flat and Access.restricted(service, player, flat)
    end
    return doors
end

return Access
