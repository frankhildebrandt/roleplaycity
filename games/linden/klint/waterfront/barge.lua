-- Deck barges of the harbour. Local X runs along the hull, +Z faces the quay and Y is measured from the quay.
local M = require("games.linden.scenery.materials")
local C = require("games.linden.scenery.traces.palette")
local Quay = require("games.linden.scenery.coast.quay")
local tyre = require("games.linden.klint.waterfront.tyre")
local heap = require("games.linden.klint.freight.heap")
local Barge = {length=44, width=12.4, deck=-1.7, keel=-4.4}
local black, deck, rim = M.iron+0x24292b, M.iron+0x5b4a40, M.iron+0x3b4143
local boot, rust, ochre = M.iron+0x6d3a2d, M.iron+0x73452f, M.iron+0xb98a2c
local boxes = M.palette(M.iron,{0x2f5068,0x943d2b,0x8f9692,0x4e5e62,0x994c2e})
local half, side, rake = Barge.length/2, Barge.width/2, 3.6

-- Both ends rise from the bottom to a blunt head, so a tug can push from either side.
local function hull(k)
    local low, chin = Barge.keel, Barge.deck-0.95
    local long = half-rake
    k:box(0,(low+Barge.deck)/2,0,2*long,Barge.deck-low,Barge.width,black)
    for s = -1,1,2 do
        local a,b = s*long,s*half
        k:box((a+b)/2,Barge.deck-0.475,0,rake,0.95,Barge.width,black)
        for t = -1,1,2 do
            local x,u = s*t > 0 and a or b,s*t > 0 and b or a
            if s*t > 0 then k:tri(x,low,t*side,u,chin,t*side,x,chin,t*side,black)
            else k:tri(u,low,t*side,u,chin,t*side,x,chin,t*side,black) end
        end
        local z = s*side
        k:tri(a,low,z,b,chin,-z,b,chin,z,boot)
        k:tri(a,low,z,a,low,-z,b,chin,-z,boot)
    end
    k:box(0,Barge.deck+0.02,0,Barge.length-0.3,0.05,Barge.width-0.3,deck)
    for s = -1,1,2 do k:box(0,Barge.deck-0.1,s*side,Barge.length,0.26,0.16,rim) end
end

-- Pairs of bitts at the corners, a hatch and a manhole between them.
local function fittings(k)
    for s = -1,1,2 do
        for t = -1,1,2 do
            for i = -1,1,2 do k:post(s*(half-1.6)+i*0.34,Barge.deck,t*(side-0.6),0.13,0.62,ochre,0.13,k.detail == 0 and 10 or 5) end
        end
        k:box(s*(half-2.6),Barge.deck+0.22,0,0.9,0.4,0.9,rim)
    end
    for t = -1,1,2 do
        for i = -2,2 do tyre(k,i*8.2+t*0.9,Barge.deck-0.62,t*(side+0.2),Barge.deck) end
    end
end

-- Two lines lead to real bollards on the quay and sag a little above the gap.
local function lines(k,site)
    for _,line in ipairs(site.lines) do
        local x,z,u,v = line.x,side-0.6,line.u,line.v
        local y,w = Barge.deck+0.4,0.32
        k:cord(0.035,C.rope,{x,y,z, (x+u)/2,(y+w)/2-0.16,(z+v)/2, u,w,v})
    end
end

-- Three rows of boxes, one short row still waits for the crane.
local function containers(k)
    for _,stack in ipairs(Barge.stacks) do
        for level = 1,stack.count do
            local box = k:at(stack.x,Barge.deck+0.05+(level-1)*2.6,stack.z)
            local color = boxes[(stack.seed*3+level*2)%#boxes+1]
            if k.detail > 1 then
                box:box(0,1.3,0,6.1,2.6,2.44,color)
            else
                box.iron,box.cream = M.iron+0x383c39,0xada79a
                Quay.container(box,{color=color})
            end
        end
    end
end

-- Steel bin walls on posts hold the scrap together, dented where the grapple swings in.
local function scrap(k,site)
    local long, wide, high = 17.2, 5.1, 2.3
    local y = Barge.deck+0.05
    for s = -1,1,2 do
        k:box(0,y+high/2,s*wide,2*long,high,0.12,rust)
        k:box(s*long,y+high/2,0,0.12,high,2*wide,rust)
        if k.detail < 2 then
            k:box(0,y+high,s*wide,2*long+0.2,0.14,0.26,rim)
            for i = -7,7 do k:box(i*2.4,y+high/2,s*(wide+0.13),0.16,high,0.2,rust) end
        end
    end
    for i = -1,1 do heap(k:at(i*10.9,y,i*0.3),site.seed+i*5,5.9,4.7,3.3+i%2*0.5) end
end

local loads = {containers=containers, scrap=scrap}
Barge.stacks = {}
for i = -2,2 do
    for j = -1,1 do
        local count = (i*5+j*3+22)%3
        if count > 0 then Barge.stacks[#Barge.stacks+1] = {x=i*6.9,z=j*3.2,count=count,seed=i*3+j+9} end
    end
end

function Barge.draw(k,site)
    hull(k)
    loads[site.load](k,site)
    if k.detail > 2 then return end
    fittings(k)
    if k.detail < 2 then lines(k,site) end
end

-- The hull and its cargo as boxes {x, z, length, width, bottom, height}.
function Barge.solids(site)
    local list = {{0,0,Barge.length,Barge.width+0.3,Barge.keel,Barge.deck-Barge.keel}}
    if site.load == "scrap" then
        list[2] = {0,0,34.6,10.5,Barge.deck,3.6}
        return list
    end
    for _,stack in ipairs(Barge.stacks) do
        list[#list+1] = {stack.x,stack.z,6.1,2.46,Barge.deck,0.05+2.6*stack.count}
    end
    return list
end

return Barge
