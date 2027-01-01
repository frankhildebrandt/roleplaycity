local KCPD = require("games.linden.duty.kcpd")
local symbols = require("games.linden.symbols")
local Plan = require("games.linden.walkways.plan")
local Influence = require("games.linden.influence.catalog")
local Crossing = require("games.linden.character.animation.crossing")
local Postures = require("games.linden.postures.catalog")
local Arms = require("games.linden.combat.codec")
local Dance = require("games.linden.gestures.dance")
local Numbers = require("games.linden.aid.litter.numbers")
local Restraint = require("games.linden.police.restraint")
-- Enough for more than fifty cars of each model beside the parked ones. Poses and packets have room up to 4095.
local Posture = {maxCar = 999}
local floor, min = math.floor, math.min

-- Hand actions use fewer than 16 bits. Reserve the high two bits for a ladder and reuse
-- the hand timer for grip strength. Unmounted poses retain their original encoding.
local stride, activities = 65536, 9
assert(101 * activities * 12 * 6 < stride and #Plan.sites <= 3)

-- A watch lasts only 1.85 seconds and is never active during a gesture. Its stamps above that are
-- unreachable and leave room for 84 dances that older clients can still read as a gesture. The first
-- dance keeps the two-second stamp with applause.
local watch, late, applause = 5, 94, 8
local room = (101 - late) * 12
assert(Dance.last - Dance.first + 1 == room)

local function pack(id)
    local index = (id - Dance.first + applause) % room
    return ((100 - floor(index / 12)) * activities + watch) * 12 + index % 12
end

local function unpackDance(activity, ticks, gesture)
    if activity ~= watch or ticks < late then return end
    return Dance.first + ((100 - ticks) * 12 + gesture - applause) % room
end

-- Numbers below the beds tell how a standing person leans over somebody hurt: 1 kneeling, 2 bent over a bed.
local leans = 2

-- A seated person needs neither the numbers of the beds nor of the loads.
local numbers, seats = 4096, 32
assert(Posture.maxCar < numbers)

local function slot(state)
    if state.car then return state.car end
    if state.bed then return state.bed + 63 end
    if state.carry then return state.carry + 2047 end
    if state.tend then return state.tend end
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

-- The pose somebody has changed to on a seat or a bed, but not on a stretcher, takes the place of the preference for sitting down.
local function carried(state)
    return state.sitting and not state.car and "seat" or state.bed and not Numbers.lying(state) and "bed" or nil
end

local function chosen(state)
    local pose = Postures[state.pose]
    return pose and pose.support == carried(state) and state.pose or state.legPose or 1
end

-- A bandage shares the symbol of the effect, whose list stays below this number.
local bandage = 32
assert(#Influence < bandage)

-- Keep the optional effect and weapon offsets stable. A sitting preference occupies the last
-- symbol even on foot, so entering a vehicle never changes the seat number or the preference. Only cuffs and the
-- ankle monitor follow behind it, and only then an unchanged sitting style takes a symbol of its own.
local function tail(state)
    local id, bonds = chosen(state), Restraint.encode(state)
    local pose = id > 1 and symbols[id] or bonds and symbols[0]
    local effect = (state.influence or 0) + (state.dressed and bandage or 0)
    if not (effect > 0 or state.weapon or pose) then return "" end
    local arms = state.weapon and Arms.encode(state) or pose and "00" or ""
    return symbols[effect] .. arms .. (pose or "") .. (bonds and symbols[bonds] or "")
end

function Posture.encode(state)
    local hand = (state.activity or 0) + activities * math.ceil((state.remaining or 0) * 50)
    local code = Dance.is(state.emote) and pack(state.emote) or (state.emote or 1) - 1 + hand * 12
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
    if #data < 9 or #data > 14 or #data == 11 then return end
    local n = {}
    for i = 1, #data do
        n[i] = symbols.index[data:byte(i)]
        if not n[i] then return end
    end
    if not KCPD.read(state, n[9]) then return end
    if n[14] and not Restraint.read(state, n[14]) then return end
    if n[13] and not (n[14] and n[13] == 0) then
        if n[13] < 2 then return end
        if Crossing.styles[n[13]] then state.legPose = n[13] else state.pose = n[13] end
    end
    local unarmed = n[13] and n[11] == 0 and n[12] == 0
    if n[11] and not unarmed and not Arms.read(state, n[11], n[12]) then return end
    if n[10] and not (n[11] and n[10] == 0) then
        local effect = n[10] % bandage
        if n[10] == 0 or effect > 0 and not Influence[effect] then return end
        state.influence, state.dressed = effect > 0 and effect or nil, n[10] >= bandage or nil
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
    local dance = (state.wave or 0) > 0 and unpackDance(activity, ticks, state.emote - 1)
    if dance then
        state.emote = dance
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
    elseif object > 0 then
        if object > leans then return end
        state.tend = object
    end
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
    -- Somebody unconscious can lie on a stretcher, but in no other bed.
    local down = state.ragdoll and not Numbers.lying(state)
    if state.sitting and (state.carry or state.bed)
        or (lift > 0 or down) and (state.sitting or state.bed or state.tend)
        or lift > 0 and state.ragdoll and state.bed
        or state.pose and chosen(state) ~= state.pose then return end
    return state
end

return Posture
