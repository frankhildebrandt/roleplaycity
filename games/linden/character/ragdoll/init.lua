local Cuffs = require("games.linden.character.ragdoll.cuffs")
local Display = require("games.linden.character.ragdoll.display")
local Skeleton = require("games.linden.character.ragdoll.skeleton")
local Solver = require("games.linden.character.ragdoll.solver")
local Litter = require("games.linden.aid.litter.numbers")
local Ragdoll = {}
Ragdoll.__index = Ragdoll

-- Allocate the physical bodies only when the actor actually falls.
function Ragdoll.new(pose, look)
    return setmetatable({pose = pose, look = look}, Ragdoll)
end

-- Inherit the displayed pose after an interrupted rise. Resolve any overlap from
-- the starting gait once, before the solver turns position changes into velocity.
function Ragdoll:fall(player, time, motion, layer)
    if self.recovery then
        local last = self.recovery
        motion.x, motion.z, motion.yaw = last.x, last.z, last.yaw
        motion.offset = last.y - motion.ground
    end
    self.rig = Skeleton.new(self.pose, self.look, motion)
    Cuffs.follow(self.rig, motion.arms.shackled, math.huge)
    Solver.start(self.rig, player, layer, motion.ground)
    self.time, self.recovery = time, nil
    local rig = self.rig
    Display.apply(rig, motion, 0)
    for _, b in ipairs(rig) do
        b.x, b.y, b.z = b.x + rig.shiftX, b.y + rig.lift, b.z + rig.shiftZ
    end
end

-- A very short stumble only needs a small correction back to the authored gait.
function Ragdoll:rise(time, motion)
    local rig = self.rig
    if not self.recovery then
        local drop = motion.ground + rig[1].cy - rig[1].y
        rig.fold = math.max(0, math.min(1, drop/(0.58*rig.scale)))
        self.recovery = {start = time, duration = 0.26 + 0.76*rig.fold}
    end
    local last = self.recovery
    local rise = (time - last.start) / last.duration
    Display.apply(rig, motion, rise)
    last.x, last.y, last.z, last.yaw = motion.x, motion.ground + motion.offset, motion.z, motion.yaw
    if rise >= 1 then self.rig, self.recovery = nil, nil end
end

-- Hand every joint back at once, because somebody lifted this person onto a stretcher.
function Ragdoll:release(motion)
    if self.rig then Display.apply(self.rig, motion, 1) end
    self.rig, self.recovery = nil, nil
end

-- Called after Motion has authored the frame, including the interpolated ground height.
function Ragdoll:apply(player, time, motion, layer)
    if Litter.lying(player.state) then
        self:release(motion)
    elseif player.state.ragdoll then
        if not self.rig or self.recovery then return self:fall(player, time, motion, layer) end
        Cuffs.follow(self.rig, motion.arms.shackled, time - self.time)
        Solver.advance(self.rig, time - self.time, layer)
        self.time = time
        Display.apply(self.rig, motion, 0)
    elseif self.rig then
        self:rise(time, motion)
    end
end

return Ragdoll
