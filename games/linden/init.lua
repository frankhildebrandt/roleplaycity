local Address = require("games.linden.klint.homes.studio.address")
local Projects = require("games.linden.klint.projects")
local Clearance = require("games.linden.klint.airport.clearance")
local Breach = require("games.linden.doors.breach")
local Locksmith = require("games.linden.police.locksmith")
local Restraint = require("games.linden.police.restraint")
local Layout = require("games.linden.layout")
local Atlas = require("games.linden.island.atlas")
local Island = require("games.linden.island")
local Seats = require("games.linden.seats")
local Doors = require("games.linden.doors")
local Crown = require("games.linden.klint.breakers.crown.site")
local Levels = require("games.linden.levels")
local Lookout = require("games.linden.island.lookout")
local Ladder = require("games.linden.walkways.ladder")
local Walkways = require("games.linden.walkways.plan")
local Look = require("games.linden.character.look")
local Identity = require("games.linden.character.identity")
local Economy = require("games.linden.economy.record")
local Service = require("games.linden.economy.service")
local Aid = require("games.linden.aid")
local Consume = require("games.linden.consume")
local Combat = require("games.linden.combat")
local Errands = require("games.linden.errands.service")

local Acts = require("games.linden.activities")
local Runtime = require("games.linden.runtime")
local Gravity = require("games.linden.gravity")
local Duty = require("games.linden.duty")
local Rest = require("games.linden.rest")
local Postures = require("games.linden.postures")
local locomotion = require("games.linden.locomotion")
local Stations = require("games.linden.diving.stations")
local Breath = require("games.linden.diving.breath")
local Shore = require("games.linden.diving.shore")
local Belt = require("games.linden.klint.expressway.belt")
local Ferry = require("games.linden.klint.ferry")
local Hoists = require("games.linden.klint.motors.highside.hoists")

local Game = {
    prepare = Runtime.prepare, arrive = Runtime.arrive, depart = Runtime.depart,
    beforeStep = Runtime.beforeStep, afterStep = Runtime.afterStep,
    replication = require("games.linden.replication"),
    id = "linden", title = "Lindenholm", layout = Layout,
    updateDoors = Doors.step,
    profile = require("games.linden.character.save"),
    ledger = require("games.linden.treasury.ledger").new,
    characters = require("games.linden.character.service"),
    capacity = 128, visibility = 84, radius = 0.32, reach = 2.5,
    voice = require("games.linden.voice"), radio = require("games.linden.duty.radio"),
    environment = require("games.linden.environment"),
    service = require("games.linden.social.exchange"),
    admin = require("games.linden.admin.service"),
    packages = require("games.linden.packages.services"),
    inbox = require("games.linden.social.inbox"),
    state = require("games.linden.state"),
}

function Game.spawn(id, name)
    local side = id % 2 == 1 and -1 or 1
    local offset = math.floor((id - 1) / 2)
    local x = id == 1 and -0.5 or side * (1.2 + offset % 4 * 1.15)
    local z = (side < 0 and 6.35 or 4.8) + math.floor(offset / 4) * 1.2
    if id > 16 then
        x, z = (id - 17) % 16 - 7.5, 9.65 + math.floor((id - 17) / 16)
    end
    return {
        id = id, name = name, speed = 0, economy = Economy.new(),
        state = {floor = 0, mode = 2, wave = 0, sitting = false, look = Identity.initial(name)},
        x = x, z = z,
        yaw = side < 0 and -0.15 or 2.35,
    }
end

function Game.step(world, player, move, dt)
    if world.exchange and player.created then
        local transition = Service.step(world.exchange, player)
        Aid.show(player)
        if player.economy.rest > 0 or transition then
            player.move, player.speed = nil, 0
            return
        end
        Combat.step(world.exchange, player, dt)
        Aid.step(world.exchange, player, move, dt)
        Consume.step(world.exchange, player, dt)
    end
    if player.hidden then return require("games.linden.gamemaster.ghost").step(world, player, move, dt, Game.radius) end
    if player.flight then return require("games.linden.admin.flight").step(world, player, move, dt, Game.radius) end
    return locomotion(world, player, move, dt, Game.radius)
end

local function faceNeighbor(world, player, players)
    local nearest = 8 * 8
    for _, other in pairs(players) do
        local dx, dz = other.x - player.x, other.z - player.z
        local d2 = dx * dx + dz * dz
        if d2 > 0 and d2 < nearest and Levels.same(player, other) then
            local from = {x = player.x, y = world:height(player.x, player.z) + 1.6, z = player.z}
            local to = {x = other.x, y = world:height(other.x, other.z) + 1.6, z = other.z}
            if world:trace(from, to) == 1 then
                nearest = d2
                player.yaw = math.atan2(-dx, -dz)
            end
        end
    end
end

-- What the key for the surroundings does at a stretcher. In front of a closed door it still opens the door.
function Game.litter(world, player)
    if not world.litters or player.state.ragdoll then return end
    local verb, target = world.litters:offer(player)
    if verb == "park" then
        local door = Levels.view(world, player.state.floor):nearDoor(player, Game.reach + 0.8)
        if door and not world.open[door.id] then return "open", door end
    end
    return verb, target
end

function Game.interaction(world, player, players)
    local state = player.state
    local deed, litter = Game.litter(world, player)
    if deed then return deed, litter end
    if state.depth then
        local partner = Breath.partner(world, player, players)
        if partner then return "air", partner end
        return
    end
    local rack = Stations.rental(player)
    if rack then return "divekit", rack end
    local site = Ladder.near(player)
    if site then return "ladder", site end
    if state.ragdoll or state.lift or state.carry or state.activity == 4 then return end
    if state.car then return end
    if state.bed then return "rest" end
    if state.sitting then return "stand" end
    local smith = state.cuffs and Locksmith.near(player)
    if smith then return "pick", smith end
    if Breach.at(world, player) then return "pry", Breach.at(world, player) end
    local destination = Ferry.destination(player)
    if destination then return "ferry", destination end
    if (player.state.floor or 0) > 2 and not Crown.inside(player.x,player.z)
        and not Projects.height(player.state.floor,player.x,player.z)
        and not require("games.linden.klint.kcpd.site").inside(player.x,player.z) then return end
    world = Levels.view(world, player.state.floor)
    local door = world:nearDoor(player, Game.reach)
    if door then return world.open[door.id] and "close" or "open", door end
    local hoist = Hoists.near(player)
    if hoist then return "hoist", hoist end
    local seat = Seats.nearest(world, player, Levels.peers(player, players))
    local bed = Rest.nearest(world, player, players)
    if bed and (not seat or (bed.x-player.x)^2 + (bed.z-player.z)^2 < (seat.x-player.x)^2 + (seat.z-player.z)^2) then
        return "rest", bed
    end
    if seat then return "sit", seat end
end

-- What the keys for a vehicle do: get in or out, turn the key of the ignition, lock or unlock the doors.
local vehicles = {
    ride = function(world, player, players) return world.vehicles:use(player, players) end,
    ignition = require("games.linden.vehicles.ignition").toggle,
    latch = require("games.linden.vehicles.locks").toggle,
}

-- Get up from the ground, a bed or a seat, or end a gesture. Somebody in a car stays there.
local function cancel(world, player, players)
    local state = player.state
    if state.ragdoll then return Gravity.action(world, player, "fall") end
    if state.bed then return Rest.use(world, player, players) end
    if state.sitting and not state.car then
        return Seats.stand(player, Levels.view(world, state.floor), players, Game.radius)
    end
    return Acts.cancel(player)
end

local function travel(world, player, players, destination)
    local state = player.state
    if state.carry or (state.lift and not state.climb) or state.bed or state.activity == 4 then return false end
    if Errands.holds(world, player) then return false end
    if state.car then world.vehicles:leave(player) end
    if not Island.arrive(world, player, destination, Game.radius, players) then return false end
    Shore.clear(player)
    return true
end

-- Do with the surroundings what Game.interaction offers. Every verb without a line of its own is about a door.
local function use(world, player, players)
    local state = player.state
    if not state.car and not state.lift then
        local granted = Clearance.grant(world, player, players)
        if granted ~= nil then return granted end
    end
    local tenancy = world.exchange and world.exchange.tenancy
    local moved = tenancy and tenancy:shutter(player, (Game.litter(world, player)))
    if moved ~= nil then return moved end
    local verb, target = Game.interaction(world, player, players)
    if not verb or state.cuffs and not Restraint.reaches(state, verb, world.vehicles:guarded(player)) then return false end
    if verb == "ferry" then return travel(world, player, players, Atlas.targets[target]) end
    if verb == "pry" or verb == "pick" then
        return world.exchange ~= nil and world.exchange.police:try(player, verb)
    end
    if verb == "air" then return Breath.share(player, target) end
    if verb == "ladder" then return Ladder.use(world, player, players, target, Game.radius) end
    if world.litters and world.litters.deeds and world.litters.deeds[verb] then
        local done, reason = world.litters:act(player, verb, target)
        if reason and world.exchange then world.exchange.send(player.id, "aid stop " .. reason) end
        return done
    end
    if verb == "rest" then return Rest.use(world, player, players) end
    if verb == "stand" then return Seats.stand(player, Levels.view(world, state.floor), players, Game.radius) end
    if verb == "divekit" then
        state.tank = not state.tank and 1 or nil
    elseif verb == "sit" then
        Seats.sit(player, target)
    elseif verb == "hoist" then
        Hoists.toggle(world, target)
        Acts.door(player, target.switch)
    else
        if not Doors.toggle(world, player, Levels.peers(player, players), target, Game.radius) then return false end
        if not state.carry then Acts.door(player, target) end
    end
    return true
end

-- Somebody hidden may still change the place, by map, lift, bus and ferry, but touches nothing there.
function Game.roams(player, action)
    if not player.hidden then return false end
    return action:match("^travel:") ~= nil or action:match("^lift:") ~= nil or action:match("^bus:") ~= nil
        or action == "use" and Ferry.destination(player) ~= nil
end

function Game.action(world, player, players, action)
    if player.managed and not player.created then return false end
    if player.flight and action ~= "voice" and not Game.roams(player, action) then return false end
    if player.economy and player.economy.rest > 0 then return false end
    if player.care and action ~= "voice" then
        return action == "cancel" and Aid.stop(world.exchange, player, "moved")
    end
    if action == "cancel" and Consume.stop(world.exchange, player) then return true end
    local id = action:match("^travel:(%w+)$")
    local destination = id and Island.destination(player, id)
    if id and not destination then return false end
    local state = player.state
    if not Restraint.allows(state, action) then return false end
    if state.depth and action ~= "voice" and action ~= "use" and not (destination and state.depth == 0) then return false end
    if player.wading and not state.depth then
        if not world.terrain.blocked(player.x, player.z) then
            Shore.clear(player)
        elseif action == "fall" or action == "take" then
            return false
        end
    end
    if player.climbing and action ~= "voice" and not destination then return false end
    if state.climb and action ~= "use" and action ~= "voice" and not destination then return false end
    if action == "fall" or action == "jump" then return Gravity.action(world, player, action, Game.radius) end
    if action == "cancel" then return cancel(world, player, players) end
    if state.ragdoll then return false end
    if vehicles[action] then return world.vehicles ~= nil and vehicles[action](world, player, players) end
    if action == "lock" then return Doors.lock(world,player,Levels.peers(player,players),Game.radius) end
    if action == "listen" or action == "talk" then
        return require("games.linden.klint.kcpd.lobby.loudspeaker").toggle(world, player, action)
    end
    if action == "vest" or action:find("^duty") then return Duty.toggle(world, player, action) end
    if action == "take" or action == "rotate" then
        if not world.props then return false end
        if action == "rotate" then return world.props:rotate(player) end
        return world.props:use(player)
    end
    local lift = action:match("^lift:([0-6])$")
    if lift then return require("games.linden.klint.kcpd.lift").ride(world,player,players,tonumber(lift),Game.radius) end
    if action:sub(1,4) == "bus:" then
        local stop = require("games.linden.klint.transit.routes").destination(player,action)
        if stop and Errands.holds(world, player) then return false end
        return Island.arrive(world, player, stop and stop.arrival, Game.radius, players)
    end
    if action == "use" then return use(world, player, players) end
    if destination then return travel(world, player, players, destination) end
    local pose = action:match("^pose:(%d%d?)$")
    if pose then return Postures.take(world, player, tonumber(pose)) end
    local look = action:match("^ch:([%w_~%-]+)$")
    if Look.valid(look) then
        if require("games.linden.duty.ranks").uniform(state.duty) then return false end
        if player.managed then return Game.characters.equip(player, look) end
        player.state.look = look
        return true
    elseif action == "voice" and Game.voice then
        player.state.mode = player.state.mode % #Game.voice.modes + 1
        return true
    end
    if not Acts.play(player, action, world.time, players) then return false end
    if (action == "wave" or action == "emote:1") and not state.sitting then
        faceNeighbor(Levels.view(world, state.floor), player, players)
    end
    return true
end

local precinct = {[3] = "KCPD · Helipad", [4] = "KCPD · Tiefgarage", [5] = "KCPD · Fitness", [6] = "KCPD · Command"}

function Game.location(world, player)
    local floor = player.state and player.state.floor or 0
    if player.state and player.state.depth then
        local site = Stations.mooring(player, 24)
        if site then return site.name end
        return require("games.linden.island.water").inland(player.x, player.z) and "Silbersee" or "Küstengewässer"
    end
    if floor == 0 and player.state then
        local rack = Stations.near(player, 11)
        if rack then return rack.site.name end
    end
    if require("games.linden.klint.breakers.flint.site").inside(player.x,player.z) then
        return "2 Crown Walk · "..(floor==2 and "Dachterrasse" or floor==0 and "EG" or "1. OG")
    end
    if Crown.inside(player.x,player.z) then
        return "6 Crown Walk · "..(floor==3 and "Dachterrasse" or floor==0 and "EG" or floor..". OG")
    end
    if player.z>=11982 and player.z<=12052 and player.x>=611 and player.x<=677 then return precinct[floor] or "KCPD" end
    local hall = require("games.linden.klint.townhall.site").location(player.x,player.z,floor)
    if hall then return hall end
    local studio = player.z > 11000 and Address(player, floor)
    if studio then return studio end
    if (floor == 3 or floor == 4) and player.z > 10000 then
        if Belt.height(player.x,player.z) then
            return floor == 4 and "Ironhook Spur" or Belt.name
        end
        if player.z > 11976 and math.abs(player.x-24) < 100 then return "Ironhook Spur" end
        local key = player.z > 12156 and 1 or (player.x > 792 and 3 or 2)
        return require("games.linden.klint.plan").expressways[key].name
    end
    local site = Walkways.locate(player.x, player.z)
    if site and player.state and (floor == Walkways.level or player.state.climb) then return site.name end
    if floor > 0 and Lookout.locate(player.x, player.z) then
        if floor == 2 then return "Adlerhöhe · Ausguck" end
        return "Adlerhöhe · Treppe"
    end
    local room = floor == 0 and Layout.room(world, player)
    if room then return room.title end
    local cell = world.grid:at(player.x, player.z)
    if cell and cell.venues then
        for _, site in ipairs(cell.venues) do
            local inside = math.abs(player.x - site.x) <= site.rx and math.abs(player.z - site.z) <= site.rz
            local approach = site.target.gathering and 6 or 3
            if inside or (player.x - site.target.x)^2 + (player.z - site.target.z)^2 < approach^2 then
                if floor > 2 then return site.target.name .. " · Treppe" end
                if floor == 1 and site.target.floorName then return site.target.name .. " · " .. site.target.floorName end
                if floor > 0 then return site.target.name .. " · " .. floor .. ". OG" end
                return site.target.name
            end
        end
    end
    if cell and cell.klint and require("games.linden.klint.breakers.grade").onWalk(player.x,player.z) then return "Crown Walk" end
    return cell and cell.name or "Stadtrand"
end

return Game
