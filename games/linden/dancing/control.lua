local Choreo = require("games.linden.dancing.choreo")
local Emotes = require("games.linden.character.animation.emotes")
local Nearby = require("games.linden.dancing.nearby")
local Stage = require("games.linden.dancing.stage")
local Store = require("games.linden.dancing.store")

-- The keys of the dance mode. They only count while the own figure dances and replace what they do otherwise.
--   1 to 7    a dance of the open page            8, 9      the dance before or after
--   Q         another style, with shift back      space     accent of the style, with shift the second one
--   F         dance up to somebody, or let go     G         follow the moves of somebody, or dance one's own again
--   Enter     begin or finish a choreography      backspace takes its last step back
-- The arrows keep turning the camera.
local Control = {}

local function pressed(letter)
    return input.pressed(string.byte(letter))
end

-- Add a step, or one more pass of the same dance.
local function record(stage, id)
    local draft = stage.draft
    local last = draft[#draft]
    if last and last.id == id and last.loops < Choreo.loops then
        last.loops = last.loops + 1
    elseif #draft == Choreo.most then
        return stage:say("Mehr als " .. Choreo.most .. " Schritte passen nicht.")
    else
        draft[#draft + 1] = {id = id, loops = 1}
    end
    return true
end

local function choose(stage, item, dispatch)
    if not item then return end
    if stage.draft and not record(stage, item.id) then return end
    stage.wish = {item = item, at = clock.now()}
    dispatch(item.action)
end

-- The neighbour of the last choice, so two quick steps lead two entries ahead.
local function neighbour(stage, page, direction)
    for i, item in ipairs(page) do
        local wish = stage.wish and stage.wish.item
        if wish and wish.action == item.action or not wish and stage:runs(item) then return page[(i - 1 + direction) % #page + 1] end
    end
    return page[direction > 0 and 1 or #page]
end

-- Enter starts with an empty list. In the middle of an own choreography it opens that one again.
local function compose(stage, me, dispatch)
    local draft, store = stage.draft, Store.current
    if not draft then
        stage.slot = stage.code and store:find(stage.code)
        if not stage.slot and store:full() then
            return stage:say("Alle " .. Store.most .. " Plätze sind belegt. Tanze eine eigene Choreografie und drücke Enter.")
        end
        stage.draft = stage.slot and Choreo.read(stage.code) or {}
        local last = stage.draft[#stage.draft]
        stage:turn(me, last and last.id or stage.base)
        return
    end
    local slot = stage.slot
    stage.draft, stage.slot, stage.wish = nil, nil, nil
    if not draft[1] then
        if slot then
            store:remove(slot)
            stage:say("Choreografie gelöscht.")
        end
        return
    end
    if not store:put(slot, draft) then stage:say("Speichern fehlgeschlagen. Die Choreografie gilt bis zum Beenden.") end
    dispatch("dance:perform:" .. Choreo.write(draft))
end

local function undo(stage)
    local last = stage.draft[#stage.draft]
    if not last then return end
    last.loops = last.loops - 1
    if last.loops == 0 then stage.draft[#stage.draft] = nil end
end

local function approach(stage, me, view, yaw, dispatch)
    if stage.partner then return dispatch("dance:apart") end
    local other = Nearby.find(me, view.players, yaw)
    if not other then return stage:say("Niemand in der Nähe.") end
    dispatch("dance:with:" .. other.id)
end

local function join(stage, me, view, yaw, dispatch)
    if stage.leader then return dispatch("dance:own") end
    local other = Nearby.find(me, view.players, yaw, Nearby.dancing)
    if not other then return stage:say("In der Nähe tanzt niemand.") end
    dispatch("dance:join:" .. other.id)
end

local function turn(stage, me, direction)
    local _, pages = stage:open(me)
    stage.page, stage.wish = (stage.page - 1 + direction) % #pages + 1, nil
end

-- Somebody on foot joins the closest dancer in view. Returns whether there is one.
function Control.join(me, view, camera, dispatch)
    local other = me and view and view.players and Nearby.find(me, view.players, -camera.yaw, Nearby.dancing)
    if not other then return false end
    dispatch("dance:join:" .. other.id)
    return true
end

-- Returns whether the figure dances and the keys are taken.
function Control.read(me, view, inbox, camera, dispatch)
    local stage = inbox and inbox.dance
    if not stage or not me or not me.state or not view or not view.players or not stage:follow(me) then return false end
    local page = stage:open(me)
    for i = 1, Stage.keys do
        if input.pressed(string.byte("0") + i) then choose(stage, page[i], dispatch) end
    end
    local shift = input.down(key.shift)
    if pressed("8") then choose(stage, neighbour(stage, page, -1), dispatch) end
    if pressed("9") then choose(stage, neighbour(stage, page, 1), dispatch) end
    if pressed("Q") then turn(stage, me, shift and -1 or 1) end
    if Emotes[stage.base].pole then return true end
    if input.pressed(key.space) then
        dispatch("dance:accent:" .. Emotes[stage.base].style.accents[shift and 2 or 1])
    end
    if pressed("F") then approach(stage, me, view, -camera.yaw, dispatch) end
    if pressed("G") then join(stage, me, view, -camera.yaw, dispatch) end
    if input.pressed(key.enter) then compose(stage, me, dispatch) end
    if stage.draft and input.pressed(key.backspace) then undo(stage) end
    return true
end

return Control
