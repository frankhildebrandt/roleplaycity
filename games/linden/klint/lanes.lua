local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.city.frame")
local Plan = require("games.linden.klint.plan")
local Roads = require("games.linden.klint.lanes.roads")
local Surface = require("games.linden.klint.lanes.surface")
local Height = require("games.linden.klint.lanes.height")
local Curb = require("games.linden.klint.lanes.curb")
local Stop = require("games.linden.klint.lanes.stop")
local Entries = require("games.linden.klint.breakers.entries")
local Walk = require("games.linden.klint.breakers.walk")
local Star = require("games.linden.klint.lanes.star")
local Landing = require("games.linden.klint.lanes.landing")
local Span = require("games.linden.klint.lanes.span")
local Lanes = {lift=Height.lift}
local abs = math.abs
for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    local p = b.path
    if p then Height.deck({x=p.x,z=p.z,c=p.cos,s=p.sin},p.w,p.d,p.top) end
end
local horizon = {x=0,z=0}
local meshes, solids = Buckets.new(48),Buckets.new(48)

local function own(p)
    if p.length then
        Height.deck(p,p.length,p.bridge and 12 or 10,Surface.base)
        Height.deck(p,p.length,7,Surface.road)
    elseif p.apron then
        Height.deck(p,p.apron,7.36,Surface.apronTop)
    elseif p.edge then
        Curb.top(Height,p.a,p.b)
    elseif not p.walk and not p.star and not p.stop and not p.curves then
        Height.corner(p.x,p.z)
    end
    meshes:add(p,p.x+24,p.z+24,p.x+24,p.z+24)
end

-- Grid buckets start at the upper-left corner. Include every cell touched by a rotated railing.
local function solid(p, dx, dz, w, d, h)
    local x,z = p.x+dx*p.c+dz*p.s,p.z+dz*p.c-dx*p.s
    local rx,rz = (w*abs(p.c)+d*abs(p.s))/2,(w*abs(p.s)+d*abs(p.c))/2
    local box = {x=x,y=p.y or 0,z=z,w=w,d=d,h=h,cos=p.c,sin=p.s}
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

local function section(a,b,street,bridge,index)
    local dx,dz = b.x-a.x,b.z-a.z
    local length = math.sqrt(dx*dx+dz*dz)
    if length == 0 then return end
    local count = bridge and 2*math.ceil(length/32) or math.ceil(length/22)
    local style = street and street.style
    for i = 1,count do
        local t = (i-0.5)/count
        local p = {
            x=a.x+dx*t, y=0, z=a.z+dz*t, c=dx/length, s=-dz/length, yaw=math.atan2(-dz,dx),
            length=length/count, index=index+i, bridge=bridge, span=length, mid=length*(t-0.5),
            worn=style == "tenement" or style == "estate" or style == "quay",
        }
        if bridge then
            for side = -1, 1, 2 do solid(p,0,side*5.79,p.length,0.42,1.33) end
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
        if interior and p.clear and p.index%2 == 0 then
            p.lamp = p.index%4 == 0 and 1 or -1
            p.shift = bridge == 3 and p.length/4 or 0
            if not bridge then
                local x,z = p.x+p.lamp*p.s*4.74,p.z+p.lamp*p.c*4.74
                local dx,dz = abs((x-408+48)%96-48),abs((z-11784+48)%96-48)
                if not Entries.clear(x,z) or ((dx<6 or dz<6) and (Plan.block(x,z) or Plan.block(x,z+7) or Plan.block(x,z-7))) then
                    p.lamp = nil
                else
                    solid(p,0,p.lamp*4.74,0.36,0.36,5.75)
                end
            end
        end
        own(p)
    end
end

for _, lane in ipairs(Roads.lanes) do
    for i, point in ipairs(lane.points) do
        if not point.mouth then own({x=point.x,y=0,z=point.z,yaw=0}) end
        if i > 1 then section(lane.points[i-1],point,lane,nil,i) end
    end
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

require("games.linden.klint.lanes.outline")(own)
Star.install(Height,own,solid)
Walk.install(Height,own,solid)
own(require("games.linden.klint.lanes.points"))
own({x=58.75,y=0,z=13028,yaw=0,apron=5.5})
own({x=110.25,y=0,z=13028,yaw=0,apron=7.5})

require("games.linden.klint.lanes.decks")(Height)

function Lanes.populate(cell)
    cell.lanes = meshes:at(cell.x,cell.z)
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
        elseif p.stop then
            Stop.draw(k)
        elseif p.star then
            Star.draw(k)
        elseif p.apron then
            Surface.apron(k,p.apron)
        elseif p.edge then
            Curb.draw(k,p)
        elseif p.length then
            Surface.draw(k,p)
            if p.bridge then Span.draw(k,p) end
        else
            Surface.corner(k)
        end
    end
end

function Lanes.lights(renderer,cell,power)
    if not cell.lanes or power <= 0 then return end
    for _, p in ipairs(cell.lanes) do
        if p.stop then
            renderer:light(p.x-0.74*p.c+2.49*p.s,6.17,p.z+0.74*p.s+2.49*p.c,14,0xffcb89,power*1.5,true)
        elseif p.lamp then
            local z = p.lamp*2.35
            renderer:light(p.x+z*p.s+p.shift*p.c,5.62,p.z+z*p.c-p.shift*p.s,10.6,0xffbc73,power*1.35,true)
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
