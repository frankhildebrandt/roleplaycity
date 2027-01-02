local Barriers = require("games.linden.police.barriers")
local Brittle = require("games.linden.brittle")
local Catalog = require("games.linden.props.catalog")
local Dynamics = require("engine.world.dynamics")
local Doors = require("games.linden.doors")
local Fleet = require("games.linden.vehicles")
local Dirt = require("games.linden.vehicles.dirt")
local Duty = require("games.linden.duty")
local Crew = require("games.linden.aid.litter.crew")
local Litters = require("games.linden.aid.litter")
local Deeds = require("games.linden.ownership.register")
local Leases = require("games.linden.klint.homes.leases")
local Shutters = require("games.linden.tenancy.shutters")
local Locks = require("games.linden.jobs.locks")
local Occupants = require("engine.world.occupants")
local Postures = require("games.linden.postures")
local Levels = require("games.linden.levels")
local Shore = require("games.linden.diving.shore")
local place = require("games.linden.character.position")
local Runtime = {}

-- Build independent instances over the same read-only placement data on both ends.
function Runtime.prepare(world, players, radius)
    world.dynamic = Dynamics.new(world, Catalog)
    world.vehicles = Fleet.new(world)
    world.barriers = Barriers.new(world)
    Locks.prepare(world)
    world.litters = (players and Crew or Litters).new(world)
    if not players then return end
    world.players = players
    world.occupants = Occupants.new(radius, Postures.feet)
    world.groundHeight = function(player, x, z)
        if player.state.depth then return Shore.base(player, x, z) end
        return Levels.view(world, player.state.floor):height(x, z) + (player.state.lift or 0)
    end
    world.occupants:begin(players, world.groundHeight)
    Duty.prepare(world)
    world.deeds, world.leases = Deeds.new(), Leases.new()
    Shutters.prepare(world)
    if Physics then world.props = require("games.linden.props").new(world, players) end
end

-- Resolve a busy spawn in exactly the same way as a displaced profile. Whoever follows a dead figure starts there, too.
function Runtime.arrive(world, player, players, previous)
    local crowd = world.occupants
    if not crowd then return end
    if previous then crowd:remove(previous) end
    local x, z, radius = player.x, player.z, crowd.radius
    if (not player.restored or player.former) and (crowd:occupied(player, x, z, world:height(x, z)) or
        world.vehicles:blocked(x, z, radius) or world:blocked(x, z, radius)) then
        local others = {}
        for id, other in pairs(players) do
            if other ~= previous and (not other.managed or other.created) then others[id] = other end
        end
        place(world, player, others, 0, player, nil, radius)
    end
    if previous then crowd:update(previous) end
    world.roster:check(player)
    crowd:update(player)
end

function Runtime.depart(world, player)
    if world.props then world.props:leave(player) end
    if world.litters.discharge then world.litters:discharge(player) end
    if world.vehicles then world.vehicles:leave(player) end
    require("games.linden.vehicles.locks").drop(player)
    if world.pool then world.pool:leave(player) end
    if player.rental then require("games.linden.klint.rental.service").release(world,player) end
    if player.admin then require("games.linden.admin.vehicles").release(world, player) end
    if world.occupants then world.occupants:remove(player) end
end

function Runtime.beforeStep(world, players, tick, dt, environment)
    world.time = tick * dt
    if environment and tick % 6 == 1 then world.environment = environment:conditions() end
    world.occupants:begin(players, world.groundHeight)
    if tick % 60 == 2 then Doors.hours(world, players, world.occupants.radius) end
    if tick % 60 == 0 then Dirt.rinse(world, 60 * dt) end
end

function Runtime.afterStep(world, players, dt)
    if world.props then world.props:step(dt) end
    world.vehicles:settle(dt)
    world.litters:step(dt)
    Brittle.step(world, players, dt)
    require("games.linden.klint.kcpd.lobby.loudspeaker").step(world, players)
end

return Runtime
