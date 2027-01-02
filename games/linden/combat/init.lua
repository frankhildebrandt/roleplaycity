local Carried = require("games.linden.economy.carried")
local Codec = require("games.linden.combat.codec")
local Slots = require("games.linden.economy.slots")
local Target = require("games.linden.combat.target")
local Weapons = require("games.linden.combat.weapons")
local Wounds = require("games.linden.combat.wounds")
local Combat = {strike = 6, patience = 1}
local max, min, pi = math.max, math.min, math.pi

-- Look for the weapon and for free hands again only after something has changed hands.
local function held(player, weapon)
    local e = player.economy
    if player.armedWith ~= e or player.armed ~= weapon then
        player.armedWith, player.armed = e, weapon
        player.held = Carried.find(e, weapon.id) and Carried.free(e, weapon.id)
    end
    return player.held
end

-- Both hands and a firm stand are needed. Attacks and flinching do not take the weapon away.
local function ready(player)
    local s = player.state
    return player.created and player.economy.rest == 0 and not player.flight and not player.call
        and not (s.car or s.carry or s.bed or s.sitting or s.ragdoll or s.climb or s.depth or s.device or s.tend or s.cuffs)
end

local function lower(player)
    player.state.aim, player.facing, player.aimed = nil, nil, nil
end

function Combat.holster(player)
    lower(player)
    player.state.weapon, player.attack = nil, nil
end

-- Take a weapon from the bag into the hand or put it away again. Return nothing for any other article.
function Combat.toggle(player, id)
    local weapon = Weapons[id]
    if not weapon then return end
    if not Carried.find(player.economy, id) then return "missing" end
    if not ready(player) then return "busy" end
    if not Carried.free(player.economy, id) then return "hands" end
    local drawn = player.state.weapon ~= weapon.index
    Combat.holster(player)
    if drawn then player.state.weapon, player.armed = weapon.index, nil end
    return drawn and "drawn" or "holstered"
end

-- Find the key of the next weapon on the quick bar behind the drawn one, or of the first one with empty hands.
function Combat.following(player)
    local e, drawn = player.economy, player.state.weapon
    local passed = not drawn
    for key = 1, Slots.keys do
        local weapon = Weapons[e.quick[key]]
        if passed and weapon and Carried.find(e, weapon.id) then return key end
        passed = passed or weapon ~= nil and weapon.index == drawn
    end
end

-- Put the weapon away that is in the hand.
function Combat.sheathe(player)
    local weapon = Weapons[player.state.weapon]
    if not weapon then return "unarmed" end
    return Combat.toggle(player, weapon.id)
end

local function angle(text, limit)
    local value = tonumber(text)
    return value and math.abs(value) <= limit and value / 1000 or nil
end

-- A client that falls silent, for example behind another window, lowers the weapon by itself.
local function aim(sim, player, yaw, pitch)
    player.state.aim = max(-Codec.steepest, min(Codec.steepest, pitch))
    player.facing, player.aimed = yaw, sim.tick
end

-- Remember the whole attack. A blow lands later, a shot at once, and neither can be hurried by another gesture.
local function attack(sim, player, weapon, sight)
    if player.attack or player.state.activity or player.state.lift then return end
    local length, impact, pause = unpack(weapon.strike)
    player.attack = {weapon = weapon, sight = sight, impact = impact, left = length + pause}
    player.facing, player.yaw = sight.yaw, sight.yaw
    player.state.activity, player.state.remaining = Combat.strike, length
    player.state.wave, player.state.emote = 0, nil
end

function Combat.receive(exchange, player, data)
    local weapon = Weapons[player.state.weapon]
    if not weapon or not ready(player) then return end
    if data == "lower" then return lower(player) end
    local verb, yaw, pitch, rest = data:match("^(%a+) (%-?%d%d?%d?%d?) (%-?%d%d?%d?%d?)(.*)$")
    yaw, pitch = angle(yaw, 3142), angle(pitch, 1000)
    if not yaw or not pitch then return end
    if verb == "aim" and rest == "" then return aim(exchange.sim, player, yaw, pitch) end
    local side, rise = rest:match("^ (%d%d?) (%d%d%d)$")
    side, rise = tonumber(side), tonumber(rise)
    if verb ~= "strike" or not side or side > 60 or rise > 210 then return end
    if weapon.range and not player.state.aim then return end
    attack(exchange.sim, player, weapon, {yaw = yaw, pitch = pitch, side = side / 100, rise = rise / 100})
end

local function land(exchange, player, now)
    local weapon = now.weapon
    now.landed = true
    local victim
    if weapon.range then
        exchange.police:shot(player, weapon)
        victim = Target.shot(exchange.sim, player, weapon.range, now.sight)
    else
        victim = Target.melee(exchange.sim, player, weapon.reach)
    end
    if victim then
        exchange.police.traces:blood(victim)
        exchange.reports:attack(player, victim, weapon)
        Wounds.inflict(exchange, victim, weapon.damage, weapon.wound)
    end
end

-- A blow to the attacker stops an attack that has not landed yet.
local function advance(exchange, player, dt)
    local now = player.attack
    if player.state.activity == Wounds.flinch then now.landed = true end
    now.impact, now.left = now.impact - dt, now.left - dt
    if now.impact <= 0 and not now.landed then land(exchange, player, now) end
    if now.left <= 0 then
        player.attack = nil
        if not player.state.aim then player.facing = nil end
    end
end

-- Turn the body towards the aim within a few ticks, standing or walking.
local function face(player, dt)
    local gap = (player.facing - player.yaw + pi) % (2 * pi) - pi
    local step = 14 * dt
    player.yaw = (player.yaw + max(-step, min(step, gap)) + pi) % (2 * pi) - pi
end

function Combat.step(exchange, player, dt)
    local weapon = Weapons[player.state.weapon]
    if not weapon then return end
    if not ready(player) or not held(player, weapon) then return Combat.holster(player) end
    if player.aimed and exchange.sim.tick - player.aimed > 60 * Combat.patience then lower(player) end
    if player.attack then advance(exchange, player, dt) end
    if player.facing then face(player, dt) end
end

-- The fastest pace a raised weapon and the wounds of its owner allow.
function Combat.pace(player)
    local weapon = (player.state.aim or player.attack) and Weapons[player.state.weapon]
    return min(Wounds.speed(player), weapon and weapon.pace or 7.6)
end

return Combat
