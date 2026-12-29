local Recipe = require("engine.packages.recipe")

-- Keep the authoring example editable without tying network tests to its prices, hours or address.
return function(id, version, name)
    id = id or "tiedje"
    return Recipe.compile({
        id = id, version = version or 1, stateVersion = 1,
        requires = {"world", "menu", "interaction", "timer", "app", "command"},
        start = function(add)
            add("object", "bistrotisch", 0, 0, 0, 0)
            add("menu", "Tiedje", "07:30", "19:00")
            add("item", "Kaffee", "2,50")
            add("item", "Espresso", "1,80")
            add("interaction", 2)
            add("app", id)
            add("command", name or id)
            add("special", 15)
        end,
        stop = function(add) add("notice", "Bis bald") end,
    }, id, {x=1305.6, z=-2404.2, yaw=12})
end
