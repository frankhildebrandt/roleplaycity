local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Paving = require("games.linden.klint.wear.paving")
local chipped = require("games.linden.klint.wear.curb")
local feeds = require("games.linden.klint.expressway.feeds")
local Width = require("games.linden.klint.expressway.width")
local Lane = require("games.linden.klint.expressway.auxiliary")
local Profile = require("games.linden.klint.lanes.profile")
local Plan = require("games.linden.klint.plan")
local Forecourt = require("games.linden.klint.transit.forecourt")
local Flanks = require("games.linden.klint.flanks")
local stations = require("games.linden.klint.rental.stations")
local Walk = {road=0.03, asphalt=M.road+0x5f5d5a}
local joints, face, lip = 0x41413e, M.concrete+0x9b9587, M.concrete+0xd3cabb
local gutter = M.asphalt+0x26292a
local granite = M.palette(M.concrete,{0xb7ae9c,0xa9a89f,0xc1baad,0xaea797})
local slabs = M.palette(M.flags,{0x7d7a71,0x75746e,0x858074,0x7a776f})
local road,corner,slab,wall = Profile.road,Profile.corner,Profile.slab,Profile.wall
local crossing,past = Profile.crossing,Profile.past
local full, ramp = {{corner,48}}, {{corner,Lane.ramp-Width.mouth},{Lane.ramp+Width.mouth,48}}
local central, depot = {{corner,24},{28,36},{44,48}}, {{corner,42}}

-- Both ends of the high-speed network open onto ordinary streets at grade.
local function spans(cell,across)
    local x,z = cell.x,cell.z
    if across then
        if z==12096 and (x==-336 or x==-288 or x==144 or x==192 or x==528 or x==576)
            or z==12144 and (x==-240 or x==-192 or x==240 or x==288)
            or z==11760 and (x==144 or x==192) or z==12240 and (x==912 or x==960) then
            return {{corner,26},{36,48}}
        end
        if z==11952 and x==240 or z==12240 and x==432 or z==11616 and x==336
            or z==11904 and (x==-240 or x==1056) or z==12096 and (x==624 or x==912) then
            return {{corner,25.5},{32.5,48}}
        end
    elseif x==-240 and (z==12000 or z==12048) then
        return {{corner,26},{36,48}}
    end
    if across and cell.fuel then return Forecourt.curb end
    -- Booking yard and basement ramp on the north side of the KCPD block.
    if across and cell.x==672 and cell.z==12000 then return {{corner,19},{28,37},{45,48}} end
    if across and cell.lot=="station" then return central end
    if across and cell.lot=="depot" and cell.sz==-1 then return depot end
    local x,z = cell.x+24*cell.sx,cell.z+24*cell.sz
    for _,path in ipairs(feeds.paths) do
        local p = path[1].y==0 and path[1] or path[#path]
        local u,v = (x-p.x)*cell.sx,(z-p.z)*cell.sz
        if not across then u,v=v,u end
        if u==Lane.ramp and v==12 then return ramp end
    end
    if not across then
        for _,p in ipairs(stations) do
            if x==p.streetX and (x-p.x)*cell.sx>0 then
                local cut = (z-p.z)*cell.sz-p.apron.d/2
                if cut>past and cut<48 then return {{corner,cut}} end
            end
        end
    end
    return full
end

-- Collision queries may come from the server before a render tile exists.
local cells,lanes = {},{}
for _,block in ipairs(Plan.blocks) do
    for x=block.left+24,block.right,48 do
        for z=block.top+24,block.bottom,48 do
            local sx,sz = Plan.quadrant(x,z)
            local cell = {x=x,z=z,sx=sx,sz=sz,lot=Plan.transitLot(x,z)}
            cell.fuel = Forecourt.at(cell)
            local _,style = Plan.district(x,z)
            cell.apron = style~="park" and not Plan.freightLot(x,z) and not cell.lot
            local _,horizontal = Plan.district(x,z+48*sz)
            local _,vertical = Plan.district(x+48*sx,z)
            if style~="park" or horizontal~="park" then cell.row=spans(cell,true) end
            if style~="park" or vertical~="park" then cell.column=spans(cell,false) end
            -- A side street ends across the avenue from each park path. Keep the park curb straight.
            if cell.row and not cell.column then
                cell.gate = {width=5.5, border=1.25, top=0.022, trim=M.pavers+0x635a51}
            elseif cell.column and not cell.row then
                cell.gate = {width=z+24*sz==11976 and 3.5 or 2.5, border=0.22, top=0.018, trim=M.concrete+0x635f55}
            end
            cell.flanks = {}
            cells[x+z*2048]=cell
            if style~="park" then
                local function mark(u,v,axis)
                    local key = u+v*2048
                    local edges = lanes[key] or {}
                    edges[axis] = true
                    lanes[key] = edges
                end
                mark(x,z,"row")
                mark(x,z,"column")
                mark(x,z+48*sz,"row")
                mark(x+48*sx,z,"column")
                mark(x+48*sx,z+48*sz,"junction")
            end
        end
    end
end

function Walk.lanes(x,z)
    return lanes[x+z*2048]
end

function Walk.at(x,z)
    return cells[x+z*2048]
end

-- The forecourt falls from the back of the slabs to the threshold of each house.
function Walk.slope(v)
    return 0.15-0.138*(v-slab)/(wall-slab)
end

-- The top of the kerb stone slopes up towards its front edge.
local function crown(depth)
    return 0.031*math.max(0,1-depth/0.32)
end

-- Both flares of a dropped kerb fold along the same diagonals as the drawn strip.
local function surface(u,v,sections,apron)
    if sections==ramp and v>=road and v<=12 and math.abs(u-Lane.ramp)<Width.mouth then
        return feeds.apron(v),M.road
    end
    if v<road or v>wall or not sections then return 0 end
    for _,segment in ipairs(sections) do
        if u>=segment[1] and u<=segment[2] then
            if v>slab then return apron and Walk.slope(v) or 0 end
            local dip = math.max(0,math.min(1,(1.5-math.abs(u-crossing))/0.66))
            return 0.15-0.119*math.min(dip,math.max(0,(corner-v)/0.88))+crown(v-road)
        end
    end
    return 0
end

-- Level paving between the foot of the apron and a wall set back behind it.
local function flank(cell,u,v)
    for _,p in ipairs(cell.flanks) do
        local depth,along = u,v
        if p.axis=="row" then depth,along=v,u end
        if depth>wall and depth<=p.depth and along>=p.from and along<=p.finish then return Walk.slope(wall) end
    end
    return 0
end

-- Walls are known once a tile is built, which always happens before anybody can stand on it.
function Walk.pave(cell)
    local walk = Walk.at(cell.x,cell.z)
    if walk and walk.apron then walk.flanks = Flanks.find(cell) end
end

function Walk.surface(x,z)
    local cx,cz = 48*math.floor(x/48+0.5),48*math.floor(z/48+0.5)
    local edges = lanes[cx+cz*2048]
    if not edges then return 0 end
    local sx,sz = Plan.quadrant(cx,cz)
    local u,v = 24+(cx-x)*sx,24+(cz-z)*sz
    if (u<road and edges.column) or (v<road and edges.row) or (u<road and v<road) then return Walk.road,M.road end
    local cell = Walk.at(cx,cz)
    if not cell then return 0 end
    if cell.fuel and Forecourt.paved(u,v) then return Walk.road,M.road end
    if cell.gate and (cell.column and v<=corner or cell.row and u<=corner) then
        if cell.column then u,v=v,u end
        if v<=slab then return 0.15+crown(v-road) end
        if v<=wall and u<=cell.gate.width then return 0.15+(cell.gate.top-0.15)*(v-slab)/(wall-slab) end
        return 0
    end
    if cx==672 and cz==12000 and v<=wall and (u>19 and u<28 or u>37 and u<45) then return Walk.road,M.road end
    if u<=corner and v<=corner then
        local depth = corner-road-math.sqrt((corner-u)^2+(corner-v)^2)
        if depth>=0 then return 0.15+crown(depth) end
        return Walk.road,M.road
    end
    local row,a = surface(u,v,cell.row,cell.apron)
    local column,b = surface(v,u,cell.column,cell.apron)
    if row>column then return row,a end
    return column>0 and column or flank(cell,u,v),b
end

function Walk.lift(x,z)
    return (Walk.surface(x,z))
end

-- Sweep the same section along a straight, a corner or the dropped crossing. Fold both flares of a crossing from the
-- lowest point of the kerb to the back, whichever way the strip runs.
local function strip(k,a,b,s,t,u,y,v,h,color)
    if s~=t then a,b=b,a end
    local x,z = s*(a.x+a.dx*u),t*(a.z+a.dz*u)
    local l,m = s*(a.x+a.dx*v),t*(a.z+a.dz*v)
    local p,q = s*(b.x+b.dx*v),t*(b.z+b.dz*v)
    local r,w = s*(b.x+b.dx*u),t*(b.z+b.dz*u)
    local ay,by = y-a.drop,y-b.drop
    local ah,bh = h-a.drop,h-b.drop
    if v>=1.2 then ah,bh=h,h end
    if b.drop>a.drop and v>=1.2 then
        k:tri(x,ay,z,l,ah,m,r,by,w,color)
        k:tri(l,ah,m,p,bh,q,r,by,w,color)
        return
    end
    if math.abs(l-p)+math.abs(m-q)>0.00001 then k:tri(x,ay,z,l,ah,m,p,bh,q,color) end
    k:tri(x,ay,z,p,bh,q,r,by,w,color)
end

-- The gutter stops where a crossing drops the kerb, because the road lies above it there.
local function stone(k,a,b,s,t,seed,radius)
    local top = granite[seed%4+1]
    if a.chipped then
        chipped(k,a.x,b.x,s,t,seed,face,lip,top)
    else
        strip(k,a,b,s,t,0,0.023,0,0.149,face)
        strip(k,a,b,s,t,0,0.149,0.042,0.181,lip)
        strip(k,a,b,s,t,0.042,0.181,0.32,0.15,top)
    end
    strip(k,a,b,s,t,0.32,0.15,1.2,0.15,slabs[seed%4+1])
    if k.detail<2 and a.drop==0 and b.drop==0 then
        strip(k,a,b,s,t,-0.175,0.035,0,0.035,gutter)
        if not radius then
            -- Straight joints share the same bevel. No extra profile record is needed for each seam.
            local x,u = a.x*s,(a.x+0.023)*s
            if s~=t then x,u=u,x end
            local z,w = (road+0.04)*t,(road+0.32)*t
            k:tri(x,0.184,z, x,0.154,w, u,0.154,w,joints)
            k:tri(x,0.184,z, u,0.154,w, u,0.184,z,joints)
        end
    end
end

-- Each half meets its neighbour on the park axis. Ease down to the existing paving behind the sidewalk.
function Walk.gate(k,s,t,gate)
    k:box(slab/2*s,0.06,(corner+slab)/2*t,slab,0.18,slab-corner,slabs[1])
    local function point(x,z)
        return {x=x,z=z,dx=0,dz=1,drop=0}
    end
    for i=0,6 do stone(k,point(i*corner/7,road),point((i+1)*corner/7,road),s,t,i) end
    local inner,depth = gate.width-gate.border,wall-slab
    strip(k,point(0,slab),point(inner,slab),s,t,0,0.15,depth,gate.top,M.flags+0xa39a8b)
    strip(k,point(inner,slab),point(gate.width,slab),s,t,0,0.15,depth,gate.top,gate.trim)
    local x,lo,hi = gate.width*s,slab*t,wall*t
    local a,b = 0.15,gate.top
    if s~=t then lo,hi,a,b=hi,lo,b,a end
    k:tri(x,a,lo,x,0,hi,x,0,lo,face)
    k:tri(x,a,lo,x,b,hi,x,0,hi,face)
end

function Walk.corner(k,s,t)
    local radius = corner-road
    local a = {x=road,z=corner,dx=1,dz=0,drop=0}
    local n = k.detail>1 and 2 or 6
    for i=1,n do
        local angle = math.pi*i/(2*n)
        local c,d = math.cos(angle),math.sin(angle)
        local b = {x=corner-radius*c,z=corner-radius*d,dx=c,dz=d,drop=0}
        stone(k,a,b,s,t,i,true)
        -- The two rectangular lanes stop at the kerb line. Close the gap up to the curve.
        local u,v = a,b
        if s~=t then u,v=v,u end
        k:tri(road*s,Walk.road,road*t,u.x*s,Walk.road,u.z*t,v.x*s,Walk.road,v.z*t,Walk.asphalt)
        a=b
    end
    local centre,width = (corner+slab)/2,slab-corner
    k:box(centre*s,0.06,centre*t,width,0.18,width,slabs[1])
end

local function point(x,drop)
    return {x=x,z=road,dx=0,dz=1,drop=drop or 0}
end

local function path(k,s,t,start,finish,seed,style)
    local lo = math.max(slab,start)
    k:box((lo+finish)*s/2,0.06,(corner+slab)/2*t,finish-lo,0.18,slab-corner,slabs[seed%4+1])
    if start==corner then
        local a,b = point(corner+0.66,0.119),point(past-0.66,0.119)
        stone(k,point(start),a,s,t,seed)
        stone(k,a,b,s,t,seed)
        stone(k,b,point(past),s,t,seed)
        if k.detail==0 then
            Paving.tactile(k,crossing*s,(road+1.44)*t)
        elseif k.detail==1 then
            for i=-3,3 do
                Paint.sheet(k,(crossing+i*0.22)*s,0.153,(road+1.44)*t,0.19,0.45,M.pavers+0xc39553)
            end
        end
        start=past
    end
    local count = k.detail>1 and 1 or math.ceil((finish-start)/1.32)
    local step = (finish-start)/count
    -- A strip consumes its endpoints immediately. Reuse the two records for the whole run.
    local a,b = point(start),point(finish)
    for i=1,count do
        local x = start+step*(i-1)
        a.x,b.x,a.chipped = x,x+step,false
        if k.detail==0 and i%2==1 and i<count and step>=1 then
            a.chipped = Paving.slab(k,s,t,x,step,seed+i,style,i==1)
        end
        stone(k,a,b,s,t,seed+i)
        if k.detail<2 and i%2==1 then k:joint(x*s,0.153,(road+slab+0.32)/2*t,0.022,slab-road-0.33,0.55) end
    end
end

-- The aprons of both streets share a mitre, so the slope turns the house corner without a step.
function Walk.draw(k,s,t,seed,sections,apron,style)
    for _,span in ipairs(sections) do
        path(k,s,t,span[1],span[2],seed,style)
        if apron and k.detail<3 then
            local mitre = span[1]==corner
            local a={x=mitre and slab or span[1],z=slab,dx=mitre and 1 or 0,dz=1,drop=0}
            local b={x=span[2],z=slab,dx=0,dz=1,drop=0}
            strip(k,a,b,s,t,0,0.15,wall-slab,Walk.slope(wall),apron)
        end
    end
end

-- Carry the lowest edge of the apron on to the walls that stand back from it.
function Walk.flanks(k,s,t,flanks,color)
    local y = Walk.slope(wall)
    for _,p in ipairs(flanks) do
        local a,b = {x=p.from,z=wall,dx=0,dz=1,drop=0},{x=p.finish,z=wall,dx=0,dz=1,drop=0}
        if p.axis=="column" then
            a,b = {x=wall,z=p.finish,dx=1,dz=0,drop=0},{x=wall,z=p.from,dx=1,dz=0,drop=0}
        end
        strip(k,a,b,s,t,0,y,p.depth-wall,y,color)
    end
end

return Walk
