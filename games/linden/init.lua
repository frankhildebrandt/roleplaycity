local Layout = require("games.linden.layout")
local Island = require("games.linden.island")
local Seats = require("games.linden.seats")
local Doors = require("games.linden.doors")
local Levels = require("games.linden.levels")
local Lookout = require("games.linden.island.lookout")
local Look = require("games.linden.character.look")
local Identity = require("games.linden.character.identity")

local Game = {
    id = "linden", title = "Lindenholm", layout = Layout,
    updateDoors = Doors.step,
    profile = require("games.linden.character.save"),
    characters = require("games.linden.character.service"),
    capacity = 128, visibility = 84, radius = 0.32, reach = 2.5,
    voice = require("games.linden.voice"),
    environment = require("games.linden.environment"),
    service = require("games.linden.social.exchange"),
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
        id = id, name = name, speed = 0,
        state = {floor = 0, mode = 2, wave = 0, sitting = false, look = Identity.initial(name)},
        x = x, z = z,
        yaw = side < 0 and -0.15 or 2.35,
    }
end

function Game.step(world, player, move, dt)
    player.state.wave = math.max(0, player.state.wave - dt)
    player.speed = 0
    if player.state.sitting or not move or (move.x == 0 and move.z == 0) then return end
    local speed = move.run and 5.8 or 3.25
    local x, z = player.x, player.z
    local layer = Levels.view(world, player.state.floor)
    local dx, dz = move.x * speed * dt, move.z * speed * dt
    if not Doors.waiting(world, player, dx, dz, Game.radius) then layer:move(player, dx, dz, Game.radius) end
    player.yaw = math.atan2(-move.x, -move.z)
    player.speed = math.sqrt((player.x - x)^2 + (player.z - z)^2) / dt
    if player.speed > 0 then Levels.advance(world, player) end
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

function Game.interaction(world, player, players)
    if player.state.sitting then return "stand" end
    if (player.state.floor or 0) > 2 then return end
    world = Levels.view(world, player.state.floor)
    local door = world:nearDoor(player, Game.reach)
    if door then return world.open[door.id] and "close" or "open", door end
    local seat = Seats.nearest(world, player, Levels.peers(player, players))
    if seat then return "sit", seat end
end

function Game.action(world, player, players, action)
    if player.managed and not player.created then return false end
    local travel = action:match("^travel:(%w+)$")
    if travel then return Island.travel(world, player, travel, Game.radius, players) end
    local look = action:match("^ch:([%w_%-]+)$")
    if Look.valid(look) then
        if player.managed then return Game.characters.equip(player, look) end
        player.state.look = look
        return true
    elseif action == "use" then
        local verb, target = Game.interaction(world, player, players)
        if not verb then return false end
        if verb == "sit" then
            Seats.sit(player, target)
        elseif verb == "stand" then
            Seats.stand(player)
        else
            return Doors.toggle(world, player, Levels.peers(player, players), target, Game.radius)
        end
        return true
    elseif action == "voice" and Game.voice then
        player.state.mode = player.state.mode % #Game.voice.modes + 1
        return true
    elseif action == "wave" then
        if not player.state.sitting then faceNeighbor(Levels.view(world, player.state.floor), player, players) end
        player.state.wave = 2
        return true
    end
    return false
end

function Game.location(world, player)
    local floor = player.state and player.state.floor or 0
    if floor > 0 and Lookout.locate(player.x, player.z) then
        if floor == 2 then return "Adlerhöhe · Ausguck" end
        return "Adlerhöhe · Treppe"
    end
    if floor > 2 then return "Stadtwache · Treppe" end
    if floor > 0 then return "Stadtwache · " .. floor .. ". OG" end
    local room = Layout.room(world, player)
    if room then return room.title end
    local cell = world.grid:at(player.x, player.z)
    if cell and cell.venues then
        for _, site in ipairs(cell.venues) do
            local inside = math.abs(player.x - site.x) <= site.rx and math.abs(player.z - site.z) <= site.rz
            if inside or (player.x - site.target.x)^2 + (player.z - site.target.z)^2 < 9 then
                return site.target.name
            end
        end
    end
    return cell and cell.name or "Stadtrand"
end

return Game
