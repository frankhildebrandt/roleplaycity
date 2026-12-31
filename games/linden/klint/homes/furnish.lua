local Buckets = require("engine.world.objects")
local Kinds = require("games.linden.klint.homes.kinds")
local Layouts = require("games.linden.klint.homes.layouts")
local Pieces = require("games.linden.klint.homes.pieces")
local Room = require("games.linden.klint.homes.room")
local Furnish = {}

local function pick(list,seed) return list[seed%#list+1] end

-- Turn a place in the house into a world instance and keep its colliders and seats with the storey.
function Furnish.put(level,objects,id,x,z,yaw,lift,scale,room)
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

local function shape(objects,id) return objects.library[id] or objects:define(id,{}) end

local function footprint(size,yaw)
    local turned = math.abs(math.sin(yaw))>0.5
    return turned and size.d or size.w,turned and size.w or size.d
end

-- Reserve the floor, then check that every door still leads to every other.
local function settle(ctx,id,x,z,yaw,reach)
    local s = shape(ctx.objects,id)
    local bounds = s.bounds
    local w,d = footprint(bounds,yaw)
    local c,n = math.cos(yaw),math.sin(yaw)
    local cx,cz = x+bounds.x*c+bounds.z*n,z-bounds.x*n+bounds.z*c
    local room = ctx.room
    if not room:free(cx,cz,w,d) then return end
    local rect = {x=cx,z=cz,w=w,d=d}
    if #s.colliders>0 then
        room.rects[#room.rects+1] = rect
        if not room:passable() then
            room.rects[#room.rects] = nil
            return
        end
    end
    if reach then room.rects[#room.rects+1] = {x=cx+n*(d*0+(math.abs(n)>0.5 and w or d)/2+reach/2),
        z=cz+c*((math.abs(n)>0.5 and w or d)/2+reach/2),w=math.abs(n)>0.5 and reach or w,d=math.abs(n)>0.5 and d or reach,soft=true,gate=true} end
    Furnish.put(ctx.level,ctx.objects,id,x,z,yaw,nil,nil,room.space)
    return {x=x,z=z,yaw=yaw,w=bounds.w,d=bounds.d,id=id}
end

local function lean(ctx,id,corner,reach)
    local bounds = shape(ctx.objects,id).bounds
    local back = bounds.z-bounds.d/2
    local room,first = ctx.room,ctx.seed%4
    for turn=0,3 do
        local side = room.sides[(first+turn)%4+1]
        local half = bounds.w/2+0.02
        local ends = side.upright and {room.z1,room.z2} or {room.x1,room.x2}
        local low,high = ends[1]+half,ends[2]-half
        if high>=low then
            local steps = math.max(1,math.floor((high-low)/0.2))
            for i=0,steps do
                local t = corner and i/steps or 0.5+(i%2==0 and 1 or -1)*math.ceil(i/2)/(steps+1)
                if ctx.seed%2==1 then t=1-t end
                local along = low+(high-low)*math.max(0,math.min(1,t))
                if room:clear(side,along-half,along+half,bounds.h>1.25) then
                    local on = room[side.name]-(side.nx+side.nz)*back
                    local x,z = side.upright and on or along,side.upright and along or on
                    local placed = settle(ctx,id,x,z,side.yaw,reach)
                    if placed then return placed end
                end
            end
        end
    end
end

local function float(ctx,id)
    local room = ctx.room
    local w,d = room.x2-room.x1,room.z2-room.z1
    for i=0,24 do
        local x = room.x1+w*(0.5+((i%5)-2)*0.14)
        local z = room.z1+d*(0.5+(math.floor(i/5)-2)*0.14)
        local yaw = w>=d and 0 or math.pi/2
        local bounds = shape(ctx.objects,id).bounds
        local u,v = footprint(bounds,yaw)
        if room:free(x,z,u+1.2,v+1.2) then
            local placed = settle(ctx,id,x,z,yaw)
            if placed then return placed end
        end
    end
end

local function ahead(place,distance,across)
    local c,s = math.cos(place.yaw),math.sin(place.yaw)
    return place.x+s*distance+c*(across or 0),place.z+c*distance-s*(across or 0)
end

local groups = {}

function groups.lounge(ctx,place)
    local id = pick(Pieces.tables[ctx.class],ctx.seed+3)
    local rug = pick(Pieces.rugs[ctx.class],ctx.seed)
    local x,z = ahead(place,1.35)
    if rug~="-" then
        local w,d = footprint(shape(ctx.objects,rug).bounds,place.yaw)
        local room = ctx.room
        if x-w/2>room.x1 and x+w/2<room.x2 and z-d/2>room.z1 and z+d/2<room.z2 then
            Furnish.put(ctx.level,ctx.objects,rug,x,z,place.yaw,0.004,nil,room.space)
        end
    end
    if id~="-" then settle(ctx,id,x,z,place.yaw) end
end

function groups.screen(ctx,place)
    if place.id~="lotsen_lowboard" then return end
    Furnish.put(ctx.level,ctx.objects,"lotsen_fernseher",place.x,place.z,place.yaw,0.62,nil,ctx.room.space)
end

function groups.dining(ctx,place)
    local id = Pieces.stool[ctx.class]
    local long = place.w>1.5
    local count = place.w>2.5 and 3 or long and 2 or 1
    for side=-1,1,2 do
        for i=1,count do
            local x,z = ahead(place,side*(place.d/2+0.22),(i-(count+1)/2)*place.w/count)
            settle(ctx,id,x,z,place.yaw+(side>0 and math.pi or 0))
        end
    end
end

function groups.bed(ctx,place)
    if place.id=="story_schlafsack" or place.id=="wald_eisenbett" then return end
    for side=-1,1,2 do
        local c,s = math.cos(place.yaw),math.sin(place.yaw)
        local u,v = side*(place.w/2+0.31),-place.d/2+0.27
        local stand = settle(ctx,"motel_nachttisch",place.x+c*u+s*v,place.z-s*u+c*v,place.yaw)
        if stand and side==1 then
            Furnish.put(ctx.level,ctx.objects,"klint_wohn_tischlampe",stand.x,stand.z,place.yaw,0.57,nil,ctx.room.space)
        end
    end
end

function groups.desk(ctx,place)
    if place.id~="eigenheim_schreibtisch" then return end
    local x,z = ahead(place,0.72)
    settle(ctx,"polizei_drehstuhl",x,z,place.yaw+math.pi)
    Furnish.put(ctx.level,ctx.objects,"polizei_schreibtischlampe",place.x,place.z,place.yaw,0.76,nil,ctx.room.space)
end

-- Pictures hang between doors, windows and tall furniture.
local function picture(ctx,id)
    local room,bounds = ctx.room,shape(ctx.objects,id).bounds
    for turn=0,3 do
        local side = room.sides[(ctx.seed+turn)%4+1]
        local middle,half = (side.low+side.high)/2,bounds.w/2+0.1
        local on = room[side.name]+(side.nx+side.nz)*0.02
        local x,z = side.upright and on or middle,side.upright and middle or on
        if #side.open==0 and side.high-side.low>2*half+0.3 and room:clear(side,middle-half,middle+half,true)
            and room:free(x+side.nx*0.2,z+side.nz*0.2,side.upright and 0.1 or 2*half,side.upright and 2*half or 0.1,true) then
            Furnish.put(ctx.level,ctx.objects,id,x,z,side.yaw,bounds.h>1.4 and 0.72 or 1.05,nil,room.space)
            return
        end
    end
end

local function mailbox(ctx,id)
    local room = ctx.room
    local side = room.sides[ctx.seed%2+3]
    local z = room.z2-1.9
    Furnish.put(ctx.level,ctx.objects,id,room[side.name],z,side.yaw,1,nil,room.space)
end

local function run(ctx,list)
    for i,entry in ipairs(list or {}) do
        ctx.seed = ctx.base+i*5
        local id = pick(entry[1],math.floor(ctx.seed/3)+i)
        if id~="-" then
            local way,placed = entry[2]
            if way=="picture" then picture(ctx,id)
            elseif way=="mailbox" then mailbox(ctx,id)
            elseif way=="free" then placed = float(ctx,id)
            else
                placed = lean(ctx,id,way=="corner",0.35)
                if not placed and entry.fallback then placed = lean(ctx,entry.fallback,true) end
            end
            if placed and groups[entry.group] then groups[entry.group](ctx,placed) end
        end
    end
end

local function lamp(level,objects)
    for _,l in ipairs(level.lamps) do
        local class = l.space.unit and l.space.unit.category or level.building.category
        local id = l.space.kind=="living" and pick(Pieces.lamps[class],level.building.seed) or "eigenheim_deckenlicht"
        Furnish.put(level,objects,id,l.x,l.z,0,level.clear,nil,l.space)
    end
end

-- A stored arrangement replaces the loose furniture of its flat. Kitchen and bathroom always stay.
function Furnish.level(level,objects)
    lamp(level,objects)
    for index,space in ipairs(level.plan.spaces) do
        local unit = space.unit
        local class = unit and unit.category or level.building.category
        local fixed,loose = Pieces.fixed[space.kind],Pieces.loose[space.kind]
        if (fixed or loose) and not Kinds[space.kind].closed then
            local seed = (unit and unit.seed or level.building.seed)*7+index*13+level.number*3
            local ctx = {level=level,objects=objects,room=Room.new(level,space),class=class,base=seed,seed=seed}
            if fixed then run(ctx,fixed(class)) end
            local bare = unit and (Layouts.of(objects,unit.id) or not unit.furnished)
            if loose and not bare then
                run(ctx,loose(class,unit and unit.rooms==1,(space.x2-space.x1)*(space.z2-space.z1)))
            end
        end
    end
    Layouts.apply(level,objects,Furnish.put)
end

return Furnish
