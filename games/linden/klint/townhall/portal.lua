-- The stone porch under the tower with its terrace, steps and ramp. Heights count from the ground floor.
local M = require("games.linden.scenery.materials")
local Site = require("games.linden.klint.townhall.site")
local Arch = require("games.linden.klint.townhall.arch")
local Portal = {}
local low,roof,spring = -Site.drop,4.95,2.3
local porch,terrace,steps,ramp = Site.porch,Site.terrace,Site.steps,Site.ramp
local front = -Site.d/2
local iron,brass,glow = M.iron+0x24302d,0xb08d52,0x01ffe3b4
local paving = M.flags+0xa79f8d
local rail = 0.95

-- Short balustrades leave the steps and the head of the ramp open: middle, width and depth.
local function balustrades()
    local edge = terrace.half-0.1
    local gap = (edge+0.1-steps.half)/2
    local list = {}
    for s=-1,1,2 do list[#list+1] = {s*(steps.half+gap),terrace.front+0.1,2*gap,0.2} end
    list[#list+1] = {edge,(terrace.front+0.2+front)/2,0.2,front-terrace.front-0.2}
    list[#list+1] = {-edge,(ramp.front+front)/2,0.2,front-ramp.front}
    return list
end

local parapets = balustrades()

local function balustrade(k,x,z,w,d,y)
    k:box(x,y+0.07,z,w,0.14,d,M.concrete+0xcfc4aa)
    k:box(x,y+rail-0.06,z,w+0.04,0.12,d+0.04,M.concrete+0xd9ceb4)
    if k.detail>1 then return k:box(x,y+rail/2,z,w*0.9,rail,d*0.5,M.concrete+0xcfc4aa) end
    local length = math.max(w,d)
    local n = math.max(2,math.floor(length/(k.detail==0 and 0.26 or 0.5)))
    for i=1,n do
        local u = (i-(n+1)/2)*length/n
        k:post(x+(w>d and u or 0),y+0.14,z+(w>d and 0 or u),0.05,rail-0.26,M.concrete+0xd9ceb4,0.07,6)
    end
end

local function slope(u)
    return low*(ramp.right-u)/(ramp.right-ramp.left)
end

-- The ramp is a wedge with a kerb and a handrail on both sides.
local function incline(k)
    local a,b,z1,z2 = ramp.left,ramp.right,ramp.back,ramp.front
    k:tri(a,low+0.004,z1,a,low+0.004,z2,b,0,z2,paving)
    k:tri(a,low+0.004,z1,b,0,z2,b,0,z1,paving)
    for _,z in ipairs({z1,z2}) do
        local s = z==z1 and -1 or 1
        local p,q = z==z1 and a or b,z==z1 and b or a
        k:tri(p,p==b and 0 or low,z,q,q==b and 0 or low,z,b,low,z,M.concrete+0xc4b99f)
        if k.detail<3 then k:rod(a,low+0.06,z+s*0.05,b,0.06,z+s*0.05,0.09,M.concrete+0xd9ceb4,4) end
        if k.detail<2 then
            for _,h in ipairs({0.55,rail}) do k:rod(a,low+h,z,b,h,z,0.028,iron,6) end
            for i=0,6 do
                local u = a+(b-a)*i/6
                k:post(u,slope(u),z,0.024,rail-0.01,iron)
            end
        end
    end
end

local function stairs(k)
    local n,rise = steps.count,Site.drop/steps.count
    for i=1,n-1 do
        local y = -i*rise
        k:box(0,(y+low)/2,terrace.front-(i-0.5)*steps.tread,2*steps.half,y-low,steps.tread,M.concrete+0xcfc4aa)
        if k.detail==0 then
            k:box(0,y-0.02,terrace.front-i*steps.tread-0.01,2*steps.half-0.006,0.05,0.03,M.concrete+0xdfd5bd)
        end
    end
    local run = (n-1)*steps.tread
    for s=-1,1,2 do
        k:box(s*(steps.half+0.2),low/2+0.06,terrace.front-run/2,0.4,Site.drop+0.12,run,M.concrete+0xd9ceb4)
        if k.detail<2 then
            k:post(s*(steps.half+0.2),0.12,terrace.front-run+0.25,0.13,0.06,brass,0.16,10)
            k:post(s*(steps.half+0.2),0.18,terrace.front-run+0.25,0.05,1.5,iron,nil,8)
            k:oval(s*(steps.half+0.2),1.84,terrace.front-run+0.25,0.2,0.2,0.2,12,glow)
        end
    end
    if k.detail>1 then return end
    k:rod(0,low+rail,terrace.front-run,0,rail,terrace.front,0.028,brass,6)
    for i=0,2 do k:post(0,low+i*Site.drop/2,terrace.front-run+i*run/2,0.024,rail,brass) end
end

-- A single arch carries the balcony below the council window.
local function entrance(k,s)
    local depth = front-porch.front
    local pier = porch.half-porch.opening
    local parapet = depth-0.2-Site.tower.proud
    for side=-1,1,2 do
        local x = side*(porch.opening+pier/2)
        k:box(x,roof/2,porch.front+depth/2,pier,roof,depth,s.stone)
        k:box(x,0.2,porch.front+depth/2-0.03,pier+0.12,0.4,depth+0.06,s.stone)
        if k.detail<2 then
            k:box(x,2.5,porch.front+depth/2-0.03,pier+0.1,0.16,depth+0.06,s.stone)
            for i=1,4 do k:box(x,0.4+i*0.46,porch.front-0.012,pier+0.03,0.03,0.03,0x8f856f) end
        end
    end
    local face = k:at(0,spring,porch.front,180)
    Arch.wall(face,porch.opening,roof-spring,0,depth,s.stone,k.detail==0 and 16 or 8)
    k:box(0,roof+0.06,porch.front+depth/2-0.08,2*porch.half+0.36,0.2,depth+0.2,s.stone)
    if k.detail>2 then return end
    balustrade(k,0,porch.front+0.12,2*porch.half,0.2,roof+0.16)
    for side=-1,1,2 do balustrade(k,side*(porch.half-0.1),porch.front+0.2+parapet/2,0.2,parapet,roof+0.16) end
    if k.detail>1 then return end
    Arch.ring(face,porch.opening,porch.opening+0.3,0.04,s.stone,k.detail==0 and 16 or 8)
    face:box(0,porch.opening+0.14,0.05,0.3,0.44,0.14,s.stone)
    k:post(0,3.3,porch.front+1,0.012,0.6,iron)
    k:box(0,3.13,porch.front+1,0.28,0.36,0.28,glow)
    for side=-1,1,2 do k:box(0,3.13+side*0.2,porch.front+1,0.34,0.05,0.34,iron) end
end

function Portal.draw(k,s)
    local d = front-terrace.front
    k:box(0,low/2,terrace.front+d/2,2*terrace.half,Site.drop,d,paving)
    stairs(k)
    incline(k)
    entrance(k,s)
    if k.detail<3 then for _,p in ipairs(parapets) do balustrade(k,p[1],p[2],p[3],p[4],0) end end
end

function Portal.build(b)
    local depth = front-porch.front
    local pier = porch.half-porch.opening
    for side=-1,1,2 do b:solid(side*(porch.opening+pier/2),roof/2,porch.front+depth/2,pier,roof,depth) end
    for _,p in ipairs(parapets) do b:solid(p[1],rail/2,p[2],p[3],rail,p[4]) end
    local run = (steps.count-1)*steps.tread
    for side=-1,1,2 do b:solid(side*(steps.half+0.2),low/2+0.5,terrace.front-run/2,0.4,Site.drop+1,run) end
    for i=1,6 do
        local w = (ramp.right-ramp.left)/6
        local u = ramp.left+(i-0.5)*w
        local top = slope(u+w/2)+rail
        for _,z in ipairs({ramp.back-0.05,ramp.front+0.05}) do b:solid(u,(top+low)/2,z,w,top-low,0.1) end
    end
    b:light(0,2.85,porch.front+1,7,0xffdca6,1.2)
    b:light(0,2.2,terrace.front-run+0.2,9,0xffdca6,1)
    b:sign(Site.house.name,0,roof-0.36,porch.front-0.03,0.34,180,0x2b2a27)
end

return Portal
