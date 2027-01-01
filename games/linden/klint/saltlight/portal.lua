local Site = require("games.linden.klint.saltlight.site")
local Brand = require("games.linden.klint.saltlight.brand")
local F = require("games.linden.klint.saltlight.finish")
local Portal = {}
local p,floor = Site.portal,Site.levels.deck
local sin,cos,pi = math.sin,math.cos,math.pi
local width = p.u2-p.u1

-- One wall with a round arch on the axis. Its two faces, the reveal and the crown share the same curve.
local function arch(k)
    local n = k.detail==0 and 24 or k.detail==1 and 14 or 8
    local y,v = p.spring,-p.half
    for i=1,n do
        local a = pi-pi*i/n
        local h,w = p.spring+p.half*sin(a),p.half*cos(a)
        for s=-1,1,2 do
            local u = s>0 and p.u2 or p.u1
            local l,r,ly,ry = v,w,y,h
            if s>0 then l,r,ly,ry = w,v,h,y end
            k:tri(u,ly,l,u,ry,r,u,p.h,r,F.lime)
            k:tri(u,ly,l,u,p.h,r,u,p.h,l,F.lime)
        end
        k:tri(p.u1,y,v,p.u2,y,v,p.u2,h,w,F.lime)
        k:tri(p.u1,y,v,p.u2,h,w,p.u1,h,w,F.lime)
        if k.detail<2 then k:rod(p.u1-0.01,y,v,p.u1-0.01,h,w,0.035,F.brass,5) end
        y,v = h,w
    end
end

local function piers(b)
    for s=-1,1,2 do
        local v1,v2 = math.min(s*p.half,s*p.v),math.max(s*p.half,s*p.v)
        b:wall(p.u1,p.u2,v1,v2,-0.2,p.h,F.lime)
        b:box(p.u1-0.04,p.u2+0.04,v1-0.04,v2+0.04,floor-0.1,floor+0.28,F.plinth,1)
        b:box(p.u1-0.02,p.u1,s*p.half-0.02,s*p.half+0.02,floor+0.28,p.spring,F.brass,1)
    end
    b:solid(p.u1,p.u2,-p.half,p.half,p.spring+p.half*0.8,p.h)
end

-- Two bronze lanterns and the lit signet lead guests from the cars to the passage.
local function lanterns(b)
    for s=-1,1,2 do
        local v = s*3.7
        b:box(p.u1-0.3,p.u1,v-0.05,v+0.05,3.02,3.1,F.brass,1)
        b:box(p.u1-0.34,p.u1-0.1,v-0.12,v+0.12,2.3,2.98,F.glow,2)
        b:box(p.u1-0.37,p.u1-0.07,v-0.15,v+0.15,2.98,3.03,F.brass,1)
        b:box(p.u1-0.37,p.u1-0.07,v-0.15,v+0.15,2.25,2.3,F.brass,1)
        b:light(p.u1-0.6,2.6,v,6.5,F.warm,1.1)
    end
end

function Portal.build(b)
    b:draw((p.u1+p.u2)/2,0,3,arch)
    piers(b)
    b:box(p.u1-0.08,p.u2+0.08,-p.v-0.08,p.v+0.08,p.h,p.h+0.12,F.coping)
    b:draw(p.u1,0.1,1,function(k) Brand.signet(k:at(p.u1-0.03,6.37,0,-90),0,0,0,0.62,F.brass) end)
    lanterns(b)
    b:light(0.2,4.6,0,5.5,F.warm,0.8)
end

return Portal
