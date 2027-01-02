-- What stands out of the walls: hoods over the first storey above the base, balconies, toothed corner stones and a few
-- air conditioners.
local M = require("games.linden.scenery.materials")
local Heads = require("games.linden.klint.houses.heads")
local Ornament = {}
local iron,zinc,shade = M.iron+0x24292a,M.iron+0xa9a79c,M.concrete+0x7a715f

-- A stone above the group. Every other one carries a gable.
local function hood(s,a,y,p,i)
    local z,w = s:at(0),a.to-a.from
    Heads.draw(s.k,"cap",a.x,y,z,w,p.trim,i)
    if p.hood=="gable" then Heads.draw(s.k,"gable",a.x,y,z,w,p.trim,i) end
end

-- A slab with either a stone balustrade or an iron rail.
local function balcony(s,a,y,p)
    local w,near = a.to-a.from+0.9,s.k.detail==0
    s:box(a.x,y,0.44,w,0.2,1.08,p.trim)
    if p.balconies=="stone" then
        s:box(a.x,y+0.53,0.88,w,0.86,0.17,p.trim)
        for side=-1,1,2 do s:box(a.x+side*(w/2-0.08),y+0.53,0.4,0.16,0.86,0.8,p.trim) end
        if not near then return end
        local count = math.floor(w/0.32)
        for i=1,count do
            local x = a.x+(i-(count+1)/2)*0.32
            s:panel(x-0.06,x+0.06,y+0.24,y+0.78,shade,0.985)
        end
    else
        s:box(a.x,y+1.02,0.92,w,0.055,0.06,iron)
        for side=-1,1,2 do s:box(a.x+side*(w/2-0.03),y+1.02,0.46,0.06,0.055,0.9,iron) end
        if near then
            local count = math.floor(w/0.24)
            for i=0,count do s:box(a.x+(i/count-0.5)*w,y+0.56,0.92,0.03,0.9,0.03,iron) end
            for side=-1,1,2 do
                for i=0,3 do s:box(a.x+side*(w/2-0.03),y+0.56,0.1+i*0.2,0.03,0.9,0.03,iron) end
            end
        end
    end
end

-- Every second corner stone is longer, as far as the outer group of windows leaves room.
local function teeth(s,axes,low,high,color)
    local to = s.half-0.92
    local from = math.max(to-0.36,axes[#axes].to)
    for y=low+0.55,math.min(high,34)-0.5,1.1 do
        s:panel(-to,-from,y-0.27,y+0.27,color,0.008)
        s:panel(from,to,y-0.27,y+0.27,color,0.008)
    end
end

local function cooler(s,a,y)
    local sash = a.sashes[#a.sashes]
    local x = (sash.from+sash.to)/2
    s:box(x,y+0.22,0.08,0.66,0.42,0.62,zinc)
    s:panel(x-0.27,x+0.27,y+0.06,y+0.38,iron,0.4)
end

-- Balconies hang in front of the outer or the middle groups of few storeys.
local function balconies(s,b,p,axes,m)
    local first,middle = m.base+1,(#axes+1)/2
    local high = first+2+b.seed%3
    for i,a in ipairs(axes) do
        local outer = i==2 or i==#axes-1
        local y = m.low-0.06
        if not m.side and m.base>0 and (b.seed%2==0 and math.abs(i-middle)<1.1 or b.seed%2==1 and outer) then
            balcony(s,a,y+(first-1)*m.step+0.3,p)
        end
        if outer and m.count>7 and not m.side then
            for floor=high,m.count-m.attic,4 do balcony(s,a,y+(floor-1)*m.step+0.2,p) end
        end
    end
end

function Ornament.draw(s,b,p,axes,m)
    balconies(s,b,p,axes,m)
    if s.k.detail>1 then return end
    local low = m.low+m.base*m.step
    if p.corner then teeth(s,axes,low+0.3,m.low+(m.count-m.attic)*m.step,p.corner) end
    for i,a in ipairs(axes) do
        if p.hood then hood(s,a,low+m.step*0.87,p,i) end
        for floor=m.base+1,m.count do
            local key = b.seed+floor*37+i*101+math.floor(s.face.offset)*7
            if (key*key)%41==1 then cooler(s,a,m.low+(floor-0.52-0.305)*m.step) end
        end
    end
end

return Ornament
