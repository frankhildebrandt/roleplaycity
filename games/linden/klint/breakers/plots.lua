local Frame = require("games.linden.scenery.city.frame")
local Portals = require("games.linden.klint.breakers.portals")
local Yard = require("games.linden.klint.breakers.yard")
local Plots = {populate=Portals.populate,label=Portals.label}
local horizon = {x=0,z=0}

-- The tile of a house owns its garden. The gates stand between the plots.
function Plots.draw(g,cell,detail)
    Portals.draw(g,cell,detail)
    for _,b in ipairs(cell.oldtown or {}) do
        if b.lot then Yard.draw(Frame.new(g,detail==3 and horizon or cell,b,detail),b) end
    end
end

return Plots
