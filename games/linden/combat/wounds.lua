local Acts = require("games.linden.activities")
local Care = require("games.linden.combat.care")
local Hurt = require("games.linden.influence.catalog").hurt
local Needs = require("games.linden.economy.needs")
local Recovery = require("games.linden.economy.recovery")
local Wounds = {flinch = 7, limit = 100, hurt = 30, severe = 60, healing = 0.5}
local min, max = math.min, math.max

-- Whoever lies unconscious, drives, dives or flies is out of reach. So is an immortal administrator.
function Wounds.vulnerable(player)
    local state = player.state
    return player.created and player.economy.rest == 0 and not player.flight and not (player.admin and player.admin.immortal)
        and not state.ragdoll and not state.car and not state.depth
end

function Wounds.speed(player)
    local wounds = player.wounds or 0
    return wounds >= Wounds.severe and 1.55 or wounds >= Wounds.hurt and 3.25 or 7.6
end

-- An injury hides an intoxication, which goes on below it.
function Wounds.visible(player)
    return (player.wounds or 0) >= Wounds.hurt and Hurt.index or nil
end

-- Wounds live as long as the connection. Only the unconsciousness itself is part of the profile.
function Wounds.heal(player)
    if not player.wounds then return end
    local step = Wounds.healing * Care.times(player)
    player.wounds = player.wounds > step and player.wounds - step or nil
    if not player.wounds then player.care = nil end
end

local function collapse(exchange, victim)
    local e = victim.economy
    e.effect, e.remaining, e.risk, e.rest = nil, 0, 0, Needs.recovery
    victim.wounds, victim.state.influence = nil, nil
    Recovery.asleep(exchange, victim)
end

-- A startle ends any gesture, but never lets go of a load or a ladder.
local function flinch(victim)
    local state = victim.state
    if state.carry or state.climb or victim.climbing or state.activity == 3 or state.activity == 4 then return end
    Acts.begin(victim, Wounds.flinch)
end

-- A new injury undoes the treatment, so that a bandage never decides a fight.
function Wounds.inflict(exchange, victim, damage)
    victim.care = nil
    victim.wounds = min(Wounds.limit, max(0, victim.wounds or 0) + damage)
    if victim.wounds >= Wounds.limit then return collapse(exchange, victim) end
    victim.state.influence = Wounds.visible(victim) or victim.state.influence
    flinch(victim)
end

return Wounds
