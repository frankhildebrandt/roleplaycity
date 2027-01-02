-- The housing stock on paper: numbers, ids, floor plans, stairs, windows and what the city keeps.
local Categories = require("games.linden.klint.homes.categories")
local Inventory = require("games.linden.klint.homes.inventory")
local Kinds = require("games.linden.klint.homes.kinds")
local Openings = require("games.linden.klint.homes.openings")
local Stock = require("games.linden.klint.homes.stock")
local Walls = require("games.linden.klint.homes.walls")
local publish = require("engine.publish")
local list = Stock.all()

local function near(a,b) return math.abs(a-b)<0.011 end

local function apart(a,b)
    return a.x2<b.x1+0.01 or b.x2<a.x1+0.01 or a.z2<b.z1+0.01 or b.z2<a.z1+0.01
end

local function flat(b,unit)
    local has = {}
    for _,s in ipairs(unit.spaces) do has[s.kind] = (has[s.kind] or 0)+1 end
    assert(unit.id:match("^[%w%-]+/%w+$") and unit.id:sub(1,#b.id+1)==b.id.."/",unit.id)
    assert(has.kitchen and has.bath,unit.id.." lacks kitchen or bathroom")
    assert(unit.rooms>=1 and unit.rooms<=(b.type=="mansion" and 8 or 5),unit.id.." has "..unit.rooms.." rooms")
    assert(#unit.doors==1,unit.id.." has "..#unit.doors.." entrances")
    assert(unit.area>=14,unit.id.." is only "..unit.area.." m²")
    assert(Categories[unit.category],unit.id)
end

-- Windows and glazed doors of a room lie in its outer wall. An open sleeping area shares the light of the living room.
local function lit(plan,s)
    if s.open then return true end
    for _,o in ipairs(plan.openings) do if o.space==s then return true end end
    for _,d in ipairs(plan.doors) do
        if (d.style=="terrace" or d.style=="house") and (near(d.z,s.z1) or near(d.z,s.z2)) and d.x>s.x1 and d.x<s.x2 then return true end
        if d.upright and d.style~="room" and (near(d.x,s.x1) or near(d.x,s.x2)) and d.z>s.z1 and d.z<s.z2 then return true end
    end
end

local function storey(b,plan)
    local name = b.id.." level "..plan.level
    for i,s in ipairs(plan.spaces) do
        for j=i+1,#plan.spaces do assert(apart(s,plan.spaces[j]),name..": "..s.kind.." overlaps "..plan.spaces[j].kind) end
        if Kinds[s.kind].habitable and s.kind=="bed" then assert(lit(plan,s),name..": dark "..s.kind) end
    end
    local walls,lines = Walls.of(plan),{}
    for _,face in ipairs(Openings.faces(b,plan.level)) do lines[face.name] = face.at end
    local function placed(point)
        for _,e in ipairs(walls) do if Walls.holds(e,point) then return true end end
    end
    for _,d in ipairs(plan.doors) do assert(placed(d),name..": "..d.style.." door without wall") end
    for _,o in ipairs(plan.openings) do
        assert((not o.face or o.line==lines[o.face]) and placed(o),name..": window off the facade")
    end
end

-- A flight arrives in a stairwell or on an outer landing. The lift keeps its shaft on every storey.
local function shafts(b)
    local car
    for level=0,b.top do
        local plan = b.plans[level]
        assert(b.heights[level],b.id)
        for _,f in ipairs(b.arrivals[level]) do
            local met = b.exterior[f]
            for _,s in ipairs(plan.spaces) do
                if s.kind=="stair" and math.abs((s.x1+s.x2)/2-f.x)<0.3 and f.z>=s.z1-0.01 and f.z<=s.z2+0.01 then met = true end
            end
            assert(met or f.unit,b.id..": stair to nowhere on level "..level)
        end
        if plan.lift then
            assert(not car or near(car.x,plan.lift.x) and near(car.z,plan.lift.z),b.id..": lift leaves its shaft")
            car = plan.lift
        end
    end
end

-- Separating axes of two turned rectangles.
local function collide(a,b)
    local function extent(box,x,z)
        return box.w/2*math.abs(box.cos*x-box.sin*z)+box.d/2*math.abs(box.sin*x+box.cos*z)
    end
    for _,box in ipairs({a,b}) do
        for _,axis in ipairs({{box.cos,-box.sin},{box.sin,box.cos}}) do
            local distance = math.abs((a.x-b.x)*axis[1]+(a.z-b.z)*axis[2])
            if distance>extent(a,axis[1],axis[2])+extent(b,axis[1],axis[2])-0.02 then return false end
        end
    end
    return true
end

local ids,numbers,total = {},{},0
for i,b in ipairs(list) do
    assert(b.type and b.district and b.address and not ids[b.id] and not numbers[b.number],b.id)
    ids[b.id],numbers[b.number] = true,true
    for j=i+1,#list do assert(not collide(b,list[j]),b.id.." stands in "..list[j].id) end
    for _,unit in ipairs(b.units) do
        assert(not ids[unit.id],unit.id)
        ids[unit.id],total = true,total+1
        flat(b,unit)
    end
    for level=0,b.top do storey(b,b.plans[level]) end
    shafts(b)
end
assert(total>=500,"Only "..total.." flats")

-- The mix follows the plan. The middle class is by far the largest group, the extremes stay small.
-- The suites of the airport hotel come on top of the flats.
local flats,homes = {},0
for _,b in ipairs(list) do
    if b.id~="layover-hotel" then flats[#flats+1],homes = b,homes+#b.units end
end
local count = Inventory.count(flats,function(unit) return unit.category end)
for _,name in ipairs(Categories.order) do
    assert(math.abs(count[name]/homes-Categories[name].share)<0.02,name.." is "..count[name].." of "..homes)
end
assert(count.mittel>2*count.gehoben and count.reich<count.gehoben and count.slum<count.reich)

-- The rich island gains flats only inside the houses it already had. A storey there is one large residence.
for _,b in ipairs(list) do
    if b.district=="The Breakers" then
        assert(b.host and b.host.address==b.address and b.w<=b.host.w and b.d<=b.host.d,b.id.." is a new house on the rich island")
        for _,unit in ipairs(b.type=="villa" and b.units or {}) do
            assert(unit.level>0 and unit.area>=180 and b.count[unit.level]==1,unit.id.." is too small for The Breakers")
        end
    end
end

-- Homes may stand above a shop but never in place of one. A house with a shop front keeps it.
local world = require("engine.world").new(require("games.linden").layout)
for _,b in ipairs(list) do
    for _,h in ipairs(world.grid:at(b.x,b.z).houses or {}) do
        if h.homes and not h.homes.above then
            assert(not (h.store or h.interior or h.community),h.address)
            assert(not h.shop or h.homes.shop,(h.address or h.homes.id).." lost its shop front")
        end
    end
end

local wards = {}
for _,part in pairs(require("tests.klint_homes.districts")) do for _,name in ipairs(part) do wards[name] = true end end
for _,b in ipairs(list) do assert(wards[b.district],"Nobody walks "..b.district) end

-- A contract names its flat by the id. A house that gets another number keeps the ids, whatever its address says.
local function ids(path,change)
    local file = assert(io.open(path:gsub("%.","/")..".lua","rb"))
    local source = change(file:read("*a"))
    file:close()
    local names = {}
    for i,p in ipairs(assert(loadstring(source))()) do names[i] = p.id end
    return table.concat(names," ")
end
local moved = 0
for path in pairs(package.loaded) do
    if path:find("^games%.linden%.klint%.homes%.sites%.") then
        local function renumber(source)
            local text,count = source:gsub('"(%d+ %u%l[%a ]+")','"9%1')
            moved = moved+count
            return text
        end
        assert(ids(path,renumber)==ids(path,function(source) return source end),path.." takes ids from the address")
    end
end
assert(moved>0)

-- The committed inventory is the public list of permanent ids. A failing test leaves the new one in build.
local path = "docs/klint-wohnungen.json"
local text = Inventory.encode(list)
local file = io.open(path,"rb")
local committed = file and file:read("*a")
if file then file:close() end
if committed~=text then
    publish("build/klint-wohnungen.json",text)
    error("The stock differs from "..path..". Compare it with build/klint-wohnungen.json and copy that file if every change is intended")
end
