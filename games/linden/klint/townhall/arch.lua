-- Round stone arches. The frame stands at the springing line in the middle of the opening, local +Z faces the viewer.
local Arch = {}

local function points(radius,n)
    local list = {}
    for i=0,n do
        local a = math.pi*(1-i/n)
        list[i+1] = {radius*math.cos(a),radius*math.sin(a)}
    end
    return list
end

-- The wall between an arch and the straight line above it, with the underside of the opening.
function Arch.wall(k,radius,top,z,depth,color,sides)
    local p = points(radius,sides)
    for i=1,sides do
        local a,b = p[i],p[i+1]
        k:tri(a[1],a[2],z,b[1],b[2],z,b[1],top,z,color)
        k:tri(a[1],a[2],z,b[1],top,z,a[1],top,z,color)
        k:tri(a[1],a[2],z-depth,b[1],b[2],z-depth,b[1],b[2],z,color)
        k:tri(a[1],a[2],z-depth,b[1],b[2],z,a[1],a[2],z,color)
    end
end

-- A flat ring of voussoirs.
function Arch.ring(k,inner,outer,z,color,sides)
    local p,q = points(inner,sides),points(outer,sides)
    for i=1,sides do
        local a,b,c,d = p[i],p[i+1],q[i+1],q[i]
        k:tri(a[1],a[2],z,b[1],b[2],z,c[1],c[2],z,color)
        k:tri(a[1],a[2],z,c[1],c[2],z,d[1],d[2],z,color)
    end
end

function Arch.fill(k,radius,z,color,sides)
    local p = points(radius,sides)
    for i=1,sides do k:tri(0,0,z,p[i+1][1],p[i+1][2],z,p[i][1],p[i][2],z,color) end
end

-- A blind arch over a window: a stone field, its ring and a keystone.
function Arch.hood(k,radius,s)
    local sides = k.detail==0 and 12 or 8
    Arch.fill(k,radius,0.015,s.stone,sides)
    Arch.ring(k,radius,radius+0.24,0.05,s.stone,sides)
    k:box(0,0.04,0.02,2*radius+0.44,0.12,0.14,s.stone)
    if k.detail==0 then k:box(0,radius+0.12,0.05,0.24,0.36,0.1,s.stone) end
end

return Arch
