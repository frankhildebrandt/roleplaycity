local Voice = require("games.linden.voice")
local Look = require("games.linden.character.look")
local State = {}

-- The first two digits encode floor and voice mode. The largest state fits exactly in 32 bytes.
function State.encode(state)
    local device = state.device and ":" .. state.device or ""
    return ("%d%d:%d:%d:%s%s"):format(state.floor or 0, state.mode, math.floor(state.wave * 1000 + 0.5),
        state.sitting and 1 or 0, state.look, device)
end

function State.decode(data)
    local device = data:match(":([123])$")
    if device then data = data:sub(1, -3) end
    local floor, mode, wave, sitting, look = data:match("^([0-4])(%d):(%d+):([01]):([%w_%-]+)$")
    mode, wave = tonumber(mode), tonumber(wave)
    if not Voice.modes[mode] or not wave or wave > 2000 or not Look.valid(look) then return end
    return {floor = tonumber(floor), mode = mode, wave = wave / 1000, sitting = sitting == "1",
            look = look, device = tonumber(device)}
end

return State
