local Room = require("games.linden.klint.homes.room")
local Units = require("games.linden.klint.homes.units")
local publish = require("engine.publish")
local Layouts = {limit=160}

-- A layout belongs to one flat: pieces with a model, a storey and a pose in the frame of the house.
-- It replaces the loose furniture of the flat. Kitchen and bathroom stay where the pipes are.
function Layouts.of(objects,id)
    return objects.layouts and objects.layouts[id]
end

function Layouts.edit(objects,id)
    objects.layouts = objects.layouts or {}
    objects.layouts[id] = objects.layouts[id] or {}
    return objects.layouts[id]
end

local function footprint(objects,piece)
    local shape = objects.library[piece.model] or objects:define(piece.model,{})
    local size,yaw = shape.bounds,math.rad(piece.yaw)
    local c,s = math.cos(yaw),math.sin(yaw)
    return {x=piece.x+size.x*c+size.z*s,z=piece.z-size.x*s+size.z*c,
        w=math.abs(c)*size.w+math.abs(s)*size.d,d=math.abs(s)*size.w+math.abs(c)*size.d}
end

local function overlaps(p,q)
    return math.abs(p.x-q.x)*2<p.w+q.w-0.01 and math.abs(p.z-q.z)*2<p.d+q.d-0.01
end

-- A piece must stand inside one room of its flat, clear of doors, walls and other pieces.
function Layouts.fits(objects,unit,piece,index)
    local size = footprint(objects,piece)
    local level = {building=unit.building,plan=unit.building.plans[piece.level]}
    if not level.plan then return false,"level" end
    local inside
    for _,space in ipairs(level.plan.spaces) do
        if space.unit==unit and piece.x>=space.x1 and piece.x<=space.x2 and piece.z>=space.z1 and piece.z<=space.z2 then
            inside = Room.new(level,space)
        end
    end
    if not inside or not inside:free(size.x,size.z,size.w,size.d) then return false,"room" end
    for i,other in ipairs(Layouts.of(objects,unit.id) or {}) do
        if i~=index and other.level==piece.level and overlaps(size,footprint(objects,other)) then return false,"taken" end
    end
    return true
end

function Layouts.place(objects,unit,model,level,x,z,yaw)
    local list = Layouts.edit(objects,unit.id)
    local piece = {model=model,level=level,x=x,z=z,yaw=yaw or 0}
    if #list>=Layouts.limit then return false,"limit" end
    local fits,reason = Layouts.fits(objects,unit,piece)
    if not fits then return false,reason end
    list[#list+1] = piece
    return piece
end

function Layouts.move(objects,unit,index,x,z,yaw)
    local piece = assert(Layouts.of(objects,unit.id))[index]
    local moved = {model=piece.model,level=piece.level,x=x,z=z,yaw=yaw or piece.yaw}
    local fits,reason = Layouts.fits(objects,unit,moved,index)
    if not fits then return false,reason end
    piece.x,piece.z,piece.yaw = moved.x,moved.z,moved.yaw
    return piece
end

function Layouts.remove(objects,unit,index)
    return table.remove(assert(Layouts.of(objects,unit.id)),index)
end

-- One line per piece. The flat keeps its id through restarts, so the file name is enough to find it again.
function Layouts.encode(list)
    local lines = {"layout 1"}
    for _,p in ipairs(list) do
        lines[#lines+1] = ("%s %d %.3f %.3f %.1f"):format(p.model,p.level,p.x,p.z,p.yaw)
    end
    return table.concat(lines,"\n").."\n"
end

function Layouts.decode(text)
    if text:sub(1,9)~="layout 1\n" then return end
    local list = {}
    for line in text:sub(10):gmatch("[^\n]+") do
        local model,level,x,z,yaw = line:match("^([%w_]+) (%d) (%-?[%d.]+) (%-?[%d.]+) (%-?[%d.]+)$")
        if not model or #list>=Layouts.limit then return end
        list[#list+1] = {model=model,level=tonumber(level),x=tonumber(x),z=tonumber(z),yaw=tonumber(yaw)}
    end
    return list
end

local function path(directory,id) return directory.."/"..id:gsub("/","_")..".layout" end

function Layouts.save(objects,id,directory)
    return publish(path(directory,id),Layouts.encode(assert(Layouts.of(objects,id))))
end

function Layouts.load(objects,id,directory)
    local file = io.open(path(directory,id),"rb")
    if not file then return end
    local list = Layouts.decode(file:read("*a"))
    file:close()
    if not list then return end
    objects.layouts = objects.layouts or {}
    objects.layouts[id] = list
    return list
end

-- Put the stored pieces of all flats on this storey into the world.
function Layouts.apply(level,objects,put)
    if not objects.layouts then return end
    for _,unit in ipairs(Units.on(level.building,level.number)) do
        for _,p in ipairs(Layouts.of(objects,unit.id) or {}) do
            if p.level==level.number then
                put(level,objects,p.model,p.x,p.z,math.rad(p.yaw),nil,nil,{unit=unit})
            end
        end
    end
end

return Layouts
