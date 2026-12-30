local KCPD = require("games.linden.duty.kcpd")
local symbols = require("games.linden.symbols")
local Plan = require("games.linden.walkways.plan")
local Influence = require("games.linden.influence.catalog")
local Crossing = require("games.linden.character.animation.crossing")
local Posture = {maxCar = 78}
local floor, min = math.floor, math.min

-- Hand actions use fewer than 16 bits. Reserve the high two bits for a ladder and reuse
-- the hand timer for grip strength. Unmounted poses retain their original encoding.
local stride = 65536
assert(101 * 6 * 12 * 6 < stride and #Plan.sites <= 3)
local function slot(state)
    if state.car then return state.car end
    if state.bed then return state.bed + 63 end
    if state.carry then return state.carry + 2047 end
    return 0
end

local function pair(x)
    return symbols[floor(x / 64)] .. symbols[x % 64]
end

-- An intoxication appends one symbol, a chosen way of sitting a second one.
local function tail(state)
    local effect = state.influence and symbols[state.influence]
    if (state.seat or 1) == 1 then return effect or "" end
    return (effect or symbols[0]) .. symbols[state.seat]
end

-- Keep the common on-foot representation unchanged and omit inactive gestures.
function Posture.encode(state)
    local hand = (state.activity or 0) + 6 * math.ceil((state.remaining or 0) * 50)
    local gesture = ((state.emote or 1) - 1 + hand * 12) * 6 + (state.walk or 1) - 1
    if state.climb then
        gesture = state.climb * stride + floor(state.grip * 100 + 0.5) * 6 + (state.walk or 1) - 1
    end
    local object = slot(state)
    local lift = min(4095, floor((state.lift or 0) * 100 + 0.5))
    local fall = state.ragdoll and min(63, 1 + floor((state.impact or 0) * 4 + 0.5)) or 0
    if gesture + object + lift + fall == 0 and not state.duty and tail(state) == "" then return "" end
    return ":" .. symbols[floor(gesture / 4096)] .. pair(gesture % 4096)
        .. pair(object) .. pair(lift) .. symbols[fall] .. symbols[KCPD.pack(state)]
        .. tail(state)
end

function Posture.read(state, data)
    if #data < 9 or #data > 11 then return end
    local n = {}
    for i = 1, #data do
        n[i] = symbols.index[data:byte(i)]
        if not n[i] then return end
    end
    if not KCPD.read(state, n[9]) then return end
    if n[11] then
        if n[11] < 2 or not Crossing.styles[n[11]] then return end
        state.seat = n[11]
        if n[10] == 0 then n[10] = nil end
    end
    if n[10] and not Influence[n[10]] then return end
    state.influence = n[10]
    local gesture = n[1] * 4096 + n[2] * 64 + n[3]
    if gesture >= stride then
        state.climb = floor(gesture / stride)
        state.grip = floor(gesture % stride / 6) / 100
        if not Plan.sites[state.climb] or state.grip > 1 then return end
        gesture = gesture % stride % 6
    end
    local hand = floor(gesture / 72)
    local activity, ticks = hand % 6, floor(hand / 6)
    if ticks > 100 or (activity == 0) ~= (ticks == 0) then return end
    state.walk, state.emote = gesture % 6 + 1, floor(gesture / 6) % 12 + 1
    if activity > 0 then state.activity, state.remaining = activity, ticks / 50 end
    local object = n[4] * 64 + n[5]
    if object > 2047 then state.carry = object - 2047
    -- Beds never set the seated flag. Preserve their existing numbers when extending the fleet.
    elseif state.sitting and object > 0 and object <= Posture.maxCar then state.car = object
    elseif object > 63 then state.bed = object - 63
    elseif object > 0 then return end
    local lift = n[6] * 64 + n[7]
    if state.climb then
        local top = floor(Plan.sites[state.climb].height * 100 + 0.5)
        if object > 0 or n[8] > 0 or state.floor ~= 0 or state.sitting or (state.wave or 0) > 0 then return end
        if lift > top or (state.grip < 1 and lift ~= 0 and lift ~= top) then return end
    end
    if lift > 0 or state.climb then state.lift = lift / 100 end
    if n[8] > 0 then
        state.ragdoll = true
        if n[8] > 1 then state.impact = (n[8] - 1) / 4 end
    end
    if state.sitting and (state.carry or state.bed)
        or (lift > 0 or state.ragdoll) and (state.sitting or state.bed) then return end
    return state
end

return Posture
