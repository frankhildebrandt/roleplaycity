local Voice = require("games.linden.voice")
local State = {}

function State.encode(state)
    return ("%d:%d:%d"):format(state.mode, math.floor(state.wave * 1000 + 0.5), state.sitting and 1 or 0)
end

function State.decode(data)
    local mode, wave, sitting = data:match("^(%d+):(%d+):([01])$")
    mode, wave = tonumber(mode), tonumber(wave)
    if not Voice.modes[mode] or not wave or wave > 2000 then return end
    return {mode = mode, wave = wave / 1000, sitting = sitting == "1"}
end

return State
