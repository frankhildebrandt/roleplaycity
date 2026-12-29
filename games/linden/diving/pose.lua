local Stroke = require("games.linden.diving.stroke")
local Water = require("games.linden.island.water")
local waves = require("games.linden.diving.waves")
local min, max, cos, sin = math.min, math.max, math.cos, math.sin
local Pose = {}

local function mix(a, b, t)
    return a + (b-a)*t
end

local function ease(t)
    t = min(1, max(0, t))
    return t*t*(3-2*t)
end

-- Use the same sea clock on both clients. Fade out wave displacement before reaching the bed.
local function place(m, player, cycle, weight, climate)
    local depth, scale = cycle.depth, m.scale
    local x, y, z = m.pose:point("eye_l", m.pose:pivot("eye_l"))
    local u, v, w = m.pose:point("eye_r", m.pose:pivot("eye_r"))
    x, y, z = (x+u)*0.5*scale, (y+v)*0.5*scale, (z+w)*0.5*scale
    m.x, m.z, m.sway = mix(m.x, player.x, weight), mix(m.z, player.z, weight), m.sway*(1-weight)
    local c, s = cos(m.yaw), sin(m.yaw)
    m.eyeX, m.eyeZ = m.x + (x*c+z*s)*weight, m.z + (z*c-x*s)*weight
    local level = Water.level(m.x, m.z)
    local lift = depth < 2 and waves(m.eyeX, m.eyeZ, climate)*(1-ease(depth/2)) or 0
    local bob = 0.028*sin(2*math.pi*cycle.t)
    local eye = level + lift - depth + 0.185*(1-cycle.dive) + bob
    m.ground = mix(m.ground, eye-1.6, weight)
    m.offset = mix(m.offset, 1.6-y, weight)
    m.eyeY = mix(m.eyeY, 1.6, weight)
    m.waterY, m.depth = level + lift, depth
end

-- Blend back into the live gait on the way out. Travel and rescue must clear every swim overlay at once.
function Pose.apply(m, player, time, world)
    local state, cycle = player.state, m.swimming
    local dt = m.lastSwim and time-m.lastSwim or 1
    m.lastSwim = time
    if not state.depth and not cycle then return end
    local snap = dt >= 0.25 or dt < 0 or state.ragdoll or state.car or state.sitting
        or cycle and (cycle.x-player.x)^2 + (cycle.z-player.z)^2 > 3^2
    if not cycle then
        cycle = {keys = Stroke.solve(m.arms.keys.arm), t = player.id*0.31%1, depth = state.depth, phase = 0}
        m.swimming = cycle
    end
    cycle.x, cycle.z = player.x, player.z
    local target = state.depth and 1 or 0
    cycle.phase = snap and target or min(1, max(0, cycle.phase + (2*target-1)*dt/0.55))
    local weight = ease(cycle.phase)
    local follow = snap and 1 or 1-math.exp(-11*dt)
    cycle.depth = mix(cycle.depth, state.depth or 0, snap and 1 or 1-math.exp(-22*dt))
    cycle.dive = ease(cycle.depth/0.88)
    local pace = min(1, player.speed/1.26)
    local effort = max(pace, state.stroke and 0.92 or 0, cycle.dive*0.48)
    cycle.swim = mix(cycle.swim or effort, effort, follow)
    cycle.fins = state.tank and 1 or 0
    cycle.breathing = (state.tank or 0) > 0
    cycle.stroke = mix(cycle.stroke or 0, state.stroke or 0, follow)
    if not snap then cycle.t = (cycle.t + dt*(0.47 + 0.20*player.speed + 0.21*math.abs(cycle.stroke)))%1 end
    Stroke.apply(m, cycle, weight)
    if weight == 0 then
        m.swimming, m.waterY, m.depth = nil, nil, nil
    else
        place(m, player, cycle, weight, world and world.environment)
    end
end

return Pose
