local Ensembles = require("games.linden.klint.homes.ensembles")
local Hanging = require("games.linden.klint.homes.hanging")
local Kinds = require("games.linden.klint.homes.kinds")
local Layouts = require("games.linden.klint.homes.layouts")
local Pieces = require("games.linden.klint.homes.pieces")
local Placing = require("games.linden.klint.homes.placing")
local Room = require("games.linden.klint.homes.room")
local outfit = require("games.linden.klint.homes.outfit")
local pick,shape = Pieces.pick,Placing.shape
local Furnish = {}

-- Pictures are only noted here. They find their place once all furniture stands.
function Furnish.put(level,objects,id,x,z,yaw,lift,scale,room)
    if not Hanging.art(id) then return Placing.put(level,objects,id,x,z,yaw,lift,scale,room) end
    level.pictures[#level.pictures+1] = {id=id,x=x,z=z,yaw=yaw,lift=lift,scale=scale,space=room}
end

-- Hang something on the wall behind it.
local function hang(ctx,id,side,middle,half,lift)
    local space,bounds = ctx.room.space,shape(ctx.objects,id).bounds
    local deep = Hanging.depth(ctx.level,space,side,middle-half,middle+half)
    if not deep then return false end
    local on = side.at+(side.nx+side.nz)*(deep+0.005-bounds.z+bounds.d/2)
    Furnish.put(ctx.level,ctx.objects,id,side.upright and on or middle,side.upright and middle or on,side.yaw,lift,nil,space)
    return true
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
            and room:free(x+side.nx*0.2,z+side.nz*0.2,side.upright and 0.1 or 2*half,side.upright and 2*half or 0.1,true)
            and hang(ctx,id,side,middle,half,bounds.h>1.4 and 0.72 or 1.05) then
            return
        end
    end
end

-- Hang the letter boxes near the entrance and keep the floor in front clear of planters.
local function mailbox(ctx,id)
    local room,bounds = ctx.room,shape(ctx.objects,id).bounds
    local half = bounds.w/2+0.05
    for i=0,math.floor((room.z2-room.z1-1.9-half)/0.2) do
        for turn=0,1 do
            local side = room.sides[(ctx.seed+turn)%2+3]
            local z = room.z2-1.9-i*0.2
            if room:clear(side,z-half,z+half,true) and hang(ctx,id,side,z,half,1) then
                local depth = bounds.d+0.8
                room.rects[#room.rects+1] = {x=room[side.name]+side.nx*depth/2,z=z,w=depth,d=2*half,gate=true}
                return
            end
        end
    end
end

local function run(ctx,list)
    for i,entry in ipairs(list or {}) do
        ctx.seed = ctx.base+i*5
        local id = pick(entry[1],math.floor(ctx.seed/3)+i)
        if id~="-" then
            local way,placed = entry[2]
            if way=="picture" then picture(ctx,id)
            elseif way=="mailbox" then mailbox(ctx,id)
            elseif way=="free" then placed = Placing.float(ctx,id)
            else
                local options = {reach=0.35,use=entry.use}
                placed = Placing.lean(ctx,id,way=="corner",options)
                if not placed and entry.fallback then placed = Placing.lean(ctx,entry.fallback,true,options) end
            end
            if placed and entry.group then Ensembles[entry.group](ctx,placed) end
        end
    end
end

local function lamp(level,objects)
    for _,l in ipairs(level.lamps) do
        local class = l.space.unit and l.space.unit.category or level.building.category
        local id = l.space.kind=="living" and pick(Pieces.lamps[class],level.building.seed) or "eigenheim_deckenlicht"
        if not l.bracket then Furnish.put(level,objects,id,l.x,l.z,0,level.clear,nil,l.space) end
    end
end

-- A stored arrangement replaces the loose furniture of its flat. Kitchen and bathroom always stay.
function Furnish.level(level,objects)
    level.pictures = {}
    lamp(level,objects)
    local rooms = {}
    for index,space in ipairs(level.plan.spaces) do
        local unit = space.unit
        local class = unit and unit.category or level.building.category
        local fixed,loose = Pieces.fixed[space.kind],Pieces.loose[space.kind]
        if (fixed or loose) and not Kinds[space.kind].closed then
            local seed = (unit and unit.seed or level.building.seed)*7+index*13+level.number*3
            local ctx = {level=level,objects=objects,room=Room.new(level,space),class=class,base=seed,seed=seed}
            ctx.room:leaves(level)
            ctx.room:join(rooms)
            rooms[space] = ctx.room
            local bare = unit and (Layouts.of(objects,unit.id) or not unit.furnished)
            local arranged = level.building.decor and (space.kind=="kitchen" or not bare) and level.building.decor(level,objects,space)
            if fixed and not arranged then outfit(ctx,fixed(class,seed)) end
            if loose and not bare and not arranged then
                run(ctx,loose(class,unit and unit.rooms==1,(space.x2-space.x1)*(space.z2-space.z1),space.open~=nil))
            end
        end
    end
    Layouts.apply(level,objects,Placing.put)
    Hanging.level(level,objects,rooms)
end

return Furnish
