local Sites = require("games.linden.klint.clubs.sites")
local Crew = require("games.linden.klint.clubs.crew")
local Worktop = require("games.linden.klint.clubs.worktop")
local Service = require("games.linden.klint.clubs.service")
local linen = require("games.linden.klint.clubs.linen")
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Pose = require("games.linden.character.interactions.pose")
local Bartenders = {}
Bartenders.__index = Bartenders
local range,talk = 30,2.6
local atan,exp,sin,sqrt = math.atan2,math.exp,math.sin,math.sqrt

function Bartenders.new()
    local set = setmetatable({},Bartenders)
    for i,site in ipairs(Sites) do
        local post,look = Crew[site.id],Look.neutral()
        for field,value in pairs(post.look) do look[field] = value end
        local actor = {id=i,name=post.name,x=site.origin.x+post.x,z=site.origin.z+post.z,yaw=post.yaw,speed=0,
            state={look=Look.encode(look),walk=post.walk,wave=0,floor=0}}
        set[i] = {actor=actor,post=post,avatar=Avatar.new(),watch=0,yaw=0,pitch=0}
    end
    return set
end

-- Turn and tilt from the bartender's eyes to a point in the room.
local function sight(actor,eye,x,y,z)
    local dx,dz = x-actor.x,z-actor.z
    local c,s = math.cos(actor.yaw),sin(actor.yaw)
    local ahead,right = -dx*s-dz*c,dx*c-dz*s
    return atan(-right,ahead),atan(y-eye,sqrt(dx*dx+dz*dz)),ahead
end

-- Find the nearest face on the guests' side of the counter.
local function guest(actor,eye,avatars)
    local best,yaw,pitch = talk^2
    for _,avatar in pairs(avatars or {}) do
        local other = avatar.motion
        local d = other and other.x and (other.x-actor.x)^2+(other.z-actor.z)^2 or best
        if d<best then
            local turn,tilt,ahead = sight(actor,eye,other.x,(other.ground or 0)+other.eyeY,other.z)
            if ahead>0.7 then best,yaw,pitch = d,turn,tilt end
        end
    end
    return yaw,pitch
end

-- Look at the working hand, up into the room between two tasks, and longer at a guest.
local function attend(set,time,dt,avatars)
    local a,m = set.actor,set.work.motion
    local yaw,pitch = guest(a,m.ground+m.eyeY,avatars)
    local pause = sin(0.41*time+a.id)
    local watch = Pose.ease(pause,yaw and -0.75 or 0.35,yaw and -0.35 or 0.7)
    set.watch = set.watch+(watch-set.watch)*(1-exp(-4*dt))
    yaw,pitch = yaw or 0.35*sin(0.23*time),pitch or -0.04
    local turn,tilt = set.work:sight(set.work.right)
    local blend = 1-exp(-6*dt)
    set.yaw = set.yaw+(turn+(yaw-turn)*set.watch-set.yaw)*blend
    set.pitch = set.pitch+(tilt+(pitch-tilt)*set.watch-set.pitch)*blend
end

local function perform(set,time,avatars)
    local a,v,post = set.actor,set.avatar,set.post
    local dt = set.time and math.max(0,time-set.time) or 1
    v:animate(a,time)
    v.motion.ground = 0.01
    if not set.work then
        set.work = Worktop.new(v.motion,a)
        set.work.fold = post.cloth and {height=linen.thickness}
    end
    Service[post.work](set.work,post.top,time+2.7*a.id,1-set.watch)
    attend(set,time,dt,avatars)
    set.work:pose(post.lean,set.yaw,set.pitch)
    v.motion.smile = v.motion.smile+0.16*set.watch
    set.time = time
end

-- Only the club around the camera is staffed. Its reflection and the main pass share one pose.
function Bartenders:draw(renderer,eye,time,avatars)
    for _,set in ipairs(self) do
        local a = set.actor
        local d = (eye.x-a.x)^2+(eye.z-a.z)^2
        if d<range^2 then
            if time~=set.time then perform(set,time,avatars) end
            set.avatar:draw(renderer,a,time,sqrt(d))
            set.avatar:contacts(renderer,eye)
            if set.post.cloth then linen.draw(renderer,set,d) end
        end
    end
end

return Bartenders
