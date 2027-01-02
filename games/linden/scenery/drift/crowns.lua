local Species = require("games.linden.scenery.nature.species")
local forms = Species.forms.broadleaf

-- Street trees all have about this height, see Props.tree and Garden.lime.
local street = {h = 7.5, variant = Species.lime.first}

-- Visit every tree of a tile that sheds leaves with its place, height and form.
return function(cell, visit)
    local function show(x, z, tree) visit(x, z, tree.tall or tree.h, forms[tree.variant]) end
    for _, plant in ipairs(cell.nature or {}) do
        if plant.kind == "broadleaf" then show(plant.x, plant.z, plant) end
    end
    for _, item in ipairs(cell.streets or {}) do
        if item.kind == "avenue" then show(item.x, item.z, item) end
    end
    for _, site in ipairs(cell.gardens or {}) do
        if site.kind == "tree" then show(site.x, site.z, site) end
    end
    for _, item in ipairs(cell.city or {}) do
        if item.kind == "tree" or item.kind == "lime" then show(item.x, item.z, street) end
    end
    for _, tree in ipairs(cell.streetTrees or {}) do show(tree.x, tree.z, tree) end
    for _, tree in ipairs(cell.trees or {}) do show(cell.x + tree.x, cell.z + tree.z, street) end
end
