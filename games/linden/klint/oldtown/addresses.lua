local M = require("games.linden.scenery.materials")
local brick,stone,render = M.exterior(M.brick),M.exterior(M.concrete),M.exterior(M.plaster)
local finishes = {
    clay=brick+0x90513d, ochre=render+0xa68861, chalk=stone+0xb7af99,
    smoke=stone+0x67696a, port=brick+0x56352e, moss=render+0x70725d,
    oxide=M.salt+0x834538, charcoal=brick+0x493f3a, zinc=M.iron+0x606766,
}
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
    b.design = {kind=kind, wall=assert(finishes[finish]), pitch=pitch, accent=accent, side=side}
end
