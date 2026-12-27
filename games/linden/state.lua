local Voice = require("games.linden.voice")
local Look = require("games.linden.character.look")
local State = {}

function State.encode(state)
    return ("%d:%d:%d:%s"):format(state.mode, math.floor(state.wave * 1000 + 0.5), state.sitting and 1 or 0, state.look)
end

function State.decode(data)
    local mode, wave, sitting, look = data:match("^(%d+):(%d+):([01]):([%w_%-]+)$")
    mode, wave = tonumber(mode), tonumber(wave)
    if not Voice.modes[mode] or not wave or wave > 2000 or not Look.valid(look) then return end
    return {mode = mode, wave = wave / 1000, sitting = sitting == "1", look = look}
end

return State
