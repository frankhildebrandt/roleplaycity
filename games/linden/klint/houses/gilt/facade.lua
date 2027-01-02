-- The walls above the ground floor: a base of stone, the shaft and one or two storeys below the roof.
local Axes = require("games.linden.klint.houses.gilt.axes")
local Masonry = require("games.linden.klint.houses.masonry")
local Ornament = require("games.linden.klint.houses.gilt.ornament")
local Panes = require("games.linden.klint.houses.gilt.panes")
local Surface = require("games.linden.klint.houses.gilt.surface")
local Zone = require("games.linden.klint.houses.gilt.zone")
local Drain = require("games.linden.klint.houses.drain")
local share = 0.61

-- Storeys keep the height they have elsewhere in the city.
local function storeys(low,top)
    local count = math.max(1,math.floor((top-low)/3.2+0.5))
    return count,(top-low)/count
end

local function rows(low,step,first,last)
    local list = {}
    for floor=first,last do
        local middle = low+(floor-0.52)*step
        list[#list+1] = {floor=floor,low=middle-step*share/2,high=middle+step*share/2}
    end
    return list
end

-- A shop on the ground floor has colours of its own, which end below the first storey.
return function(face,b,low,top,side)
    local k,p = face.kit,Masonry.scheme(b)
    local wall = Masonry.finish(b,p.walls)
    local whole,rear = k.detail<3 or b.fine,not side and face.offset<0
    local s = Surface.new(face)
    local axes = Axes.of(p,face.half*2,not side,not whole or rear and k.detail==3)
    local count,step = storeys(low,top)
    local base = math.min(p.lower,math.max(0,count-2))
    local attic = count>8 and 2 or count>3 and 1 or 0
    local pane = Panes.new(b,face.offset,side,whole)
    local function zone(first,last,more)
        if last<first then return end
        more.low,more.high = low+(first-1)*step,low+last*step
        more.rows,more.pane,more.trim,more.plain = rows(low,step,first,last),pane,p.trim,rear
        Zone.draw(s,axes,more)
    end
    zone(1,base,{color=p.base,joint=not rear and p.joint})
    zone(base+1,count-attic,{color=wall,corner=p.corner,fill=p.fill,accent=p.accent,lintel=p.lintel})
    zone(count-attic+1,count,{color=p.corner and p.trim or wall,fill=p.fill,accent=p.accent,lintel=p.lintel and not p.corner})
    if whole then
        if base>0 then Masonry.band(face,side,low+base*step-0.05,0.4,0.11,0.3,0.14,p.trim) end
        if attic>0 then Masonry.band(face,side,low+(count-attic)*step,0.3,0.11,0.24,0.14,p.trim) end
        local shaft = count-attic-base
        if shaft>8 then Masonry.band(face,side,low+(base+math.floor(shaft*0.6))*step,0.2,0.11,0.17,0.14,p.trim) end
        Masonry.band(face,side,top-0.19,0.33,0.145,0.365,0.16,p.trim)
    end
    if k.detail<3 and not rear then Ornament.draw(s,b,p,axes,{low=low,step=step,base=base,attic=attic,count=count,side=side}) end
    if k.detail==0 and not side and not rear then Drain.draw(k,face.offset,top,p) end
    face.bottom = top
end
