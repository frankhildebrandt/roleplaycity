local Selection = {}

-- Include the original transform so an old reference cannot silently select a different prop.
local function reference(index, item)
    return ("%d@%s@%.3f,%.3f,%.3f,%.3f,%.3f"):format(index, item.shape.id, item.x, item.y,
        item.z, item.yaw, item.scale)
end

local function eligible(world, item)
    return item and not item.door and not (world.dynamic and world.dynamic.ids and world.dynamic.ids[item])
end

function Selection.find(world, id, anchor)
    local index = tonumber(id:match("^(%d+)@"))
    local item = index and world.objects.all[index]
    assert(eligible(world, item) and reference(index, item) == id, "Objekt erneut auswählen")
    assert((item.x-anchor.x)^2 + (item.z-anchor.z)^2 <= 128^2, "Objekt außerhalb der Probe")
    return item
end

-- This runs only on an explicit inspection request, never inside the frame loop.
function Selection.list(world, me, radius)
    local list = {}
    for i, item in ipairs(world.objects.all) do
        local d = (item.x-me.x)^2 + (item.z-me.z)^2
        if d <= radius^2 and eligible(world, item) then
            list[#list+1] = {index=i, item=item, distance=d}
        end
    end
    table.sort(list, function(a, b)
        if a.distance == b.distance then return a.index < b.index end
        return a.distance < b.distance
    end)
    local lines = {("Statische Modelle im Umkreis von %d m · %d Treffer"):format(radius, #list)}
    for i = 1, math.min(32, #list) do
        local pick = list[i]
        lines[#lines+1] = ("%.2f m  %s"):format(math.sqrt(pick.distance), reference(pick.index, pick.item))
    end
    return table.concat(lines, "\n")
end

return Selection
