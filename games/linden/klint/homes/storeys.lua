local Level = require("games.linden.klint.homes.level")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = {}

local function cache(objects)
    objects.homes = objects.homes or setmetatable({},{__mode="v"})
    return objects.homes
end

-- Every world furnishes a storey once and forgets it as soon as no cell, door or view needs it.
function Storeys.get(objects,b,n)
    local list,key = cache(objects),b.number*8+n
    local level = list[key]
    if not level then
        level = Level.new(b,n,objects)
        list[key] = level
    end
    return level
end

function Storeys.loaded(objects,b,n)
    return cache(objects)[b.number*8+n]
end

-- A door id leads back to its storey without building one that nobody needs yet.
function Storeys.door(objects,id)
    local rest = id-Level.Doors.first
    local b = Stock.byNumber and Stock.byNumber[math.floor(rest/10000)]
    local level = b and Storeys.loaded(objects,b,math.floor(rest%10000/1000))
    return level and level.doors[rest%1000]
end

local function touches(cell,box)
    return math.abs(box.x-cell.x)<=24+box.rx and math.abs(box.z-cell.z)<=24+box.rz
end

local function within(cell,p)
    local x,z = p.x-cell.x,p.z-cell.z
    return x>=-24 and x<24 and z>=-24 and z<24
end

-- Hand colliders, doors and seats of one storey to the 48 m cell they stand in. The cell keeps the storey alive.
function Storeys.fill(objects,cell,b,n)
    local level = Storeys.get(objects,b,n)
    cell.storeys = cell.storeys or {}
    cell.storeys[#cell.storeys+1] = level
    for _,box in ipairs(level.solids) do
        if touches(cell,box) then cell.solids[#cell.solids+1] = box end
    end
    for _,door in ipairs(level.doors) do
        if within(cell,door) then cell.doors[#cell.doors+1] = door end
        for _,leaf in ipairs(door.leaves) do
            local box = leaf.box
            box.rx,box.rz = door.w+0.2,door.w+0.2
            if touches(cell,box) then cell.solids[#cell.solids+1] = box end
        end
    end
    for _,seat in ipairs(level.seats) do
        if within(cell,seat) then cell.seats[#cell.seats+1] = seat end
    end
end

return Storeys
