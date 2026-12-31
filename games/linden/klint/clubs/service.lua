local Hands = require("games.linden.character.animation.hands")
local Pose = require("games.linden.character.interactions.pose")
local Service = {}
local sin,cos,max = math.sin,math.cos,math.max

local function spread(fold,x,z,turn) fold.x,fold.z,fold.turn = x,z,turn end

-- Wipe short loops with a folded cloth between the taps and the glasses. The other hand steadies the body.
function Service.wipe(work,top,t,busy)
    local x,z = 0.125+0.016*busy*sin(1.9*t),0.435+0.045*busy*cos(1.9*t)
    work:touch(work.left,"palm",0.15,top,0.42,0.1)
    work:touch(work.right,"cloth",x,top+work.fold.height,z,0.12-0.1*busy*sin(1.9*t))
    spread(work.fold,x,z+0.03,work.right.turn)
end

-- Lean on both palms. Now and then the fingers of one hand follow the record, little finger first.
function Service.lean(work,top,t,busy)
    work:touch(work.left,"palm",0.28,top,0.41,0.05)
    work:touch(work.right,"palm",0.26,top,0.42,0.12)
    local shape,play = work.right.shape,busy*Pose.ease(sin(0.37*t),0.1,0.5)
    for i=1,4 do shape[i] = shape[i]-0.26*play*max(0,sin(6.6*t+0.7*i))^3 end
end

-- Stroke a linen napkin flat, also while looking around. Offer the finished drink with an open palm to a guest only.
function Service.smooth(work,top,t,_,guest)
    local right,busy,offer = work.right,1-guest,guest*Pose.ease(sin(0.45*t),0.45,0.8)
    local lift = 0.022*busy*max(0,-cos(1.5*t))+0.12*offer
    work:touch(work.left,"palm",0.2,top,0.41,0.25)
    work:touch(right,"cloth",0.14+0.13*offer,top+work.fold.height+lift,0.43+0.035*busy*sin(1.5*t)+0.04*offer,
        0.15-0.4*offer)
    right.roll = 2.1*offer
    Hands.mix(right.shape,Hands.open,offer)
    spread(work.fold,0.14,0.46,0.08)
end

return Service
