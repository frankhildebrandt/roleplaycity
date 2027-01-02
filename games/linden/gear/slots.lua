-- Decides which things a figure can show in its current position. Everything else stays in the inventory unseen.
local Bags = require("games.linden.gear.bags")
local Climbing = require("games.linden.climbing")
local Goods = require("games.linden.gear.goods")
local Servings = require("games.linden.consume.servings")
local Slots = {}

-- Positions in which neither a bag on the back nor one in the hand finds room.
local function stowed(state)
    return state.car or state.climb or state.bed or state.ragdoll or state.activity == Climbing.activity
end

-- What a handover shows and the hand that holds it. The giver has it until the hands meet, then the other one.
local function passed(state)
    if not state.pass then return end
    local holds = (state.pass == 2) == (state.passed == true)
    return holds and (state.passGood or "bundle") or nil, state.passLeft and "left" or "right"
end

-- A bag that somebody takes off to hand it over is not worn at the same time.
local function handed(state, id)
    local good, side = passed(state)
    return good ~= nil and good == id and state.gear[side] ~= id
end

-- A backrest, a diving tank or a mattress takes the place of the pack. The holster only makes way for lying down.
function Slots.worn(state)
    local gear = state.gear
    if not gear or stowed(state) or state.depth then return nil, nil end
    local back, hip = not (state.sitting or state.tank) and gear.back or nil, gear.hip
    return not handed(state, back) and back or nil, not handed(state, hip) and hip or nil
end

-- Devices, crates, weapons, cuffs and somebody who is being treated need the hand first, and so does a pole, which counts as
-- "raised". Bags that hang below the knee and long weapons have no room on a chair. What somebody eats or drinks replaces
-- the article in that hand, and so does a handover.
function Slots.held(state, side, raised)
    local good, hand = passed(state)
    if hand == side then return good end
    local serving = state.consume and Servings.held(state, side)
    if serving then return serving end
    local gear = state.gear
    local id = gear and gear[side]
    if not id or stowed(state) or state.depth or state.carry or state.tend or state.cuffs then return end
    if state.sitting and (Bags[id] or Goods(id).long) then return end
    if state.device == 2 or side == "right" and (state.device or state.weapon) or raised then return end
    return id
end

return Slots
