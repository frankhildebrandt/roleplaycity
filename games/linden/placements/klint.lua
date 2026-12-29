local stores = require("games.linden.klint.stores")
local furnish = {
    klintrook = require("games.linden.placements.klint_market"),
    klintmorrow = require("games.linden.placements.klint_diner"),
    klintcutler = require("games.linden.placements.klint_clothier"),
}

return function(objects)
    local first = #objects.all + 1
    require("games.linden.placements.ironhook")(objects)
    for _, site in ipairs(stores) do furnish[site.id](objects, site.origin) end
    for i = first, #objects.all do objects.all[i].fixed = true end
end
