local Voice = require("games.linden.voice")
local Look = require("games.linden.character.look")
local symbols = require("games.linden.symbols")
local Posture = require("games.linden.posture")
local Partners = require("games.linden.partners.state")
local State = {}

-- Pack five floors, three voice modes, eight flags and 0..2000 ms into three symbols.
local floors, modes = 5, #Voice.modes
assert(2001 * floors * modes * 8 <= 64^3)

function State.encode(state)
    local flags = (state.sitting and 4 or 0) + (state.device or 0)
    local ms = math.floor(state.wave * 1000 + 0.5)
    local value = ((ms * floors + (state.floor or 0)) * modes + state.mode - 1) * 8 + flags
    return symbols[math.floor(value / 4096)] .. symbols[math.floor(value / 64) % 64]
        .. symbols[value % 64] .. state.look .. (Partners.encode(state) or Posture.encode(state))
end

function State.decode(data)
    if type(data) ~= "string" or #data < 3 then return end
    local a, b, c = symbols.index[data:byte(1)], symbols.index[data:byte(2)], symbols.index[data:byte(3)]
    if not a or not b or not c then return end
    local value = a * 4096 + b * 64 + c
    local device, sitting = value % 4, value % 8 >= 4
    value = math.floor(value / 8)
    local mode = value % modes + 1
    value = math.floor(value / modes)
    local ms, look = math.floor(value / floors), data:sub(4)
    local extra
    if look:sub(-10, -10) == ":" then
        look, extra = look:sub(1, -11), look:sub(-9)
    end
    if ms > 2000 or not Look.valid(look) then return end
    local state = {floor = value % floors, mode = mode, wave = ms / 1000, sitting = sitting,
            look = look, device = device > 0 and device or nil}
    if extra and extra:sub(1, 1) == ":" then return Partners.read(state, extra) end
    if extra then return Posture.read(state, extra) end
    return state
end

return State
