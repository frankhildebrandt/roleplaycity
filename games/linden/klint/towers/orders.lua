-- The ways a tower turns floors and bays into a facade. Every surface is a single layer, so nothing flickers far away.
-- Each order gets an edge, the height it covers, its measures and a picker for the pane of a floor and bay.
local Orders = {}

-- Bays of about this width between two solid corners.
local function bays(width,pitch)
    local count = math.max(1,math.floor(width/pitch+0.5))
    return count,width/count
end

-- Piers run past all floors. Windows and dark spandrels lie in the slots between them. The shader paints the frame and
-- the bar in the middle of each window, as bars of their own would be thinner than a pixel across the water.
function Orders.piers(e,low,top,s,pane)
    local corner = math.min(s.corner,e.length*0.16)
    local count,gap = bays(e.length-2*corner,s.pitch)
    local head,slot = top-s.head,gap-s.pier
    local floors,rise = bays(head-low,s.rise)
    e:wall(0,corner+s.pier/2,low,head,0,s.wall)
    e:wall(e.length-corner-s.pier/2,e.length,low,head,0,s.wall)
    e:wall(0,e.length,head,top,0,s.wall)
    for i=1,count do
        local u = corner+(i-1)*gap+s.pier/2
        if i<count then e:wall(u+slot,u+gap,low,head,0,s.wall) end
        e:flank(u,low,head,-s.deep,0,s.wall,true)
        e:flank(u+slot,low,head,-s.deep,0,s.wall)
        e:shelf(head,-s.deep,0,s.wall,true,u,u+slot)
        for floor=1,floors do
            local y = low+(floor-1)*rise
            e:wall(u,u+slot,y,y+rise*s.sill,-s.deep,s.spandrel)
            e:pane(u,u+slot,y+rise*s.sill,y+rise,-s.deep,pane(floor,i),true)
        end
    end
end

-- Bands of masonry and glass run around the whole tower.
function Orders.ribbon(e,low,top,s,pane)
    local floors,rise = bays(top-low,s.rise)
    local sill = rise*s.sill
    local first,last = e:span(-s.deep)
    local count,gap = bays(last-first,s.pitch)
    for floor=1,floors do
        local y = low+(floor-1)*rise
        e:wall(0,e.length,y,y+sill,0,s.wall)
        e:shelf(y+sill,-s.deep,0,s.wall)
        if floor>1 then e:shelf(y,-s.deep,0,s.spandrel,true) end
        for i=1,count do
            local u = first+(i-1)*gap
            local bar = i%s.group==0 and i<count and s.bar or 0
            e:pane(u,u+gap-bar,y+sill,y+rise,-s.deep,pane(floor,math.floor((i-1)/s.group)))
            if bar>0 then e:wall(u+gap-bar,u+gap,y+sill,y+rise,-s.deep,s.bars) end
        end
    end
end

-- A skin of glass with darker glass in front of the slabs and slim ribs over the full height.
function Orders.curtain(e,low,top,s,pane)
    local floors,rise = bays(top-low,s.rise)
    local count,gap = bays(e.length,s.pitch)
    local sill = rise*s.sill
    for floor=1,floors do
        local y = low+(floor-1)*rise
        e:pane(0,e.length,y,y+sill,0,s.spandrel)
        for i=1,count do e:pane((i-1)*gap,i*gap,y+sill,y+rise,0,pane(floor,math.floor((i-1)/s.group))) end
    end
    for i=0,count,s.every do
        local u,v = i*gap-s.rib/2,i*gap+s.rib/2
        e:wall(u,v,low,top,s.proud,s.bars)
        e:flank(u,low,top,0,s.proud,s.bars)
        e:flank(v,low,top,0,s.proud,s.bars,true)
    end
end

-- A deep frame of columns and beams with the glass well behind it.
function Orders.grid(e,low,top,s,pane)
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
            e:pane(u,v,y+beam,y+rise,-s.deep,pane(floor,i))
        end
    end
end

return Orders
