-- Eating, drinking and smoking take time. The server sets the beginning, the duration and the end, and only the end uses
-- the article up. Whoever breaks off before keeps it.
local Carried = require("games.linden.economy.carried")
local Combat = require("games.linden.combat")
local Emotes = require("games.linden.character.animation.emotes")
local Luggage = require("games.linden.economy.luggage")
local kinds = require("games.linden.consume.kinds")
local Consume = {jog = 3.5}

-- The economy asks this module, so it can only be loaded later.
local function service()
    return require("games.linden.economy.service")
end

local function holds(player, side, id)
    local thing = player.economy.worn.slots[Luggage.places[side]]
    return thing ~= nil and thing.id == id
end

-- Whether a hand holds nothing but the article itself. The phone is always in the right one.
local function free(player, side, id)
    local device = player.state.device
    if device == 2 or device and side == "right" then return false end
    return holds(player, side, id) or not player.economy.worn.slots[Luggage.places[side]]
end

local function able(player, meal)
    if kinds(meal.id).kind.both then return free(player, "left", meal.id) and free(player, "right", meal.id) end
    return free(player, meal.side, meal.id)
end

-- The hand that already holds the article, otherwise the right one before the left one.
local function choose(player, id)
    local first = holds(player, "left", id) and not holds(player, "right", id) and "left" or "right"
    for _, side in ipairs({first, first == "left" and "right" or "left"}) do
        if able(player, {id = id, side = side}) then return side end
    end
end

-- Passengers can eat, the driver cannot.
local function hindered(player)
    local s = player.state
    local pole = (s.wave or 0) > 0 and (Emotes[s.emote or 1] or {}).pole
    return s.carry or s.bed or s.ragdoll or s.climb or s.lift or s.tend or s.cuffs or s.depth or s.weapon or s.activity or pole
        or player.flight or player.climbing or player.care or player.economy.rest > 0
        or s.car and (s.seat or 1) == 1 or not s.car and player.speed > Consume.jog
end

local function finish(player)
    local s = player.state
    player.meal, s.consume, s.consumeLeft, s.consumeAge = nil, nil, nil, nil
end

-- Break off without using anything up.
function Consume.stop(exchange, player, reason)
    if not player.meal then return false end
    finish(player)
    exchange.send(player.id, "econ meal " .. (reason or "stopped"))
    return true
end

-- Begin with the article at a place, or break off if it is already on its way to the mouth. Returns the result for the
-- request. "confirmed" accepts a second effect.
function Consume.begin(player, id, bag, slot, confirmed)
    local meal = player.meal
    if meal then
        if meal.id ~= id then return "eating" end
        finish(player)
        return "stopped"
    end
    local side = choose(player, id)
    if not side then return "hands" end
    Combat.holster(player)
    player.meal = {id = id, side = side, key = bag.key, slot = slot, confirmed = confirmed, elapsed = 0,
                   economy = player.economy, count = Carried.count(player.economy, id)}
    local s = player.state
    s.consume, s.consumeLeft, s.consumeAge = id, side == "left" or nil, 0
    return "started"
end

-- Nobody can sell, drop or hand over the article on its way to the mouth.
local function gone(player, meal)
    if meal.economy == player.economy then return false end
    meal.economy = player.economy
    return Carried.count(player.economy, meal.id) < meal.count
end

-- The chosen piece, or another one of the same kind if it has been moved.
function Consume.place(e, meal)
    local bag = Carried.container(e, meal.key)
    local thing = bag and bag.slots[meal.slot]
    if thing and thing.id == meal.id then return {bag = bag, slot = meal.slot} end
    return Carried.find(e, meal.id)
end

function Consume.step(exchange, player, dt)
    local meal = player.meal
    if not meal then return end
    if gone(player, meal) then return Consume.stop(exchange, player, "missing") end
    if hindered(player) or not able(player, meal) then return Consume.stop(exchange, player) end
    meal.elapsed = meal.elapsed + dt
    if meal.elapsed < kinds(meal.id).seconds then
        player.state.consumeAge = math.floor(meal.elapsed)
        return
    end
    finish(player)
    service().swallow(exchange, player, meal)
end

return Consume
