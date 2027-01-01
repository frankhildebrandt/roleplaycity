local Crossing = require("games.linden.character.animation.crossing")
local Emotes = require("games.linden.character.animation.emotes")
local Walks = require("games.linden.character.animation.walks")
local Dance = require("games.linden.gestures.dance")
local Interactions = require("games.linden.character.interactions")
local Poles = require("games.linden.poles")
local Acts = {}

function Acts.begin(player, id)
    local state = player.state
    state.activity, state.remaining = id, Interactions.duration[id]
    state.wave, state.emote = 0, nil
end

function Acts.door(player, door)
    local state = player.state
    if state.sitting or state.device or state.bed or state.ragdoll or state.carry or state.activity or state.consume then return end
    local x, z = Interactions.handle(door)
    local yaw = player.yaw or math.atan2(player.x-x, player.z-z)
    local side = (x - player.x) * math.cos(yaw) - (z - player.z) * math.sin(yaw)
    Acts.begin(player, side > 0 and 2 or 1)
end

-- Every dance follows the clock of the world, so the same dance shows the same step on all its dancers. The
-- countdown of two seconds covers one pass of the loop, however long it is.
local function countdown(id, time)
    local left = 2 - 2 * (time / Emotes[id].period % 1)
    -- A remainder below half a 5 ms network tick would read as a stop on the upper floors.
    return left < 0.0025 and 2 or left
end

-- Map transfers can move a stationary player. The inventory and counter mark requests by tick.
local function continues(player, move)
    local start = player.dance
    return start and player.state.wave > 0 and Dance.available(player, move) and start.trade == player.tradeTick
        and start.x == player.x and start.z == player.z and start.floor == player.state.floor
end

function Acts.tick(player, dt, move, clock)
    local state = player.state
    if not Dance.is(state.emote) then
        state.wave = math.max(0, state.wave - dt)
    elseif continues(player, move) then
        player.dance.time = clock and clock - player.dance.from or player.dance.time + dt
        state.wave = countdown(state.emote, player.dance.time)
    else
        state.wave = 0
    end
    if state.wave == 0 then state.emote = nil end
    if player.dance and not Dance.is(state.emote) then player.dance = nil end
    if state.remaining then
        state.remaining = state.remaining - dt
        if state.remaining <= 0 then state.remaining, state.activity = nil, nil end
    end
end

-- End a gesture, a dance or a look at the watch. Hands that reach for a door or a load finish their way.
function Acts.cancel(player)
    local state = player.state
    local watching, moving = state.activity == 5, (state.wave or 0) > 0
    if not watching and not moving then return false end
    if watching then state.activity, state.remaining = nil, nil end
    state.wave, state.emote, player.dance = 0, nil, nil
    return true
end

-- All loops run from the start of the world. At a pole the loop begins with the nearest beat, as nobody can join a
-- climb halfway up.
local function origin(emote, clock)
    return emote.pole and math.floor(clock * emote.rate + 0.5) / emote.rate or 0
end

-- Start in step with the others. A repeated start must neither reset the beat nor replace a newer gesture,
-- but a dancer can change to another dance. Each pole holds one person.
local function dance(player, id, clock, players)
    local state, emote = player.state, Emotes[id]
    local busy = (state.wave or 0) > 0 and not Dance.current(state)
    if busy or Dance.current(state) == id or not emote.available(player) then return false end
    if emote.pole and Poles.taken(player, players) then return false end
    local from = origin(emote, clock or 0)
    local time = (clock or 0) - from
    player.dance = {x = player.x, z = player.z, floor = state.floor, trade = player.tradeTick,
                    time = time, from = from}
    state.wave, state.emote = countdown(id, time), id
    return true
end

-- Use a separate gesture ID while preserving the original two-second wave clock.
function Acts.play(player, action, clock, players)
    local state = player.state
    if action == "dance:stop" then
        return Dance.is(state.emote) and Acts.cancel(player)
    end
    local id = tonumber(action:match("^walk:(%d)$"))
    if Walks[id] then
        state.walk = id
        return true
    end
    id = tonumber(action:match("^seat:(%d)$"))
    if Crossing.styles[id] then
        state.legPose, state.pose = id > 1 and id or nil, nil
        return true
    end
    if state.bed or state.ragdoll or state.car or state.carry or state.activity == 4
        or (state.activity or 0) > 5 then return false end
    if action == "watch" and not state.activity and not state.lift and not state.sitting and not state.device and player.speed < 0.25 then
        Acts.begin(player, 5)
        return true
    end
    id = action == "wave" and 1 or tonumber(action:match("^emote:(%d%d?)$"))
    if not Emotes[id] then return false end
    if Dance.is(id) then return dance(player, id, clock, players) end
    state.activity, state.remaining = nil, nil
    state.wave, state.emote = 2, id
    return true
end

return Acts
