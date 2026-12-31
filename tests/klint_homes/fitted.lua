-- Inspect the placed models in every room and the wall behind each letter box.
local Collision = require("engine.world.collision")
local Objects = require("engine.world.objects")
local Game = require("games.linden")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local objects = require("engine.world").new(Game.layout).objects
local needs = {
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

-- Furnished studios use the living room for sleeping. Bare units keep all fixtures.
local function required(s)
    if not s.unit then return end
    if s.kind=="bed" or s.kind=="living" and s.unit.rooms==1 then
        if s.unit.furnished then return needs.bed end
        return
    end
    return needs[s.kind]
end

-- Cabinet rows have a built-in sink and hob. A modular kitchenette must contain both parts.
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
        if s.unit and s.kind=="kitchen" then
            local row = has(rooms[s],{"kueche","kochzeile","kombuese"})
            local modules = has(rooms[s],{"motel_spuele"}) and has(rooms[s],{"motel_kochfeld"})
            assert(row or modules,name(b,n,s).." lacks sink or hob")
        end
        for _,names in ipairs(required(s) or {}) do
            assert(has(rooms[s],names),name(b,n,s).." lacks "..names[1])
        end
    end
end

-- Use the full model bounds here. A potted tree can hide a mailbox above its small collider.
local function clear(b,n,level,item)
    local size = item.shape.bounds
    for _,other in ipairs(level.items) do
        if other~=item and other.room==item.room and #other.shape.colliders>0 then
            local box = Objects.volume(other,other.shape.bounds)
            for side=-1,1 do
                local u,v = side*(size.w/2-Game.radius),size.d+Game.radius
                local x,z = item.x+item.c*u+item.s*v,item.z-item.s*u+item.c*v
                assert(not Collision.overlaps(box,x,z,Game.radius),name(b,n,item.room)..": blocked letter box")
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
                clear(b,n,level,item)
                boxes = boxes+1
            end
        end
    end
end
assert(flats>0 and boxes>0,"No Klint flats or letter boxes to check")
print(("Klint homes · %d flats with kitchen and complete bathroom, %d letter boxes"):format(flats,boxes))
