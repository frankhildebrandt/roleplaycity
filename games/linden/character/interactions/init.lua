local Climb = require("games.linden.character.interactions.climb")
local Climbing = require("games.linden.climbing")
local Door = require("games.linden.character.interactions.door")
local Lift = require("games.linden.character.interactions.lift")
local watch = require("games.linden.character.interactions.watch")
local flinch = require("games.linden.combat.flinch")
-- Number six is an attack, whose length depends on the weapon.
local Interactions = {duration = {0.90, 0.90, 1.50, 1.50, 1.85, [7] = 0.45,
                                 [Climbing.activity] = Climbing.duration}, handle = Door.handle}
Interactions.__index = Interactions
local tick = 1 / 50
local watches = {[2] = true, [7] = true, [9] = true, [13] = true}

-- Prefer the left wrist unless only the right one has a watch.
function Interactions.new(pose, look)
    local wrist = watches[look.wristR] and not watches[look.wristL] and 1 or -1
    return setmetatable({pose = pose, wrist = wrist}, Interactions)
end

-- Snapshots round up to the nearest 20 ms. Run continuously between them and catch up after braking.
local function advance(self, player, time, length)
    local id, left = player.state.activity, player.state.remaining
    local t = math.max(0, length - left)
    if self.id == id and left <= self.left and time >= self.time then
        local elapsed = self.elapsed + (time - self.time)
        if t < elapsed + tick then t = elapsed end
    else
        self.arm, self.stopped = nil, nil
    end
    self.id, self.left, self.time, self.elapsed = id, left, time, t
    if t >= length then return end
    if id >= 3 and id <= 5 and player.speed > 0.25 then self.stopped = time end
    if self.stopped then t = math.min(t, 1.5 * (time - self.stopped)) end
    return t
end

-- Supply the carry weight before the base pose, even for a late join.
function Interactions:prepare(player, time, motion)
    local state = player.state
    local id, left = state.activity, state.remaining
    local length = Interactions.duration[id]
    self.prepared, self.phase = time, nil
    if self.id == 3 or self.id == 4 then motion.carry = nil end
    if not length or not left or left <= 0 or left >= length + tick or state.sitting or state.device
        or state.bed or state.car or state.ragdoll or (state.wave or 0) > 0 or id ~= Climbing.activity and (state.lift or 0) > 0
        or (id ~= 3 and id ~= 4 and state.carry) then
        self.id, self.arm = nil, nil
        return
    end
    local t = advance(self, player, time, length)
    if not t then return end
    if id == 3 or id == 4 then motion.carry = Lift.carry(id == 3, t) end
    if t > 0 then self.phase = t end
end

-- Layer the interaction over the fresh gait and expression without moving the player.
function Interactions:apply(player, time, motion, layer)
    if self.prepared ~= time then self:prepare(player, time, motion) end
    self.prepared = nil
    local id, t = self.id, self.phase
    if not t then return end
    if id <= 2 then
        self.arm = self.arm or Door.begin(layer, player, id == 1 and -1 or 1, motion.body)
        Door.apply(self.pose, motion, t, self.arm)
    elseif id <= 4 then
        Lift.apply(self.pose, motion, id == 3, t)
    elseif id == 5 then
        watch(self.pose, motion, self.wrist, t)
    elseif id == Climbing.activity then
        self.arm = self.arm or Climb.begin(layer, player, motion)
        Climb.apply(self.pose, motion, t, self.arm)
    else
        flinch(self.pose, t)
    end
end

return Interactions
