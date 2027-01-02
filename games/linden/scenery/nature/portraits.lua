local Species = require("games.linden.scenery.nature.species")
local Trees = require("games.linden.scenery.nature.trees")
local Portraits = {}

-- A prototype of unit height that still counts as a tree and not as a shrub, see foliageMark in native/graphics/plants.cpp.
local function prototype(g)
    return {
        plant = function(_, x, y, z, _, flex) return g:plant(x, y, z, 3, flex, 0, 0) end,
        triangle = function(_, ...) return g:triangle(...) end,
        still = function() return g:still() end,
    }
end

-- One tree of unit height for each picture, in the order of Species.picture.
function Portraits.all()
    local list = {}
    for _, kind in ipairs({"broadleaf", "fir"}) do
        for variant = 0, #Species.forms[kind] do
            local g = Geometry.new()
            Trees[kind](prototype(g), 0, 0, 0, {variant = variant, h = 1}, 0)
            g:upload()
            list[#list + 1] = g
        end
    end
    return list
end

return Portraits
