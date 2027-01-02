-- Draws the bags and goods of a figure and the bags that lie in the world.
local Bags = require("games.linden.gear.bags")
local Forms = require("games.linden.gear.forms")
local Grasp = require("games.linden.combat.grasp")
local Ground = require("games.linden.gear.ground")
local Models = require("games.linden.gear.models")
local Rotation = require("games.linden.character.animation.rotation")
local Slots = require("games.linden.gear.slots")
local Turns = require("games.linden.gear.turns")
local Weapons = require("games.linden.combat.models")
local Appearance = {}
local sin, cos, atan, pi = math.sin, math.cos, math.atan2, math.pi
local yaw, lean, turn, local_ = Rotation.new(), Rotation.new(), Rotation.new(), Rotation.new()
local row, origin = {}, {0, 0, 0}
local hands = {left = {sign = -1, joint = "hand_l"}, right = {sign = 1, joint = "hand_r"}}
-- Beyond these distances in metres a thing in the hand or a holster covers hardly a pixel.
local small, tiny = 45, 90
local back, down = {0, 0, 1}, {0, 1, 0}
local stance = {knife = 0.95, bat = 1.05, crowbar = 1.05, pistol = 0}

function Appearance.warm()
    local paths = {}
    for _, bag in pairs(Bags) do
        paths[#paths + 1], paths[#paths + 2] = bag.model, bag.slack
    end
    Models.warm(paths)
end

-- Carry a point of the posed figure into the world.
local function world(motion, x, y, z)
    local c, s, scale = cos(motion.yaw), sin(motion.yaw), motion.scale
    return motion.x + (x*c + z*s) * scale, motion.ground + motion.offset + y * scale, motion.z + (z*c - x*s) * scale
end

-- Draw a model that is fixed to a joint. "q" turns it in the bind pose, where its "pin" rests at x, y, z.
local function fixed(renderer, motion, path, joint, x, y, z, q, pin, size, distance)
    local px, py, pz, qx, qy, qz, qw = motion.pose:frame(joint, x, y, z)
    turn[1], turn[2], turn[3], turn[4] = qw, qx, qy, qz
    Rotation.multiply(turn, Turns.yaw(yaw, motion.yaw), Rotation.multiply(turn, turn, q))
    px, py, pz = world(motion, px, py, pz)
    Models.draw(renderer, path, Turns.place(row, px, py, pz, size * motion.scale, turn, pin), distance)
end

local function pack(renderer, motion, id, distance)
    local seat = motion.arms.gear.seats.back
    if not seat then return end
    Rotation.euler(local_, seat.pitch, 0, 0)
    fixed(renderer, motion, Bags[id].model, "spine_03", seat[1], seat[2], seat[3], local_, origin, 1, distance)
end

-- The barrel of a holstered pistol points down and its grip to the back.
local function holster(renderer, motion, id, distance, weapon)
    local seat = motion.arms.gear.seats.hip
    if not seat or (distance or 0) > tiny then return end
    local x, y, z = unpack(seat)
    Rotation.euler(local_, 0, pi, 0)
    fixed(renderer, motion, Bags[id].model, "pelvis", x, y, z, local_, origin, 1, distance)
    if weapon == "pistol" and (distance or 0) < small then
        local u, v, w = Rotation.apply(local_, 0, -0.022, -0.058)
        local pitch, turned, roll = Rotation.angles(Rotation.multiply(lean, local_, Turns.axes(lean, back, down)))
        renderer:attach(Weapons.mesh(weapon), motion.pose, "pelvis", x + u, y + v, z + w, turned, pitch, roll)
    end
end

-- Hang a bag from the fist. Gravity and its swing set the lean, the knuckles only its heading. An arm that hands it over
-- turns it further.
local function hanging(renderer, motion, hand, side, distance)
    local hold, bag = motion.arms.gear, hand.bag
    local measured = hold.keys.hand
    local x, y, z = hold:hand(side.sign)
    local px, py, pz = motion.pose:point(side.joint, x, y, z)
    local t = measured.thumb
    local ax, _, az = motion.pose:point(side.joint, x + side.sign * 0.1 * t[1], y + 0.1 * t[2], z + 0.1 * t[3])
    local heading = atan(px - ax, pz - az)
    local most = 0.5 + (pi / 2 - 0.5) * motion.arms.handover:at(side.sign)
    heading = motion.yaw + math.max(-most, math.min(most, heading)) + side.sign * pi / 2
    Turns.hang(lean, hand.x, hand.z)
    Rotation.multiply(turn, lean, Turns.yaw(yaw, heading))
    Rotation.multiply(turn, turn, Rotation.euler(local_, bag.stand.pitch, 0, 0))
    px, py, pz = world(motion, px, py, pz)
    Turns.place(row, px, py, pz, (bag.scale or 1) * motion.scale, turn, bag.handle)
    Models.draw(renderer, bag.model, row, distance)
end

local up, front = {0, 0, 0}, {0, 0, 0}

-- Turn a good in the bind pose so that it stands in the closed fist or lies on the palm.
local function seat(hold, good, sign)
    local hand = hold.keys.hand
    local flat = good.grip ~= "upright"
    local axis = flat and hand.palm or hand.thumb
    for i = 1, 3 do up[i], front[i] = axis[i], hand.knuckles[i] end
    up[1], front[1] = sign * up[1], sign * front[1]
    Turns.axes(local_, up, front)
    if good.across then Rotation.multiply(local_, local_, Rotation.euler(lean, 0, 0, pi / 2)) end
    local x, y, z = hold:hand(sign)
    local away = flat and -0.016 or good.round + 0.012 - 0.030
    local n = hand.palm
    return x + sign * n[1] * away, y + n[2] * away, z + n[3] * away
end

-- A weapon that somebody hands over turns across the outstretched hand, so that it points past the other one.
local function weapon(renderer, motion, hold, good, side)
    local tilt = stance[good.weapon]
    tilt = tilt + ((good.weapon == "pistol" and pi / 2 or 0) - tilt) * motion.arms.handover:at(side.sign)
    local x, y, z, turned, pitch, roll = Grasp.mount(hold.keys.hand, tilt)
    renderer:attach(Weapons.mesh(good.weapon), motion.pose, side.joint, side.sign * x, y, z, side.sign * turned, pitch,
                    side.sign * roll)
end

-- A bitten piece shrinks, a swallowed one is gone. Returns whether to draw anything and the share that is left.
local function remaining(motion, good)
    local meal = motion.arms.meal
    if good.once then return not meal.taken end
    return not good.left or meal.left > 0.01, good.left and meal.left
end

-- Between index and middle finger, with the filter towards the palm.
local function cigarette(renderer, motion, hold, good, side, left)
    local hand, at = hold.keys.hand, motion.arms.meal.fingers
    for i = 1, 3 do up[i], front[i] = hand.thumb[i], -hand.palm[i] end
    up[1], front[1] = side.sign * up[1], side.sign * front[1]
    local pitch, turned, roll = Rotation.angles(Turns.axes(local_, up, front))
    renderer:attach(Forms.mesh(good.form, good.color, left), motion.pose, side.joint, side.sign * at.x, at.y, at.z,
                    turned, pitch, roll)
end

local function held(renderer, motion, name, distance)
    local hold, side = motion.arms.gear, hands[name]
    local hand = hold[name]
    if not hand.shown then return end
    if hand.bag then return hanging(renderer, motion, hand, side, distance) end
    if (distance or 0) > small then return end
    local good = hand.good
    if good.weapon then return weapon(renderer, motion, hold, good, side) end
    local visible, left = remaining(motion, good)
    if not visible or not (good.form or good.model) then return end
    if good.grip == "finger" then return cigarette(renderer, motion, hold, good, side, left) end
    local x, y, z = seat(hold, good, side.sign)
    if good.model then
        return fixed(renderer, motion, good.model, side.joint, x, y, z, local_, good.at, good.scale or 1, distance)
    end
    local px, py, pz = Rotation.apply(local_, unpack(good.at))
    local pitch, turned, roll = Rotation.angles(local_)
    renderer:attach(Forms.mesh(good.form, good.color, left), motion.pose, side.joint, x - px, y - py, z - pz,
                    turned, pitch, roll)
end

-- Draw everything a person wears and holds. "state.gear" names one article for each of back, hip, left and right.
-- "state.holstered" names the weapon in the holster, if there is one.
function Appearance.wear(renderer, pose, motion, look, state, distance)
    if not (state.gear or state.consume or state.pass) then return end
    local back, hip = Slots.worn(state)
    if back then pack(renderer, motion, back, distance) end
    if hip then holster(renderer, motion, hip, distance, state.holstered) end
    held(renderer, motion, "left", distance)
    held(renderer, motion, "right", distance)
end

-- Draw a bag that lies on the floor. "height" is a function(x, z) that returns the ground around it, so the bag follows
-- slopes and steps. "spot" is {id, x, z, yaw} and should stay the same table while the bag lies there.
function Appearance.lying(renderer, spot, height, distance)
    local bag = Bags[spot.id]
    local place = Ground.place(bag, spot, height)
    Models.draw(renderer, bag.model, place, distance)
    if bag.slack and (distance or 0) < small then Models.draw(renderer, bag.slack, place, distance) end
end

return Appearance
