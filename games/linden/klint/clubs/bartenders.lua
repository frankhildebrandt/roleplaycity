local Staff = require("games.linden.klint.clubs.staff")
local Venues = require("games.linden.klint.clubs.venues")
local Crew = require("games.linden.klint.clubs.crew")
local Worktop = require("games.linden.klint.clubs.worktop")
local Service = require("games.linden.klint.clubs.service")
local linen = require("games.linden.klint.clubs.linen")
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Pose = require("games.linden.character.interactions.pose")
local Bartenders = Staff.crew()
-- Metres from the bartender to the last guest, across the counter to the first one and up to the next storey.
local talk,counter,storey = 2.6,1.1,1
local abs,atan,exp,sin,sqrt = math.abs,math.atan2,math.exp,math.sin,math.sqrt

function Bartenders.new()
    local set = setmetatable({},Bartenders)
    for i,site in ipairs(Venues) do
        local post,look = Crew[site.id],Look.neutral()
        for field,value in pairs(post.look) do look[field] = value end
        local actor = {id=i,name=post.name,x=site.origin.x+post.x,z=site.origin.z+post.z,yaw=post.yaw,speed=0,
            state={look=Look.encode(look),walk=post.walk,wave=0,floor=0}}
        set[i] = {actor=actor,post=post,avatar=Avatar.new(),watch=0,company=0,heed=0,yaw=0,pitch=0}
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

-- Find the nearest face on the guests' side of the counter, on the same floor.
local function guest(actor,ground,eye,avatars,near)
    local best,yaw,pitch = near^2
    for _,avatar in pairs(avatars or {}) do
        local other = avatar.motion
        local d = other and other.x and (other.x-actor.x)^2+(other.z-actor.z)^2 or best
        if d<best and abs((other.ground or 0)-ground)<storey then
            local turn,tilt,ahead = sight(actor,ground+eye,other.x,(other.ground or 0)+other.eyeY,other.z)
            if ahead>counter then best,yaw,pitch = d,turn,tilt end
        end
    end
    return yaw,pitch
end

-- Look up into the room between two tasks, and longer at a guest. "heed" is the share of a real guest in that look.
-- It follows softly even when the guest walks off. Return the turn and tilt towards the room.
local function attend(set,time,dt,avatars)
    local a,m = set.actor,set.avatar.motion
    local yaw,pitch = guest(a,m.ground,m.eyeY,avatars,set.post.talk or talk)
    local pause = sin(0.41*time+a.id)
    local watch = Pose.ease(pause,yaw and -0.75 or 0.35,yaw and -0.35 or 0.7)
    local settle = 1-exp(-4*dt)
    set.watch = set.watch+(watch-set.watch)*settle
    set.company = set.company+((yaw and 1 or 0)-set.company)*settle
    set.heed = set.heed+(set.watch*set.company-set.heed)*settle
    return yaw or 0.35*sin(0.23*time),pitch or -0.04
end

-- Let the eyes wander between the working hand and the room.
local function gaze(set,dt,yaw,pitch)
    local turn,tilt = set.work:sight(set.work.right)
    local blend = 1-exp(-6*dt)
    set.yaw = set.yaw+(turn+(yaw-turn)*set.watch-set.yaw)*blend
    set.pitch = set.pitch+(tilt+(pitch-tilt)*set.watch-set.pitch)*blend
end

-- Decide who is there before the hands move. After a break out of sight they must not finish an old offer.
function Bartenders.perform(set,time,avatars,distance)
    local a,v,post = set.actor,set.avatar,set.post
    local dt = set.time and math.max(0,time-set.time) or 1
    v:animate(a,time,nil,nil,nil,distance)
    if v.hidden then return end
    v.motion.ground = post.floor or 0.01
    if not set.work then
        set.work = Worktop.new(v.motion,a)
        set.work.fold = post.cloth and {height=linen.thickness}
    end
    local yaw,pitch = attend(set,time,dt,avatars)
    Service[post.work](set.work,post.top,time+2.7*a.id,1-set.watch,set.heed)
    gaze(set,dt,yaw,pitch)
    set.work:pose(post.lean,set.yaw,set.pitch)
    v.motion.smile = v.motion.smile+0.16*set.watch
    set.time = time
end

function Bartenders.furnish(renderer,set,distance)
    if set.post.cloth then linen.draw(renderer,set,distance) end
end

return Bartenders
