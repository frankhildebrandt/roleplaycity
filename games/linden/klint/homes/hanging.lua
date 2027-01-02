local Objects = require("engine.world.objects")
local Pieces = require("games.linden.klint.homes.pieces")
local Placing = require("games.linden.klint.homes.placing")
local Walls = require("games.linden.klint.homes.walls")
local Hanging = {prints={"klint_bild_nacht","klint_bild_pylon","klint_bild_kupfer","klint_bild_kaskade"}}
local sight,edge,step,small = 0.7,0.17,0.1,0.75

function Hanging.art(id) return id:find("klint_bild_",1,true)==1 end

-- Depth of the wall between two marks. A step or a gap would leave a part in the air.
function Hanging.depth(level,space,side,low,high)
    local count,depth = math.ceil((high-low)/step)
    for i=0,count do
        local along = low+(high-low)*i/count
        local here = Walls.depth(level.plan,space,side.upright or false,side.at,along,along)
        if here==0 or here~=(depth or here) then return end
        depth = here
    end
    return depth
end

-- What an object covers in the frame of the house, with its height above the floor.
function Hanging.extent(level,item)
    local b,box = level.building,Objects.volume(item,item.shape.bounds)
    local x,z = b:locate(box.x,box.z)
    local c,s = math.abs(math.cos(item.yaw-b.yaw)),math.abs(math.sin(item.yaw-b.yaw))
    local low = box.y-b.y-level.y
    return {x=x,z=z,w=c*box.w+s*box.d,d=s*box.w+c*box.d,low=low,high=low+box.h}
end

local function visible(extents,x,z,w,d,low,high)
    for _,e in ipairs(extents) do
        if e.low<high and e.high>low and math.abs(e.x-x)*2<e.w+w and math.abs(e.z-z)*2<e.d+d then return false end
    end
    return true
end

-- Hang a picture here if it has solid wall behind it, room for a door frame beside it and nothing tall before it.
local function hang(ctx,extents,piece,side,along)
    local level,room,upright = ctx.level,ctx.room,side.upright
    local size,scale = Placing.shape(ctx.objects,piece.id).bounds,piece.scale or 1
    local half = size.w*scale/2+edge
    local low,high = along-half,along+half
    if low<(upright and room.z1 or room.x1) or high>(upright and room.z2 or room.x2) or not room:clear(side,low,high,true,true) then return end
    local depth = Hanging.depth(level,room.space,side,low,high)
    if not depth then return end
    local out = side.nx+side.nz
    local front,back = side.at+out*(depth+sight/2),side.at+out*(depth+0.005-(size.z-size.d/2)*scale)
    if not visible(extents,upright and front or along,upright and along or front,upright and sight or 2*half,upright and 2*half or sight,
        piece.lift,piece.lift+size.h*scale) then return end
    return Placing.put(level,ctx.objects,piece.id,upright and back or along,upright and along or back,side.yaw,piece.lift,piece.scale,room.space)
end

-- The closest free place along the wall.
local function slide(ctx,extents,piece,side,along)
    for i=0,math.ceil(2*(side.high-side.low)/step) do
        local item = hang(ctx,extents,piece,side,along+(i%2==0 and 1 or -1)*math.ceil(i/2)*step)
        if item then return item end
    end
end

-- A small print at the same eye level for walls that are too short for the wanted picture.
local function smaller(ctx,piece)
    local id = Pieces.pick(Hanging.prints,ctx.level.building.seed+ctx.level.number)
    local wanted,size = Placing.shape(ctx.objects,piece.id).bounds,Placing.shape(ctx.objects,id).bounds
    return {id=id,scale=small,lift=piece.lift+wanted.y*(piece.scale or 1)-size.y*small}
end

-- A picture stays on its wall and as close to the wanted place as possible.
local function settle(ctx,extents,piece)
    for _,side in ipairs(ctx.room.sides) do
        if math.cos(side.yaw-piece.yaw)>0.9 then
            local along = side.upright and piece.z or piece.x
            return slide(ctx,extents,piece,side,along) or slide(ctx,extents,smaller(ctx,piece),side,along)
        end
    end
end

-- Pictures wait until all furniture of the storey stands. Where none fits, the wall stays empty.
function Hanging.level(level,objects,rooms)
    local extents = {}
    for i,item in ipairs(level.items) do extents[i] = Hanging.extent(level,item) end
    for _,piece in ipairs(level.pictures) do
        local ctx = {level=level,objects=objects,room=rooms[piece.space]}
        local item = settle(ctx,extents,piece)
        if item then extents[#extents+1] = Hanging.extent(level,item) end
    end
end

return Hanging
