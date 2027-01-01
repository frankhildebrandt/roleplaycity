local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local plot = require("games.linden.klint.gateway.plots").freight
local maroon,mustard = M.lacquer+0x5b1f2a,0xd8a032
local sheet,rib = M.plaster+0xcfc8b8,M.plaster+0xbdb5a4
local frame,rubber,zinc = M.lacquer+0x2a2c2d,0x1e2021,M.iron+0xa4aaab
local stone,glass = M.concrete+0x9a9486,M.glass+0x3c4f55
local width,depth,height = 24,21,8.2
local office,dock = 7.2,1.14
local gates = {-9.4,-4.7,0}

-- Two bulkheads with an arrow between them: goods go through. Sizes in metres times the scale, seen from +Z.
local function signet(k,size,glow)
    local ink = (glow or 0)+mustard
    for s=-1,1,2 do k:box(s*0.44*size,0,0,0.13*size,0.9*size,0.03,ink) end
    k:box(-0.1*size,0,0,0.38*size,0.17*size,0.03,ink)
    k:tri(0.06*size,-0.25*size,0.016,0.32*size,0,0.016,0.06*size,0.25*size,0.016,ink)
end

-- A sectional door between two bumpers. The shelter seals a truck that has backed up to it.
local function gate(k,i)
    k:bevel(0,dock+1.55,0.06,3.5,3.3,0.16,frame,0.05)
    k:box(0,dock+1.45,0.15,2.9,2.9,0.03,zinc)
    for y=1,5 do k:box(0,dock+y*0.48,0.17,2.9,0.02,0.02,frame) end
    k:box(0,dock+2.15,0.17,1.1,0.3,0.02,glass)
    for s=-1,1,2 do
        k:bevel(s*1.66,dock+1.5,0.42,0.42,3.3,0.66,rubber,0.1)
        k:box(s*1.2,0.72,0.42,0.3,0.7,0.24,rubber)
        k:box(s*1.66,dock+1.5,0.755,0.07,3,0.01,M.chalk+mustard)
    end
    k:bevel(0,dock+3.32,0.42,3.76,0.5,0.66,rubber,0.1)
    k:box(0,dock+0.02,0.36,2.3,0.05,0.5,zinc)
    k:bevel(0,dock+4.1,0.5,0.9,0.14,0.4,frame,0.04)
    k:box(0,dock+4.02,0.5,0.8,0.02,0.3,0x18ffe2b0)
    if k.detail>0 then return end
    k:bevel(2.2,1.7,0.1,0.28,0.42,0.14,0x3b4143,0.02)
    for j=0,1 do k:ball(2.2,1.78-j*0.15,0.18,0.03,j==0 and 0x3fa05c or 0xbb3630) end
end

-- Offices on two floors turn the corner behind long panes.
local function offices(k)
    local x,w,d = width/2-office/2,office,10
    k:bevel(x,height/2+0.25,-d/2+0.9,w+0.5,height+0.9,d,maroon,0.9,0.08,true)
    for level=0,1 do
        local y = 1.75+level*3.5
        for side=0,1 do
            local f = side==0 and k:at(x,y,0.9) or k:at(x+w/2+0.25,y,-d/2+0.9,90)
            local span = side==0 and 5.4 or 8
            f:box(0,0,0.02,span,2,0.06,level==0 and M.lit+0x6d6a5c or glass)
            for i=0,4 do f:box((i/4-0.5)*span,0,0.07,0.06,2.06,0.08,frame) end
            for s=-1,1,2 do f:box(0,s*1.02,0.07,span+0.06,0.07,0.12,frame) end
        end
    end
    k:bevel(x-1.2,3.05,1.7,2.6,0.16,1.7,frame,0.1,0.06)
    k:box(x-1.2,1.15,0.98,1.3,2.3,0.06,frame)
    k:box(x-1.2,1.2,1.02,1.1,2.06,0.03,glass)
    k:box(x-1.2,2.95,1.7,1.4,0.03,0.2,0x18ffe2b0)
end

local function hall(k)
    k:bevel(-office/2+0.2,height/2,-depth/2,width-office+0.6,height,depth,sheet,0.3,0.1)
    k:box(width/2-office/2,height/2-0.3,-depth/2-4,office,height-0.6,depth-8,sheet)
    k:box(-office/2,height-0.75,0.03,width-office,0.9,0.1,maroon)
    k:box(-office/2,height-1.27,0.05,width-office,0.09,0.1,M.lacquer+mustard)
    k:bevel(0,height+0.06,-depth/2,width+0.5,0.26,depth+0.4,M.roof+0x54585a,0.3,0.08)
    k:box(-office/2,dock/2,0.05,width-office,dock,0.3,stone)
    if k.detail>1 then return end
    for i=0,27 do k:box(-width/2+0.3+i*0.6,(height+dock)/2-0.6,0.01,0.05,height-dock-1.3,0.05,rib) end
    for i=-5,5 do
        for s=-1,1,2 do k:box(s*width/2+(s<0 and -0.02 or 0),height/2,-depth/2+i*1.9,0.1,height,0.14,rib) end
    end
    for i=-1,1 do
        k:bevel(i*6-3,height+0.5,-depth/2,2.4,0.7,4.6,zinc,0.1,0.06)
        k:box(i*6-3,height+0.88,-depth/2,2.1,0.05,4.3,glass)
    end
end

-- Steps at the north end lead up to the dock.
local function steps(k)
    for i=0,5 do k:box(-width/2+0.7,dock*(6-i)/12,0.45+i*0.3,1.1,dock*(6-i)/6,0.3,stone) end
    for s=-1,1,2 do
        local x = -width/2+0.7+s*0.5
        k:rod(x,dock+0.95,0.2,x,1.05,2.1,0.025,M.lacquer+mustard,8)
        k:rod(x,0,2.1,x,1.05,2.1,0.025,M.lacquer+mustard,8)
    end
end

local function building(k)
    hall(k)
    offices(k)
    if k.detail<3 then
        for i,x in ipairs(gates) do gate(k:at(x,0,0.06),i) end
        signet(k:at(-9.3,height-0.75,0.1),0.66)
        signet(k:at(width/2+0.34,height-0.95,-5,90),0.9)
    end
    if k.detail<2 then steps(k) end
end

-- The yard reaches from the kerb to the dock. Lines guide the trucks backwards to the gates.
local function yard(k)
    Paint.sheet(k,0,0.026,9.6,width+1,19,M.asphalt+0x4c4b49)
    Paint.sheet(k,0,0.031,1.9,17,3.8,M.concrete+0x827d72)
    if k.detail>1 then return end
    for _,x in ipairs(gates) do
        for s=-1,1,2 do Paint.sheet(k,x+s*1.72,0.036,7.2,0.12,12.6,M.chalk+mustard) end
    end
    for i=0,2 do Paint.sheet(k,5.4+i*2.7,0.036,4.3,0.1,4.8,M.chalk+0xd8d2c0) end
end

local function pallets(k)
    for i=0,2 do
        k:box(0,0.07+i*0.15,0,1.2,0.1,0.8,M.planks+0x9a7448)
        for s=-1,1 do k:box(s*0.5,0.02+i*0.15,0,0.12,0.09,0.8,M.planks+0x7c5c39) end
    end
end

local function fence(k,length)
    k:box(0,0.15,0,length,0.3,0.22,stone)
    for i=0,math.floor(length/2.4) do k:box(-length/2+i*2.4+0.05,1.1,0,0.08,1.7,0.08,frame) end
    for _,y in ipairs({0.45,1.85}) do k:box(0,y,0,length,0.05,0.05,frame) end
    if k.detail>1 then return end
    for i=1,math.floor(length/0.16)-1 do k:box(-length/2+i*0.16,1.15,0,0.022,1.4,0.022,frame) end
end

-- The mark stands at the gateway without the name, which is on the hall behind it.
local function totem(k)
    k:bevel(0,0.2,0,2.1,0.4,1,stone,0.1,0.05)
    k:bevel(0,2.9,0,1.7,5.2,0.5,maroon,0.14,0.08,true)
    k:box(0,1,0,1.72,0.06,0.52,M.lacquer+mustard)
    for side=0,180,180 do signet(k:at(0,0,0,side):at(0,4.3,0.27),1.2,0x18000000) end
end

-- The docks face west towards Approach Road, so that the yard shows from the terminal.
return function(site)
    local x,z = plot.x+1,plot.z
    local function at(u,v) return x-v,z+u end
    local function part(draw,u,v,turn,...)
        local a,b = at(u,v)
        site.part(draw,a,b,-90+(turn or 0),...)
    end
    local function solid(u,v,w,d,h,y)
        local a,b = at(u,v)
        site.solid(a,b,d,w,h,y)
    end
    part(building,0,0)
    part(yard,0,0)
    solid(0,-depth/2,width,depth,height)
    solid(width/2-office/2+0.1,0.45,office+0.3,0.9,height+0.7)
    for _,gateX in ipairs(gates) do solid(gateX,0.42,3.7,0.7,1.2) end
    for i=0,5 do solid(-width/2+0.7,0.45+i*0.3,1.1,0.3,dock*(6-i)/6) end
    for i=0,1 do
        part(pallets,3.1+i*0.1,1.4+i*1.5,i*14)
        solid(3.1+i*0.1,1.4+i*1.5,1.3,0.95,0.5)
    end
    for s=-1,1,2 do
        part(fence,s*(width/2+0.3),9.2,90,17)
        solid(s*(width/2+0.3),9.2,0.25,17,1.95)
    end
    part(totem,width/2-0.6,19.4,62)
    solid(width/2-0.6,19.4,1.6,1.6,5.4)
    for _,gateX in ipairs(gates) do
        local a,b = at(gateX,1.6)
        site.light(a,5.1,b,8,0xffdca6,1.5)
    end
    local a,b = at(width/2-office/2-1.2,2.2)
    site.light(a,2.7,b,5,0xffdca6,1.2)
    a,b = at(-3.1,0.17)
    site.sign("Bulkhead Freight",a,height-0.75,b,-90,0.92,mustard)
end
