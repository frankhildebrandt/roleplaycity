local Look = require("games.linden.character.look")
-- Each row belongs together and only counts as a whole. What a later row needs comes first.
local rows = {
    {"floor"}, {"mode"}, {"wave"}, {"device"}, {"sitting"}, {"walk"}, {"emote"}, {"tempo"}, {"activity", "remaining"},
    {"climb", "grip"}, {"car", "seat"}, {"bed"}, {"carry"}, {"tend"}, {"lift"}, {"ragdoll", "impact"},
    {"influence"}, {"dressed"}, {"weapon", "aim"}, {"legPose"}, {"pose"}, {"cuffs"}, {"monitor"}, {"duty", "vest"},
    {"depth", "stroke"}, {"tank"}, {"air"}, {"gear", "holstered"},
    {"consume", "consumeLeft", "consumeAge"}, {"pass", "passLeft", "passPeer", "passGood", "passed", "passOpen"},
}

local function code(codec, state, previous)
    local intact, extra = pcall(codec.encode, state)
    return intact and codec.decode(extra, previous) and extra
end

-- The field of a row that is to blame: the first one that no number can express, otherwise the one that names the row.
local function culprit(state, row)
    for _, key in ipairs(row) do
        local value = state[key]
        if type(value) == "number" and value - value ~= 0 then return key end
    end
    return row[1]
end

-- Start from somebody who only stands there, add the fields of a broken state row by row and leave out those the
-- receiver would refuse. Returns the code of what is left and reports the rest.
return function(codec, state, previous, report)
    local draft = {floor = 0, mode = 1, wave = 0, sitting = false, look = state.look}
    local extra = code(codec, draft, previous)
    if not extra then
        report("look", state.look)
        draft.look = previous and previous.look or Look.encode(Look.neutral())
        extra = assert(code(codec, draft, previous))
    end
    for _, row in ipairs(rows) do
        local before = {}
        for _, key in ipairs(row) do before[key], draft[key] = draft[key], state[key] end
        local better = code(codec, draft, previous)
        if not better then
            local key = culprit(state, row)
            report(key, state[key])
            for _, name in ipairs(row) do draft[name] = before[name] end
        end
        extra = better or extra
    end
    return extra
end
