local quad = require("games.linden.vehicles.surfaces").quad
local Panels = {}

-- Draw on the right, then mirror both positions and winding for the left.
function Panels.side(g, side, a, b, c, d, color)
    if side == 1 then
        quad(g, a, b, c, d, color)
    else
        g:triangle(-a[1],a[2],a[3], -c[1],c[2],c[3], -b[1],b[2],b[3], color)
        g:triangle(-a[1],a[2],a[3], -d[1],d[2],d[3], -c[1],c[2],c[3], color)
    end
end

return Panels
