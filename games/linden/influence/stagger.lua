local swing = require("games.linden.influence").swing
local Stagger = {}
Stagger.__index = Stagger
local min, max, tau = math.min, math.max, 2 * math.pi

function Stagger.new()
    return setmetatable({free = 0, weight = 0, x = 0, z = 0}, Stagger)
end

-- Seats, beds, vehicles, loads, devices, gestures and interactions keep their own exact pose.
local function free(player)
    local s = player.state
    return not (s.sitting or s.bed or s.car or s.climb or s.ragdoll or s.carry or s.device)
           and (s.wave or 0) <= 0 and (s.remaining or 0) <= 0 and (player.lift or s.lift or 0) < 0.03
end

-- Let the body stray from its path. The bends follow the distance covered, so a standing figure keeps its place and
-- the feet land below the body. It never leaves the server's position by more than ten centimetres.
function Stagger:update(player, dt)
    local influence = player.influence
    if not influence then
        self.free, self.weight, self.x, self.z = 0, 0, 0, 0
        return
    end
    local goal = free(player) and 1 or 0
    self.free = dt >= 0.25 and goal or max(0, min(1, self.free + (2 * goal - 1) * dt / 0.4))
    self.kind, self.weight = influence.kind, influence.weight * self.free
    local body = self.kind.body
    local way = tau * (player.distance or 0) / body.stretch + 1.7 * player.id
    self.x, self.z = body.weave * self.weight * swing(way), 0.6 * body.weave * self.weight * swing(0.77 * way + 2.1)
end

-- Add the slow swaying to the posture of this frame, after waiting has set it and before the hips are turned.
function Stagger:sway(idle, gait, time, id)
    local weight = self.weight
    if weight == 0 then return end
    local body = self.kind.body
    local beat = tau * time / body.period + 1.7 * id
    local side = weight * swing(beat)
    gait.sway = gait.sway + body.hips * side * gait.scale
    idle.lie = idle.lie + body.side * weight * swing(beat - 0.7)
    idle.lean = idle.lean + body.lean * weight * swing(0.81 * beat + 0.9)
    idle.twist = idle.twist + body.twist * weight * swing(0.63 * beat + 2.4)
    idle.chin = idle.chin - body.head * weight * swing(beat - 1.4)
    idle.nod = idle.nod - 0.6 * body.head * weight * (0.5 + 0.5 * swing(0.71 * beat + 0.4))
end

return Stagger
