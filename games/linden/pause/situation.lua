local Dance = require("games.linden.gestures.dance")
local Hurt = require("games.linden.influence.catalog").hurt
local Wounds = require("games.linden.combat.wounds")
-- What happens to the figure while its player reads the menu.
local Situation = {}
Situation.__index = Situation
local leeway = 2.5

local function alarms(state)
    return {fallen = state.ragdoll == true, struck = state.activity == Wounds.flinch, hurt = state.influence == Hurt.index,
            cuffed = state.cuffs ~= nil}
end

function Situation.new(me)
    return setmetatable({x = me.x, z = me.z, car = me.state.car, alarms = alarms(me.state)}, Situation)
end

-- Whether the player is needed: a blow, a fall, cuffs, a place in another car, or somebody who leads the figure away.
-- A dancer on the way to a partner travels by choice.
function Situation:urgent(me)
    local before, now = self.alarms, alarms(me.state)
    self.alarms = now
    for name, raised in pairs(now) do if raised and not before[name] then return true end end
    if me.state.car ~= self.car then return true end
    return not me.state.car and not Dance.current(me.state) and (me.x - self.x)^2 + (me.z - self.z)^2 > leeway^2
end

-- Whether the figure keeps still enough for a portrait. In a moving car everybody keeps the road in sight.
function Situation.calm(world, me)
    local car = me.state.car and world.vehicles and world.vehicles.list[me.state.car]
    return not me.boarding and not (car and (car.speed ~= 0 or car.tumbling))
end

return Situation
