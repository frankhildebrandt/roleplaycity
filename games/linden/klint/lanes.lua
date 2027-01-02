local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local Plan = require("games.linden.klint.plan")
local Roads = require("games.linden.klint.lanes.roads")
local Curve = require("games.linden.klint.lanes.curve")
local Surface = require("games.linden.klint.lanes.surface")
local Lantern = require("games.linden.klint.lanes.lantern")
local Height = require("games.linden.klint.lanes.height")
local Curb = require("games.linden.klint.lanes.curb")
local Divider = require("games.linden.klint.lanes.divider")
local Stop = require("games.linden.klint.lanes.stop")
local Entries = require("games.linden.klint.breakers.entries")
local avenue = require("games.linden.klint.lanes.profile").road
local Walk = require("games.linden.klint.breakers.walk")
local Paving = require("games.linden.klint.breakers.paving")
local Star = require("games.linden.klint.lanes.star")
local Landing = require("games.linden.klint.lanes.landing")
local Span = require("games.linden.klint.lanes.span")
local Lanes = {lift=Height.lift,kerbs={}}
local Gates = require("games.linden.klint.breakers.gates")
local abs = math.abs
local houses = require("games.linden.klint.oldtown").houses
local free = require("games.linden.klint.oldtown.thresholds")
local edges = Buckets.new(16)
local horizon = {x=0,z=0}
local meshes, solids, lamps = Buckets.new(48),Buckets.new(48),Buckets.new(48)

local sections,corners = {},{}
local function own(p)
    if p.length and not p.arched then
        sections[#sections+1] = p
    elseif p.apron then
        Height.deck(p,p.apron,7.36,Surface.apronTop)
    elseif p.edge then
        if p.corner then corners[#corners+1] = p end
        Lanes.kerbs[#Lanes.kerbs+1] = p
        Curb.top(Height,p.a,p.b)
        Paving.record(edges,p)
    elseif p.walk then
        Paving.record(edges,p)
    end
    local x,z = p.x+24,p.z+24
    meshes:add(p,x,z,x,z)
    if p.lamp or p.stop then lamps:add(p,x,z,x,z) end
end

-- Grid buckets start at the upper-left corner. Include every cell touched by a rotated railing.
local function solid(p, dx, dz, w, d, h, bottom)
    local x,z = p.x+dx*p.c+dz*p.s,p.z+dz*p.c-dx*p.s
    local rx,rz = (w*abs(p.c)+d*abs(p.s))/2,(w*abs(p.s)+d*abs(p.c))/2
    local box = {x=x,y=bottom or p.y or 0,z=z,w=w,d=d,h=h,cos=p.c,sin=p.s,volume=bottom~=nil}
    solids:add(box,x-rx+24,z-rz+24,x+rx+24,z+rz+24)
end

-- Reserve actual crossings even where a side street joins between two waypoints.
local function close(x,z,a,b,radius)
    local dx,dz = b.x-a.x,b.z-a.z
    local u,v = x-a.x,z-a.z
    local l2 = dx*dx+dz*dz
    local t = l2 > 0 and math.max(0,math.min(1,(u*dx+v*dz)/l2)) or 0
    return (u-t*dx)^2+(v-t*dz)^2 < radius*radius
end

local function clear(p, street)
    local gap = 5+p.length/2
    for _, lane in ipairs(Roads.lanes) do
        if lane ~= street then
            for i = 2,#lane.points do
                if close(p.x,p.z,lane.points[i-1],lane.points[i],gap) then return false end
            end
        end
    end
    for _, link in ipairs(Plan.links) do
        if link ~= street and close(p.x,p.z,link.a,link.b,gap+1) then return false end
    end
    return true
end

-- Slide along the kerb until no gate stands behind the post.
local function beside(p,offset,along)
    for _,step in ipairs({0,4,-4,8,-8}) do
        local u = along+step
        if Gates.clear(p.x+offset*p.s+u*p.c,p.z+offset*p.c-u*p.s) then return u end
    end
    return along
end

-- Alternate verges, keeping the foot clear of driveways, street doors and the ends of the broad avenues.
local function lamp(p,style)
    local side = p.index%4 == 0 and 1 or -1
    local fixture = Lantern.profile(style,p.bridge)
    local along = p.bridge == 3 and p.length/4 or 0
    if not p.bridge then
        local offset = side*Lantern.kerb
        local x,z = p.x+offset*p.s,p.z+offset*p.c
        if not free(x,z,0.18) then
            along = 1.4
        end
        along = beside(p,offset,along)
        x,z = x+along*p.c,z-along*p.s
        local dx,dz = abs((x-408+48)%96-48),abs((z-11784+48)%96-48)
        if not Entries.clear(x,z) then return end
        if (dx<avenue or dz<avenue) and (Plan.block(x,z) or Plan.block(x,z+7) or Plan.block(x,z-7)) then return end
        solid(p,along,offset,0.36,0.36,fixture.y-0.05)
    end
    p.lamp,p.lantern = side,fixture
    p.shift = along
end

-- Fixtures and wear follow the arc of a lane. Its asphalt comes from the finer path in Roads.
local function section(a,b,street,bridge,index,arc)
    local dx,dz = b.x-a.x,b.z-a.z
    local length = math.sqrt(dx*dx+dz*dz)
    if length == 0 then return end
    local count = a.flare and 1 or bridge and 2*math.ceil(length/32) or math.ceil(length/22)
    local style = street and street.style
    for i = 1,count do
        local t = (i-0.5)/count
        local at = arc and Curve.at(arc,t) or {x=a.x+dx*t,z=a.z+dz*t,dx=dx/length,dz=dz/length}
        local p = {
            x=at.x, y=0, z=at.z, c=at.dx, s=-at.dz, yaw=math.atan2(-at.dz,at.dx), arched=arc~=nil,
            length=length/count, index=index+i, bridge=bridge, flare=a.flare, span=length, mid=length*(t-0.5),
            worn=style == "tenement" or style == "estate" or style == "quay",
        }
        if bridge then
            for side = -1, 1, 2 do solid(p,0,side*5.79,p.length,0.42,1.33) end
            Span.bases(p,solid)
            if bridge==2 and (i==1 or i==count) then
                local f = Span.footing
                local endX = (i==1 and -1 or 1)*p.length/2
                for side=-1,1,2 do solid(p,endX,side*f.z,f.w,f.d,f.h) end
            end
            p.clear = i > 1 and i < count
            p.entry = bridge<=2 and i==1
        else
            p.clear = length > 8 and clear(p,street)
        end
        local interior = bridge or (street.points and index > 3 and index < #street.points-1)
        if interior and p.clear and p.index%2 == 0 then lamp(p,style) end
        own(p)
    end
end

for _, lane in ipairs(Roads.lanes) do
    for i=2,#lane.points do section(lane.points[i-1],lane.points[i],lane,nil,i,lane.arcs[i-1]) end
end

-- Keep the abutments near the actual shoreline so cross streets on land remain open.
local function landing(a,b)
    local dx,dz = b.x-a.x,b.z-a.z
    local length = math.sqrt(dx*dx+dz*dz)
    local c,s = dx/length,dz/length
    for i = 6,length/2,2 do
        local x,z = a.x+c*i,a.z+s*i
        if math.min(Plan.shore(x-6*s,z+6*c),Plan.shore(x+6*s,z-6*c)) <= 9 then
            return {x=x,z=z}
        end
    end
    return a
end

for i, link in ipairs(Plan.links) do
    local entry = Roads.entries[i]
    local a,b = entry or landing(link.a,link.b),landing(link.b,link.a)
    if entry then Landing.install(link,entry,Height,own,solid)
    else section(link.a,a,link,nil,0) end
    section(a,b,nil,i,0)
    section(b,link.b,link,nil,0)
end

local roads = Roads.build()
require("games.linden.klint.lanes.outline")(own,roads)
require("games.linden.klint.lanes.pavement")(roads,sections,corners,Height,own)
Star.install(Height,own,solid)
Walk.install(Height,own,solid,edges)
Paving.install(edges,Height,houses)
require("games.linden.klint.wharf.paving")(Height,own)
own(require("games.linden.klint.lanes.points"))
own({x=58.75,y=0,z=13028,yaw=0,apron=5.5})
own({x=110.25,y=0,z=13028,yaw=0,apron=7.5})

require("games.linden.klint.lanes.decks")(Height)

function Lanes.populate(cell)
    cell.lanes = meshes:at(cell.x,cell.z)
    cell.laneLights = lamps:at(cell.x,cell.z)
    local list = solids:at(cell.x,cell.z)
    if list then
        for _, box in ipairs(list) do cell.solids[#cell.solids+1] = box end
    end
end

function Lanes.draw(g,cell,detail)
    if not cell.lanes then return end
    for _, p in ipairs(cell.lanes) do
        local k = Frame.new(g,detail == 3 and horizon or cell,p,detail)
        if p.walk then
            Walk.draw(k,p)
        elseif p.curves then
            Landing.draw(k,p)
        elseif p.stop and detail<3 then
            Stop.draw(k)
        elseif p.star then
            Star.draw(k)
        elseif p.apron then
            Surface.apron(k,p.apron)
        elseif p.edge then
            Curb.draw(k,p)
        elseif p.divider then
            Divider.draw(k,p)
        elseif p.length then
            Surface.draw(k,p)
            if p.bridge then Span.draw(k,p) end
        elseif p.faces then
            for _,face in ipairs(p.faces) do k:tri(unpack(face)) end
        end
    end
end

-- Skip the kerbs and paving when only the strength of the street lights changes.
function Lanes.lights(renderer,cell,power)
    if power <= 0 or not cell.laneLights then return end
    for _, p in ipairs(cell.laneLights) do
        if p.stop then
            renderer:light(p.x-0.74*p.c+2.49*p.s,6.17,p.z+0.74*p.s+2.49*p.c,12.4,0xffdd9b,power*1.32,true)
        else
            Lantern.light(renderer,p,power)
        end
    end
end

function Lanes.label(fonts,cell)
    if not cell.lanes then return end
    for _,p in ipairs(cell.lanes) do
        if p.curves then require("games.linden.klint.lanes.direction").label(fonts,p) end
        if p.stop then Stop.label(fonts,p) end
    end
end

return Lanes
