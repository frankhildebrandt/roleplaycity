-- The headland of The Breakers: every villa of the first and second row above the water. One family lives in each.
-- Plot, silhouette and glass line belong to the existing house, the rooms follow from its type.
-- The estate closes the row at the southern shore.
local list = {}
for i,address in ipairs({
    "4 Crown Walk","8 Crown Walk","10 Crown Walk","12 Crown Walk",
    "1 Beacon Point","3 Beacon Point","5 Beacon Point","6 Beacon Point","7 Beacon Point","9 Beacon Point","10 Beacon Point",
    "1 Belmont Drive","3 Belmont Drive","5 Belmont Drive","7 Belmont Drive","9 Belmont Drive",
    "15 Net Loft Road",
}) do
    list[i] = {number=120+i,id="breakers-"..address:lower():gsub(" ","-"),district="The Breakers",kind="mansion",address=address,
        class="reich",layout="villa",seed=11+i*37}
end
-- Everybody may lie down in the beds and on the loungers of the newest villa.
list[#list].rest = true

return list
