local Fixtures = {}
local iron, brass = 0x26373a, 0xb3894c

-- A painted annulus needs no hidden caps or side walls.
function Fixtures.ring(k, x, y, z, inner, outer, n, color, vertical)
    local function point(a, r)
        local u, v = r*math.cos(a), r*math.sin(a)
        if vertical then return x+u, y+v, z end
        return x+u, y, z-v
    end
    local a, b, c = point(0, inner)
    local d, e, f = point(0, outer)
    for i = 1, n do
        local theta = 2*math.pi*i/n
        local u, v, w = point(theta, outer)
        local l, m, p = point(theta, inner)
        k:tri(a,b,c, d,e,f, u,v,w, color)
        k:tri(a,b,c, u,v,w, l,m,p, color)
        a, b, c, d, e, f = l, m, p, u, v, w
    end
end

function Fixtures.lantern(k, x, y, z, color)
    if k.detail > 1 then return end
    k:box(x,y,z, 0.21,0.34,0.21, 0x18000000+color)
    k:box(x,y-0.18,z, 0.27,0.08,0.27, iron)
    k:tube(x,y+0.16,z, x,y+0.31,z, 0.23,0.05, 6, iron)
    if k.detail > 0 then return end
    for s = -1, 1, 2 do
        k:box(x+s*0.108,y,z+0.106, 0.028,0.36,0.028, iron)
    end
    k:box(x,y+0.32,z, 0.072,0.072,0.072, brass)
end

function Fixtures.board(k, x, y, z, w, h, color, edge)
    if k.detail > 1 then return end
    k:box(x,y,z, w,h,0.112, edge or brass)
    k:box(x,y,z+0.061, w-0.096,h-0.092,0.044, color)
    if k.detail > 0 then return end
    for s = -1, 1, 2 do
        k:box(x+s*(w/2-0.114),y,z+0.085, 0.04,0.04,0.026, edge or brass)
    end
end

return Fixtures
