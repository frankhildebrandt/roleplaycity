local Categories = require("games.linden.klint.homes.categories")
local Units = {}
local letters = {r="reich",g="gehoben",m="mittel",a="arm",s="slum"}

-- The id names the house, the storey and the place on the landing. It never depends on load order.
function Units.open(b,level,class,label)
    local storey = b.names and b.names[level] or tostring(level+1)
    b.count[level] = (b.count[level] or 0)+1
    label = label or storey..string.char(64+b.count[level])
    local category = letters[class] or b.category
    assert(Categories[category],category)
    local unit = {id=b.id.."/"..label:lower(),label=label,building=b,level=level,storey=storey,
        category=category,seed=b.seed+#b.units}
    unit.furnished = unit.seed%Categories[category].bare~=0
    b.units[#b.units+1] = unit
    return unit
end

-- Find the maisonette whose stair arrives in this slot.
function Units.below(b,level,s)
    for _,unit in ipairs(b.units) do
        local slot = unit.slot
        if slot and unit.level==level-1 and math.abs(slot.x1-s.x1)<0.01 and slot.facade==s.facade then
            s.flip = slot.flip
            return unit
        end
    end
end

-- A maisonette also belongs to the storey above its door.
function Units.on(b,level)
    local list = {}
    for _,unit in ipairs(b.units) do
        if unit.level==level or unit.slot and unit.level==level-1 or b.layout=="cottage" or b.layout=="villa" then list[#list+1] = unit end
    end
    return list
end

-- Collect rooms, area and the entrance once every storey is drawn.
function Units.measure(b)
    local Kinds = require("games.linden.klint.homes.kinds")
    for _,unit in ipairs(b.units) do
        unit.rooms,unit.area,unit.spaces,unit.doors = 0,0,{},{}
    end
    for level=b.lowest,b.top do
        local plan = b.plans[level]
        for _,s in ipairs(plan.spaces) do
            local unit = s.unit
            if unit then
                local kind = Kinds[s.kind]
                s.level = level
                unit.spaces[#unit.spaces+1] = s
                if not kind.outdoor then unit.area = unit.area+(s.x2-s.x1)*(s.z2-s.z1) end
                if kind.habitable then unit.rooms = unit.rooms+1 end
            end
        end
        for _,d in ipairs(plan.doors) do
            if d.unit and (d.style=="flat" or d.style=="house") then
                d.level = level
                table.insert(d.unit.doors,d)
            end
        end
    end
    for _,unit in ipairs(b.units) do unit.area = math.floor(unit.area*10+0.5)/10 end
end

return Units
