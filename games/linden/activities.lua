local Crossing = require("games.linden.character.animation.crossing")
local Emotes = require("games.linden.character.animation.emotes")
local Walks = require("games.linden.character.animation.walks")
local Dance = require("games.linden.gestures.dance")
local Dancing = require("games.linden.dancing")
local Interactions = require("games.linden.character.interactions")
local Surrender = require("games.linden.robbery.surrender")
local Acts = {}

function Acts.begin(player, id)
    local state = player.state
    state.activity, state.remaining = id, Interactions.duration[id]
    state.wave, state.emote, player.dance = 0, nil, nil
end

-- Whoever dances through a door keeps both hands in the dance.
function Acts.door(player, door)
    local state = player.state
    local busy = state.sitting or state.device or state.bed or state.ragdoll or state.carry or state.activity or state.consume
    if busy or player.dance then return end
    local x, z = Interactions.handle(door)
    local yaw = player.yaw or math.atan2(player.x-x, player.z-z)
    local side = (x - player.x) * math.cos(yaw) - (z - player.z) * math.sin(yaw)
    Acts.begin(player, side > 0 and 2 or 1)
end

function Acts.tick(player, dt, move, clock, players)
    local state = player.state
    if not Dancing.tick(player, dt, move, clock, players) then
        state.wave = Dance.is(state.emote) and 0 or math.max(Surrender.hold(player), state.wave - dt)
    end
    if state.wave == 0 then state.emote = nil end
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

-- Use a separate gesture ID while preserving the original two-second wave clock.
function Acts.play(player, action, clock, players)
    local state = player.state
    if action:sub(1, 6) == "dance:" then return Dancing.request(player, action, clock, players) end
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
    id = action == "wave" and 1 or tonumber(action:match("^emote:(%d%d?%d?%d?)$"))
    if not Emotes[id] then return false end
    if Dance.is(id) then return Dancing.start(player, id, clock, players) end
    state.activity, state.remaining, player.dance = nil, nil, nil
    state.wave, state.emote = 2, id
    return true
end

return Acts
