local Trim = {}
local pi, sin, cos = math.pi, math.sin, math.cos

-- Leave a real opening above the adjuster. The band follows the back of the head.
function Trim.strap(mesh, reverse, far, cloth, shade)
    local sign = reverse and -1 or 1
    local function point(angle, height, out)
        local z = sign*(119+out)*cos(angle)
        return {-sign*(93+out)*sin(angle), height - 0.095*z, z}
    end
    local previous
    local steps = far and 10 or 24
    for i = 0, steps do
        local angle = 0.92*(i/steps - 0.5)
        local row = {point(angle, 30, -4), point(angle, 30, 0), point(angle, 44, 0),
                     point(angle, 44, -4), point(angle, 30, -4)}
        if previous then mesh:strip(row, previous, shade) end
        previous = row
    end
    if far then return end
    for i = -3, 3 do
        local a = i*0.085
        mesh:tube(point(a, 37, 0), point(a, 37, 1.5), 2.8, cloth, 2.5, 10)
    end
    local buckle = point(-0.31, 37, 0)
    mesh:box(buckle[1], buckle[2], buckle[3], 8, 17, 7, 0xb59566)
end

function Trim.eyelets(mesh, at, seam, shade)
    for i = -3, 2 do
        local angle = (i+0.5)*pi/3
        local p = at(angle, 0.47, 1.5)
        mesh:tube(at(angle, 0.47, -1), p, 4, seam, 3.8, 12)
        mesh:tube(p, at(angle, 0.47, 2), 2.4, shade, nil, 10)
    end
end

-- Stagger dark diamonds by half a cell across the four mesh panels.
function Trim.net(mesh, at, shade)
    for j = 1, 8 do
        local t = j/14
        for i = 1, 40 do
            local a = pi/3 + (i-0.75+0.5*(j%2))*pi/30
            if a > pi then a = a - 2*pi end
            if math.abs(a) < 2.68 or j > 3 then
                local l, r = at(a-0.026, t, 0.85), at(a+0.026, t, 0.85)
                local b, u = at(a, t-0.018, 0.85), at(a, t+0.018, 0.85)
                mesh:triangle(b, l, u, shade)
                mesh:triangle(b, u, r, shade)
            end
        end
    end
end

-- Two embroidered waves sit just off the centre seam.
function Trim.wave(mesh, at, color)
    for j = 0, 1 do
        local lo, hi = {}, {}
        for i = 1, 25 do
            local u = (i-1)/24
            local a, t = 0.09 + 0.40*u, 0.16 + 0.041*j + 0.014*sin(3*pi*u)
            lo[i], hi[i] = at(a, t, 1), at(a, t+0.016, 1)
        end
        mesh:strip(lo, hi, color)
    end
end

function Trim.yoke(mesh, at, shade, seam)
    local lo, mid, hi = {}, {}, {}
    for i = 1, 33 do
        local a = (i-17)*pi/48
        local t = 0.34 + 0.11*cos(1.5*a)
        lo[i], mid[i], hi[i] = at(a, t, 1), at(a, t+0.017, 1), at(a, t+0.03, 1)
    end
    mesh:strip(lo, mid, shade)
    mesh:strip(mid, hi, seam)
end

return Trim
