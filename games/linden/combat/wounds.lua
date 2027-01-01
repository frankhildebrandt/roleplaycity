local Acts = require("games.linden.activities")
local Care = require("games.linden.combat.care")
local Hurt = require("games.linden.influence.catalog").hurt
local Needs = require("games.linden.economy.needs")
local Recovery = require("games.linden.economy.recovery")
-- "healing" counts points per second, "bleeding" and "lasting" seconds.
local Wounds = {flinch = 7, limit = 100, hurt = 30, severe = 60, healing = 0.5, bleeding = 120, lasting = 900}
local min, max = math.min, math.max

-- Whoever lies unconscious, drives, dives or flies is out of reach. So is an immortal administrator.
function Wounds.vulnerable(player)
    local state = player.state
    return player.created and player.economy.rest == 0 and not player.flight and not (player.admin and player.admin.immortal)
        and not state.ragdoll and not state.car and not state.depth
end

-- Painkillers hide one or two levels of an injury. The wound below them stays.
local function pain(player)
    return (player.wounds or 0) - (player.relief and player.relief.levels * (Wounds.severe - Wounds.hurt) or 0)
end

function Wounds.speed(player)
    local wounds = pain(player)
    return wounds >= Wounds.severe and 1.55 or wounds >= Wounds.hurt and 3.25 or 7.6
end

-- An injury hides an intoxication, which goes on below it.
function Wounds.visible(player)
    return pain(player) >= Wounds.hurt and Hurt.index or nil
end

function Wounds.cure(player)
    player.wounds, player.injury, player.remedy, player.relief = nil, nil, nil, nil
end

-- Wounds live as long as the connection. Only the unconsciousness itself is part of the profile. Nothing heals while it
-- bleeds, a bandage and salve each add to the pace, and after a collapse the last part waits for the clinic for a while.
function Wounds.heal(player)
    local wounds, injury = player.wounds, player.injury
    if not wounds then return end
    Care.ease(player)
    local floor, times = 0, 1
    if injury then
        if injury.bleeding then
            injury.bleeding = injury.bleeding > 1 and injury.bleeding - 1 or nil
            return
        end
        if injury.lasting then
            floor = min(wounds, Wounds.hurt)
            injury.lasting = injury.lasting > 1 and injury.lasting - 1 or nil
        end
        if injury.dressed then times = 2 end
    end
    times = times + Care.extra(player)
    player.wounds = max(floor, wounds - times * Wounds.healing)
    if player.wounds <= 0 then Wounds.cure(player) end
end

-- Whoever was knocked out while the clinic was on duty gets up badly hurt.
function Wounds.wake(player)
    local faint = player.faint
    player.faint = nil
    if not (faint and faint.served and faint.cause == "wound") then return Wounds.cure(player) end
    player.injury = player.injury or {}
    player.wounds, player.injury.lasting = Wounds.severe, Wounds.lasting
    player.state.influence = Wounds.visible(player)
end

local function collapse(exchange, victim)
    local e = victim.economy
    e.effect, e.remaining, e.risk, e.rest = nil, 0, 0, Needs.recovery
    victim.wounds, victim.state.influence = nil, nil
    Recovery.asleep(exchange, victim, "wound")
end

-- A startle ends any gesture, but never lets go of a load or a ladder.
local function flinch(victim)
    local state = victim.state
    if state.carry or state.climb or victim.climbing or state.activity == 3 or state.activity == 4 then return end
    Acts.begin(victim, Wounds.flinch)
end

-- Count the wounds by kind for a later examination. Shots and stabs bleed, also through an older bandage.
local function mark(victim, kind)
    local injury = victim.wounds and victim.injury or {}
    victim.injury = injury
    if not kind then return end
    injury[kind] = min(9, (injury[kind] or 0) + 1)
    if kind ~= "blow" then injury.bleeding, injury.dressed = Wounds.bleeding, nil end
end

-- Every new injury wipes off the salve and is stronger than any painkiller.
function Wounds.inflict(exchange, victim, damage, kind)
    victim.remedy, victim.relief = nil, nil
    mark(victim, kind)
    victim.wounds = min(Wounds.limit, max(0, victim.wounds or 0) + damage)
    if victim.wounds >= Wounds.limit then return collapse(exchange, victim) end
    victim.state.influence = Wounds.visible(victim) or victim.state.influence
    flinch(victim)
end

return Wounds
