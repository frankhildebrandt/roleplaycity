local Sites = require("games.linden.klint.clubs.sites")
local Worktop = require("games.linden.klint.clubs.worktop")
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Pose = require("games.linden.character.interactions.pose")
local DJs = {}
DJs.__index = DJs
local sin,cos,max,sqrt = math.sin,math.cos,math.max,math.sqrt

local residents = {
    rubyrooms={body=2,skin=3,age=2,hair=9,color=4,outfit=1,trousers=3,dye=3,pants=8,earL=3,earR=3},
    aftercut={body=1,skin=5,hair=17,color=1,outfit=4,trousers=2,dye=2,pants=2,wristR=3,neck=10},
    velvetfinch={body=2,skin=4,age=2,hair=7,color=1,outfit=3,trousers=3,dye=1,pants=8,glasses=4,neck=2},
}

-- What each hand works on: metres outwards from the middle of the body, above the booth floor and ahead.
-- "record" is a spot near the rim. The other hand changes between two controls, "from" and "to",
-- with its fingers turned inwards by "turn".
local decks = {
    -- Jo runs a single turntable. The left hand changes between its start button and the near rim.
    rubyrooms={cue="right",mix="left",lean=0.27,turn=0.4,record={0.24,0.996,0.51},
        from={-0.025,0.972,0.448},to={-0.1,0.996,0.475}},
    -- A fader and the knob of the same channel.
    aftercut={cue="right",mix="left",lean=0.2,turn=0.08,record={0.12,1.156,0.56},
        from={0.312,1.1295,0.61},to={0.312,1.1385,0.451}},
    velvetfinch={cue="left",mix="right",lean=0.17,turn=0.08,record={0.2,1.156,0.55},
        from={0.327,1.1295,0.58},to={0.327,1.1385,0.421}},
}

function DJs.new()
    local set = setmetatable({},DJs)
    for _,p in ipairs(Sites) do
        local dj,look = p.dj,Look.neutral()
        for field,value in pairs(residents[p.id]) do look[field]=value end
        local actor = {id=0,name=dj.name,x=p.origin.x+dj.x,z=p.origin.z+dj.z,yaw=dj.yaw,speed=0,
            state={look=Look.encode(look),wave=0,floor=0}}
        set[#set+1] = {actor=actor,deck=decks[p.id],avatar=Avatar.new()}
    end
    return set
end

-- Push the record along its rim with three fingertips, let go and come back on the beat.
local function cue(work,hand,spot,t)
    local free = Pose.pulse(t%6.28,4.1,4.7,5.6,6.2)
    work:touch(hand,"tips",spot[1]+0.012*(1-free)*sin(4*t),spot[2]+0.03*free,spot[3]-0.015*free,0.1)
end

-- Rest on one control, then lift the hand over to the other. Return how busy the hand is.
local function mix(work,hand,from,to,turn,t)
    local u = t%9.42
    local s = Pose.pulse(u,2.8,3.5,7.1,7.8)
    local lift = 4*s*(1-s)
    work:touch(hand,"tips",from[1]+(to[1]-from[1])*s,from[2]+(to[2]-from[2])*s+0.03*lift,from[3]+(to[3]-from[3])*s,turn)
    return Pose.pulse(u,2.2,2.8,4.1,4.9)+Pose.pulse(u,6.5,7.1,8.2,9)
end

-- Nod to the record, follow the busy hand and check the dance floor now and then.
local function perform(set,time,t)
    local a,v,deck = set.actor,set.avatar,set.deck
    v:animate(a,time)
    v.motion.ground = 0.01
    set.work = set.work or Worktop.new(v.motion,a)
    local work,beat = set.work,sin(8*t)
    local record,control = work[deck.cue],work[deck.mix]
    cue(work,record,deck.record,t)
    local busy = mix(work,control,deck.from,deck.to,deck.turn,t)
    local yaw,pitch = work:sight(record)
    local turn,tilt = work:sight(control)
    yaw,pitch = yaw+(turn-yaw)*busy,pitch+(tilt-pitch)*busy
    local glance = max(0,sin(0.63*t))^4
    yaw,pitch = yaw*(1-glance)+0.17*sin(1.7*t)*glance,pitch+(-0.09-pitch)*glance
    work:pose(deck.lean+0.012*beat,yaw,pitch+0.05*beat)
    set.time = time
end

-- The reflection and the main pass see the same hands and the same glance towards the floor.
function DJs:draw(renderer,eye,time)
    for i,set in ipairs(self) do
        local a = set.actor
        local d = (eye.x-a.x)^2+(eye.z-a.z)^2
        if d<30^2 then
            if time~=set.time then perform(set,time,time+i*2.7) end
            set.avatar:draw(renderer,a,time,sqrt(d))
            set.avatar:contacts(renderer,eye)
        end
    end
end

return DJs
