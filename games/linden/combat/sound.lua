local Breach = require("games.linden.doors.breach")
local Combat = require("games.linden.combat")
local Weapons = require("games.linden.combat.weapons")
local Wounds = require("games.linden.combat.wounds")
local earshot, nearby, early = 84, 22, 0.10
local pitch = {knife = 1.35, bat = 0.92, crowbar = 1.0}

-- A new attack or blow starts the countdown again. An actor who has just come into view is only noted.
local function fresh(track, state)
    local known, activity, left = track.known, state.activity, state.remaining or 0
    local again = known and activity and (activity ~= track.activity or left > track.remaining + 0.05)
    track.known, track.activity, track.remaining = true, activity, left
    return again and activity
end

local function attack(bus, actor, track, world)
    local weapon = Weapons[actor.state.weapon]
    if not weapon then return end
    if weapon.range then return bus.bank:play("action", "shot", bus:locate(actor, earshot)) end
    track.swing = {at = bus.now + math.max(0, weapon.strike[2] - early), pitch = pitch[weapon.id]}
    track.door = world and Breach.at(world, actor)
end

local function listen(bus, actor, track, world)
    local state = actor.state
    local activity, fallen = fresh(track, state), track.down == false and state.ragdoll
    local gain, pan = bus:locate(actor, nearby)
    if activity == Combat.strike then attack(bus, actor, track, world) end
    if activity == Wounds.flinch or fallen then
        bus.bank:play("action", "blow", 0.85 * gain, pan, fallen and 0.72 or 1)
    end
    track.down = state.ragdoll or false
    if track.swing and bus.now >= track.swing.at then
        bus.bank:play("action", "swing", 0.62 * gain, pan, track.swing.pitch)
        track.swing = nil
        if track.door then track.thud = bus.now + early end
    end
    if track.thud and bus.now >= track.thud then
        bus.bank:play("action", "blow", gain, pan, 0.55)
        track.thud, track.door = nil, nil
    end
end

-- Follow the replicated state: a swing just before it lands, a shot far away, and a thud for a blow, a fall or a crowbar
-- at a locked door.
return function(bus, actors, world)
    for id in pairs(bus.fighters) do
        if not actors[id] then bus.fighters[id] = nil end
    end
    for id, actor in pairs(actors) do
        local track = bus.fighters[id]
        if not track or track.actor ~= actor then
            track = {actor = actor}
            bus.fighters[id] = track
        end
        listen(bus, actor, track, world)
    end
end
