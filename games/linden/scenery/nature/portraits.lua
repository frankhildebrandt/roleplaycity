local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local Portraits = {}
local broadleaf = #Species.forms.broadleaf + 1

-- Every variant of both kinds has its own picture, the firs behind the broadleaf trees.
function Portraits.layer(form, variant)
    return variant + (form.kind == "fir" and broadleaf or 0)
end

function Portraits.all()
    local list = {}
    for _, kind in ipairs({"broadleaf", "fir"}) do
        for variant = 0, #Species.forms[kind] do
            local g = Geometry.new()
            Trees[kind](g, 0, 0, 0, {variant = variant, h = 1}, 0)
            g:upload()
            list[#list + 1] = g
        end
    end
    return list
end

return Portraits
