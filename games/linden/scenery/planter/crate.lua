local Crate = {}

-- Four long sides and four chamfers around a level, clockwise as the walls need them.
local function outline(level)
    local w, d, r = level[1]/2, level[2]/2, level[3]
    return {w,d-r, w-r,d, r-w,d, -w,d-r, -w,r-d, r-w,-d, w-r,-d, w,r-d}
end

-- Close the wall between two levels of width, depth, chamfer and height. There are no caps to hide.
function Crate.wall(k, lower, upper, color)
    local a, b, lo, hi = outline(lower), outline(upper), lower[4], upper[4]
    for i = 1, 15, 2 do
        local j = (i + 1) % 16 + 1
        k:tri(a[i],lo,a[i+1], b[j],hi,b[j+1], a[j],lo,a[j+1], color)
        k:tri(a[i],lo,a[i+1], b[i],hi,b[i+1], b[j],hi,b[j+1], color)
    end
end

-- Close the underside of a box that hangs above eye level.
function Crate.floor(k, level, color)
    local a, y = outline(level), level[4]
    for i = 3, 13, 2 do k:tri(a[1],y,a[2], a[i+2],y,a[i+3], a[i],y,a[i+1], color) end
end

-- Heap the earth to a low ridge between the plants. Its edge meets the box.
function Crate.earth(k, w, d, y, color)
    local x, z, ridge, top = w/2, d/2, w/2 - d*0.3, y + 0.028
    for s = -1, 1, 2 do
        k:tri(-s*x,y,s*z, s*x,y,s*z, s*ridge,top,0, color)
        k:tri(-s*x,y,s*z, s*ridge,top,0, -s*ridge,top,0, color)
        k:tri(s*x,y,s*z, s*x,y,-s*z, s*ridge,top,0, color)
    end
end

-- Two triangles keep the colour of the earth in the distance.
function Crate.bed(k, w, d, y, color)
    local x, z = w/2, d/2
    k:tri(-x,y,z, x,y,z, x,y,-z, color)
    k:tri(-x,y,z, x,y,-z, -x,y,-z, color)
end

return Crate
