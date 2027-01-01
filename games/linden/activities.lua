local Gestures = require("games.linden.gestures.catalog")
local Dance = require("games.linden.gestures.dance")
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

function Acts.tick(player, dt, move)
    local state = player.state
    if state.emote == Dance.id then
        -- Map transfers can move a stationary player. The inventory and counter mark requests by tick.
        local start = player.dance
        if not start or state.wave <= 0 or not Dance.available(player, move) or start.trade ~= player.tradeTick
            or start.x ~= player.x or start.z ~= player.z or start.floor ~= state.floor then
            state.wave = 0
        else
            -- A remainder below half a 5 ms network tick would read as a stop on the upper floors.
            local left = (state.wave - dt) % 2
            state.wave = left < 0.0025 and 2 or left
        end
    else
        state.wave = math.max(0, state.wave - dt)
    end
    if state.wave == 0 then state.emote = nil end
    if player.dance and state.emote ~= Dance.id then player.dance = nil end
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
function Acts.play(player, action)
    local state = player.state
    if action == "dance:stop" then
        return state.emote == Dance.id and Acts.cancel(player)
    end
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
    if id == Dance.id then
        -- A repeated start must neither reset the beat nor replace a newer gesture.
        if (state.wave or 0) > 0 or not Dance.available(player) then return false end
        player.dance = {x = player.x, z = player.z, floor = state.floor, trade = player.tradeTick}
    end
    state.activity, state.remaining = nil, nil
    state.wave, state.emote = 2, id
    return true
end

return Acts
