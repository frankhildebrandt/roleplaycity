local Materials = require("games.linden.scenery.materials")
local stone, rim = Materials.concrete + 0xb9ad99, Materials.concrete + 0xe7d9bb
local blue, white, red, steel = 0x1767ad, 0xf6f5e6, 0xc84434, 0x43595f

-- The two signs face the approaching driver. Their arrows point down to the driver's right.
local function sign(g, x, y, z, s, detail)
    local function disc(radius, a, b, color)
        g:tube(x, y+1.85, z+a*s, x, y+1.85, z+b*s, radius, radius, 24, color)
    end
    g:tube(x,y,z, x,y+1.85,z, 0.05,0.041,8,steel)
    g:box(x,y+0.69,z,0.225,1.04,0.14,white)
    for i = 0, 2 do
        g:box(x,y+0.34+0.31*i,z+0.077*s,0.204,0.148,0.022,red,0,0,-0.36*s)
    end
    disc(0.363, -0.056, 0.055, steel)
    disc(0.354, 0.055, 0.067, white)
    disc(0.33, 0.067, 0.078, blue)
    local function arrow(a, b, c, d, e, f)
        local front = z + s*0.085
        g:triangle(x+a*s,y+1.85+b,front, x+c*s,y+1.85+d,front, x+e*s,y+1.85+f,front, white)
    end
    arrow(-0.193,0.103, 0.0105,-0.1005, 0.1005,-0.0105)
    arrow(-0.193,0.103, 0.1005,-0.0105, -0.103,0.193)
    arrow(-0.079,-0.19, 0.19,-0.19, 0.19,0.079)
    if detail < 2 then
        g:box(x,y+1.85,z-0.085*s,0.09,0.42,0.07,steel)
        g:box(x,y+0.22,z,0.265,0.135,0.178,steel)
    end
end

-- A cut-stone surround with a rounded nose and a square end at the level passage.
local function edging(m, p)
    local half, depth = p.w / 2, p.d / 2
    local function section(x, z, nx, nz)
        local function point(inset, h)
            return m:point(p.x + x - inset*nx, p.z + p.sign*(z - inset*nz), h)
        end
        return {point(0, 0), point(0, 0.105), point(0.034, 0.14), point(0.19, 0.14),
                point(0.19, 0.114)}
    end
    local rows = {section(-half, -depth, -1, -1), section(half, -depth, 1, -1)}
    for i = 0, 10 do
        local a = math.pi * i / 10
        local x, z = math.cos(a), math.sin(a)
        rows[#rows + 1] = section(half*x, depth - half + half*z, x, z)
    end
    local center = m:point(p.x, p.z, 0.114)
    for i, a in ipairs(rows) do
        local b = rows[i % #rows + 1]
        if p.sign == 1 then a, b = b, a end
        m:face(a[1], b[1], b[2], a[2], stone)
        m:face(a[2], b[2], b[3], a[3], rim)
        m:face(a[3], b[3], b[4], a[4], i % 3 == 0 and stone or rim)
        m:face(a[4], b[4], b[5], a[5], stone)
        local u, v = a[5], b[5]
        m.g:triangle(u[1],u[2],u[3], v[1],v[2],v[3], center[1],center[2],center[3], Materials.soil + 0x6a523e)
    end
end

return function(m, p)
    local x, z, y, s = p.x - m.x, p.z - m.z, p.y, p.sign
    edging(m, p)
    sign(m.g, x, y, z + s * 1.12, s, m.detail)
    for j = 0, 5 do
        local u, v = x + 0.18 * math.sin(j*3.7), z + s * (0.50 - j * 0.39)
        local h = y + 0.23 + j % 3 * 0.033
        m.g:oval(u, h, v, 0.39, 0.21, 0.41, 6, Materials.leaves + (j % 2 == 0 and 0x537248 or 0x6b8746))
        if m.detail == 0 then
            for i = 1, 4 do
                local a = j + i * 2.4
                m.g:oval(u + math.cos(a)*0.23, h + 0.16, v + math.sin(a)*0.23,
                         0.077, 0.075, 0.069, 5, i % 2 == 0 and 0xe28b95 or 0xf5c1b2)
            end
        end
    end
end
