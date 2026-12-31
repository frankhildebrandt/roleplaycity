local Paint = {}

-- A horizontal sheet winds upwards, a poster towards local +Z.
function Paint.sheet(k, x, y, z, w, d, color, angle)
    local a = math.rad(angle or 0)
    local u, v = w*math.cos(a)/2, -w*math.sin(a)/2
    local s, t = d*math.sin(a)/2, d*math.cos(a)/2
    k:tri(x-u-s,y,z-v-t, x-u+s,y,z-v+t, x+u+s,y,z+v+t, color)
    k:tri(x-u-s,y,z-v-t, x+u+s,y,z+v+t, x+u-s,y,z+v-t, color)
end

function Paint.face(k, x, y, z, w, h, color, angle)
    local a = math.rad(angle or 0)
    local u, v = w*math.cos(a)/2, w*math.sin(a)/2
    local s, t = -h*math.sin(a)/2, h*math.cos(a)/2
    k:tri(x-u-s,y-v-t,z, x+u-s,y+v-t,z, x+u+s,y+v+t,z, color)
    k:tri(x-u-s,y-v-t,z, x+u+s,y+v+t,z, x-u+s,y-v+t,z, color)
end

-- Radii follow the perimeter in angular order. Each triangle runs from the centre to two rim points.
function Paint.spot(k, x, y, z, rx, rz, color, radii, rim)
    if rim and k.g and k.g.vertexColors then color = k.g:vertexColors(color, rim, rim) end
    local u, v = x + rx*radii[1], z
    for i = 1, #radii do
        local a, r = i * 2*math.pi/#radii, radii[i % #radii + 1]
        local tx, tz = x + rx*r*math.cos(a), z + rz*r*math.sin(a)
        k:tri(x,y,z, tx,y,tz, u,y,v, color)
        u, v = tx, tz
    end
end

function Paint.stroke(k, y, width, color, points)
    for i = 1, #points-2, 2 do
        local x, z, u, v = points[i], points[i+1], points[i+2], points[i+3]
        local length = math.sqrt((u-x)^2 + (v-z)^2)
        Paint.sheet(k, (x+u)/2,y,(z+v)/2, length+width*0.4,width, color, math.deg(math.atan2(z-v, u-x)))
    end
end

return Paint
