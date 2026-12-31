-- Every flat has the equipment nobody can live without, and nothing hangs in the air.
local Game = require("games.linden")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local objects = require("engine.world").new(Game.layout).objects
local needs = {
    kitchen = {{"kueche","kochzeile","kombuese","spuele"}},
    bath = {{"_wc"},{"waschtisch","waschbecken"},{"dusche","wanne"}},
    bed = {{"bett","schlafsack"}},
}

local function has(items,names)
    for _,item in ipairs(items or {}) do
        for _,name in ipairs(names) do
            if item.shape.file:find(name,1,true) then return true end
        end
    end
end

local function name(b,n,s)
    return ("%s level %d %s %s"):format(b.id,n,s.unit and s.unit.label or "",s.kind)
end

-- An empty flat keeps its kitchen and bathroom, but nobody has slept there yet.
local function complete(b,n,level)
    local rooms = {}
    for _,item in ipairs(level.items) do
        local s = item.room
        if s then
            rooms[s] = rooms[s] or {}
            table.insert(rooms[s],item)
        end
    end
    for _,s in ipairs(level.plan.spaces) do
        if s.unit and (s.kind~="bed" or s.unit.furnished) then
            for _,names in ipairs(needs[s.kind] or {}) do
                assert(has(rooms[s],names),name(b,n,s).." lacks "..names[1])
            end
        end
    end
end

-- Behind the middle and both ends of a letter box there must be wall.
local function mounted(b,n,level,item)
    local size = item.shape.bounds
    for side=-1,1 do
        local u = side*size.w*0.45
        local x,z = item.x+item.c*u-item.s*0.05,item.z-item.s*u-item.c*0.05
        local wall
        for _,box in ipairs(level.solids) do
            local dx,dz = x-box.x,z-box.z
            local v,w = dx*box.cos-dz*box.sin,dx*box.sin+dz*box.cos
            if box.h>1.8 and math.abs(v)<box.w/2+0.03 and math.abs(w)<box.d/2+0.03 then wall = true end
        end
        assert(wall,name(b,n,item.room)..": letter box without wall")
    end
end

local flats,boxes = 0,0
for _,b in ipairs(Stock.all()) do
    flats = flats+#b.units
    for n=0,b.top do
        local level = Storeys.get(objects,b,n)
        complete(b,n,level)
        for _,item in ipairs(level.items) do
            if item.shape.file:find("moewenhof_post",1,true) then
                mounted(b,n,level,item)
                boxes = boxes+1
            end
        end
    end
end
print(("Klint homes · %d flats with kitchen, toilet, basin and shower, %d letter boxes"):format(flats,boxes))
