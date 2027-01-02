local Site = require("games.linden.klint.saltlight.site")
local F = require("games.linden.klint.saltlight.finish")
local M = require("games.linden.scenery.materials")
local Brand = require("games.linden.klint.saltlight.brand")
local House = {}
local h,floor = Site.hall,Site.levels.deck
local t,top,mid = h.wall,h.ceiling,h.passage
local inner = top-floor

-- Outer walls are closed towards the road and both neighbours. Narrow lit slits break the long facade.
local function shell(b)
    for s=-1,1,2 do
        local v1,v2 = math.min(s*mid,s*h.v2),math.max(s*mid,s*h.v2)
        b:wall(h.u1,h.u1+t,v1,v2,-0.2,top,F.lime)
        local a = s<0 and h.v1 or h.v2-t
        b:wall(h.u1,h.u2,a,a+t,-0.2,top,F.lime)
        for i=0,3 do
            local v = s*(8.2+i*3.2)
            b:box(-0.03,0.02,v-0.16,v+0.16,floor+0.7,floor+2.9,M.lit+0x6f5c40,2)
            for side=-1,1,2 do b:box(-0.05,0.02,v+side*0.18-0.02,v+side*0.18+0.02,floor+0.66,floor+2.94,F.brass,0) end
        end
    end
end

-- Both wings open to the passage through one wide gap each.
local function passage(b)
    for s=-1,1,2 do
        local a = s<0 and -mid-t or mid
        b:wall(h.u1,6.6,a,a+t,floor-0.2,top,F.lime)
        b:wall(10.4,h.u2,a,a+t,floor-0.2,top,F.lime)
        b:box(6.6,10.4,a,a+t,floor+2.75,top,F.lime)
        b:solid(6.6,10.4,a,a+t,floor+2.75,top)
        b:box(h.u1+0.5,h.u2,s*(mid-0.06)-0.03,s*(mid-0.06)+0.03,floor+0.06,floor+0.1,F.glow,1)
        b:light(3,1.5,s*2.9,4.4,F.warm,0.6)
        b:light(9,1.5,s*2.9,4.4,F.warm,0.6)
    end
    b:draw(6,0,2,function(k)
        for i=0,(k.detail==0 and 22 or 11) do
            local u = 0.9+i*(k.detail==0 and 0.49 or 0.98)
            k:box(u,top+0.05,0,0.09,0.24,2*mid+0.3,F.timber)
        end
    end)
end

-- Timber posts carry the roof along the open side. The closed end of the southern wing hides the washrooms.
local function front(b)
    for s=-1,1,2 do
        for i=0,4 do
            local v = s*(mid+0.18+i*(s<0 and 4.28 or 2.3))
            b:wall(h.u2-0.32,h.u2-0.04,v-0.14,v+0.14,floor,top,F.dark)
        end
    end
    b:wall(h.u2-t,h.u2,12.9,h.v2,floor-0.2,top,F.lime)
end

local function cubicles(b,u1,u2)
    local back = h.v2-t
    local middle = (u1+u2)/2
    for _,u in ipairs({u1+1.3,u1+2.6}) do b:wall(u-0.04,u+0.04,back-1.55,back,floor,floor+2.15,F.night) end
    for i=0,1 do b:wall(u1+i*1.3+0.04,u1+i*1.3+0.42,back-1.55,back-1.49,floor,floor+2.15,F.night) end
    b:box(u1,u1+2.6,back-1.57,back-1.47,floor+2.15,floor+2.19,F.brass,1)
    b:box(u1,u2,back-0.02,back,floor,floor+1.3,F.tile,1)
    b:light(middle,3.3,back-2.6,4.8,0xffe3bd,0.9,true)
end

-- Two washrooms share one lobby. Its screen blocks every view from the lounge, so neither needs a door.
local function washrooms(b)
    local v = 12.9
    b:wall(h.u1+t,5.2,v,v+0.2,floor,top,F.lime)
    b:wall(6.9,h.u2-t,v,v+0.2,floor,top,F.lime)
    b:box(5.2,6.9,v,v+0.2,floor+2.4,top,F.lime)
    b:solid(5.2,6.9,v,v+0.2,floor+2.4,top)
    b:wall(4.5,7.6,15.2,15.4,floor,top,F.night)
    for _,u in ipairs({4.5,7.4}) do
        b:wall(u,u+0.2,v+0.2,13.5,floor,top,F.lime)
        b:wall(u,u+0.2,14.9,h.v2-t,floor,top,F.lime)
    end
    b:solid(4.7,7.4,15.4,h.v2-t,floor,top)
    b:light(6,3.3,14.2,3.6,F.warm,0.7,true)
    cubicles(b,h.u1+t,4.5)
    cubicles(b,7.6,h.u2-t)
end

local function ceiling(b)
    for s=-1,1,2 do
        local v1,v2 = math.min(s*mid,s*h.v2),math.max(s*mid,s*h.v2)
        b:box(h.u1+t,h.u2-0.01,v1+0.1,v2-0.1,top-0.04,top,F.wood)
        b:draw(6,(v1+v2)/2,0,function(k)
            for i=0,6 do k:box(1.2+i*1.6,top-0.14,(v1+v2)/2,0.12,0.2,v2-v1-0.7,F.dark) end
        end)
    end
end

-- Guests check in at a low desk beside the axis. The signet hangs on its front.
local function reception(b)
    local u1,u2,v1,v2 = 2.4,4.9,-2.95,-2.3
    b:wall(u1,u2,v1,v2,floor,floor+1,F.timber)
    b:box(u1-0.06,u2+0.06,v1-0.06,v2+0.06,floor+1,floor+1.06,F.stone)
    b:box(u1+0.01,u2-0.01,v2-0.01,v2+0.012,floor+0.06,floor+0.1,F.glow,1)
    b:draw((u1+u2)/2,v2,1,function(k) Brand.signet(k:at((u1+u2)/2,floor+0.52,v2+0.02),0,0,0,0.62,F.brass) end)
    b:light(3.6,floor+2.3,-2,4,F.warm,0.9,true)
end

function House.build(b)
    reception(b)
    shell(b)
    passage(b)
    front(b)
    washrooms(b)
    ceiling(b)
    for _,p in ipairs({{7.5,-7},{7.5,-12.5},{7.5,-18},{6,6},{6,10.3}}) do b:light(p[1],inner+0.1,p[2],7.2,F.warm,0.95,true) end
end

return House
