local Layout = require("games.linden.layout")
local Levels = require("games.linden.levels")
local Shore = require("games.linden.diving.shore")
local Look = require("games.linden.character.look")
local Stature = require("games.linden.character.stature")
local Acoustics = require("games.linden.acoustics")
local Interviews = require("games.linden.klint.kcpd.lobby.acoustics")
local Loudspeaker = require("games.linden.klint.kcpd.lobby.loudspeaker")
local Voice = {}
local shopWall = Acoustics.wall(0.28)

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
    if player.head then return player.head end
    local actor = actors[player.id]
    if actor and actor.earY then return actor.earY end
    local base = height(world, player)
    if player.state.depth then return base + Shore.clearance end
    local body, size = Look.size(player.state.look)
    return base + (player.state.lift or 0) + Stature.eyeHeight(body, player.state.sitting, size)
end

-- Walls and doors only change when somebody moves or a snapshot brings another set of open doors.
local function obstructed(world, speaker, from, to, limit)
    local heard = world.heard or {}
    world.heard = heard
    local last, now = heard[speaker.id], clock.now()
    if last and last.open == world.open and now - last.at < 0.25 and last.floor == speaker.state.floor
        and (last.x - from.x)^2 + (last.z - from.z)^2 < 0.04 and (last.u - to.x)^2 + (last.v - to.z)^2 < 0.04 then
        return last.extra, last.muffle
    end
    local extra, muffle = Acoustics.path(Levels.view(world, speaker.state.floor), from, to, speaker.state.floor or 0, limit)
    heard[speaker.id] = {open = world.open, at = now, floor = speaker.state.floor,
                         x = from.x, z = from.z, u = to.x, v = to.z, extra = extra, muffle = muffle}
    return extra, muffle
end

-- Only direct speech crosses a club boundary here. An open slider leaves the full width clear.
local function barrier(world, point, direct)
    local room = Layout.room(world, point)
    if room and room.club and (not direct or world.open[room.door.id]) then return end
    return room
end

local function carry(world, speaker, listener, actors, limit, direct)
    local base = world.base or world
    world = Levels.view(world, speaker.state.floor)
    local straight = distance(world, speaker, listener)
    local path = Interviews.path(world, speaker, listener, straight)
    if path >= limit then return 0 end
    local first, last = barrier(world, speaker, direct), barrier(world, listener, direct)
    if first ~= last then
        local a, b = first and first.door or speaker, last and last.door or listener
        local through = path + shopWall * ((first and 1 or 0) + (last and 1 or 0))
        path = distance(world, speaker, a) + distance(world, a, b) + distance(world, b, listener) + 0.8
        if first and not world.open[first.door.id] then path = path + Acoustics.door end
        if last and not world.open[last.door.id] then path = path + Acoustics.door end
        path = math.min(path, through)
    end
    local rise, muffle
    if actors and path < limit then
        local mouth, ear = ears(world, speaker, actors), ears(world, listener, actors)
        rise, muffle = mouth - ear, 0
        if not speaker.state.depth then
            local extra
            extra, muffle = obstructed(base, speaker, {x = speaker.x, y = mouth, z = speaker.z},
                                       {x = listener.x, y = ear, z = listener.z}, limit + 2)
            path = math.max(path, straight + extra)
        end
    end
    local fraction = math.min(1, math.max(0, (path - 1) / (limit - 1)))
    local gain = (1 - fraction)^2 * (1 + 2 * fraction)
    if gain > 0 then return gain, rise, muffle end
    return 0
end

-- The server limits the range and knows the closed shops. Every client adds the walls around its own few speakers,
-- so a crowd costs the server no extra traces. Returns the gain, the rise between the ears, the muffling and the
-- loudspeaker that carries the voice instead of the mouth.
function Voice.gain(world, speaker, listener, actors)
    if speaker.economy and speaker.economy.rest > 0 then return 0 end
    if not Levels.same(speaker, listener) then return 0 end
    local limit = Voice.range(speaker)
    local gain, rise, muffle = carry(world, speaker, listener, actors, limit, true)
    local box = Loudspeaker.carrying(world, speaker, limit)
    if box then
        local louder, above, dull = carry(world, box, listener, actors, Voice.modes[2].range)
        if louder > gain then return louder, above, dull, box end
    end
    return gain, rise, muffle
end

-- A phone on loudspeaker carries less far than a voice.
Voice.phone = 6

function Voice.aloud(world, carrier, listener, actors)
    if not Levels.same(carrier, listener) then return 0 end
    return carry(world, carrier, listener, actors, Voice.phone)
end

-- The handset is always held to the right ear. On loudspeaker the call plays unfiltered on both sides.
local handset = {tone = "phone", left = 0, right = 1}
function Voice.receiver(call)
    if not call or not call.speaker then return handset end
end

return Voice
