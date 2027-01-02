-- Stairs, slabs and the partitions both floors share.
local F = require("games.linden.klint.kcpd.lobby.fittings")
local Stairs = require("games.linden.klint.civic.stairs")
local Site = require("games.linden.klint.townhall.site")
local front = -Site.d/2+0.27

return function(b)
    Stairs.slab(b)
    Stairs.build(b)
    if b.floor==1 then b:wall(0,4.375,0,Site.w-0.1,0.25,Site.d-0.1,b.site.stone) end
    F.wall(b,-7.72,-4.6,2.5,0.15)
    F.wall(b,-8.9,-1.3,0.2,6.45)
    F.partition(b,-1,-8.6,front,-4.7,-7,1.2,"privacy")
end
