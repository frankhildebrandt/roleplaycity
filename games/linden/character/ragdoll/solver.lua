local Rotation = require("games.linden.character.ragdoll.rotation")
local Joint = require("games.linden.character.ragdoll.joint")
local Contacts = require("games.linden.character.ragdoll.contacts")
local Solver = {}
local min, max, sqrt = math.min, math.max, math.sqrt
local dt, lean, falling = 1/120, 8, 360 -- seconds, metres per second squared and steps

-- GMDCSA24, subject 3, falls 01/03/04: reach forward or brace to one side as the hips drop first. Cuffed arms cannot.
local function impulse(b, height, side, tilt, impact)
    local arm = not b.turn and b.side
    local x = side*height*0.22 + (arm or 0)*0.63
    local z = tilt*(height - 0.39)*1.47
    if impact == 0 and tilt > 0 then
        z = min(z, 0.72) - 0.86*max(0, height-1)
        if arm then
            x = x + (arm == side and -0.17 or 0.98)*arm
            z = arm == side and 1.08 or -0.91
        end
    elseif impact == 0 and arm then
        z = z - 1.1
    end
    return x, -impact, z - (b.kick or 0)
end

-- The server supplies vertical impact speed. Break symmetry consistently for each actor.
function Solver.start(rig, player, layer, ground)
    local impact = min(14, math.abs(player.state.impact or 0))
    local side = player.id % 2 == 0 and -1 or 1
    local tilt = player.id % 3 == 0 and -1 or 1
    rig.impact, rig.side = impact, side
    rig.floor = Contacts.floor(layer, ground, rig.x, rig.z)
    Contacts.nearby(rig, layer)
    rig.steps, rig.quiet, rig.accumulator = 0, 0, 0
    for _, b in ipairs(rig) do
        local u, v, w = Rotation.vector(rig, impulse(b, b.y - rig.y, side, tilt, impact))
        b.vx, b.vy, b.vz = u*dt, v*dt, w*dt
        b.wx, b.wy, b.wz = 0, 0, 0
    end
end

-- Store velocities as displacements over one fixed step.
local function predict(b, boxes)
    Contacts.start(b, boxes)
    b.ox, b.oy, b.oz = b.x, b.y, b.z
    b.ix, b.iy, b.iz, b.iw = b.qx, b.qy, b.qz, b.qw
    b.x, b.y, b.z = b.x + b.vx, b.y + b.vy - 9.81*dt*dt, b.z + b.vz
    Rotation.advance(b, b.wx, b.wy, b.wz)
end

-- Recover linear and angular velocity from the constrained motion, damping high-energy impacts.
local function velocity(b)
    local x, y, z = b.x-b.ox, b.y-b.oy, b.z-b.oz
    local u, v, t, w = Rotation.compose(b, -b.ix, -b.iy, -b.iz, b.iw)
    if b.supported then y = min(y, max(0.002, b.vy, -b.vy*0.08)) end
    local speed, spin = x*x + y*y + z*z, u*u + v*v + t*t
    local k = min(0.992, 0.16/sqrt(speed))
    local r = min(1.94, 0.22/sqrt(spin)) * (w < 0 and -1 or 1)
    b.vx, b.vy, b.vz = k*x, k*y, k*z
    b.wx, b.wy, b.wz = r*u, r*v, r*t
    return speed + 0.09*spin
end

-- Hands locked together could prop the body up like a stool. An unconscious one cannot balance, so it tips to the side.
local function topple(rig)
    local hip, chest = rig[1], rig[3]
    if rig.steps > falling or chest.y - hip.y < 0.1*rig.scale then return end
    local x, _, z = Rotation.vector(chest, rig.side, 0, 0)
    local k = lean*dt*dt / sqrt(x*x + z*z + 1e-6)
    for _, b in ipairs(rig) do
        if b.y > hip.y then b.vx, b.vz = b.vx + k*x, b.vz + k*z end
    end
end

-- Alternate the traversal so reactions reach the pelvis as well as the extremities.
local function step(rig, layer)
    if rig.steps % 15 == 14 then Contacts.nearby(rig, layer) end
    if rig.cuffs then topple(rig) end
    for _, b in ipairs(rig) do predict(b, rig.boxes) end
    local passes = rig.impact > 5 and rig.steps < 18 and 16 or 6
    for pass = 1, passes do
        if pass % 2 == 0 then
            for i = 2, #rig do Joint.connect(rig[i]) end
        else
            for i = #rig, 2, -1 do Joint.connect(rig[i]) end
        end
        Contacts.solve(rig)
    end
    local energy = 0
    for i, b in ipairs(rig) do
        if i > 1 then Joint.limit(b, true) end
        energy = max(energy, velocity(b))
    end
    rig.steps = rig.steps + 1
    rig.quiet = energy < 0.0007^2 and rig.quiet + 1 or 0
    rig.sleeping = rig.quiet >= 20
end

-- Bound catch-up after a stall. A settled character costs no more physics work.
function Solver.advance(rig, elapsed, layer)
    if rig.sleeping then return end
    rig.accumulator = rig.accumulator + max(0, min(0.2, elapsed))
    while rig.accumulator + 1e-10 >= dt and not rig.sleeping do
        step(rig, layer)
        rig.accumulator = rig.accumulator - dt
    end
end

return Solver
