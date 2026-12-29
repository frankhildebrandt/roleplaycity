-- A venue can cross several tiles. The one at its centre submits its lamps and plumes.
return function(cell, site)
    local dx, dz = site.x - cell.x, site.z - cell.z
    return dx >= -24 and dx < 24 and dz >= -24 and dz < 24
end
