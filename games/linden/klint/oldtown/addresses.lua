local finishes = require("games.linden.klint.oldtown.paints").finishes
local Looks = require("games.linden.klint.quarters.looks")
local plots = {}
for i=1,10 do
    for address,lot in pairs(require("games.linden.klint.oldtown.plots.block"..i)) do
        assert(not plots[address],address)
        plots[address] = lot
    end
end

local function survey(b)
    local lot = plots[b.address]
    if not lot then return end
    local kind,finish,pitch,accent,side = unpack(lot)
    assert(finishes[finish],finish)
    return {kind=kind, finish=finish, pitch=pitch, accent=accent, side=side}
end

-- Preserve the original footprint, including rear workshops and separately authored shops. A quarter paints its houses
-- over the finish of the lot.
return function(b)
    if b.shop or b.home or b.shed then return end
    b.design = b.design or survey(b)
    for key,value in pairs(Looks[b.address] or {}) do b.design[key] = value end
end
