local Permissions = require("engine.permissions")
local Conditions = require("games.linden.economy.conditions")
local Grants = require("games.linden.admin.grants")
local Flight = require("games.linden.admin.flight")
local Vehicles = require("games.linden.admin.vehicles")
local Admin = {}

local function reply(server, player, status)
    local a, e = player.admin, player.economy
    server.sim.service.send(player.id, ("admin %s %d %s %d %d %d %s"):format(status,
        a.immortal and 1 or 0, not player.hidden and player.flight and player.flight.mode or "off", a.debug and 1 or 0,
        e.revision, e.cash, server.version))
end

-- Only a server with gateway admissions installs this service. A reset creates a new player object.
function Admin.sync(server, player)
    local sim = server.sim
    local allowed = server.admissions and sim.game.id == "linden" and player.managed and player.created
        and Permissions.allows(player, "adminMenu")
    if allowed and not player.admin then
        server.version = server.version or require("games.linden.admin.version")()
        player.admin = {}
        reply(server, player, "ready")
    elseif not allowed and player.admin then
        if not player.hidden then Flight.land(sim, player, true) end
        Vehicles.release(sim.world, player)
        sim.world.occupants:update(player)
        sim.interest:update(player)
        local frozen = player.admin.immortal and player.economy.effect
        player.admin = nil
        sim.service.send(player.id, "admin off")
        if frozen then Conditions.resume(sim.service, player) end
    end
end

-- Somebody hidden may look and edit the list of articles, but changes nothing around them.
function Admin.execute(sim, player, data)
    if player.economy.rest > 0 then return "busy" end
    if data == "view" then return "ready" end
    if data == "copy" then return "copy" end
    if data:sub(1, 6) == "goods " then
        if not sim.service then return "offline" end
        return sim.service.creations:receive(player, data:sub(7))
    end
    if player.hidden then return "busy" end
    local toggle, value = data:match("^(%a+) ([01])$")
    if toggle == "immortal" or toggle == "debug" then
        player.admin[toggle] = value == "1"
        return "updated"
    end
    if toggle == "limiter" then return Vehicles.limit(sim, player, value == "1") end
    local mode = data:match("^flight (%a+)$")
    if mode then return Flight.set(sim, player, mode) end
    local model = data:match("^vehicle ([1-9]%d?)$")
    if model then return Vehicles.spawn(sim, player, tonumber(model)) end
    return Grants.apply(sim, player, data)
end

-- Re-read the live, port-bound admission before executing any request, even between refreshes.
function Admin.authorize(server, player)
    local sim, a = server.sim, player.admin
    if not a or not server.admissions or sim.players[player.id] ~= player then return end
    local credits = math.min(5, (a.credits or 5) + (sim.tick - (a.tick or sim.tick)) / 12)
    if credits < 1 and sim.tick < (a.notice or 0) then return end
    local name, _, roles = server.admissions:name(server.host, player.id)
    player.teamRoles = name == player.account and roles or nil
    Admin.sync(server, player)
    if not player.admin then return end
    if credits < 1 then
        a.notice = sim.tick + 30
        reply(server, player, "busy")
        return
    end
    a.credits, a.tick = credits - 1, sim.tick
    return true
end

function Admin.receive(server, player, data)
    if not Admin.authorize(server, player) then return end
    local sim, a = server.sim, player.admin
    local request = data:match("^money (.+)$")
    if request then return sim.service.treasury:receive(player, request) end
    local wasProtected = a.immortal
    local status = Admin.execute(sim, player, data)
    if status then reply(server, player, status) end
    if wasProtected ~= a.immortal and player.economy.effect then Conditions.resume(sim.service, player) end
end

return Admin
