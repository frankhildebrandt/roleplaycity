local Layout = require("games.linden.layout")
local Levels = require("games.linden.levels")
local Windows = require("games.linden.vehicles.windows")
local Voice = {}

Voice.modes = {
    {name = "Flüstern", range = 4},
    {name = "Sprechen", range = 12},
    {name = "Rufen", range = 26},
}

function Voice.range(speaker)
    return Voice.modes[speaker.state.mode].range
end

local function distance(world, a, b)
    local rise = world:height(a.x, a.z) - world:height(b.x, b.z)
    return math.sqrt((a.x - b.x)^2 + (a.z - b.z)^2 + rise^2)
end

local function cabin(world, inside, outside)
    local id = inside.state.car
    if not id then return 1 end
    local car = world.vehicles and world.vehicles.list[id]
    return car and Windows.gain(car, inside.state.seat or 1, outside) or 0
end

-- Sound between rooms travels through their entrances. A closed door isolates the room.
function Voice.gain(world, speaker, listener)
    if speaker.economy and speaker.economy.rest > 0 then return 0 end
    if not Levels.same(speaker, listener) then return 0 end
    local transmission = 1
    if speaker.state.car ~= listener.state.car then
        transmission = cabin(world, speaker, listener) * cabin(world, listener, speaker)
    end
    world = Levels.view(world, speaker.state.floor)
    local limit = Voice.range(speaker)
    local path = distance(world, speaker, listener)
    if path >= limit then return 0 end
    local first, last = Layout.room(world, speaker), Layout.room(world, listener)
    if first ~= last then
        if first and not world.open[first.door.id] then return 0 end
        if last and not world.open[last.door.id] then return 0 end
        local a, b = first and first.door or speaker, last and last.door or listener
        path = distance(world, speaker, a) + distance(world, a, b) + distance(world, b, listener) + 0.8
    end
    local fraction = math.min(1, math.max(0, (path - 1) / (limit - 1)))
    return transmission * (1 - fraction)^2 * (1 + 2 * fraction)
end

return Voice
