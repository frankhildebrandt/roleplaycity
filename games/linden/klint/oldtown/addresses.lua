local finishes = require("games.linden.klint.oldtown.paints").finishes
local plots = {}
for i=1,10 do
    for address,lot in pairs(require("games.linden.klint.oldtown.plots.block"..i)) do
        assert(not plots[address],address)
        plots[address] = lot
    end
end

-- Preserve the original footprint, including rear workshops and separately authored shops.
return function(b)
    if b.design or b.shop or b.home or b.shed then return end
    local lot = plots[b.address]
    if not lot then return end
    local kind,finish,pitch,accent,side = unpack(lot)
    assert(finishes[finish],finish)
    b.design = {kind=kind, finish=finish, pitch=pitch, accent=accent, side=side}
end
