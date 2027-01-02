local Projects = require("games.linden.klint.projects")
local stores = require("games.linden.klint.stores")
local branch = require("games.linden.placements.rook")
local clothier = require("games.linden.placements.klint_clothier")
local furnish = {
    klintrook = require("games.linden.placements.klint_market"),
    klintmorrow = require("games.linden.placements.klint_diner"),
    klintvane = require("games.linden.placements.klint_outfitter"),
}

return function(objects)
    require("games.linden.klint.kcpd").install(objects)
    local first = #objects.all + 1
    require("games.linden.placements.ironhook")(objects)
    for _, site in ipairs(stores) do
        if site.service then clothier(objects, site)
        elseif not site.till then furnish[site.id](objects, site.origin) end
    end
    require("games.linden.placements.klint_ads")(objects)
    require("games.linden.klint.breakers.crown").install(objects)
    for _, site in ipairs(stores) do
        if site.till then branch(objects,site) end
    end
    require("games.linden.klint.transit.office").furnish(objects)
    require("games.linden.klint.wharf").furnish(objects)
    require("games.linden.klint.breakers.flint").install(objects)
    Projects.load()
    Projects.install(objects)
    for i = first, #objects.all do objects.all[i].fixed = true end
end
