local M = require("games.linden.scenery.materials")
local surface = require("games.linden.klint.expressway.surface")
local Deck = require("games.linden.klint.expressway.deck")
local Foot = require("games.linden.klint.expressway.retaining.foot")
local Steel = require("games.linden.klint.expressway.steel")
local Column = require("games.linden.klint.expressway.column")
local Mesh = {}
local iron, rust, zinc = M.iron+0x323d40, M.iron+0x794435, M.iron+0x5c6360
local coat = Steel.coat
local concrete, base = M.concrete+0x726f67, M.concrete+0x555753
local galvanized,glint = M.iron+0x838a89,M.iron+0xaeb4b1

-- Roll the traffic face into two ridges. Each panel follows its own grade and tangent.
function Mesh.rail(k,x,y,z,u,v,w,side,reflect)
    local width = math.sqrt((u-x)^2+(w-z)^2)
    local rise = v-y
    k = k:at(x,y,z,math.deg(math.atan2(z-w,u-x)))
    local function strip(a,l,b,r,color)
        if side<0 then a,b,l,r = b,a,r,l end
        l,r = l*side,r*side
        k:tri(-0.02,a,l,-0.02,b,r,width+0.02,b+rise,r,color)
        k:tri(-0.02,a,l,width+0.02,b+rise,r,width+0.02,a+rise,l,color)
    end
    if k.detail<2 then
        strip(0.52,-0.068,0.59,-0.19,iron)
        strip(0.59,-0.19,0.65,-0.19,galvanized)
        strip(0.65,-0.19,0.71,-0.1,glint)
        strip(0.71,-0.1,0.77,-0.19,iron)
        strip(0.77,-0.19,0.83,-0.19,galvanized)
        strip(0.83,-0.19,0.9,-0.068,glint)
    else
        strip(0.52,-0.14,0.9,-0.14,galvanized)
    end
    strip(0.9,-0.068,0.52,-0.068,iron)
    if k.detail==3 then return end
    local n = math.max(1,math.floor(width/3.2+0.5))
    for i=1,n do
        local t = (i-0.5)/n
        local a,h = width*t,rise*t
        Steel.stand(k,a,h+0.5,side*0.036,0.15,0.92,0.212,iron)
        if k.detail==0 then
            Steel.stand(k,a,h+0.088,side*0.02,0.32,0.069,0.34,galvanized)
            Steel.stud(k,a,h+0.71,-side*0.149,0.045,-side,glint)
        end
        if reflect and i%2==1 and k.detail<2 then
            k:box(a,h+0.96,0,0.09,0.21,0.27,0x35393b)
            k:box(a,h+0.975,0,0.116,0.11,0.19,0x18eee2bb)
        end
    end
end

-- A paired sodium luminaire above the centre divider.
function Mesh.lamp(k,x,y)
    k:post(x,y+0.93,0,0.12,5.97,iron,0.065,k.detail==0 and 14 or 6)
    for s = -1,1,2 do
        k:rod(x,y+6.46,0, x,y+7.25,s*3.2,0.088,iron)
        k:box(x,y+7.25,s*3.2,0.56,0.22,1.28,zinc)
        k:box(x,y+7.1,s*3.2,0.46,0.098,1.15,0x18ffd594)
        if k.detail < 2 then
            k:rod(x,y+5.88,0, x,y+7.08,s*2.52,0.05,zinc)
        end
    end
    if k.detail < 2 then
        k:post(x,y+1.07,0,0.18,0.42,zinc)
        k:post(x,y+1.28,0,0.19,0.078,rust)
    end
end

-- Keep all crossheads above the clearance envelope of the street below. They reach a centimetre below the girders.
function Mesh.pier(k,p)
    local x = p.column
    k:bevel(x,7.575,0,2.4,0.94,Deck.width-0.14,concrete,0.089)
    for s = -1,1,2 do
        local z = s*Deck.column
        local u,v = p.x+p.c*x+p.s*z,p.z-p.s*x+p.c*z
        local curb = p.x==984 and p.z-p.s*x==11856 and s==-1
        Column(k:at(x,0,z),u,v,curb)
        if curb and k.detail==0 then Foot.pier(k:at(x,0,z)) end
    end
end

function Mesh.marine(k,x)
    k:bevel(x,-5.69,0,6.6,7.3,Deck.width+1.82,base,0.14)
    k:bevel(x,2.51,0,4.52,9.52,Deck.width-1.92,concrete,0.13)
    k:bevel(x,7.59,0,5.33,0.94,Deck.width-0.05,base,0.11)
    if k.detail > 1 then return end
    k:box(x,-1.92,0,5.55,0.58,Deck.width+0.21,iron)
    for s = -1,1,2 do
        k:box(x,0.12,s*(Deck.edge-0.92),4.26,4.11,0.37,base)
        k:box(x,4.75,s*(Deck.edge-0.94),0.49,4.58,0.28,rust)
        k:box(x,5.04,s*(Deck.edge-0.77),0.36,0.45,0.16,0x18fa8245)
    end
end

-- The steel webs sit inside the slab edge. Rivet plates and runoff only stream nearby.
local function girder(k,a,b,s,water)
    local x,z = (a+b)/2,Deck.girder*s
    local steel = water and coat.lattice or coat.plate
    k:box(x,7.87,z,b-a,1.28,0.24,steel)
    k:box(x,7.22,z,b-a,0.21,0.75,coat.plate)
    if k.detail >= 2 then return end
    k:box(x,8.43,z,b-a,0.17,0.66,coat.plate)
    k:box(x,7.95,s*2.42,b-a,1.14,0.42,coat.plate)
    for u = a+2,b-1,4 do
        k:box(u,7.87,z,0.126,1.19,0.58,steel)
        if water then
            local l,r = math.max(a,u-2),math.min(b,u+2)
            k:rod(l,7.33,z+s*0.16, r,8.37,z+s*0.16,0.09,coat.plate)
        end
        if k.detail == 0 then
            k:box(u+0.12,8.67,s*(Deck.edge-0.003),0.14,0.42,0.03,0x595950)
            for i = -1,1 do
                Steel.stud(k,u,7.86+0.388*i,z+s*0.294,0.085,s,Steel.rivet)
            end
        end
    end
end

-- Frame-local X follows traffic. Split the frame wherever the gradient changes.
function Mesh.span(k,a,b,height,junction,water)
    surface(k,a,b,height,junction,Mesh.rail)
    if height(a) ~= height(b) then return end
    k = k:at(0,height(a)-9,0)
    for s = -1,1,2 do girder(k,a,b,s,water) end
    if k.detail < 2 then
        for x = a+4,b-1,8 do k:box(x,8.04,0,0.28,0.86,Deck.width-1.2,coat.plate) end
    end
end

return Mesh
