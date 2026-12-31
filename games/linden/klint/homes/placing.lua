local Buckets = require("engine.world.objects")
local Pieces = require("games.linden.klint.homes.pieces")
local Placing = {}

-- Turn a place in the house into a world instance and keep its colliders and seats with the storey.
function Placing.put(level,objects,id,x,z,yaw,lift,scale,room)
    local b = level.building
    local px,pz = b:point(x,z)
    local group = objects:group({x=px,z=pz,yaw=math.deg(b.yaw+yaw)})
    local item = group:preview(id,{altitude=b.y+level.y+(lift or 0),scale=scale})
    item.fixed,item.unit,item.room = true,room and room.unit,room
    level.items[#level.items+1] = item
    for _,box in ipairs(item.shape.colliders) do level.solids[#level.solids+1] = Buckets.volume(item,box) end
    for _,seat in ipairs(item.shape.seats or {}) do
        local u,v = seat.x or 0,seat.z or 0
        level.seats[#level.seats+1] = {x=item.x+item.c*u+item.s*v,z=item.z-item.s*u+item.c*v,object=item,
            yaw=(item.yaw+math.rad(seat.yaw or 180)+math.pi)%(2*math.pi)-math.pi}
    end
    return item
end

-- A row of modules has the measures of all its parts.
local function row(objects,ids)
    local w,d,h = 0,0,0
    for _,id in ipairs(ids) do
        local size = Placing.shape(objects,id).bounds
        w,d,h = w+size.w,math.max(d,size.d),math.max(h,size.h)
    end
    return {bounds={x=0,z=0,w=w,d=d,h=h},colliders=ids}
end

function Placing.shape(objects,id)
    if Pieces.rows[id] then return row(objects,Pieces.rows[id]) end
    return objects.library[id] or objects:define(id,{})
end

function Placing.footprint(size,yaw)
    local turned = math.abs(math.sin(yaw))>0.5
    return turned and size.d or size.w,turned and size.w or size.d
end

local function scaled(b,scale)
    if not scale then return b end
    return {x=b.x*scale,z=b.z*scale,w=b.w*scale,d=b.d*scale,h=b.h*scale}
end

-- A point this far in front of a placed piece and beside its middle.
function Placing.ahead(place,distance,across)
    local c,s = math.cos(place.yaw),math.sin(place.yaw)
    return place.x+s*distance+c*(across or 0),place.z+c*distance-s*(across or 0)
end

-- The backs of all modules stand on one line.
local function stand(ctx,id,place,scale)
    local ids,at = Pieces.rows[id],-place.w/2
    if not ids then return Placing.put(ctx.level,ctx.objects,id,place.x,place.z,place.yaw,nil,scale,ctx.room.space) end
    for _,part in ipairs(ids) do
        local size = Placing.shape(ctx.objects,part).bounds
        local x,z = Placing.ahead(place,(size.d-place.d)/2-size.z,at+size.w/2-size.x)
        Placing.put(ctx.level,ctx.objects,part,x,z,place.yaw,nil,nil,ctx.room.space)
        at = at+size.w
    end
end

local approaches = {}

function approaches.front(rect,step) return {{{0,rect.d/2+step}}} end

-- One long side of a bed stays free to get in. A double bed also needs a way around its foot.
function approaches.bed(rect,step)
    local side = rect.w/2+step
    local list = {{{-side,0},{side,0}}}
    if rect.w>1.5 then list[2] = {{0,rect.d/2+step}} end
    return list
end

local function approach(room,middle,use)
    for _,places in ipairs(approaches[use](middle,room.grain.body+0.06)) do
        local points = {}
        for i,p in ipairs(places) do
            local x,z = Placing.ahead(middle,p[2],p[1])
            points[i] = {x=x,z=z}
        end
        room.goals[#room.goals+1] = points
    end
end

local function cut(list,count)
    for i=#list,count+1,-1 do list[i] = nil end
end

-- Reserve the floor, then check that every door and every piece can still be reached.
-- Options: scale, use names the approach to keep, reach the depth in front that stays empty.
function Placing.settle(ctx,id,x,z,yaw,options)
    local o,s,room = options or {},Placing.shape(ctx.objects,id),ctx.room
    local bounds = scaled(s.bounds,o.scale)
    local w,d = Placing.footprint(bounds,yaw)
    local c,n = math.cos(yaw),math.sin(yaw)
    local cx,cz = x+bounds.x*c+bounds.z*n,z-bounds.x*n+bounds.z*c
    if not room:free(cx,cz,w,d) then return end
    if #s.colliders>0 then
        local rects,goals = #room.rects,#room.goals
        room.rects[rects+1] = {x=cx,z=cz,w=w,d=d}
        if o.use then approach(room,{x=cx,z=cz,yaw=yaw,w=bounds.w,d=bounds.d},o.use) end
        if not room:passable() then
            cut(room.rects,rects)
            cut(room.goals,goals)
            return
        end
    end
    if o.reach then
        local turned = math.abs(n)>0.5
        local out = (turned and w or d)/2+o.reach/2
        room.rects[#room.rects+1] = {x=cx+n*out,z=cz+c*out,w=turned and o.reach or w,d=turned and d or o.reach,soft=true,gate=true}
    end
    local place = {x=x,z=z,yaw=yaw,w=bounds.w,d=bounds.d,id=id}
    stand(ctx,id,place,o.scale)
    return place
end

-- Places along a wall. In a corner a piece starts at the end or flush beside another one, otherwise in the middle.
local function spots(ctx,side,half,low,high,corner)
    local list,steps,back = {},math.max(1,math.floor((high-low)/0.2)),ctx.seed%2==1
    if corner then
        list[1],list[2] = back and high or low,back and low or high
        for _,r in ipairs(ctx.room.rects) do
            local middle,reach = side.upright and r.z or r.x,(side.upright and r.d or r.w)/2+half
            for s=-1,1,2 do
                local along = middle+s*reach
                if along>low and along<high then list[#list+1] = along end
            end
        end
    end
    for i=0,steps do
        local t = corner and i/steps or 0.5+(i%2==0 and 1 or -1)*math.ceil(i/2)/(steps+1)
        list[#list+1] = low+(high-low)*math.max(0,math.min(1,back and 1-t or t))
    end
    return list
end

-- Try all four walls until the piece fits.
function Placing.lean(ctx,id,corner,options)
    local bounds = scaled(Placing.shape(ctx.objects,id).bounds,options.scale)
    local back = bounds.z-bounds.d/2
    local room,first = ctx.room,ctx.seed%4
    for turn=0,3 do
        local side = room.sides[(first+turn)%4+1]
        local half = bounds.w/2+0.005
        local ends = side.upright and {room.z1,room.z2} or {room.x1,room.x2}
        local low,high = ends[1]+half,ends[2]-half
        if high>=low then
            for _,along in ipairs(spots(ctx,side,half,low,high,corner)) do
                if room:clear(side,along-half,along+half,bounds.h>1.25) then
                    local on = room[side.name]-(side.nx+side.nz)*back
                    local x,z = side.upright and on or along,side.upright and along or on
                    local placed = Placing.settle(ctx,id,x,z,side.yaw,options)
                    if placed then return placed end
                end
            end
        end
    end
end

-- Look for an open place near the middle of the room.
function Placing.float(ctx,id)
    local room = ctx.room
    local w,d = room.x2-room.x1,room.z2-room.z1
    for i=0,24 do
        local x = room.x1+w*(0.5+((i%5)-2)*0.14)
        local z = room.z1+d*(0.5+(math.floor(i/5)-2)*0.14)
        local yaw = w>=d and 0 or math.pi/2
        local u,v = Placing.footprint(Placing.shape(ctx.objects,id).bounds,yaw)
        if room:free(x,z,u+1.2,v+1.2) then
            local placed = Placing.settle(ctx,id,x,z,yaw)
            if placed then return placed end
        end
    end
end

return Placing
