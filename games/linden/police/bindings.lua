-- What ties both wrists together without handcuffs: a cable tie pulled tight around them, or a few turns of rope. Both hang
-- on the left forearm and point from there to the right one.
local Rotation = require("games.linden.character.animation.rotation")
local Turns = require("games.linden.gear.turns")
local Wardrobe = require("games.linden.character.wardrobe")
local mesh = require("games.linden.police.tie_models")
local Bindings = {}
local sqrt = math.sqrt
-- The tie sits this far above the hand, and not at all while the wrists are further apart than that, in metres.
local above, apart, joint = 0.022, 0.15, "lowerarm_l"
-- It lies on the skin below these upper parts and over the sleeves of all others.
local skin, sleeve, short = 0.029, 0.042, {[4] = true, [7] = true, [8] = true}
local turn, goal = Rotation.new(), Rotation.new()

-- The place of a wrist in the pose of this frame and the way the forearm points there.
local function wrist(pose, side)
    local elbow, hand = "lowerarm_" .. side, "hand_" .. side
    local ax, ay, az = pose:point(elbow, pose:pivot(elbow))
    local bx, by, bz = pose:point(elbow, pose:pivot(hand))
    local dx, dy, dz = bx - ax, by - ay, bz - az
    local length = sqrt(dx*dx + dy*dy + dz*dz)
    dx, dy, dz = dx / length, dy / length, dz / length
    return {bx - dx * above, by - dy * above, bz - dz * above}, {dx, dy, dz}
end

local function unit(x, y, z)
    local length = sqrt(x*x + y*y + z*z)
    return {x / length, y / length, z / length}, length
end

-- "kind" is state.tie: 1 for the cable tie and 2 for the rope. Called with the clothes that the figure wears.
function Bindings.draw(renderer, pose, look, kind, near)
    local a, u = wrist(pose, "l")
    local b, v = wrist(pose, "r")
    local across, gap = unit(b[1] - a[1], b[2] - a[2], b[3] - a[3])
    if gap > apart then return end
    local along = {u[1] + v[1], u[2] + v[2], u[3] + v[3]}
    local lean = along[1] * across[1] + along[2] * across[2] + along[3] * across[3]
    along = unit(along[1] - lean * across[1], along[2] - lean * across[2], along[3] - lean * across[3])
    local out = {along[2] * across[3] - along[3] * across[2], along[3] * across[1] - along[1] * across[3],
                 along[1] * across[2] - along[2] * across[1]}
    local ox, oy, oz = pose:pivot(joint)
    local px, py, pz, x, y, z, w = pose:frame(joint, ox, oy, oz)
    turn[1], turn[2], turn[3], turn[4] = w, -x, -y, -z
    local lx, ly, lz = Rotation.apply(turn, (a[1] + b[1]) / 2 - px, (a[2] + b[2]) / 2 - py, (a[3] + b[3]) / 2 - pz)
    local pitch, yaw, roll = Rotation.angles(Rotation.multiply(goal, turn, Turns.axes(goal, along, out)))
    local model = mesh(kind, gap, short[Wardrobe.upper(look) or 1] and skin or sleeve, near)
    renderer:attach(model, pose, joint, ox + lx, oy + ly, oz + lz, yaw, pitch, roll)
end

return Bindings
