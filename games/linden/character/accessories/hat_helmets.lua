local Helmets = {}
local sin, cos, pi = math.sin, math.cos, math.pi
local rubber, web, pearl, amber = 0x12202c, 0x30414d, 0xfff3d9, 0xff7c36

-- Give the edge of a strap a visible thickness even when viewed straight along its face.
local function tape(mesh, sign, path, width)
    local last
    for i, point in ipairs(path) do
        local a, b = path[i-1] or point, path[i+1] or point
        local dx, dy = b[1]-a[1], b[2]-a[2]
        local t = 1.4/math.sqrt(dx*dx+dy*dy)
        local function corner(out, z)
            return {sign*(point[1]-out*dy*t), point[2]+out*dx*t, point[3]+sign*z}
        end
        local edge = {corner(1, width), corner(1, -width), corner(-1, -width), corner(-1, width)}
        edge[5] = edge[1]
        if last then mesh:strip(last, edge, web) end
        last = edge
    end
end

-- Follow the jaw independently of crown scaling. The climbing helmet adds a rear fork on each side.
local function straps(mesh, far, look, fork)
    local chin = (look.chinHeight or 4)-4
    local drop = (look.body == 2 and 110 or 127) + math.max(1.3*chin, 2.8*chin)
    local rise = 128-drop/(mesh.sy*1000)
    for sign = -1, 1, 2 do
        local joint = {76, -66+rise*0.25, -24}
        local start = fork and {90, 43, -45} or {97, -41, -11}
        tape(mesh, sign, {start, joint, {61, -91+rise*0.55, -43}, {39, -116+rise, -68},
                          {24, -124+rise, -75}, {11, -127+rise, -79}, {0, -128+rise, -80}}, 7.5)
        if fork then
            tape(mesh, sign, {{83, 13, 61}, {78, -30, 38}, joint}, 6)
            mesh:oval(sign*76, joint[2], -24, 4, 9, 11, rubber, far and 6 or 10)
        end
        if not far then
            local function buckle(t)
                return {sign*(76-15*t), joint[2]-(25-rise*0.3)*t, -24-19*t}
            end
            mesh:tube(buckle(0), buckle(0.65), 8.5, rubber, nil, 8)
            mesh:tube(buckle(0.15), buckle(0.31), 9, amber, nil, 8)
        end
    end
end

-- Sweep the shell below the ears, leaving the full visor opening between the pivot mounts.
function Helmets.rescue(mesh, far, dye, shade, seam, contrast, look)
    local function shell(x, y, z, a)
        local c = cos(a)
        local front = math.min(1, math.max(0, (c-0.18)/0.42))
        local rear = math.max(0, -c)
        local drop = -73 + 120*front^2*(3-2*front) + 35*rear
        local ridge = math.max(0, 1-((math.abs(x)-28)/11)^2)
        return {x, y+drop*(1-y/146)^1.55+ridge*4*y/146, z}
    end
    mesh:loft({
        {18, 88, 108}, {1, 92, 116, rubber}, {0, 98, 124, rubber}, {2, 101, 127, rubber},
        {6, 102, 128, web}, {8, 102, 128, shade}, {26, 104, 130, dye},
        {42, 105, 130, dye}, {46, 106, 131, seam}, {50, 105, 130, dye},
        {57, 104, 128, dye}, {64, 103, 126, pearl}, {77, 99, 122, dye},
        {96, 91, 113, dye}, {113, 80, 100, dye}, {127, 65, 81, dye},
        {137, 47, 60, dye}, {144, 24, 31, dye}, {146, 0, 0, dye},
    }, far and 32 or 72, shell)
    straps(mesh, far, look, false)
    for sign = -1, 1, 2 do
        local function port(x, radius, depth, color)
            mesh:tube({sign*x, -22, 1}, {sign*(x+depth), -22, 1}, radius, color, radius-1, far and 10 or 24)
        end
        port(99, 21, 8, rubber)
        port(107, 17, 3, web)
        if not far then
            port(110, 12, 1.6, rubber)
            for i = -1, 1 do
                mesh:tube({110*sign, -22+5*i, -5}, {112*sign, -22+5*i, -5}, 1.4, pearl)
                mesh:tube({110*sign, -22+5*i, 1}, {112*sign, -22+5*i, 1}, 1.4, pearl)
                mesh:tube({110*sign, -22+5*i, 7}, {112*sign, -22+5*i, 7}, 1.4, pearl)
            end
            for z = -31, -10, 21 do
                mesh:tube({sign*96, 11, z}, {sign*106, 11, z}, 5.1, rubber, 4, 12)
            end
        end
    end
end

-- The cutouts replace cells in the sidewall. Turn each lip inwards to expose the dark shock liner.
local function vents(mesh, far, dye, seam, shape)
    local n = far and 32 or 64
    local function row(i, top, recess)
        local a = 2*pi*i/n
        local r = recess and 10 or 0
        if top then
            a = a+0.12*sin(a)
            return shape((92-r)*sin(a), 86-r/2, -(114-r)*cos(a), a)
        end
        return shape((100-r)*sin(a), 57-r/2, -(123-r)*cos(a), a)
    end
    local function hole(i)
        local k = math.min((i+0.5)/n, 1-(i+0.5)/n)*32
        return k > 4 and k < 13 and (k-4)%3 < 2
    end
    for i = 0, n-1 do
        local a, b = row(i, false), row(i+1, false)
        local c, d = row(i, true), row(i+1, true)
        if hole(i) then
            local e, f = row(i, false, true), row(i+1, false, true)
            local g, h = row(i, true, true), row(i+1, true, true)
            mesh:strip({a, b}, {e, f}, seam)
            mesh:strip({g, h}, {c, d}, web)
            if not hole(i-1) then mesh:strip({a, e}, {c, g}, web) end
            if not hole(i+1) then mesh:strip({f, b}, {h, d}, web) end
            mesh:strip({e, f}, {g, h}, rubber)
        else
            mesh:strip({a, b}, {c, d}, dye)
        end
    end
end

function Helmets.summit(mesh, far, dye, shade, seam, contrast, look)
    local function shell(x, y, z, a)
        local c = cos(a)
        local rim = 40*math.min(0, c) + 18*math.max(0, c) - 6*sin(2*a)^2
        return {x, y+rim*math.max(0, 1-y/126), z}
    end
    local n = far and 32 or 64
    mesh:loft({
        {42, 78, 103}, {34, 94, 119, rubber}, {34, 100, 125, rubber}, {38, 101, 126, web},
        {44, 101, 126, web}, {46, 102, 127, shade}, {51, 101, 125, dye}, {57, 100, 123, dye},
    }, n, shell)
    vents(mesh, far, dye, seam, shell)
    mesh:loft({
        {86, 92, 114}, {91, 90, 112, shade}, {96, 88, 110, seam}, {112, 78, 98, dye},
        {129, 63, 78, dye}, {140, 42, 53, dye}, {145, 22, 28, dye}, {147, 0, 0, dye},
    }, n, function(x, y, z, a)
        if y == 86 then
            a = a+0.12*sin(a)
            x, z = 92*sin(a), -114*cos(a)
        end
        return shell(x, y, z, a)
    end)
    straps(mesh, far, look, true)
    for sign = -1, 1, 2 do
        mesh:tube({0, 77, -124}, {sign*19, 62, -125}, 3.2, contrast, nil, 5)
        if not far then
            mesh:tube({sign*17, 73, -123}, {sign*28, 63, -122}, 2, contrast, nil, 5)
            mesh:tube({sign*87, 47, -58}, {sign*94, 48, -59}, 8, rubber, 6, 12)
            mesh:tube({sign*93, 48, -59}, {sign*96, 48, -59}, 3, pearl, nil, 8)
        end
    end
end

return Helmets
