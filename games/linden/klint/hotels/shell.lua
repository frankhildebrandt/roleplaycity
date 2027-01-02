local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.city.frame")
local base = require("games.linden.klint.hotels.base")
local Crowns = require("games.linden.klint.towers.crowns")
local Designs = require("games.linden.klint.towers.designs")
local District = require("games.linden.klint.towers.district")
local Facade = require("games.linden.klint.towers.facade")
local Plan = require("games.linden.klint.towers.plan")
local Programmes = require("games.linden.klint.rooftops.programmes")
local Tiers = require("games.linden.klint.rooftops.tiers")
local steel = M.iron+0x303436

-- The facade stands this far in front of the walls of the guest rooms.
local skin = 0.46
local core = 4.62

-- The design of the lot in the colours of the hotel. Other measures belong to this part of the facade.
local function dressed(s,more)
    for key,value in pairs(s.coat) do more[key] = value end
    more.rise,more.plant = s.pitch,false
    return Designs.dressed(District.design(s),more)
end

-- One bay per guest room. A curtain wall puts two panes between its ribs.
local function front(s)
    local bay = (s.width-core)/s.rooms
    local style = dressed(s,{corner=0,pier=0.6,head=0.5,pitch=bay})
    if style.order=="curtain" then style.pitch,style.group,style.every = bay/2,2,2 end
    return style
end

local function corner(k,x,z,low,high,color)
    k:box(x,(low+high)/2,z,0.7,high-low,0.7,color)
end

-- Guest rooms lie behind the front and the rear. The lift and the closed ends follow the plain measures of the design.
local function tower(k,s,roof)
    local w,d,low = s.width,s.depth,s.podium
    local ends = dressed(s,{})
    local painted = k.detail<2 and low+(s.rows-6)*s.pitch or low+s.rows*s.pitch
    local u,v,left = w/2+skin,d/2+skin,core-w/2-0.22
    Facade.plan(k,{
        {a={left-0.23,d/2+0.23},b={w/2,d/2+0.23},first=0,last=0},
        {a={w/2,-d/2-0.23},b={left-0.23,-d/2-0.23},first=0,last=0},
    },low,painted,front(s))
    Facade.plan(k,{
        {a={-u,v},b={left,v},first=0,last=0},{a={left,-v},b={-u,-v},first=0,last=0},
        {a={u,v},b={u,-v},first=0,last=0},{a={-u,-v},b={-u,v},first=0,last=0},
    },low,roof,ends)
    for side=-1,1,2 do corner(k,w/2+0.12,side*(d/2+0.12),low,roof,ends.wall) end
    for side=-1,1,2 do k:box(left,(low+roof)/2,side*(d/2+0.2),0.5,roof-low,0.54,ends.wall) end
    Crowns.parapet(k,Plan.rect(2*u,2*v),s.h,ends.trim)
    Crowns[({"temple","louvres","lantern"})[s.index]](k,{plan=Plan.rect(w,d),high=s.h,w=w,d=d},ends)
end

-- Real, clear windows wrap the guest stack. The opaque bands hide the slab edges.
local function crown(k,s,roof)
    local w,d,low = s.width,s.depth,s.heights[1]
    local h,count = roof-low,s.rooms/2
    local span,style = (w-core)/count,front(s)
    local post = style.order=="piers" and style.wall or style.bars
    for side=-1,1,2 do
        local z = side*d/2
        k:box(side*(w/2+0.07),low+h/2,0,0.15,h,d,s.face)
        k:box(2.09-w/2,low+h/2,z,core,h,0.28,s.face)
        for i=0,count do
            local x = 4.4-w/2+i*span
            k:box(x,low+h/2,z,0.45,h,0.45,post)
            if i<count then k:box(x+span/2,low+h/2,z+side*0.1,0.45,h,0.25,post) end
        end
        for _,y in ipairs(s.heights) do
            k:box(0,y+0.36,z,w,0.9,0.33,style.spandrel)
            k:box(0,y+2.99,z,w,0.42,0.34,style.spandrel)
            k:box(2.09,y+1.82,z,w-core,1.98,0.02,M.pane+0xbcced2)
        end
    end
end

local function signet(k,s,x,z)
    if s.index==1 then
        k:box(x,3.15,z,0.74,0.086,0.052,s.trim)
        for i=-1,1 do k:box(x+i*0.24,3.38,z,0.11,0.5-0.19*math.abs(i),0.05,s.trim) end
    elseif s.index==2 then
        for i=-1,1 do k:box(x+0.16*i,3.42,z,0.08,0.51,0.056,s.trim,-0.52) end
    else
        for i=0,3 do k:box(x,3.4,z,0.057,i%2==0 and 0.76 or 0.52,0.054,s.trim,i*math.pi/4) end
    end
end

return function(g,cell,s,detail,fine)
    local k = Kit.new(g,{x=s.x-cell.x,y=0,z=s.z-cell.z,facing=1,kind="block",seed=s.x,style="finance",
        frontage={kind="hotel"},fine=fine},detail)
    if detail==3 then k:box(0,1.91,0,s.w,4.42,s.d,s.tint) end
    if s.podium>5 then
        Facade.plan(k,Plan.edges(Plan.rect(s.w,s.d)),4.12,s.podium-0.31,
            dressed(s,{head=0.6}))
        Tiers.draw(k,Plan.rect(s.w,s.d),s.podium,{Plan.rect(s.width+1,s.depth+1)},Programmes.setback,s.index*29,dressed(s,{trim=s.coat.trim}))
    end
    local roof = s.h-0.39
    tower(k,s,roof)
    if detail<2 then crown(k,s,roof) end
    base(Frame.new(g,cell,s,detail),s)
    if detail==3 then return end
    local z = -s.d/2
    k:box(0,3.4,z-0.93,9.82,0.85,2.09,s.tint)
    k:box(0,3.01,z-0.95,9.93,0.063,2.16,s.trim)
    if s.serif then
        k:box(0,4.78,z+(0.04-s.fascia)/2,10.64,1.42,s.fascia+0.04,s.tint)
        for side=-1,1,2 do
            k:box(0,4.78+side*0.66,z-s.fascia-0.015,10.68,0.063,0.05,s.trim)
            signet(k,s,side*3.97,z-2.013)
        end
    else
        signet(k,s,3.97,z-2.013)
    end
    for side=-1,1,2 do
        k:box(side*4.49,3.92,z-0.88,0.08,0.09,1.94,s.trim,0,0.32)
        k:box(side*2.83,1.5,z-0.04,0.27,3,0.49,s.tint)
        k:box(side*2.83,1.65,z-0.31,0.092,1.85,0.06,0x01ffda91)
    end
    for i=-6,6 do k:box(i*0.73,2.947,z-1.63,0.17,0.05,0.2,0x01ffedca) end
end
