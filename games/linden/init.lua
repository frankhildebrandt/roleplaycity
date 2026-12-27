local Layout = require("games.linden.layout")

local Game = {
    id = "linden", title = "Lindenkai", layout = Layout,
    capacity = 16, visibility = 84, radius = 0.32, reach = 2.5,
    voices = {
        {name = "Flüstern", range = 4},
        {name = "Sprechen", range = 12},
        {name = "Rufen", range = 26},
    },
}

function Game.spawn(id, name)
    local side = id % 2 == 1 and -1 or 1
    local offset = math.floor((id - 1) / 2)
    return {
        id = id, name = name, mode = 2, wave = 0, speed = 0,
        x = side * (1.2 + offset % 4 * 1.15), z = (side < 0 and 6.35 or 4.8) + math.floor(offset / 4) * 1.2,
        yaw = side < 0 and -0.15 or 2.35,
    }
end

function Game.step(world, player, move, dt)
    player.wave = math.max(0, player.wave - dt)
    player.speed = 0
    if not move or (move.x == 0 and move.z == 0) then return end
    local speed = move.run and 5.8 or 3.25
    local x, z = player.x, player.z
    world:move(player, move.x * speed * dt, move.z * speed * dt, Game.radius)
    player.yaw = math.atan2(-move.x, -move.z)
    player.speed = math.sqrt((player.x - x)^2 + (player.z - z)^2) / dt
end

function Game.action(world, player, players, action)
    if action == "use" then
        local door = world:nearDoor(player, Game.reach)
        if door then return world:toggle(door, players, Game.radius) end
    elseif action == "voice" then
        player.mode = player.mode % #Game.voices + 1
        return true
    elseif action == "wave" then
        player.wave = 2
        return true
    end
    return false
end

local function distance(a, b)
    return math.sqrt((a.x - b.x)^2 + (a.z - b.z)^2)
end

-- Sound between rooms travels through their entrances. A closed door isolates the room.
function Game.gain(world, speaker, listener)
    local limit = Game.voices[speaker.mode].range
    local path = distance(speaker, listener)
    if path >= limit then return 0 end
    local first, last = Layout.room(world, speaker), Layout.room(world, listener)
    if first ~= last then
        if first and not world.open[first.door.id] then return 0 end
        if last and not world.open[last.door.id] then return 0 end
        local a, b = first and first.door or speaker, last and last.door or listener
        path = distance(speaker, a) + distance(a, b) + distance(b, listener) + 0.8
    end
    local fraction = math.min(1, math.max(0, (path - 1) / (limit - 1)))
    return (1 - fraction)^2 * (1 + 2 * fraction)
end

function Game.location(world, player)
    local room = Layout.room(world, player)
    if room then return room.title end
    local cell = world.grid:at(player.x, player.z)
    return cell and (cell.j == 0 and Game.title or "Uferweg " .. tostring(cell.j + Layout.extent + 1)) or "Stadtrand"
end

return Game
