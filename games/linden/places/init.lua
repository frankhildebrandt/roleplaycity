-- Landmarks and leisure spots on Lindenholm. Their maps list them in this regional order.
local Places = {sights = {}, leisure = {}}

for _, region in ipairs({"stories", "fishery", "cape", "summer", "marsh", "asphalt", "woodland", "docks", "dives"}) do
    for _, place in ipairs(require("games.linden.places." .. region)) do
        local list = place.leisure and Places.leisure or Places.sights
        place.gathering = true
        list[#list + 1] = place
    end
end

return Places
