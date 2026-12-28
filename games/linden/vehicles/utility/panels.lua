local quad = require("games.linden.vehicles.surfaces").quad
local Curves = require("games.linden.vehicles.utility.curves")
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

-- Sweep cross sections from nose to tail. Follow each section from the sill towards the centre.
function Panels.join(g, side, a, b, colors)
    for i, color in ipairs(colors) do
        Panels.side(g, side, a[i], a[i+1], b[i+1], b[i], color)
    end
end

-- Flat inserts on the nose or tail, in counter-clockwise order as seen from the rear.
function Panels.face(g, side, z, color, ax,ay, bx,by, cx,cy, dx,dy)
    local a, b, c, d = {ax,ay,z}, {bx,by,z}, {cx,cy,z}, {dx,dy,z}
    if z < 0 then b, d = d, b end
    Panels.side(g, side, a, b, c, d, color)
end

function Panels.bar(g, side, z, color, x1, y1, x2, y2)
    Panels.face(g, side, z, color, x1,y1, x2,y1, x2,y2, x1,y2)
end

-- Continue a lens around the bevel and taper it into the wing.
function Panels.corner(g, car, level, side, sign, color, y, tip, depth)
    local u = car.stripeX-car.bevel-0.017
    local z = sign < 0 and car.lightZ or car.tailZ
    local a,b = {u,y-0.018,z}, {u,y+0.018,z}
    local function strip(x, h, v, r)
        local c,d = {x,h+r,v}, {x,h-r,v}
        if sign < 0 then Panels.side(g, side, a,b,c,d, color)
        else Panels.side(g, side, d,c,b,a, color) end
        a,b = d,c
    end
    local n = Curves.segments(car, level)
    for i = 1, n do
        local x, edge, _, t = Curves.corner(car, i/n)
        strip(x+0.003, y+(tip-y)*i/n, sign*edge+(z-sign*car.bodyZ)*(1-t), 0.018)
    end
    strip(car.stripeX+0.003, tip, sign*(car.bodyZ-car.bevel-depth), 0.01)
end

function Panels.line(g, side, x, color, y1, z1, y2, z2, width)
    local dy, dz = y2-y1, z2-z1
    local h = width / (2 * math.sqrt(dy*dy + dz*dz))
    local a, b = dz*h, dy*h
    Panels.side(g, side, {x,y1-a,z1+b}, {x,y1+a,z1-b}, {x,y2+a,z2-b}, {x,y2-a,z2+b}, color)
end

return Panels
