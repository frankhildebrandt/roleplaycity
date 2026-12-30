local Gestures = require("games.linden.gestures.catalog")
local Interactions = require("games.linden.character.interactions")
local Acts = {}

function Acts.begin(player, id)
    local state = player.state
    state.activity, state.remaining = id, Interactions.duration[id]
    state.wave, state.emote = 0, nil
end

function Acts.door(player, door)
    local state = player.state
    if state.sitting or state.device or state.bed or state.ragdoll or state.carry or state.activity then return end
    local x, z = Interactions.handle(door)
    local yaw = player.yaw or math.atan2(player.x-x, player.z-z)
    local side = (x - player.x) * math.cos(yaw) - (z - player.z) * math.sin(yaw)
    Acts.begin(player, side > 0 and 2 or 1)
end

function Acts.tick(player, dt)
    local state = player.state
    state.wave = math.max(0, state.wave - dt)
    if state.wave == 0 then state.emote = nil end
    if state.remaining then
        state.remaining = state.remaining - dt
        if state.remaining <= 0 then state.remaining, state.activity = nil, nil end
    end
end

-- Use a separate gesture ID while preserving the original two-second wave clock.
function Acts.play(player, action)
    local state = player.state
    local id = tonumber(action:match("^walk:(%d)$"))
    if Gestures.walk[id] then
        state.walk = id
        return true
    end
    id = tonumber(action:match("^seat:(%d)$"))
    if Gestures.seat[id] then
        state.legPose = id > 1 and id or nil
        return true
    end
    if state.bed or state.ragdoll or state.car or state.carry or state.activity == 4
        or (state.activity or 0) > 5 then return false end
    if action == "watch" and not state.activity and not state.lift and not state.sitting and not state.device and player.speed < 0.25 then
        Acts.begin(player, 5)
        return true
    end
    id = action == "wave" and 1 or tonumber(action:match("^emote:(%d%d?)$"))
    if not Gestures.emote[id] then return false end
    state.activity, state.remaining = nil, nil
    state.wave, state.emote = 2, id
    return true
end

return Acts
