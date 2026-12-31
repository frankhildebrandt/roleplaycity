local Sites = require("games.linden.klint.clubs.sites")
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Arm = require("games.linden.character.animation.arm")
local Hands = require("games.linden.character.animation.hands")
local Rotation = require("games.linden.character.animation.rotation")
local Pose = require("games.linden.character.interactions.pose")
local DJs = {}
DJs.__index = DJs

local residents = {
    rubyrooms={body=2,skin=3,age=2,hair=9,color=4,outfit=1,trousers=3,dye=3,pants=8,earL=3,earR=3},
    aftercut={body=1,skin=5,hair=17,color=1,outfit=4,trousers=2,dye=2,pants=2,wristR=3,neck=10},
    velvetfinch={body=2,skin=4,age=2,hair=7,color=1,outfit=3,trousers=3,dye=1,pants=8,glasses=4,neck=2},
}

function DJs.new()
    local set = setmetatable({},DJs)
    for _,p in ipairs(Sites) do
        local dj,look = p.dj,Look.neutral()
        for field,value in pairs(residents[p.id]) do look[field]=value end
        local actor = {id=0,name=dj.name,x=p.origin.x+dj.x,z=p.origin.z+dj.z,yaw=dj.yaw,speed=0,
            state={look=Look.encode(look),wave=0,floor=0}}
        set[#set+1] = {actor=actor,platter=dj.platter,avatar=Avatar.new()}
    end
    return set
end

-- Solve both ends of a short cueing stroke once, in metres above the booth floor.
local function fit(pose,height)
    local arm = Arm.new(pose)
    local scale = 0.53/(arm.upper+arm.lower)
    local x,y,z = pose:pivot("upperarm_r")
    local function reach(out,up,front)
        return arm:reach({"upperarm_r",(out-x)*scale,(height+up-y)*scale,(front+z)*scale,
            along=0.97, fingers={-0.09,-0.26,1}, palm={0,-1,0}, elbow={0.65,-1,-0.48}, forward=0.14})
    end
    return {start=reach(0.18,0.055,0.54),finish=reach(0.13,0.1,0.45),turn=Rotation.new()}
end

local function cue(pose,arm,stroke,t)
    local s = arm.sign
    pose:rotate(arm.clavicle,0,s*stroke.start.forward,0)
    for i,joint in ipairs(arm.joints) do
        local q = stroke.turn
        q[1],q[2],q[3],q[4] = unpack(stroke.start[i])
        local pitch,yaw,roll = Rotation.angles(Rotation.mix(q,stroke.finish[i],t))
        pose:rotate(joint,pitch,s*yaw,s*roll)
    end
    Hands.apply(pose,arm.name,s,Hands.soft)
end

-- The reflection and the main pass see the same hands and the same glance towards the floor.
function DJs:draw(renderer,eye,time)
    for i,set in ipairs(self) do
        local a,v = set.actor,set.avatar
        local d = (eye.x-a.x)^2+(eye.z-a.z)^2
        if d<30^2 then
            if time~=set.time then
                v:animate(a,time)
                local m,t = v.motion,time+i*2.7
                m.ground = 0.01
                set.stroke = set.stroke or fit(v.pose,set.platter-m.ground)
                cue(v.pose,m.arms.left,set.stroke,0.5+0.5*math.sin(1.7*t))
                cue(v.pose,m.arms.right,set.stroke,0.5+0.5*math.cos(2.4*t))
                local glance = math.max(0,math.sin(0.63*t))^4
                Pose.focus(v.pose,m.face,1,-0.58+0.49*glance+0.06*math.sin(8*t),0.17*math.sin(1.7*t),0)
                set.time = time
            end
            v:draw(renderer,a,time,math.sqrt(d))
        end
    end
end

return DJs
