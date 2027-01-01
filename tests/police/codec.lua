-- Cuffs and the ankle monitor survive the trip over the network together with everything that shares their place.
local Catalog = require("games.linden.postures.catalog")
local Crossing = require("games.linden.character.animation.crossing")
local Dance = require("games.linden.gestures.dance")
local Identity = require("games.linden.character.identity")
local Influence = require("games.linden.influence.catalog")
local Posture = require("games.linden.posture")
local State = require("games.linden.state")
local Weapons = require("games.linden.combat.weapons")
local look = Identity.initial("Mira")
local keys = {"cuffs", "monitor", "legPose", "pose", "weapon", "influence", "car", "seat", "bed", "carry", "sitting",
    "activity", "ragdoll", "holstered", "floor", "device"}

local function trip(extra)
    local state = {floor = 0, mode = 2, wave = 0, sitting = false, look = look, walk = 1, emote = 1}
    for key, value in pairs(extra) do state[key] = value end
    local code = State.encode(state)
    local copy = assert(State.decode(code), code)
    for _, key in ipairs(keys) do assert(copy[key] == state[key], key .. " in " .. code) end
    assert((copy.walk or 1) == state.walk and (copy.emote or 1) == state.emote, code)
    for place, id in pairs(state.gear or {}) do assert(copy.gear[place] == id, place) end
    assert((copy.gear ~= nil) == (state.gear ~= nil) and State.encode(copy) == code)
    return code
end

local function join(...)
    local all = {}
    for _, part in ipairs({...}) do for key, value in pairs(part) do all[key] = value end end
    return all
end

-- What the body does: each way of standing, sitting, lying, dancing, riding, carrying and falling.
local bodies = {{}, {ragdoll = true}, {device = 1}, {activity = 1, remaining = 0.5}, {carry = 1}, {carry = 2048}, {floor = 3}, {walk = 6}}
for id in pairs(Crossing.styles) do
    if id > 1 then
        bodies[#bodies + 1] = {legPose = id}
        bodies[#bodies + 1] = {legPose = id, sitting = true}
        bodies[#bodies + 1] = {legPose = id, sitting = true, car = 127, seat = 4}
        bodies[#bodies + 1] = {legPose = id, bed = 1}
    end
end
for id, pose in pairs(Catalog) do
    bodies[#bodies + 1] = pose.support == "seat" and {sitting = true, pose = id} or {bed = 1984, pose = id}
end
for id = 1, Dance.last do bodies[#bodies + 1] = {emote = id, wave = 1.5} end
bodies[#bodies + 1] = {sitting = true, car = 1}

local extras = {{}, {gear = {left = "suitcase", hip = "holster"}, holstered = "pistol"}, {gear = {back = "pack", right = "coffee"}}}
for id = 1, #Influence do extras[#extras + 1] = {influence = id} end
for id = 1, #Weapons do extras[#extras + 1] = {weapon = id, influence = id % 2 == 0 and 1 or nil} end
extras[#extras + 1] = {weapon = 4, influence = 2, gear = {back = "pack", hip = "holster"}}

local count = 0
for cuffs = 0, 2 do
    for monitor = 0, 2 do
        local bonds = {cuffs = cuffs > 0 and cuffs or nil, monitor = monitor > 0 and monitor or nil}
        for _, body in ipairs(bodies) do
            for _, extra in ipairs(extras) do
                trip(join(body, extra, bonds))
                count = count + 1
            end
        end
    end
end

-- Free people send exactly what they sent before.
assert(#trip({}) == 3 + #look)
local bound = trip({cuffs = 1})
assert(not State.decode(bound:sub(1, -2) .. "0") and not State.decode(bound:sub(1, -2) .. "9"))

-- The medics come later. Their bandage adds 32 to the tenth symbol, a stretcher lies as a bed from 1901 on and is pushed as
-- a load from 2001 on. Nothing of today reaches into these numbers, and the numbers of the stretcher already pass.
assert(#Influence < 32)
assert(#trip({bed = 1984, cuffs = 2, monitor = 2}) == #trip({carry = 2048, cuffs = 2, monitor = 2}))
local state = {look = look, wave = 0, sitting = false, floor = 0, influence = 1, cuffs = 2}
assert(Posture.encode(state):sub(11, 11) == "1" and not Posture.read({wave = 0}, Posture.encode(state):sub(2, 10) .. "X" .. Posture.encode(state):sub(12)))
print(("PASS police codec | %d combinations"):format(count))
