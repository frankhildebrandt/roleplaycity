local Actors = {}
Actors.__index = Actors

function Actors.new(snap)
    return setmetatable({visible = {}, snap = snap}, Actors)
end

local function smooth(actor, state, dt, snap)
    local factor = 1 - math.exp(-20 * dt)
    if snap and actor.state and snap(actor.state, state.state) then factor = 1 end
    if (actor.x - state.x)^2 + (actor.z - state.z)^2 > 4 then factor = 1 end
    local dx, dz = (state.x - actor.x) * factor, (state.z - actor.z) * factor
    actor.x, actor.z = actor.x + dx, actor.z + dz
    local turn = (state.yaw - actor.yaw + math.pi) % (2 * math.pi) - math.pi
    actor.yaw = actor.yaw + turn * factor
    actor.speed = actor.speed + (state.speed - actor.speed) * factor
    if factor < 1 then actor.distance = actor.distance + math.sqrt(dx * dx + dz * dz) end
    local lift = state.state and state.state.lift or 0
    actor.lift = (actor.lift or lift) * (1-factor) + lift * factor
    actor.state = state.state
end

function Actors:update(states, dt)
    for id in pairs(self.visible) do
        if not states[id] then self.visible[id] = nil end
    end
    for id, state in pairs(states) do
        if not self.visible[id] or self.visible[id].name ~= state.name then
            self.visible[id] = {
                id = id, name = state.name, x = state.x, z = state.z,
                yaw = state.yaw, speed = 0, distance = 0,
            }
        end
        smooth(self.visible[id], state, dt, self.snap)
    end
end

return Actors
