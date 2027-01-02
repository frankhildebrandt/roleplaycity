-- Cuffs, ties, the ankle monitor and a bandage survive the trip over the network together with everything that shares their place.
local Catalog = require("games.linden.postures.catalog")
local Crossing = require("games.linden.character.animation.crossing")
local Dance = require("games.linden.gestures.dance")
local Identity = require("games.linden.character.identity")
local Influence = require("games.linden.influence.catalog")
local Numbers = require("games.linden.aid.litter.numbers")
local Mend = require("games.linden.mend")
local Posture = require("games.linden.posture")
local State = require("games.linden.state")
local symbols = require("games.linden.symbols")
local Weapons = require("games.linden.combat.weapons")
local look = Identity.initial("Mira")
local keys = {"cuffs", "tie", "monitor", "legPose", "pose", "weapon", "influence", "car", "seat", "bed", "carry", "sitting",
    "activity", "ragdoll", "holstered", "floor", "device", "dressed", "tend"}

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
local bodies = {{}, {ragdoll = true}, {device = 1}, {activity = 1, remaining = 0.5}, {carry = 1}, {carry = Numbers.loads}, {floor = 3},
    {walk = 6}, {tend = 1}, {tend = 2}}
for id in pairs(Crossing.styles) do
    if id > 1 then
        bodies[#bodies + 1] = {legPose = id}
        bodies[#bodies + 1] = {legPose = id, sitting = true}
        bodies[#bodies + 1] = {legPose = id, sitting = true, car = 127, seat = 4}
        bodies[#bodies + 1] = {legPose = id, bed = 1}
    end
end
for id, pose in pairs(Catalog) do
    bodies[#bodies + 1] = pose.support == "seat" and {sitting = true, pose = id} or {bed = Numbers.beds, pose = id}
end
-- The first and the last stretcher: pushed, and with somebody awake or unconscious on it.
for _, id in ipairs({1, Numbers.most}) do
    for _, body in ipairs({{carry = Numbers.loads + id}, {bed = Numbers.beds + id}, {bed = Numbers.beds + id, ragdoll = true}}) do
        bodies[#bodies + 1] = body
    end
end
for id = 1, 255 do bodies[#bodies + 1] = {emote = id, wave = 1.5} end
bodies[#bodies + 1] = {sitting = true, car = 1}

local extras = {{}, {gear = {left = "suitcase", hip = "holster"}, holstered = "pistol"}, {gear = {back = "pack", right = "coffee"}}}
for id = 1, #Influence do extras[#extras + 1] = {influence = id} end
for id = 1, #Weapons do extras[#extras + 1] = {weapon = id, influence = id % 2 == 0 and 1 or nil} end
extras[#extras + 1] = {weapon = 4, influence = 2, gear = {back = "pack", hip = "holster"}}

local count = 0
-- Free hands, both ways to wear cuffs, a cable tie and a rope.
for _, hands in ipairs({{}, {cuffs = 1}, {cuffs = 2}, {cuffs = 2, tie = 1}, {cuffs = 2, tie = 2}}) do
    for monitor = 0, 2 do
        local bonds = join(hands, {monitor = monitor > 0 and monitor or nil})
        for _, body in ipairs(bodies) do
            for _, extra in ipairs(extras) do
                trip(join(body, extra, bonds))
                trip(join(body, extra, bonds, {dressed = true}))
                count = count + 2
            end
        end
        -- Every car there can be, and the numbers of the stretchers stay far away from them.
        for car = 1, Posture.maxCar do
            trip(join({sitting = true, car = car, seat = car % 4 > 0 and car % 4 + 1 or nil, dressed = car % 2 == 0 or nil}, bonds))
            count = count + 1
        end
    end
end

-- Free people send exactly what they sent before.
assert(#trip({}) == 3 + #look)
local bound = trip({cuffs = 1})
for id = 0, #symbols do
    local hands, tie = id % 3, math.floor(id / 9)
    local known = id > 0 and tie < 3 and (tie == 0 or hands > 0)
    assert((State.decode(bound:sub(1, -2) .. symbols[id]) ~= nil) == known, "Symbol " .. id)
end
-- A tie that lost its cuffs goes alone. Everything else of the person stays.
local lost
local mended = State.decode(Mend(State, {floor = 0, mode = 2, wave = 0, sitting = false, look = look, tie = 1, monitor = 1}, nil,
    function(field) lost = field end))
assert(lost == "cuffs" and not mended.tie and mended.monitor == 1)

-- An effect nobody knows breaks the message, with or without a bandage.
local code = Posture.encode({look = look, wave = 0, sitting = false, floor = 0, influence = 1, cuffs = 2})
for _, effect in ipairs({#Influence + 1, 32 + #Influence + 1}) do
    assert(not Posture.read({wave = 0}, code:sub(2, 10) .. symbols[effect] .. code:sub(12)))
end
print(("PASS police codec | %d combinations"):format(count))
