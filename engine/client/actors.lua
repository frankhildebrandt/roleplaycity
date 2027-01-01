local Playback = require("engine.client.playback")
local Actors = {}
Actors.__index = Actors
local reach = 2

function Actors.new(snap)
    return setmetatable({visible = {}, snap = snap, playback = Playback.new()}, Actors)
end

-- A seat, a bed, a car, a journey or a long silence takes effect at once, together with the new position. Somebody in a
-- fast car covers more ground between two updates, but never much more than in the one before.
local function jumped(self, actor, state, tick)
    if not actor.state or self.snap and self.snap(actor.state, state.state) then return true end
    if tick and tick - actor.tick > Playback.bridge then return true end
    local step = math.sqrt((actor.knownX - state.x)^2 + (actor.knownZ - state.z)^2)
    if step > reach + 1.5 * actor.stride then return true end
    if tick ~= actor.tick then actor.stride = step end
    return false
end

local function show(self, actor, state, dt, tick, ground)
    local jump = jumped(self, actor, state, tick)
    if jump then actor.since, actor.stride = tick, 0 end
    actor.knownX, actor.knownZ, actor.tick, actor.state = state.x, state.z, tick, state.state
    local x, z, yaw, speed, lift = state.x, state.z, state.yaw, state.speed, state.state and state.state.lift or 0
    if tick then
        x, z, yaw, speed, lift = self.playback:sample(actor.id, actor.since, state, ground)
        if self.playback:waiting() then speed = 0 end
    end
    if not jump then actor.distance = actor.distance + math.sqrt((x - actor.x)^2 + (z - actor.z)^2) end
    local follow = jump and 1 or 1 - math.exp(-20 * dt)
    local turn = (yaw - actor.yaw + math.pi) % (2 * math.pi) - math.pi
    actor.x, actor.z, actor.lift = x, z, lift
    actor.yaw = actor.yaw + turn * follow
    actor.speed = actor.speed + (speed - actor.speed) * follow
end

-- "tick" is the server tick of these states and must be given always or never. Without one they are shown as they are.
-- "ground" returns the height of the floor a state stands on at a place.
function Actors:update(states, dt, tick, ground)
    if tick then self.playback:record(states, tick, dt) end
    for id in pairs(self.visible) do
        if not states[id] then self.visible[id] = nil end
    end
    for id, state in pairs(states) do
        local actor = self.visible[id]
        if not actor or actor.name ~= state.name then
            actor = {id = id, name = state.name, x = state.x, z = state.z, yaw = state.yaw, speed = 0, distance = 0, stride = 0}
            self.visible[id] = actor
        end
        show(self, actor, state, dt, tick, ground)
    end
end

return Actors
