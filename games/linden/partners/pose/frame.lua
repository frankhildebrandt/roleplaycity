local Rotation = require("games.linden.character.animation.rotation")
local Pose = require("games.linden.character.interactions.pose")
local grasp = require("games.linden.character.animation.grasp")
local Frame = {}
Frame.__index = Frame
local spine = {"pelvis", "spine_01", "spine_02", "spine_03"}
local sin, cos = math.sin, math.cos

-- Each participant has their own right and forward axes. Both share world heights in metres.
function Frame.new(avatar, actor, fx, fz)
    local self = setmetatable({avatar = avatar, m = avatar.motion, actor = actor, fx = fx, fz = fz}, Frame)
    self.eye = self:joint("eye_r").y
    return self
end

function Frame:joint(name)
    local m = self.m
    local x, y, z = m.pose:point(name, m.pose:pivot(name))
    local c, s = cos(m.yaw)*m.scale, sin(m.yaw)*m.scale
    return {x = m.x + x*c + z*s, y = m.ground + m.offset + y*m.scale, z = m.z + z*c - x*s}
end

function Frame:offset(point, right, up, front)
    return {x = point.x - self.fz*right + self.fx*front, y = point.y + up,
            z = point.z + self.fx*right + self.fz*front}
end

function Frame:direction(right, up, front)
    return {-self.fz*right + self.fx*front, up, self.fx*right + self.fz*front}
end

-- Bend before measuring the chest. The gait, shoes, body scale and torso all affect the arm targets.
function Frame:lean(amount, pitch, yaw, roll, gaze, turn)
    local m = self.m
    m.pose:turn("spine_01", pitch*0.68, yaw*0.42, roll*0.65)
    m.pose:turn("spine_03", pitch*0.32, yaw*0.58, roll*0.35)
    Pose.focus(m.pose, m.face, amount, gaze, turn or 0, -0.5*roll)
    m.smile = math.max(m.smile, 0.47*amount)
    self.chest, self.shoulder = self:joint("spine_03"), self:joint("upperarm_r").y
    local q = Rotation.euler({}, 0, m.yaw, 0)
    for _, joint in ipairs(spine) do
        local x, y, z, w = m.pose:orientation(joint)
        Rotation.multiply(q, q, {w, x, y, z})
    end
    self.inverse = Rotation.inverse(q, q)
    m.eyeY = (self:joint("eye_r").y + self:joint("eye_l").y)/2 - m.ground
    self.actor.eyeY = m.eyeY
end

-- Convert only at the last step. The two arms can then aim at the very same point in space.
function Frame:reach(arm, at, goal, shape, weight)
    local p = self.chest
    grasp(self.m, arm, self.inverse, at.x-p.x, at.y-p.y, at.z-p.z, goal, shape, weight)
end

return Frame
