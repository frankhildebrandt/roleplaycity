-- A tower stands on the podium of its block. The tier of the caller draws that podium with its shops and doors.
local Designs = require("games.linden.klint.towers.designs")
local Plan = require("games.linden.klint.towers.plan")
local rise = require("games.linden.klint.towers.rise")

return function(k,b,_,tier)
    local design,podium = Designs.of(b),Designs.podium(b)
    tier(k,b,1,0,podium,design.style.wall)
    rise(k,design,Plan.rect(b.w,b.d),b.w,b.d,podium,b.h)
end
