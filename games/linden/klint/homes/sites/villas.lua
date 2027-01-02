-- The headland of The Breakers: every villa of the first and second row above the water. One family lives in each.
-- Plot, silhouette and glass line belong to the existing house, the rooms follow from its type.
-- The estate closes the row at the southern shore.
-- The id of a house is permanent, contracts name it. A new address leaves it alone.
local list = {}
for i,p in ipairs({
    {"breakers-4-crown-walk","4 Crown Walk"},
    {"breakers-8-crown-walk","8 Crown Walk"},
    {"breakers-10-crown-walk","10 Crown Walk"},
    {"breakers-12-crown-walk","12 Crown Walk"},
    {"breakers-1-beacon-point","1 Beacon Point"},
    {"breakers-3-beacon-point","3 Beacon Point"},
    {"breakers-5-beacon-point","5 Beacon Point"},
    {"breakers-6-beacon-point","6 Beacon Point"},
    {"breakers-7-beacon-point","7 Beacon Point"},
    {"breakers-9-beacon-point","9 Beacon Point"},
    {"breakers-10-beacon-point","10 Beacon Point"},
    {"breakers-1-belmont-drive","1 Belmont Drive"},
    {"breakers-3-belmont-drive","3 Belmont Drive"},
    {"breakers-5-belmont-drive","5 Belmont Drive"},
    {"breakers-7-belmont-drive","7 Belmont Drive"},
    {"breakers-9-belmont-drive","9 Belmont Drive"},
    {"breakers-15-net-loft-road","15 Net Loft Road"},
}) do
    list[i] = {number=120+i,id=p[1],district="The Breakers",kind="mansion",address=p[2],
        class="reich",layout="villa",seed=11+i*37}
end
-- Everybody may lie down in the beds and on the loungers of the newest villa.
list[#list].rest = true

return list
