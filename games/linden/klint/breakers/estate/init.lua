local Entries = require("games.linden.klint.breakers.entries")
local Parcels = require("games.linden.klint.oldtown.parcels")
local Site = require("games.linden.klint.breakers.estate.site")

-- Lay out the plot with its drive to the street and its garden towards the sea.
return function(index,houses,palette)
    local b = Parcels.box(Site.x,Site.z,Site.w,Site.d,-1,0)
    assert(Parcels.clear(index,b),Site.address)
    b.address,b.kind,b.style,b.seed = Site.address,"block","residential",15*379
    b.home,b.variant,b.palette = "villa",5,palette
    b.floors,b.y,b.drive = 3,0,Site.drive
    b.h = b.floors*3.35
    Entries.layout(b,Site.entry)
    local g = Site.garden
    local x,z = Site.point(g.u,g.v)
    b.garden = Parcels.box(x,z,g.w,g.d,1,0)
    Parcels.reserve(index,b)
    houses[#houses+1] = b
end
