-- The ways to split a stack of several units: all of them, half or one. "act" gets the count.
return function(count, act)
    local list = {}
    local function add(name, units)
        list[#list + 1] = {name = name, action = function() act(units) end}
    end
    add("Alle " .. count .. " Stück", count)
    if count > 3 then add("Die Hälfte · " .. math.floor(count / 2) .. " Stück", math.floor(count / 2)) end
    add("1 Stück", 1)
    return list
end
