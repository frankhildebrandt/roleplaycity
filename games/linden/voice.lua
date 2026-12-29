local Layout = require("games.linden.layout")
local Levels = require("games.linden.levels")
local Shore = require("games.linden.diving.shore")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Acoustics = require("games.linden.klint.kcpd.lobby.acoustics")
local Voice = {}

Voice.modes = {
    {name = "Flüstern", range = 4},
    {name = "Sprechen", range = 12},
    {name = "Rufen", range = 26},
}

function Voice.range(speaker)
    return Voice.modes[speaker.state.mode].range
end

local function height(world, p)
    if p.state and p.state.depth then return Shore.base(p, p.x, p.z) end
    return world:height(p.x, p.z)
end

local function distance(world, a, b)
    local rise = height(world, a) - height(world, b)
    return math.sqrt((a.x - b.x)^2 + (a.z - b.z)^2 + rise^2)
end

-- Use the animated head, including the car, seat or dive pose. New arrivals may have no pose yet.
local function ears(world, player, actors)
    local actor = actors[player.id]
    if actor and actor.earY then return actor.earY end
    local base = height(world, player)
    if player.state.depth then return base + Shore.clearance end
    local body, size = Look.size(player.state.look)
    return base + (player.state.lift or 0) + Stature.eyeHeight(body, player.state.sitting, size)
end

-- Sound between rooms travels through their entrances. A closed door isolates the room.
function Voice.gain(world, speaker, listener, actors)
    if speaker.economy and speaker.economy.rest > 0 then return 0 end
    if not Levels.same(speaker, listener) then return 0 end
    world = Levels.view(world, speaker.state.floor)
    local limit = Voice.range(speaker)
    local path = Acoustics.path(world, speaker, listener, distance(world, speaker, listener))
    if path >= limit then return 0 end
    local first, last = Layout.room(world, speaker), Layout.room(world, listener)
    if first ~= last then
        if first and not world.open[first.door.id] then return 0 end
        if last and not world.open[last.door.id] then return 0 end
        local a, b = first and first.door or speaker, last and last.door or listener
        path = distance(world, speaker, a) + distance(world, a, b) + distance(world, b, listener) + 0.8
    end
    local fraction = math.min(1, math.max(0, (path - 1) / (limit - 1)))
    local gain = (1 - fraction)^2 * (1 + 2 * fraction)
    if actors and gain > 0 then return gain, ears(world, speaker, actors) - ears(world, listener, actors) end
    return gain
end

return Voice
