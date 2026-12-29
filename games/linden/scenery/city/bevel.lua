-- One flat wall of the body, ordered counterclockwise when seen from above.
local function wall(k,color,lo,hi,ax,az,bx,bz)
    k:tri(ax,lo,az, bx,lo,bz, bx,hi,bz, color)
    k:tri(ax,lo,az, bx,hi,bz, ax,hi,az, color)
end

local function corner(k,color,lo,hi,rise,bx,bz,cx,cz,dx,dz)
    wall(k,color,lo+rise,hi-rise,bx,bz,cx,cz)
    k:tri(bx,hi-rise,bz, cx,hi-rise,cz, dx,hi,dz, color)
    k:tri(bx,lo+rise,bz, dx,lo,dz, cx,lo+rise,cz, color)
end

-- Bend the sheet through three 30 degree turns, leaving the full flat face between bends.
local function bend(k,color,lo,hi,rise,bx,bz,cx,cz,dx,dz)
    local q = math.sqrt(3)/2
    local x,z = dx+q*(bx-dx)+0.5*(cx-dx),dz+q*(bz-dz)+0.5*(cz-dz)
    local u,v = dx+0.5*(bx-dx)+q*(cx-dx),dz+0.5*(bz-dz)+q*(cz-dz)
    corner(k,color,lo,hi,rise,bx,bz,x,z,dx,dz)
    corner(k,color,lo,hi,rise,x,z,u,v,dx,dz)
    corner(k,color,lo,hi,rise,u,v,cx,cz,dx,dz)
end

-- AB is a long edge, BC turns the corner, ED is inset on the two rectangular end caps.
local function side(edge,k,color,lo,hi,rise,ax,az,bx,bz,cx,cz,dx,dz,ex,ez)
    local low,high = lo+rise,hi-rise
    wall(k,color,low,high,ax,az,bx,bz)
    edge(k,color,lo,hi,rise,bx,bz,cx,cz,dx,dz)
    k:tri(ax,high,az, bx,high,bz, dx,hi,dz, color)
    k:tri(ax,high,az, dx,hi,dz, ex,hi,ez, color)
    k:tri(ax,low,az, dx,lo,dz, bx,low,bz, color)
    k:tri(ax,low,az, ex,lo,ez, dx,lo,dz, color)
end

-- Keep the box dimensions and flat face normals. Thin collars can use a shallower vertical lip.
return function(k,x,y,z,w,h,d,color,radius,lip,rolled)
    local r = math.min(radius,w*0.45,d*0.45)
    local rise = math.min(lip or r,h*0.45)
    if r<=0 or rise<=0 or k.detail>1 or (k.detail==1 and r<0.03) then
        return k:box(x,y,z,w,h,d,color)
    end
    local x0,x3,z0,z3 = x-w/2,x+w/2,z-d/2,z+d/2
    local x1,x2,z1,z2 = x0+r,x3-r,z0+r,z3-r
    local lo,hi = y-h/2,y+h/2
    local edge = rolled and k.detail==0 and bend or corner
    local start = edge==bend and k.g.smooth and k.g:triangles()
    side(edge,k,color,lo,hi,rise, x1,z3,x2,z3,x3,z2,x2,z2,x1,z2)
    side(edge,k,color,lo,hi,rise, x3,z2,x3,z1,x2,z0,x2,z1,x2,z2)
    side(edge,k,color,lo,hi,rise, x2,z0,x1,z0,x0,z1,x1,z1,x2,z1)
    side(edge,k,color,lo,hi,rise, x0,z1,x0,z2,x1,z3,x1,z2,x1,z1)
    k:tri(x1,hi,z2, x2,hi,z2, x2,hi,z1, color)
    k:tri(x1,hi,z2, x2,hi,z1, x1,hi,z1, color)
    k:tri(x1,lo,z2, x2,lo,z1, x2,lo,z2, color)
    k:tri(x1,lo,z2, x1,lo,z1, x2,lo,z1, color)
    if start then k.g:smooth(32,start) end
end
