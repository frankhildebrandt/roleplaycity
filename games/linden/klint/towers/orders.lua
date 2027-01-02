-- The ways a tower turns floors and bays into a facade. Posts and bars stand at least a hand in front of the
-- surface behind them, so nothing flickers far away.
-- Each order gets an edge, the height it covers, its measures, a picker for the pane of a floor and bay and the floor that
-- holds the plant instead of offices.
local M = require("games.linden.scenery.materials")
local Tones = require("games.linden.klint.towers.tones")
local Upkeep = require("games.linden.klint.towers.upkeep")
local Orders = {}
local louvres = M.iron+0x454c50

-- Bays of about this width between two solid corners.
local function bays(width,pitch)
    local count = math.max(1,math.floor(width/pitch+0.5))
    return count,width/count
end

-- One opening full of louvres. Their slats only show from the street and the neighbouring roofs.
local function vent(e,u,v,low,high,out)
    e:wall(u,v,low,high,out,louvres)
    if e.k.detail>0 or v-u<1 then return end
    for i=1,5 do
        local y = low+(i-0.5)*(high-low)/5
        e:shelf(y,out,out+0.1,Tones.shade(louvres,1.5),false,u,v)
    end
end

-- A group of windows between two piers, with slim posts in front of the joints.
local function windows(e,u,v,low,rise,floors,s,pane,plant,group)
    local lights = s.light and math.max(1,math.floor((v-u)/s.light+0.5)) or 1
    local width = (v-u)/lights
    for floor=1,floors do
        local y = low+(floor-1)*rise
        if floor==plant then vent(e,u,v,y,y+rise,-s.deep)
        else
            local belt = s.belt and (floor==floors or floor%s.belt==0)
            local color = belt and s.trim or Tones.shade(s.spandrel,0.95+0.1*Tones.share(floor,group,1))
            e:wall(u,v,y,y+rise*s.sill,-s.deep,color)
            for i=1,lights do
                local left,bay = u+(i-1)*width,(group-1)*lights+i
                e:pane(left,left+width,y+rise*s.sill,y+rise,-s.deep,pane(floor,bay),not s.light)
                if s.light and not s.transom then Upkeep.sash(e,left,left+width,y+rise,-s.deep,floor,bay) end
            end
            if s.transom then e:wall(u,v,y+rise*0.69,y+rise*0.69+0.2,0.1-s.deep,s.spandrel) end
        end
    end
    for i=1,lights-1 do e:wall(u+i*width-0.14,u+i*width+0.14,low,low+floors*rise,0.14-s.deep,s.spandrel) end
end

-- The solid part at each end of a wall, and the piers and groups of windows between them.
local function axes(e,s)
    local corner = math.min(s.corner,e.length*0.16)
    return corner,bays(e.length-2*corner,s.pitch)
end

-- The piers of the highest storeys rise above the roof.
function Orders.finials(e,top,s)
    local corner,count,gap = axes(e,s)
    if gap-s.pier<0.9 then return end
    for i=0,count do
        local x,z = e:at(corner+i*gap,0.05)
        local along,wide = math.abs(e.tx)>0.5,s.pier*0.55
        e.k:box(x,top+0.5,z,along and wide or 0.6,3.4,along and 0.6 or wide,s.trim)
    end
end

-- Piers run past all floors. Groups of windows and recessed panels lie in the slots between them. Narrow sides and the
-- corners stay solid. Soot has gathered under the cornice.
function Orders.piers(e,low,top,s,pane,plant)
    local corner,count,gap = axes(e,s)
    local head,slot = top-s.head,gap-s.pier
    local floors,rise = bays(head-low,s.rise)
    e:wall(0,e.length,head,top,0,Tones.shade(s.wall,0.84))
    if slot<0.9 then return e:wall(0,e.length,low,head,0,s.wall) end
    e:wall(0,corner+s.pier/2,low,head,0,s.wall)
    e:wall(e.length-corner-s.pier/2,e.length,low,head,0,s.wall)
    for i=1,count do
        local u = corner+(i-1)*gap+s.pier/2
        if i<count then e:wall(u+slot,u+gap,low,head,0,Tones.shade(s.wall,0.96+0.08*Tones.share(count,i,2))) end
        e:flank(u,low,head,-s.deep,0,s.wall,true)
        e:flank(u+slot,low,head,-s.deep,0,s.wall)
        e:shelf(head,-s.deep,0,s.wall,true,u,u+slot)
        if s.belt and e.k.detail<2 then e:wall(u+0.15,u+slot-0.15,head+0.2,top-0.7,0.05,s.spandrel) end
        windows(e,u,u+slot,low,rise,floors,s,pane,plant,i)
    end
end

-- Bands of masonry and glass run around the whole tower.
function Orders.ribbon(e,low,top,s,pane,plant)
    local floors,rise = bays(top-low,s.rise)
    local sill = rise*s.sill
    local first,last = e:span(-s.deep)
    local count,gap = bays(last-first,s.pitch)
    for floor=1,floors do
        local y = low+(floor-1)*rise
        e:wall(0,e.length,y,y+sill,0,Tones.shade(s.wall,0.97+0.06*Tones.share(floor,count,3)))
        e:shelf(y+sill,-s.deep,0,s.wall)
        if floor>1 then e:shelf(y,-s.deep,0,s.spandrel,true) end
        if floor==plant then vent(e,first,last,y+sill,y+rise,-s.deep) end
        for i=1,floor==plant and 0 or count do
            local u = first+(i-1)*gap
            local bar = i%s.group==0 and i<count and s.bar or 0
            e:pane(u,u+gap-bar,y+sill,y+rise,-s.deep,pane(floor,math.floor((i-1)/s.group)))
            if bar>0 then e:wall(u+gap-bar,u+gap,y+sill,y+rise,-s.deep,s.bars) end
        end
    end
end

-- A skin of glass with opaque panels in front of the slabs and slim ribs over the full height.
function Orders.curtain(e,low,top,s,pane,plant)
    local floors,rise = bays(top-low,s.rise)
    local count,gap = bays(e.length,s.pitch)
    local sill = rise*s.sill
    for floor=1,floors do
        local y = low+(floor-1)*rise
        if floor==plant then vent(e,0,e.length,y,y+rise,0)
        else
            e:pane(0,e.length,y,y+sill,0,s.spandrel)
            for i=1,count do e:pane((i-1)*gap,i*gap,y+sill,y+rise,0,pane(floor,math.floor((i-1)/s.group))) end
        end
    end
    for i=0,count,s.every do
        local u,v = i*gap-s.rib/2,i*gap+s.rib/2
        e:wall(u,v,low,top,s.proud,s.bars)
        e:flank(u,low,top,0,s.proud,s.bars)
        e:flank(v,low,top,0,s.proud,s.bars,true)
    end
end

-- A deep frame of columns and beams with the glass well behind it.
function Orders.grid(e,low,top,s,pane,plant)
    local count,gap = bays(e.length-s.pier,s.pitch)
    local floors,rise = bays(top-low,s.rise)
    local beam = rise*s.sill
    for i=0,count do
        local u = i*gap
        e:wall(u,u+s.pier,low,top,0,s.wall)
        if i<count then e:flank(u+s.pier,low,top,-s.deep,0,s.wall,true) end
        if i>0 then e:flank(u,low,top,-s.deep,0,s.wall) end
    end
    for floor=1,floors do
        local y = low+(floor-1)*rise
        for i=1,count do
            local u,v = (i-1)*gap+s.pier,i*gap
            e:wall(u,v,y,y+beam,0,s.wall)
            e:shelf(y+beam,-s.deep,0,s.wall,false,u,v)
            if floor>1 then e:shelf(y,-s.deep,0,s.spandrel,true,u,v) end
            if floor==plant then vent(e,u,v,y+beam,y+rise,-s.deep)
            else e:pane(u,v,y+beam,y+rise,-s.deep,pane(floor,i)) end
        end
    end
end

return Orders
