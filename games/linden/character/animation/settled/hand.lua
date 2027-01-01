local Goal = require("games.linden.character.animation.settled.goal")
local Hands = require("games.linden.character.animation.hands")
local Limb = require("games.linden.character.animation.limb")
local Rotation = require("games.linden.character.animation.rotation")
local Hand = {}
Hand.__index = Hand

-- Turns of shoulder, elbow and wrist, the movement of the collarbone and the shape of the hand, as in gesture.lua.
local function blank()
    return {Rotation.new(), Rotation.new(), Rotation.new(), shape = {0, 0, 0, 0, 0, 0, 0, 0, 0}, forward = 0, raise = 0}
end

local function copy(to, from)
    for i = 1, 3 do
        local a, b = to[i], from[i]
        a[1], a[2], a[3], a[4] = b[1], b[2], b[3], b[4]
    end
    for i = 1, 9 do to.shape[i] = from.shape[i] end
    to.forward, to.raise = from.forward, from.raise
end

local function mix(to, goal, weight)
    for i = 1, 3 do Rotation.mix(to[i], goal[i], weight) end
    Hands.mix(to.shape, goal.shape, weight)
    to.forward = to.forward + (goal.forward - to.forward) * weight
    to.raise = to.raise + (goal.raise - to.raise) * weight
end

-- One hand that can rest on a knee, an armrest or a pillow. "arm" solves the right arm, so the left one is mirrored.
function Hand.new(pose, arm, name, side)
    return setmetatable({
        pose = pose, arm = arm, side = side, from = blank(), now = blank(), key = blank(), shown = blank(), place = {},
        clavicle = "clavicle_" .. name, joints = {"upperarm_" .. name, "lowerarm_" .. name, "hand_" .. name},
    }, Hand)
end

function Hand:keep()
    copy(self.from, self.now)
end

-- Solve the arm for a goal from the displayed chest. The goal names the place of the wrist.
local function solve(self, goal, origin, chest, frame)
    local place, key, side, back = self.place, self.key, self.side, chest.back
    Goal.place(goal, side, origin, frame, self.pose, place)
    local wx, wy, wz = chest:rest(place[1], place[2], place[3])
    local px, py, pz = Limb.unit(back(chest, place[4], place[5], place[6]))
    local nx, ny, nz = back(chest, place[7], place[8], place[9])
    nx, ny, nz = Limb.across(nx, ny, nz, px, py, pz)
    local ox, oy, oz = back(chest, place[10], place[11], place[12])
    key.forward, key.raise, key.shape = goal.forward or 0, goal.raise or 0, Hands[goal.shape or "flat"]
    return self.arm:solve(key, side * wx, wy, wz, side * px, py, pz, side * nx, ny, nz, side * ox, oy, oz)
end

-- Replace the arm of the ordinary animation in "shown". Without a goal it is the place to return to.
function Hand:reach(shown, goal, fresh, weight, origin, chest, frame)
    if fresh then copy(self.from, shown) end
    local target = goal and solve(self, goal, origin, chest, frame) or shown
    copy(self.now, self.from)
    mix(self.now, target, weight)
    copy(shown, self.now)
end

-- Read the arm from the skeleton, for a body whose ordinary arms are already posed.
function Hand:read(forward, raise)
    local shown, side = self.shown, self.side
    for i, joint in ipairs(self.joints) do
        local x, y, z, w = self.pose:orientation(joint)
        local q = shown[i]
        q[1], q[2], q[3], q[4] = w, x, side * y, side * z
    end
    shown.forward, shown.raise = forward, raise
    return shown
end

-- Put the arm on the skeleton. "free" is the share that holds nothing.
function Hand:write(shown, free)
    local pose, side = self.pose, self.side
    for i, joint in ipairs(self.joints) do
        local x, y, z, w = pose:orientation(joint)
        local held = self.key[i]
        held[1], held[2], held[3], held[4] = w, x, side * y, side * z
        local pitch, yaw, roll = Rotation.angles(Rotation.mix(held, shown[i], free))
        pose:rotate(joint, pitch, side * yaw, side * roll)
    end
    pose:rotate(self.clavicle, 0, side * shown.forward * free, side * shown.raise * free)
end

return Hand
