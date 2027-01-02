local Form = require("games.linden.klint.breakers.form")
local Garage = require("games.linden.klint.breakers.garage")
local Skin = require("games.linden.klint.homes.facade.skin")
local Leaves = require("games.linden.klint.homes.leaves")

-- A single outward face, even on the short returns beside a recessed room.
local function panel(k,f,a,b,low,high,color)
    if f.out==-1 then a,b=b,a end
    local x,z,u,v = a,f.at,b,f.at
    if f.upright then x,z,u,v = f.at,b,f.at,a end
    k:tri(x,low,z, u,low,v, u,high,v, color)
    k:tri(x,low,z, u,high,v, x,high,z, color)
end

-- The outline visits neighbouring rooms in order. Keep just one unfinished strip
-- so a continuous pane or stone wall costs two triangles across room boundaries.
local function strips(emit)
    local face,left,right,bottom,top,tint
    return function(f,a,b,low,high,color)
        if f and (b-a<0.01 or high-low<0.01) then return end
        if face then
            if f and a==right and low==bottom and high==top and color==tint
                and f.at==face.at and f.upright==face.upright and f.out==face.out then
                right = b
                return
            end
            emit(face,left,right,bottom,top,tint)
        end
        face,left,right,bottom,top,tint = f,a,b,low,high,color
    end
end

-- Split the wall at the opening so the infill never sits on a second surface.
local function inset(put,f,low,high,a,b,sill,head,frame,color)
    put(f,f.from,a,low,high,frame)
    put(f,a,b,low,sill,frame)
    put(f,a,b,head,high,frame)
    put(f,a,b,sill,head,color)
    put(f,b,f.to,low,high,frame)
end

-- Somebody lives here, so the glass shines at night like the real rooms do from close by.
-- Join neighbouring panes and terrace doors. Keep masonry at the hearth and piers,
-- the high bathroom windows and the actual front door inside its timber surround.
local function wall(put,home,n,f,low,high,p)
    local start,last = f.from,f.from
    for _,o in ipairs(Skin.holes(home,n,f,true)) do
        -- The projecting pier also hides part of the glazed terrace door.
        if o.door and n==1 and not f.upright and home.form.name=="pier" then
            local pier = home.form.blocks[1]
            if home.form.side>0 then o.to=math.min(o.to,pier.x1)
            else o.from=math.max(o.from,pier.x2) end
        end
        if o.from>f.from and o.to<f.to and o.to>o.from then
            local door = o.door and o.door.style=="house"
            if door or f.space.kind=="bath" then
                local floor = home.y-home.host.y
                return inset(put,f,low,high,o.from,o.to,door and low or floor+o.low,floor+o.high,
                    door and p.wood or p.stone,door and Leaves.tint(home,o.door) or p.lit)
            end
            if o.from-last>0.18 then
                put(f,start,last,low,high,p.lit)
                put(f,last,o.from,low,high,p.stone)
                start = o.from
            end
            last = o.to
        end
    end
    if last>start and f.to-last<0.18 then last=f.to end
    put(f,start,last,low,high,p.lit)
    put(f,last,f.to,low,high,p.stone)
end

-- Tiles and horizon patches have different origins. Keep the merged spans in house coordinates.
local function wallPanels(home,n,p)
    local list,y = {},home.heights[n]
    local put = strips(function(...) list[#list+1] = {...} end)
    for _,f in ipairs(home.outline(n)) do
        local lid = n==1 and home.form.name=="tower" and f.space.kind=="bath"
        wall(put,home,n,f,y,y+(lid and 3.13 or 3.01),p)
    end
    put()
    return list
end

-- Only the outer metal outline survives. Clear glass would add daylight openings.
-- The decks of the estate run around the house, so each edge keeps only its handrail.
local function terrace(k,home,n,p)
    local deck = home.form.decks[n]
    local bottom = home.heights[n]
    local top = bottom+home.y-home.host.y+1.1
    if home.form.name=="estate" then
        for _,e in ipairs(home.plans[n].walls) do
            if e.kind=="rail" then
                panel(k,{at=e.at,upright=e.upright or nil,out=e.a and 1 or -1},e.from,e.to,top-0.08,top,p.metal)
            end
        end
        return
    end
    local front = {at=deck.z2-0.02}
    local a,b = math.huge,-math.huge
    for _,e in ipairs(home.plans[n].walls) do
        if e.kind=="rail" and not e.upright and math.abs(e.at-front.at)<0.01 then
            a,b = math.min(a,e.from),math.max(b,e.to)
        end
    end
    if home.form.name=="gable" then a,b=deck.x1+0.05,deck.x2-0.05 end
    if b<=a then return end
    panel(k,front,a,b,top-0.08,top,p.metal)
    panel(k,front,a,a+0.08,bottom,top-0.08,p.metal)
    panel(k,front,b-0.08,b,bottom,top-0.08,p.metal)
end

-- Close the real wall lines with flat fields instead of backing them with a glass box.
return function(k,b,form,x,wing,base)
    local home,p = b.residents,b.palette
    home.elevation = home.elevation or {}
    for n=0,home.top do
        local m,y = form[n],home.heights[n]
        home.elevation[n] = home.elevation[n] or wallPanels(home,n,p)
        -- The frame encloses the ground-floor side walls, but leaves a gap upstairs.
        local covered = k.detail==3 and n==0 and form.name=="frame"
        for _,span in ipairs(home.elevation[n]) do
            if not (covered and span[1].upright) then panel(k,unpack(span)) end
        end
        k:box(m.x,y+3.18,m.z,m.w+0.74,0.34,m.d+0.76,p.trim)
        if n>0 then terrace(k,home,n,p) end
    end
    for _,m in ipairs(form.blocks) do
        local low = m.hollow and m.high-0.34 or (form.name=="pier" and 2 or 1)*Form.pitch-0.02
        local high,depth = m.high,m.d
        -- Recess the frame slightly under the pergola beam and roof cap.
        if form.name=="frame" then low,high,depth=0,high-0.02,depth-0.06 end
        k:box(m.x,(low+high)/2,m.z,m.w,high-low,depth,m.color)
    end
    for _,m in ipairs(form.screens) do
        local y = m.level*Form.pitch
        panel(k,{at=m.z,out=1},m.x-m.w/2,m.x+m.w/2,y,y+m.h,p.wood)
    end
    if b.garage then
        local f = {from=x-wing/2,to=x+wing/2,at=b.d/2}
        local put = strips(function(...) panel(k,...) end)
        inset(put,f,base,3.01,f.from+0.17,f.to-0.17,base,2.615,p.stone,Garage.color(b))
        put()
        for s=-1,1,2 do
            panel(k,{upright=true,at=x+s*wing/2,out=s},form[0].z2,f.at,base,3.01,p.stone)
        end
    else
        panel(k,{at=b.d/2-0.18,out=1},x-wing*0.345,x+wing*0.345,0,3.02,p.wood)
    end
end
