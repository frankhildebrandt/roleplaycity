local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Paving = require("games.linden.klint.wear.paving")
local chipped = require("games.linden.klint.wear.curb")
local feeds = require("games.linden.klint.expressway.feeds")
local Width = require("games.linden.klint.expressway.width")
local Plan = require("games.linden.klint.plan")
local Forecourt = require("games.linden.klint.transit.forecourt")
local stations = require("games.linden.klint.rental.stations")
local Walk = {road=0.03, asphalt=M.road+0x38393a}
local joints, face, lip = 0x41413e, M.concrete+0x9b9587, M.concrete+0xd3cabb
local gutter = M.asphalt+0x26292a
local granite = M.palette(M.concrete,{0xb7ae9c,0xa9a89f,0xc1baad,0xaea797})
local slabs = M.palette(M.flags,{0x7d7a71,0x75746e,0x858074,0x7a776f})
local full, ramp = {{7.2,48}}, {{7.2,15-Width.mouth},{15+Width.mouth,48}}
local central, depot = {{7.2,24},{28,36},{44,48}}, {{7.2,42}}

-- Both ends of the high-speed network open onto ordinary streets at grade.
local function spans(cell,across)
    local x,z = cell.x,cell.z
    if across then
        if z==12096 and (x==-336 or x==-288 or x==144 or x==192 or x==528 or x==576)
            or z==11760 and (x==144 or x==192) or z==12240 and (x==912 or x==960) then
            return {{7.2,26},{36,48}}
        end
        if z==11952 and x==240 or z==12240 and x==432 or z==11616 and x==336
            or z==11904 and (x==-240 or x==1056) or z==12096 and x==912 then
            return {{7.2,25.5},{32.5,48}}
        end
    elseif x==-240 and (z==12000 or z==12048) then
        return {{7.2,26},{36,48}}
    end
    if across and cell.fuel then return Forecourt.curb end
    -- Booking yard and basement ramp on the north side of the KCPD block.
    if across and cell.x==672 and cell.z==12000 then return {{7.2,19},{28,37},{45,48}} end
    if across and cell.lot=="station" then return central end
    if across and cell.lot=="depot" and cell.sz==-1 then return depot end
    local x,z = cell.x+24*cell.sx,cell.z+24*cell.sz
    for _,path in ipairs(feeds.paths) do
        local p = path[1].y==0 and path[1] or path[#path]
        local u,v = (x-p.x)*cell.sx,(z-p.z)*cell.sz
        if not across then u,v=v,u end
        if u==15 and v==12 then return ramp end
    end
    if not across then
        for _,p in ipairs(stations) do
            if x==p.streetX and (x-p.x)*cell.sx>0 then
                local cut = (z-p.z)*cell.sz-p.apron.d/2
                if cut>10.2 and cut<48 then return {{7.2,cut}} end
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

local function surface(u,v,sections,apron)
    if sections==ramp and v>=6 and v<=12 and math.abs(u-15)<Width.mouth then
        return feeds.apron(v)
    end
    if v<6 or v>11 or not sections then return 0 end
    for _,segment in ipairs(sections) do
        if u>=segment[1] and u<=segment[2] then
            if v>9 then
                if not apron or u<10.2 then return 0 end
                return 0.15-0.069*(v-9)
            end
            local dip = math.max(0,math.min(1,(1.5-math.abs(u-8.7))/0.66))
            local height = 0.15-0.119*dip*math.max(0,math.min(1,(7.2-v)/0.88))
            return height+0.031*math.max(0,1-(v-6)/0.32)
        end
    end
    return 0
end

function Walk.lift(x,z)
    local cx,cz = 48*math.floor(x/48+0.5),48*math.floor(z/48+0.5)
    local edges = lanes[cx+cz*2048]
    if not edges then return 0 end
    local sx,sz = Plan.quadrant(cx,cz)
    local u,v = 24+(cx-x)*sx,24+(cz-z)*sz
    if (u<6 and edges.column) or (v<6 and edges.row) or (u<6 and v<6) then return Walk.road end
    local cell = Walk.at(cx,cz)
    if not cell then return 0 end
    if cell.fuel and Forecourt.paved(u,v) then return Walk.road end
    if cell.gate and (cell.column and v<=7.2 or cell.row and u<=7.2) then
        if cell.column then u,v=v,u end
        if v<=9 then return 0.15+0.031*math.max(0,1-(v-6)/0.32) end
        if v<=11 and u<=cell.gate.width then return 0.15+(cell.gate.top-0.15)*(v-9)/2 end
        return 0
    end
    if cx==672 and cz==12000 and v<=11 and (u>19 and u<28 or u>37 and u<45) then return Walk.road end
    if u<=7.2 and v<=7.2 then return (7.2-u)^2+(7.2-v)^2<=1.44 and 0.15 or Walk.road end
    return math.max(surface(u,v,cell.row,cell.apron),surface(v,u,cell.column,cell.apron))
end

-- Sweep the same section along a straight, a corner or the dropped crossing.
local function strip(k,a,b,s,t,u,y,v,h,color)
    if s~=t then a,b=b,a end
    local x,z = s*(a.x+a.dx*u),t*(a.z+a.dz*u)
    local l,m = s*(a.x+a.dx*v),t*(a.z+a.dz*v)
    local p,q = s*(b.x+b.dx*v),t*(b.z+b.dz*v)
    local r,w = s*(b.x+b.dx*u),t*(b.z+b.dz*u)
    local ay,by = y-a.drop,y-b.drop
    local ah,bh = h-a.drop,h-b.drop
    if v>=1.2 then ah,bh=h,h end
    if math.abs(l-p)+math.abs(m-q)>0.00001 then k:tri(x,ay,z,l,ah,m,p,bh,q,color) end
    k:tri(x,ay,z,p,bh,q,r,by,w,color)
end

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
    if k.detail<2 then
        strip(k,a,b,s,t,-0.175,0.035,0,0.035,gutter)
        if not radius and a.drop==0 and b.drop==0 then
            local dirt = {x=a.x+0.023,z=6,dx=0,dz=1,drop=0}
            strip(k,a,dirt,s,t,0.04,0.184,0.32,0.154,joints)
        end
    end
end

-- Each half meets its neighbour on the park axis. Ease down to the existing paving behind the sidewalk.
function Walk.gate(k,s,t,gate)
    k:box(4.5*s,0.06,8.1*t,9,0.18,1.8,slabs[1])
    local function point(x,z)
        return {x=x,z=z,dx=0,dz=1,drop=0}
    end
    for i=0,5 do stone(k,point(i*1.2,6),point((i+1)*1.2,6),s,t,i) end
    local inner = gate.width-gate.border
    strip(k,point(0,9),point(inner,9),s,t,0,0.15,2,gate.top,M.flags+0xa39a8b)
    strip(k,point(inner,9),point(gate.width,9),s,t,0,0.15,2,gate.top,gate.trim)
    local x,lo,hi = gate.width*s,9*t,11*t
    local a,b = 0.15,gate.top
    if s~=t then lo,hi,a,b=hi,lo,b,a end
    k:tri(x,a,lo,x,0,hi,x,0,lo,face)
    k:tri(x,a,lo,x,b,hi,x,0,hi,face)
end

function Walk.corner(k,s,t)
    local a = {x=6,z=7.2,dx=1,dz=0,drop=0}
    local n = k.detail>1 and 2 or 6
    for i=1,n do
        local angle = math.pi*i/(2*n)
        local c,d = math.cos(angle),math.sin(angle)
        local b = {x=7.2-1.2*c,z=7.2-1.2*d,dx=c,dz=d,drop=0}
        stone(k,a,b,s,t,i,true)
        -- The two rectangular lanes stop at six metres. Close the gap up to the curved kerb.
        local u,v = a,b
        if s~=t then u,v=v,u end
        k:tri(6*s,Walk.road,6*t,u.x*s,Walk.road,u.z*t,v.x*s,Walk.road,v.z*t,Walk.asphalt)
        a=b
    end
    k:box(8.1*s,0.06,8.1*t,1.8,0.18,1.8,slabs[1])
end

local function path(k,s,t,start,finish,seed,style)
    local lo = math.max(9,start)
    k:box((lo+finish)*s/2,0.06,8.1*t,finish-lo,0.18,1.8,slabs[seed%4+1])
    local function point(x,drop)
        return {x=x,z=6,dx=0,dz=1,drop=drop or 0}
    end
    if start==7.2 then
        local a,b = point(7.86,0.119),point(9.54,0.119)
        stone(k,point(start),a,s,t,seed)
        stone(k,a,b,s,t,seed)
        stone(k,b,point(10.2),s,t,seed)
        if k.detail<2 then
            for i=-3,3 do
                Paint.sheet(k,(8.7+i*0.22)*s,0.153,7.44*t,0.19,0.45,M.pavers+0xc39553)
            end
        end
        start=10.2
    end
    local count = k.detail>1 and 1 or math.ceil((finish-start)/1.32)
    local step = (finish-start)/count
    for i=1,count do
        local x = start+step*(i-1)
        local a = point(x)
        if k.detail==0 and i%2==1 and i<count and step>=1 then
            a.chipped = Paving.slab(k,s,t,x,step,seed+i,style)
        end
        stone(k,a,point(x+step),s,t,seed+i)
        if k.detail<2 and i%2==1 then Paint.sheet(k,x*s,0.153,7.66*t,0.022,2.67,joints) end
    end
end

function Walk.draw(k,s,t,seed,sections,apron,style)
    for _,span in ipairs(sections) do
        path(k,s,t,span[1],span[2],seed,style)
        if apron and k.detail<3 then
            local a={x=math.max(10.2,span[1]),z=9,dx=0,dz=1,drop=0}
            local b={x=span[2],z=9,dx=0,dz=1,drop=0}
            strip(k,a,b,s,t,0,0.15,2,0.012,apron)
        end
    end
end

return Walk
