local KCPD = require("games.linden.duty.kcpd")
local symbols = require("games.linden.symbols")
local Plan = require("games.linden.walkways.plan")
local Influence = require("games.linden.influence.catalog")
local Crossing = require("games.linden.character.animation.crossing")
local Arms = require("games.linden.combat.codec")
local Dance = require("games.linden.gestures.dance")
-- Enough for more than fifty cars of each model beside the parked ones. Poses and packets have room up to 4095.
local Posture = {maxCar = 999}
local floor, min = math.floor, math.min

-- Hand actions use fewer than 16 bits. Reserve the high two bits for a ladder and reuse
-- the hand timer for grip strength. Unmounted poses retain their original encoding.
local stride, activities = 65536, 9
assert(101 * activities * 12 * 6 < stride and #Plan.sites <= 3)

-- A watch lasts only 1.85 seconds and is never active during a gesture. Use its unreachable
-- two-second stamp with applause so older clients can still read the entire snapshot.
local dance = (100 * activities + 5) * 12 + 8

-- A seated person needs neither the numbers of the beds nor of the loads.
local numbers, seats = 4096, 32
assert(Posture.maxCar < numbers)

local function slot(state)
    if state.car then return state.car end
    if state.bed then return state.bed + 63 end
    if state.carry then return state.carry + 2047 end
    return 0
end

-- Nobody rises from the ground in a car, so the height tells the seat behind the wheel there.
local function height(state)
    if state.car then return (state.seat or 1) - 1 end
    return min(numbers - 1, floor((state.lift or 0) * 100 + 0.5))
end

local function pair(x)
    return symbols[floor(x / 64)] .. symbols[x % 64]
end

-- Keep the optional effect and weapon offsets stable. A sitting preference occupies the last
-- symbol even on foot, so entering a vehicle never changes the seat number or the preference.
local function tail(state)
    local pose = (state.legPose or 1) > 1 and symbols[state.legPose]
    if not (state.influence or state.weapon or pose) then return "" end
    local arms = state.weapon and Arms.encode(state) or pose and "00" or ""
    return symbols[state.influence or 0] .. arms .. (pose or "")
end

function Posture.encode(state)
    local hand = (state.activity or 0) + activities * math.ceil((state.remaining or 0) * 50)
    local code = state.emote == Dance.id and dance or (state.emote or 1) - 1 + hand * 12
    local gesture = code * 6 + (state.walk or 1) - 1
    if state.climb then
        gesture = state.climb * stride + floor(state.grip * 100 + 0.5) * 6 + (state.walk or 1) - 1
    end
    local object = slot(state)
    local lift = height(state)
    local fall = state.ragdoll and min(63, 1 + floor((state.impact or 0) * 4 + 0.5)) or 0
    local extra = tail(state)
    if gesture + object + lift + fall == 0 and not state.duty and extra == "" then return "" end
    return ":" .. symbols[floor(gesture / 4096)] .. pair(gesture % 4096)
        .. pair(object) .. pair(lift) .. symbols[fall] .. symbols[KCPD.pack(state)]
        .. extra
end

function Posture.read(state, data)
    if #data ~= 9 and #data ~= 10 and #data ~= 12 and #data ~= 13 then return end
    local n = {}
    for i = 1, #data do
        n[i] = symbols.index[data:byte(i)]
        if not n[i] then return end
    end
    if not KCPD.read(state, n[9]) then return end
    if n[13] then
        if n[13] < 2 or not Crossing.styles[n[13]] then return end
        state.legPose = n[13]
    end
    local unarmed = n[13] and n[11] == 0 and n[12] == 0
    if n[11] and not unarmed and not Arms.read(state, n[11], n[12]) then return end
    if n[10] and not (n[11] and n[10] == 0) then
        if not Influence[n[10]] then return end
        state.influence = n[10]
    end
    local gesture = n[1] * 4096 + n[2] * 64 + n[3]
    if gesture >= stride then
        state.climb = floor(gesture / stride)
        state.grip = floor(gesture % stride / 6) / 100
        if not Plan.sites[state.climb] or state.grip > 1 then return end
        gesture = gesture % stride % 6
    end
    local hand = floor(gesture / 72)
    local activity, ticks = hand % activities, floor(hand / activities)
    if ticks > 100 or (activity == 0) ~= (ticks == 0) then return end
    state.walk, state.emote = gesture % 6 + 1, floor(gesture / 6) % 12 + 1
    if floor(gesture / 6) == dance and (state.wave or 0) > 0 then
        state.emote = Dance.id
    elseif activity > 0 then
        state.activity, state.remaining = activity, ticks / 50
    end
    local object, lift = n[4] * 64 + n[5], n[6] * 64 + n[7]
    -- Beds never set the seated flag. Preserve their existing numbers when extending the fleet.
    if state.sitting and object > 0 then
        if object > Posture.maxCar or lift >= seats then return end
        state.car, state.seat, lift = object, lift > 0 and lift + 1 or nil, 0
    elseif object > 2047 then state.carry = object - 2047
    elseif object > 63 then state.bed = object - 63
    elseif object > 0 then return end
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
