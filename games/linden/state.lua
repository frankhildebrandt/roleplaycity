local Voice = require("games.linden.voice")
local Look = require("games.linden.character.look")
local symbols = require("games.linden.symbols")
local Posture = require("games.linden.posture")
local Diving = require("games.linden.diving.codec")
local Dance = require("games.linden.gestures.dance")
local Gear = require("games.linden.gear")
local Consume = require("games.linden.consume.codec")
local mend = require("games.linden.mend")
local State = {}

-- Somebody who dances at another tempo than usual for the dance adds it at the very end, in even beats per minute.
local slowest, ending = 60, ":~"

local function tempo(state)
    return state.tempo and state.wave > 0 and Dance.is(state.emote) and ending .. symbols[(state.tempo - slowest) / 2] or ""
end

-- Preserve every legacy code. Two extra levels use the unused range with a 5 ms wave tick.
local floors, modes = 5, #Voice.modes
local extra = 2001 * floors
assert((extra + 401 * 2) * modes * 8 <= 64^3)

function State.encode(state)
    local flags = (state.sitting and 4 or 0) + (state.device or 0)
    local ms = math.floor(state.wave * 1000 + 0.5)
    local level = state.floor or 0
    local stamp = level < floors and ms * floors + level or extra + math.floor((ms+2)/5)*2 + level-floors
    local value = (stamp * modes + state.mode - 1) * 8 + flags
    return symbols[math.floor(value / 4096)] .. symbols[math.floor(value / 64) % 64]
        .. symbols[value % 64] .. state.look .. (state.depth and "" or Posture.encode(state)) .. Diving.encode(state) .. Gear.encode(state)
        .. Consume.encode(state) .. tempo(state)
end

-- Checking a look takes longer than everything else together, so the one of the last accepted state counts as valid.
function State.decode(data, previous)
    if type(data) ~= "string" or #data < 3 then return end
    local a, b, c = symbols.index[data:byte(1)], symbols.index[data:byte(2)], symbols.index[data:byte(3)]
    if not a or not b or not c then return end
    local value = a * 4096 + b * 64 + c
    local device, sitting = value % 4, value % 8 >= 4
    value = math.floor(value / 8)
    local mode = value % modes + 1
    value = math.floor(value / modes)
    local level, ms = value % floors, math.floor(value / floors)
    if value >= extra then
        level, ms = floors + (value-extra)%2, math.floor((value-extra)/2)*5
    end
    if ms > 2000 then return end
    local state = {floor = level, mode = mode, wave = ms / 1000, sitting = sitting,
                   device = device > 0 and device or nil}
    data = data:sub(4)
    if data:sub(-3, -2) == ending then
        local step = symbols.index[data:byte(-1)]
        if not step then return end
        state.tempo, data = slowest + 2 * step, data:sub(1, -4)
    end
    local worn = Consume.read(state, data)
    local body = worn and Gear.read(state, worn)
    local look = body and Diving.read(state, body)
    if not look then return end
    local extra
    local mark = look:find(":", 1, true)
    if mark and not state.depth then look, extra = look:sub(1, mark - 1), look:sub(mark + 1) end
    if not (previous and previous.look == look) and not Look.valid(look) then return end
    state.look = look
    if extra then return Posture.read(state, extra) end
    return state
end

-- The code of a state that the receiver would refuse, without the fields that are to blame.
function State.mend(state, previous, report)
    return mend(State, state, previous, report)
end

return State
