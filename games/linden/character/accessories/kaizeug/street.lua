local loft = require("games.linden.character.accessories.hat_loft")
local Street = {skate = require("games.linden.character.accessories.kaizeug.skate")}
local sin, cos, pi = math.sin, math.cos, math.pi
local rubber, lime, coral, tin = 0x191925, 0xd8fc52, 0xff5264, 0xd6d9e3

local function fit(x, y, z, a)
    local seat = 1+0.051*sin(2*a)^2
    return {x*seat, y-z*0.095, z*seat}
end

-- Sweep the studs along the sagittal seam. Each foot is sunk into its own broad metal washer.
function Street.spikes(mesh, far, cloth, shade, seam)
    loft(mesh, {
        {33, 72, 96}, {33, 91, 118, rubber}, {36, 94, 121, shade}, {39, 95, 122, seam},
        {54, 95, 122, shade}, {57, 94, 121, rubber}, {59, 91, 118, cloth}, {83, 87, 111, cloth},
        {106, 77, 99, cloth}, {124, 60, 78, cloth}, {137, 38, 49, cloth}, {143, 0, 0, cloth},
    }, far, fit)
    for i = -4, 4 do
        local a = i*0.289
        local y, z = 44+99*cos(a), 121*sin(a)
        local function at(h)
            local d = z+h*sin(a)
            return {0, y+h*cos(a)-d*0.095, d}
        end
        local length = 61-1.6*i*i
        mesh:tube(at(-5), at(4), 13, rubber, 12, far and 7 or 12)
        mesh:tube(at(4), at(8), 11.6, coral, 10.8, far and 7 or 12)
        mesh:tube(at(8), at(length), 9.5, tin, 0.8, far and 6 or 10)
    end
    if far then return end
    for i = 0, 23 do
        local a = (i+0.5)*pi/12
        local function stud(d) return fit((94+d)*sin(a), 46, -(121+d)*cos(a), a) end
        mesh:tube(stud(-1), stud(4), 4.7, tin, 3.8, 8)
        mesh:tube(stud(4), stud(4.7), 2.4, rubber, nil, 8)
    end
end

-- Pleat the nape flap into a low knot. The two shorter ties can move with the head above the collar.
local function tails(mesh, far, cloth, shade, seam)
    local last, n = nil, far and 8 or 24
    for i = 0, 9 do
        local line = {}
        local v = i/9
        for j = 0, n do
            local u = 2*j/n-1
            local z = 111+16*sin(pi*v)+3.8*sin(3*pi*u+v)-26*u*u
            line[j+1] = {-(64-22*v)*u, 37-v*(118+11*u-12*u*u), z}
        end
        if last then
            mesh:strip(line, last, i == 9 and shade or cloth)
            mesh:strip(last, line, shade)
        end
        last = line
    end
    for sign = -1, 1, 2 do
        mesh:loft({
            {0, 0, 0}, {2, 10, 4, seam}, {13, 14, 4, cloth}, {39, 10, 6, cloth},
            {57, 8, 6, shade}, {65, 0, 0, shade},
        }, far and 6 or 12, function(x, y, z)
            return {x+sign*(65-y)*0.63, y-44+4*sign+0.34*sign*x, z+133+9*sin(pi*y/65)}
        end)
    end
    mesh:oval(0, 19, 124, 23, 16, 13, shade, far and 6 or 12)
end

function Street.durag(mesh, far, cloth, shade, seam)
    local function silk(x, y, z, a)
        local t = math.max(0, 1-y/100)
        local p = fit(x, y, z, a)
        p[2] = p[2]+t*(4*sin(2*a)-22*math.max(0, -cos(a))^2)
        return p
    end
    local rows = loft(mesh, {
        {33, 72, 93}, {33, 89, 116, shade}, {36, 91, 118, seam}, {52, 92, 119, cloth},
        {54, 92, 119, shade}, {57, 91, 119, seam}, {66, 89, 117, cloth}, {67, 87, 114, shade},
        {85, 83, 109, cloth}, {108, 73, 96, cloth}, {124, 56, 76, cloth}, {134, 34, 46, cloth},
        {138, 12, 17, cloth}, {139, 0, 0, cloth},
    }, far, silk)
    tails(mesh, far, cloth, shade, seam)
    if far then return end
    for sign = -1, 1, 2 do
        local last
        for _, row in ipairs(rows) do
            local y, _, d = unpack(row)
            if y >= 67 then
                local p = silk(0, y, -sign*d, sign > 0 and 0 or pi)
                if last then mesh:tube(last, p, 1.24, seam, nil, 5) end
                last = p
            end
        end
    end
    local a, b = {}, {}
    for i = 0, 24 do
        local u = (i/24-0.5)*2.65
        local level = 51 + 7*sin(1.3*u)
        a[i+1] = silk(94*sin(u), level, -121*cos(u), u)
        b[i+1] = silk(94*sin(u), level+2.2, -121*cos(u), u)
    end
    mesh:strip(a, b, seam)
end

-- An open elastic loop holds a tilting two-lens housing. The lamp is a prop with a fixed reflector.
function Street.lamp(mesh, far, strap, shade, seam)
    mesh:loft({
        {37, 70, 87}, {37, 89, 113, rubber}, {40, 89, 113, seam}, {43, 89, 113, shade},
        {56, 87, 111, strap}, {58, 87, 111, lime}, {62, 86, 110, strap}, {65, 85, 109, seam},
        {65, 69, 84, shade}, {37, 70, 87, rubber},
    }, far and 28 or 64, function(x, y, z, a)
        local p = fit(x, y, z, a)
        p[2] = y-z*0.18
        p[3] = p[3]+7*math.max(0, cos(a))^2*(y-37)/28
        return p
    end)
    mesh:box(0, 71, -109, 72, 39, 12, rubber)
    mesh:box(0, 72, -120, 62, 33, 20, strap)
    mesh:box(0, 72, -131, 54, 26, 6, rubber)
    mesh:box(0, 91, -121, 22, 6, 11, lime)
    for sign = -1, 1, 2 do
        mesh:tube({26*sign, 67, -117}, {38*sign, 67, -117}, 8, shade, 7, far and 6 or 12)
        mesh:tube({38*sign, 67, -117}, {40*sign, 67, -117}, 4, tin)
    end
    local function lens(x, y, z, r, color)
        mesh:tube({x, y, -z}, {x, y, -z-2}, r, color, r*0.92, far and 8 or 18)
    end
    lens(-10, 72, 133, 14, tin)
    lens(-10, 72, 135, 11.5, 0x8bc4e1)
    lens(-10, 72, 137, 7.5, 0xffffe8)
    lens(14, 72, 133, 9, coral)
    mesh:box(0, 31, 108, 41, 32, 11, rubber)
    if far then return end
    for i = -1, 1 do mesh:box(10*i, 31, 114, 4, 21, 3, shade) end
    for sign = -1, 1, 2 do
        for i = 0, 2 do mesh:box(90*sign, 51+3*i, -3-17*i, 4, 22, 6, lime) end
    end
end

return Street
