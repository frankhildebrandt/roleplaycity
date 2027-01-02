local Staff = require("games.linden.klint.clubs.staff")
local Venues = require("games.linden.klint.clubs.venues")
local Worktop = require("games.linden.klint.clubs.worktop")
local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local Pose = require("games.linden.character.interactions.pose")
local DJs = Staff.crew()
local atan,sin,max = math.atan2,math.sin,math.max

local residents = {
    rubyrooms={body=2,skin=3,age=2,hair=9,color=4,outfit=1,trousers=3,dye=3,pants=8,earL=3,earR=3},
    aftercut={body=1,skin=5,hair=17,color=1,outfit=4,trousers=2,dye=2,pants=2,wristR=3,neck=10},
    velvetfinch={body=2,skin=4,age=2,hair=7,color=1,outfit=3,trousers=3,dye=1,pants=8,glasses=4,neck=2},
    klintsaltlight={body=1,skin=2,hair=12,color=3,outfit=3,trousers=1,dye=4,pants=8,glasses=2,wristL=5},
}

-- What each hand works on: metres outwards from the middle of the body, above the booth floor and ahead.
-- "record" is a spot near the rim. The other hand changes between two controls, "from" and "to",
-- with its fingers turned inwards by "turn". The middle fingertip lands 8 mm ahead of these points.
-- "show" is the turn to something worth a look between two tasks. "nod" replaces the quicker beat of the head.
local decks = {
    -- Jo runs a single turntable. The left hand changes between its start button and the near rim.
    -- Her glance goes to the pole on the stage, 6.75 m to the left and 10.85 m ahead.
    rubyrooms={cue="right",mix="left",lean=0.27,turn=0.4,record={0.24,0.996,0.51},
        from={-0.027,0.966,0.439},to={-0.1,0.996,0.475},
        show=atan(6.75,10.85)},
    -- A fader and the headphone knob in line with it at the edge of the mixer. Cam nods once a second, twice in every
    -- step of the dancers.
    aftercut={cue="right",mix="left",lean=0.2,turn=0.08,record={0.12,1.156,0.56},
        from={0.306,1.13,0.602},to={0.306,1.1385,0.443},
        nod=2*math.pi},
    velvetfinch={cue="left",mix="right",lean=0.17,turn=0.08,record={0.2,1.156,0.55},
        from={0.321,1.13,0.572},to={0.321,1.1385,0.413}},
    -- The same equipment as in Aftercut on the open-air stage, 1.31 m higher.
    klintsaltlight={cue="right",mix="left",lean=0.2,turn=0.08,record={0.12,2.466,0.56},
        from={0.306,2.44,0.602},to={0.306,2.4485,0.443}},
}

function DJs.new()
    local set = setmetatable({},DJs)
    for i,p in ipairs(Venues) do
        local dj,look = p.dj,Look.neutral()
        for field,value in pairs(residents[p.id]) do look[field]=value end
        local actor = {id=0,name=dj.name,x=p.origin.x+dj.x,z=p.origin.z+dj.z,yaw=dj.yaw,speed=0,
            state={look=Look.encode(look),wave=0,floor=0}}
        set[i] = {actor=actor,floor=dj.floor or 0.01,phase=i*2.7,deck=decks[p.id],avatar=Avatar.new()}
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

-- Nod to the record, follow the busy hand and check the dance floor or the show now and then.
function DJs.perform(set,time,_,distance)
    local a,v,deck,t = set.actor,set.avatar,set.deck,time+set.phase
    v:animate(a,time,nil,nil,nil,distance)
    if v.hidden then return end
    v.motion.ground = set.floor
    set.work = set.work or Worktop.new(v.motion,a)
    local work,beat = set.work,sin(8*t)
    local record,control = work[deck.cue],work[deck.mix]
    cue(work,record,deck.record,t)
    local busy = mix(work,control,deck.from,deck.to,deck.turn,t)
    local yaw,pitch = work:sight(record)
    local turn,tilt = work:sight(control)
    yaw,pitch = yaw+(turn-yaw)*busy,pitch+(tilt-pitch)*busy
    local glance = max(0,sin(0.63*t))^4
    local sway = 0.17*sin(1.7*t)
    yaw,pitch = yaw*(1-glance)+sway*glance,pitch+(-0.09-pitch)*glance
    local nod = deck.nod and sin(deck.nod*time) or beat
    work:pose(deck.lean+0.012*beat,yaw,pitch+0.05*nod,deck.show and glance*(deck.show-sway))
    set.time = time
end

return DJs
