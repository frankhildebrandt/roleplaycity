local cos, sin = math.cos, math.sin

-- Lay an oval half beside the midrib. The other half mirrors it, so its triangles run the other way.
local function half(g, x, y, z, mx, my, mz, tx, ty, tz, u, v, lift, breadth, side, color)
    local ax, ay, az = x + 0.24*u + breadth*side*v, (y+my)/2 + lift, z + 0.24*v - breadth*side*u
    local bx, by, bz = x + 0.68*u + breadth*side*v, (my+ty)/2 + lift, z + 0.68*v - breadth*side*u
    if side < 0 then
        g:triangle(x,y,z, ax,ay,az, mx,my,mz, color)
        g:triangle(mx,my,mz, ax,ay,az, bx,by,bz, color)
        g:triangle(mx,my,mz, bx,by,bz, tx,ty,tz, color)
    else
        g:triangle(x,y,z, mx,my,mz, ax,ay,az, color)
        g:triangle(mx,my,mz, bx,by,bz, ax,ay,az, color)
        g:triangle(mx,my,mz, tx,ty,tz, bx,by,bz, color)
    end
end

-- One leaf folded along a midrib that arches up and sinks to its tip. Its breadth counts from the midrib in leaf lengths.
return function(g, x, y, z, a, length, rise, color, breadth)
    local u, v = cos(a) * length, sin(a) * length
    local mx, my, mz = x + 0.48*u, y + (0.6*rise + 0.08)*length, z + 0.48*v
    local tx, ty, tz = x + u, y + (rise - 0.15)*length, z + v
    half(g, x,y,z, mx,my,mz, tx,ty,tz, u,v, 0.09*length, breadth or 0.25, 1, color)
    half(g, x,y,z, mx,my,mz, tx,ty,tz, u,v, 0.09*length, breadth or 0.25, -1, color)
end
