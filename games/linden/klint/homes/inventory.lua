local Categories = require("games.linden.klint.homes.categories")
local Kinds = require("games.linden.klint.homes.kinds")
local Inventory = {version=1}

-- Odd eighths are the only exact binary ties at two decimal places.
-- Round them to the nearest even hundredth before LuaJIT versions can disagree.
local function number(value)
    if math.abs(value)*8%2==1 then value = math.floor(value*50+0.5)/50 end
    local text = ("%.2f"):format(value):gsub("0+$",""):gsub("%.$","")
    return text=="-0" and "0" or text
end

local function text(value) return '"'..value:gsub('[\\"]',"\\%0")..'"' end

-- Fields keep their written order, so a changed flat shows up as one changed line.
local function object(fields)
    local list = {}
    for i=1,#fields,2 do list[#list+1] = text(fields[i])..":"..fields[i+1] end
    return "{"..table.concat(list,",").."}"
end

local function array(list,separator) return "["..table.concat(list,separator or ",").."]" end

local function room(s)
    return object{"kind",text(s.kind),"level",number(s.level),
        "x1",number(s.x1),"x2",number(s.x2),"z1",number(s.z1),"z2",number(s.z2)}
end

-- Rooms are given in the frame of the house, the entrance in the world.
local function flat(b,unit)
    local rooms,door = {},unit.doors[1]
    for i,s in ipairs(unit.spaces) do rooms[i] = room(s) end
    local x,z = b:point(door.x,door.z)
    return object{"id",text(unit.id),"number",text(unit.label),"category",text(unit.category),
        "level",number(unit.level),"storey",text(unit.storey),"rooms",number(unit.rooms),"area",number(unit.area),
        "furnished",tostring(unit.furnished),
        "door",object{"x",number(x),"y",number(b.y+b.heights[door.level]),"z",number(z)},"spaces",array(rooms)}
end

local function house(b)
    local units = {}
    for i,unit in ipairs(b.units) do units[i] = "  "..flat(b,unit) end
    return object{"id",text(b.id),"address",b.address and text(b.address) or "null","district",text(b.district),
        "type",text(b.type),"x",number(b.x),"y",number(b.y),"z",number(b.z),"yaw",number(math.deg(b.yaw)),
        "width",number(b.w),"depth",number(b.d),"units","[\n"..table.concat(units,",\n").."]"}
end

-- Count the flats by whatever a building or a unit is sorted into.
function Inventory.count(list,key)
    local count = {}
    for _,b in ipairs(list) do
        for _,unit in ipairs(b.units) do
            local value = key(unit,b)
            count[value] = (count[value] or 0)+1
        end
    end
    return count
end

local function summary(list,key)
    local count,names,fields = Inventory.count(list,key),{},{}
    for name in pairs(count) do names[#names+1] = name end
    table.sort(names)
    for _,name in ipairs(names) do
        fields[#fields+1] = tostring(name)
        fields[#fields+1] = number(count[name])
    end
    return object(fields)
end

local function legend(list,names)
    local fields = {}
    for _,name in ipairs(names) do
        fields[#fields+1] = name
        fields[#fields+1] = text(list[name].name)
    end
    return object(fields)
end

function Inventory.encode(list)
    local houses,kinds,total = {},{},0
    for i,b in ipairs(list) do
        houses[i],total = house(b),total+#b.units
    end
    for kind,spec in pairs(Kinds) do if spec.name then kinds[#kinds+1] = kind end end
    table.sort(kinds)
    return object{"version",number(Inventory.version),"units",number(total),"buildings",number(#list),
        "byDistrict",summary(list,function(_,b) return b.district end),
        "byCategory",summary(list,function(unit) return unit.category end),
        "byRooms",summary(list,function(unit) return unit.rooms end),
        "byType",summary(list,function(_,b) return b.type end),
        "categories",legend(Categories,Categories.order),"spaces",legend(Kinds,kinds),
        "houses","[\n"..table.concat(houses,",\n").."]"}.."\n"
end

return Inventory
