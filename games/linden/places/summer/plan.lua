local arrivals = require("games.linden.places.summer")
local Plan = {}

function Plan.define(fixtures)
    for _, site in ipairs(arrivals) do
        local scene = require("games.linden.places.summer." .. site.id)
        for id, model in pairs(scene.models) do
            assert(not fixtures[id], "Duplicate fixture " .. id)
            fixtures[id] = model
        end
    end
end

-- Each entrance faces west. Local X runs along the beach, negative Z towards the water.
function Plan.place(put)
    for _, site in ipairs(arrivals) do
        local scene = require("games.linden.places.summer." .. site.id)
        scene.place(function(kind, x, z, turn, title)
            put(kind, site.x-z, site.z+x, (turn or 0)-90, title)
        end)
    end
end

return Plan
