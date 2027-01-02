local Foliage = {}
local sin, cos = math.sin, math.cos

-- Stitch a shaded underside to an irregular sunlit rim. Add a shoulder for large masses.
function Foliage.tuft(g, x, y, z, w, h, seed, colors, tone, n, shoulder)
    local ax, ay, az, bx, by, bz
    for i = 0, n do
        local a = seed + (i % n) * 2 * math.pi / n
        local u, v = cos(a) * w, sin(a) * w
        local width = 0.89 + 0.11 * sin(a * 13.3)
        local cy = y - h * ((shoulder and 0.49 or 0.06) + 0.20 * sin(a * 7.1))
        local cx, cz = x + u * width, z + v * width
        local dx, dy, dz = x + u*0.72 - v*0.27, y + h * (0.58 + 0.19 * cos(a * 4.3)), z + v*0.72 + u*0.27
        if ax then
            g:triangle(x,y-h,z, ax,ay,az, cx,cy,cz, colors[tone-1])
            if shoulder then
                g:triangle(ax,ay,az, bx,by,bz, dx,dy,dz, colors[tone])
                g:triangle(ax,ay,az, dx,dy,dz, cx,cy,cz, colors[tone])
                g:triangle(x,y+h,z, dx,dy,dz, bx,by,bz, colors[tone+1])
            else
                g:triangle(x,y+h,z, cx,cy,cz, ax,ay,az, colors[tone])
            end
        end
        ax, ay, az, bx, by, bz = cx, cy, cz, dx, dy, dz
    end
end

-- Two ragged edges step out from the shaded core of a shrub or pine.
function Foliage.cluster(g, x, y, z, w, h, seed, colors, tone)
    local ax, ay, az, bx, by, bz, cx, cy, cz
    for i = 0, 7 do
        local a = seed + (i % 7) * 2 * math.pi / 7
        local u, v = cos(a)*w, sin(a)*w
        local radius = 0.57 + 0.16 * sin(a * 12.4)
        local dx, dy, dz = x+u*radius, y-h*(0.66 + 0.16*sin(a*7.3)), z+v*radius
        local r = 0.81 + 0.11*cos(a*3.1)
        local ex, ey, ez = x+u*r-v*0.17, y+h*(0.21*sin(a*4.6)-0.07), z+v*r+u*0.17
        local width = 0.57 + 0.14*cos(a*11.4)
        local fx, fy, fz = x+u*width, y+h*(0.65+0.14*sin(a*8.6)), z+v*width
        if ax then
            local angle = a - 0.38
            local u, v = cos(angle)*w, sin(angle)*w
            local length = 0.89 + 0.085*sin(a*6.3)
            local drop = 0.48 + 0.17*cos(a*12)
            local tx, ty, tz = x+u*length, y-h*drop, z+v*length
            local lift = 0.34 + 0.19*sin(a*4.2)
            local px, py, pz = x+u*0.86-v*0.21, y+h*lift, z+v*0.86+u*0.21
            local shade = i%3 == 2 and tone-1 or tone
            g:triangle(x,y-h,z, ax,ay,az, dx,dy,dz, colors[tone-1])
            g:triangle(ax,ay,az, bx,by,bz, tx,ty,tz, colors[shade])
            g:triangle(bx,by,bz, ex,ey,ez, tx,ty,tz, colors[tone])
            g:triangle(ex,ey,ez, dx,dy,dz, tx,ty,tz, colors[tone])
            g:triangle(dx,dy,dz, ax,ay,az, tx,ty,tz, colors[tone-1])
            g:triangle(bx,by,bz, cx,cy,cz, px,py,pz, colors[tone])
            g:triangle(cx,cy,cz, fx,fy,fz, px,py,pz, colors[tone+1])
            g:triangle(fx,fy,fz, ex,ey,ez, px,py,pz, colors[tone])
            g:triangle(ex,ey,ez, bx,by,bz, px,py,pz, colors[shade])
            g:triangle(x,y+h,z, fx,fy,fz, cx,cy,cz, colors[tone+1])
            local lx, ly, lz = x+u*1.04+v*0.11, (ey+ty)*0.5, z+v*1.04-u*0.11
            g:triangle(tx,ty,tz, px,py,pz, lx,ly,lz, colors[tone])
            g:triangle(px,py,pz, ex,ey,ez, lx,ly,lz, colors[shade])
            g:triangle(ex,ey,ez, tx,ty,tz, lx,ly,lz, colors[tone-1])
        end
        ax, ay, az, bx, by, bz, cx, cy, cz = dx, dy, dz, ex, ey, ez, fx, fy, fz
    end
end

-- Orient overlapping leaf sprays along a golden-angle spiral on an ellipsoid.
-- The last triangle touches the very top. Shorter groups use broader faces to keep their cover.
function Foliage.spray(g, x, y, z, w, h, seed, colors, tone, count, hanging)
    local depth = count >= 16 and 0.72 or count >= 12 and 0.636 or 0.545
    for i = 1, count do
        local a = seed + i * 2.39996
        local u, v = cos(a) * w, sin(a) * w
        local d = depth + 0.046 * sin(a * 7.1)
        local tilt = i == count and d or (2*i - 1) / count - 1
        local side = math.sqrt(1 - tilt*tilt)
        local reach = math.sqrt(1 - d*d) * ((count-i) % 2 == 0 and 1 or -1)
        local shoulder = d*side + 0.5*reach*tilt
        local tip = d*side - reach*tilt
        local low = d*tilt - 0.5*reach*side
        local high = d*tilt + reach*side
        local dx, dz = x + u*shoulder, z + v*shoulder
        local span = reach * 0.866
        local by = y + h * low * (hanging and low < 0 and 1.11 or 1)
        local ty = y + h * high * (hanging and high < 0 and 1.18 or 1)
        local shade = tilt < -0.5 and tone-1 or tilt > 0.63 and tone+1 or tone
        g:triangle(dx+v*span,by,dz-u*span, x+u*tip,ty,z+v*tip, dx-v*span,by,dz+u*span, colors[shade])
    end
end

-- Loose sprays of leaves around the end of a twig, scattered through a cloud instead of closing around it.
-- The first corner of every triangle points down to the wood. The last triangle touches the very top.
-- The middle distance keeps every other one at its place and a little larger, so count has to be even.
function Foliage.twigs(g, x, y, z, w, h, seed, colors, tone, count, detail, hanging)
    local step, size = detail == 0 and 1 or 2, detail == 0 and 1 or 1.12
    for i = step, count, step do
        local a, last = seed + i * 2.39996, i == count
        local u, v = cos(a), sin(a)
        local tilt = last and 0.35 or (2*i - 1) / count - 1
        local side = math.sqrt(1 - tilt*tilt)
        local depth = 0.42 + 0.26 * sin(a * 7.1)
        local reach = math.sqrt(1 - depth*depth) * (0.93 + 0.07 * sin(a * 4.7)) * (last and 1 or size)
        local turn = last and 0 or 0.8 * sin(a * 3.3)
        local middle = last and 1 - cos(0.94) * reach * side or depth * tilt
        local function corner(angle)
            local across, up = sin(angle) * reach, cos(angle) * reach
            local out, high = depth*side - up*tilt, math.min(1, middle + up*side)
            return x + w * (out*u - across*v), y + h * high * (hanging and high < 0 and 1.18 or 1), z + w * (out*v + across*u)
        end
        local ax, ay, az = corner(turn + math.pi)
        local bx, by, bz = corner(turn - 0.94)
        local cx, cy, cz = corner(turn + 0.94)
        g:triangle(ax,ay,az, bx,by,bz, cx,cy,cz, colors[tilt < -0.5 and tone-1 or tilt > 0.5 and tone+1 or tone])
    end
end

return Foliage
