local Cladding = require("games.linden.klint.breakers.cladding")
local M = require("games.linden.scenery.materials")
local Skin = require("games.linden.klint.homes.facade.skin")
local Slab = require("games.linden.klint.homes.facade.slab")
local rail,warm = M.pane+0x9db8bc,0x18ffdda4
local skin = 0.05

-- One thin slab of facade on the outer side of a wall. It reaches from "back" to "front", both measured from the wall.
local function clad(k,f,from,to,low,high,front,color,back)
    if to-from<0.01 or high-low<0.01 then return end
    back = back or 0
    local thick = front-back
    local across,middle = f.at+f.out*(front+back)/2,(from+to)/2
    if f.upright then k:box(across,(low+high)/2,middle,thick,high-low,to-from,color)
    else k:box(middle,(low+high)/2,across,to-from,high-low,thick,color) end
end

-- Doors of the neighbouring rooms stand in the same line, but not in this piece of wall.
local function holes(home,n,f)
    local list = {}
    for _,o in ipairs(Skin.holes(home,n,f,true)) do
        if o.from>f.from and o.to<f.to then list[#list+1] = o end
    end
    return list
end

-- Closed walls are stone, narrow gaps between two panes disappear behind a metal post. The posts reach a
-- little beyond the skin on every side, so the two never share a plane.
local function wall(k,home,n,f,p,color,top)
    local y,at = home.heights[n],f.from
    local function fill(to,low,high)
        clad(k,f,at,to,low,high,to-at<0.35 and 0.075 or skin,to-at<0.35 and p.metal or color)
    end
    for _,o in ipairs(holes(home,n,f)) do
        fill(o.from,y,top)
        clad(k,f,o.from,o.to,y,o.low,skin,o.low-y<0.1 and p.metal or color)
        clad(k,f,o.from,o.to,o.high,top,skin,top-o.high<0.4 and p.metal or color)
        for _,u in ipairs({o.from,o.to}) do clad(k,f,u-0.04,u+0.04,y-0.005,top+0.005,0.085,p.metal,0.005) end
        at = o.to
    end
    fill(f.to,y,top)
end

-- Timber lining, handle and warm light around the front door, with the house number beside it.
local function entry(k,home,p)
    for _,d in ipairs(home.plans[0].doors) do
        if d.style=="house" then
            local z,half = d.z+0.06,d.width/2
            for s=-1,1,2 do
                k:box(d.x+s*(half+0.33),1.43,z+0.03,0.58,2.86,0.13,p.wood)
                k:box(d.x+s*(half+0.03),1.27,z+0.06,0.06,2.54,0.17,p.metal)
            end
            k:box(d.x,2.7,z+0.03,d.width+0.12,0.34,0.13,p.wood)
            k:box(d.x,2.53,z+0.06,d.width+0.12,0.06,0.17,p.metal)
            k:box(d.x+half+0.15,1.72,z+0.1,0.26,0.2,0.012,M.lacquer+0x243238)
            k:box(d.x-half-0.38,1.72,z+0.13,0.105,0.97,0.09,warm)
        end
    end
end

local function handrail(k,f,from,to,y,p)
    clad(k,{at=f.at-0.02,out=1,upright=f.upright},from,to,y+0.02,y+1.04,0.034,rail)
    clad(k,{at=f.at-0.03,out=1,upright=f.upright},from-0.03,to+0.03,y+1.05,y+1.1,0.061,p.metal)
    if k.detail>0 then return end
    local count = math.max(1,math.ceil((to-from)/1.82))
    for i=0,count do
        local at = from+(to-from)*i/count
        clad(k,{at=f.at-0.024,out=1,upright=f.upright},at-0.014,at+0.014,y,y+1.04,0.048,p.metal)
    end
end

-- The gabled wing nearly reaches the edge. Only the railing passes in front of it.
local function ledge(k,home,form,p)
    local s,m,deck = form.side,form[1],form.decks[1]
    local a,b = s*m.x-m.w/2,deck.w/2-0.05
    handrail(k,{at=deck.z2-0.02},math.min(s*a,s*b),math.max(s*a,s*b),home.heights[1],p)
end

-- Glass balustrades follow every open edge of the sun decks.
local function balustrade(k,home,n,p)
    for _,e in ipairs(home.plans[n].walls) do
        if e.kind=="rail" then handrail(k,e,e.from,e.to,home.heights[n],p) end
    end
end

-- A metal base lies on the cornice of the storey below, only the lowest one sinks into the foundation.
local function plates(k,home,n,m,pitch,p)
    local low,high = n==0 and -0.02 or 0,0.11
    Slab.draw(k,home,n,m.x,n*pitch+(low+high)/2,m.z,m.w,high-low,m.d,p.metal)
    local w,d,y = m.w+0.74,m.d+0.76,n*pitch+3.18
    if n==home.top then k:at(m.x,0,m.z):bevel(0,y,0,w,0.34,d,p.trim,0.075,0.026,true)
    else Slab.draw(k,home,n+1,m.x,y,m.z,w,0.34,d,p.trim) end
end

-- Solid masses stay on the roof of the ground floor. The hollow tower gets a lid above its rooms.
-- The frame is slimmer downstairs, where the rooms reach further out. Frame and pier stand in front of the skin.
local function blocks(k,form,home)
    for _,m in ipairs(form.blocks) do
        local low = form.name=="pier" and 2*3.35 or 3.35
        if form.name=="frame" then
            local out = m.x<0 and -1 or 1
            k:box(m.x+out*(0.32+skin)/2,1.67,m.z,m.w-0.32-skin,3.35,m.d,m.color)
            low = 3.35
        end
        if m.hollow then k:box(m.x,m.high-0.17,m.z,m.w,0.34,m.d,m.color)
        else
            k:box(m.x,(low+m.high)/2,m.z,m.w,m.high-low,m.d,m.color)
            if home.host.palette.garden then
                Cladding.block(k,{x=m.x,z=m.z,w=m.w,d=m.d,low=low,high=m.high,color=m.color},home.host.palette)
            end
        end
        if form.name=="pier" then
            for s=-1,1,2 do
                local z = s>0 and form[1].z2 or form[1].z1
                k:box(m.x,3.35*1.5,z+s*(0.2+skin)/2,m.w,3.35,0.2-skin,m.color)
            end
        end
    end
end

-- The outside of a villa with real rooms: the same masses, but every wall and pane follows the floor plan.
return function(k,b,form)
    local home,p = b.residents,b.palette
    local own = k:at(0,home.y-b.y,0)
    blocks(k,form,home)
    for n=0,home.top do
        plates(k,home,n,form[n],3.35,p)
        for _,f in ipairs(home.outline(n)) do
            local lid = n==1 and form.name=="tower" and f.space.kind=="bath"
            wall(own,home,n,f,p,p.stone,home.heights[n]+(lid and 3.15 or 2.9))
        end
        if n>0 then balustrade(own,home,n,p) end
    end
    if form.name=="gable" then ledge(own,home,form,p) end
    entry(own,home,p)
end
