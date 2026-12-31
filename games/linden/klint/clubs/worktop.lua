local Rotation = require("games.linden.character.animation.rotation")
local Hands = require("games.linden.character.animation.hands")
local Pose = require("games.linden.character.interactions.pose")
local Grips = require("games.linden.klint.clubs.grips")
local Worktop = {}
Worktop.__index = Worktop
local sin,cos,atan,sqrt = math.sin,math.cos,math.atan2,math.sqrt

-- Someone who works with both hands on a surface. The feet stand still, whatever the hips and the chest do.
function Worktop.new(motion,actor)
    local rig = motion.arms.keys.arm
    return setmetatable({motion=motion,actor=actor,length=(rig.upper+rig.lower)/0.53,
        left={shape={}},right={shape={}}},Worktop)
end

-- Touch a point with one hand. "x" counts outwards from the middle of the body, "z" ahead of it and "y" above the
-- floor of the world, in metres. "turn" points the fingers inwards.
function Worktop:touch(hand,grip,x,y,z,turn)
    local fit = Grips[grip][self.motion.body]
    hand.x,hand.y,hand.z,hand.turn,hand.roll = x,y,z,turn,0
    hand.tilt,hand.ahead,hand.down = fit.tilt,fit.ahead,fit.down
    for i=1,9 do hand.shape[i] = fit.shape[i] end
end

-- Turn and tilt from the eyes to the point under a hand.
function Worktop:sight(hand)
    local m = self.motion
    local side = hand==self.left and 1 or -1
    return side*atan(hand.x,hand.z),atan(hand.y-m.ground-m.eyeY,sqrt(hand.x^2+hand.z^2))
end

-- Read how the breathing chest stands right now, so that a hand can stay where it is.
local function chest(pose)
    local x,y,z = pose:pivot("spine_03")
    local ox,oy,oz = pose:point("spine_03",x,y,z)
    local ax,ay,az = pose:point("spine_03",x+1,y,z)
    local bx,by,bz = pose:point("spine_03",x,y+1,z)
    local cx,cy,cz = pose:point("spine_03",x,y,z+1)
    ax,ay,az,bx,by,bz,cx,cy,cz = ax-ox,ay-oy,az-oz,bx-ox,by-oy,bz-oz,cx-ox,cy-oy,cz-oz
    local function inside(u,v,w)
        return ax*u+ay*v+az*w,bx*u+by*v+bz*w,cx*u+cy*v+cz*w
    end
    return ox,oy,oz,inside
end

-- Solve one arm from the shoulder to the wrist. The solver knows the right side and mirrors the left.
local function reach(self,arm,hand,ox,oy,oz,inside)
    local m,sign,k = self.motion,arm.sign,self.motion.scale
    local function mirrored(u,v,w)
        u,v,w = inside(sign*u,v,w)
        return sign*u,v,-w
    end
    -- Along the fingers, and down towards the surface as the hand rolls open.
    local hx,hz = -sin(hand.turn),-cos(hand.turn)
    local dx,dy,dz = hz*sin(hand.roll),-cos(hand.roll),-hx*sin(hand.roll)
    local x,z = self.actor.x-m.x,self.actor.z-m.z
    x,z = sign*(x*cos(m.yaw)-z*sin(m.yaw))+hand.x,x*sin(m.yaw)+z*cos(m.yaw)-hand.z
    local y = hand.y-m.ground-m.offset
    x = x/k-hx*hand.ahead-dx*hand.down-sign*ox
    y = y/k-dy*hand.down-oy
    z = z/k-hz*hand.ahead-dz*hand.down-oz
    local out,up,front = mirrored(x/self.length,y/self.length,z/self.length)
    local c,s = cos(hand.tilt),sin(hand.tilt)
    return m.arms.keys.arm:reach({"spine_03",out,up,front,forward=hand.forward or 0.12,
        fingers={mirrored(hx*c+dx*s,dy*s,hz*c+dz*s)},palm={mirrored(dx*c-hx*s,dy*c,dz*c-hz*s)},
        elbow={0.62,-1,-0.55}})
end

local function place(self,arm,hand,...)
    local pose,sign,goal = self.motion.pose,arm.sign,reach(self,arm,hand,...)
    pose:rotate(arm.clavicle,0,sign*goal.forward,0)
    for i,joint in ipairs(arm.joints) do
        local pitch,yaw,roll = Rotation.angles(goal[i])
        pose:rotate(joint,pitch,sign*yaw,sign*roll)
    end
    Hands.apply(pose,arm.name,sign,hand.shape)
end

-- Lean over the surface, plant both hands and let the eyes lead the head. "aside" turns the head alone.
function Worktop:pose(lean,yaw,pitch,aside)
    local m = self.motion
    m.pose:turn("spine_01",-lean,0.12*yaw,0)
    local ox,oy,oz,inside = chest(m.pose)
    place(self,m.arms.left,self.left,ox,oy,oz,inside)
    place(self,m.arms.right,self.right,ox,oy,oz,inside)
    Pose.focus(m.pose,m.face,1,pitch+lean,0.88*yaw+(aside or 0),0)
end

return Worktop
