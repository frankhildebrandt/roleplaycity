local Plan = require("games.linden.klint.plan")
local M = require("games.linden.scenery.materials")
local Soffit = {}
local iron, zinc = M.iron+0x2e3435, M.iron+0x6a706d

-- Wall packs brighten the street below the deck. Spans over the water keep their navigation lights only.
function Soffit.lit(p)
    return p.lamp and Plan.shore(p.x,p.z) > 9
end

-- The conduit runs along the crossbeam to the lamp in the middle of the street.
function Soffit.draw(k)
    if k.detail == 3 then return end
    k:box(0,7.52,0,0.62,0.2,1.34,iron)
    k:box(0,7.39,0,0.5,0.07,1.18,0x18ffcf92)
    if k.detail > 1 then return end
    k:rod(0,7.66,-7.6,0,7.66,7.6,0.045,zinc)
    for s = -1,1,2 do k:box(0,7.5,s*0.69,0.68,0.27,0.05,zinc) end
end

return Soffit
