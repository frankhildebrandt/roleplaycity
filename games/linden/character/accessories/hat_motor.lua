local sin, cos, pi = math.sin, math.cos, math.pi
local rubber, alloy, smoke = 0x0d1016, 0x8996a0, 0x222934

-- One shell chart in millimetres. The opening runs from the chin bar at 0 to the brow at 1.
local function shell(a, t, lift)
    local c, s = cos(a), sin(a)
    local front = math.max(0, c)
    local chin, brow = -29 - 47*front^2, 33 + 9*front
    local y, w, d, nose
    if t < 0 then
        local curve = cos(t*pi/2)
        y = chin + t*(chin + 104 + 39*c)
        w, d, nose = 94 + 18*curve, 104 + 26*curve, 22 - 11*t
    elseif t < 1 then
        y = chin + (brow-chin)*t
        w, d, nose = 112, 130, 22 - 16*t + 5*sin(pi*t)
    else
        local r = cos((t-1)*pi/2)
        y = brow + (153-brow)*sin((t-1)*pi/2)
        w, d, nose = 112*r, 130*r, 6*r*r
    end
    return {(w+lift)*s*(1+0.07*sin(2*a)^2), y, -(d+lift)*c - nose*front^2}
end

-- Turn the neck opening into its liner and leave a continuous gap between the two hinge plates.
local function body(mesh, far, dye, lining, seam)
    local n = far and 32 or 64
    local function row(t, lift, opening)
        local line = {}
        local cut = opening and n*7/32 or 0
        for i = cut, n-cut do line[#line+1] = shell(i*2*pi/n, t, lift) end
        return line
    end
    local last = row(-0.91, -26)
    mesh:strip(row(0, -8), last, rubber)
    mesh:strip(row(1, -8, true), row(0, -8, true), rubber)
    local function join(t, lift, color, opening)
        local edge = row(t, lift, opening)
        mesh:strip(last, edge, color)
        last = edge
    end
    join(-1, -6, rubber)
    join(-1, 0, lining)
    join(-0.94, 0.6, rubber)
    join(-0.91, 0.4, seam)
    for i = 3, 0, -1 do join(-i*0.23, 0, dye) end
    join(0, -8, rubber)
    last = row(0, 0, true)
    join(1, 0, dye, true)
    last = row(1, -8)
    join(1, 0, rubber)
    local steps = far and 6 or 12
    for i = 1, steps-1 do join(1+i/steps, 0, dye) end
    local pole = {0, 153, 0}
    for i = 1, n do mesh:triangle(last[i], pole, last[i+1], dye) end
end

-- Seat the inlet above the brow, with a thin shadow under the raised leading edge.
local function intake(mesh, far, lining)
    local base, edge, top = {}, {}, {}
    local steps = far and 3 or 6
    for i = -steps, steps do
        local u = i/steps
        base[#base+1] = shell(0.39*u, 1.015, 0)
        edge[#edge+1] = shell(0.39*u, 1.026, 5)
        top[#top+1] = shell(0.34*u, 1.121-0.045*u^4, 0.6)
    end
    mesh:strip(base, edge, rubber)
    mesh:strip(edge, top, lining)
end

-- Taper the reflected light across the curved shield. Share each strip edge to avoid overlay flicker.
local glass = {
    {-1.49}, {-1.43, rubber}, {-1.24, smoke}, {-1.09, 0x363f49}, {-1.02, 0x73828b},
    {-0.99, 0xd4ddd9}, {-0.93, 0x54616b}, {-0.78, 0x323d49}, {-0.55, smoke},
    {-0.30, 0x222935}, {-0.07, 0x282f3a}, {0.09, 0x343e4a}, {0.16, 0x64737e},
    {0.20, 0xbdccd1}, {0.26, 0xf6fcff}, {0.30, 0xb5c3c6}, {0.34, 0x526170},
    {0.46, 0x303a45}, {0.49, 0xb1baba}, {0.57, 0x455061}, {0.77, 0x2c3542},
    {0.99, smoke}, {1.19, 0x303947}, {1.43, smoke}, {1.49, rubber},
}

local function shield(mesh, far, raised)
    local last
    local function row(t, trim)
        local edge = {}
        for i, stop in ipairs(glass) do
            local a, color = unpack(stop)
            local offset = a - 0.22
            a = a - offset*math.max(0, 1 - (offset/0.32)^2)*0.77*t
            a = a + ((0.45-t)*0.20 + 0.06*sin(pi*t))*cos(a)
            local p = shell(a, t, 3.2)
            if raised then
                p[2] = p[2] + 30*cos(a)^2
                p[3] = p[3] - 22*(1-t)*cos(a)^2
            end
            edge[i] = p
            if last and i > 1 then
                mesh:triangle(last[i-1], edge[i-1], p, trim or color)
                mesh:triangle(last[i-1], p, last[i], trim or color)
            end
        end
        last = edge
    end
    row(-0.026)
    row(0.012, rubber)
    local steps = far and 3 or 7
    for i = 1, steps-1 do row(i/steps) end
    row(0.98)
    row(1.02, rubber)
end

-- Wrap tapered tongues of amber around the chin and up the back of the helmet.
local function flames(mesh, far)
    local n = far and 5 or 14
    for side = -1, 1, 2 do
        for k, reach in ipairs({0.52, 0.71, 0.59, 0.84, 1.31, 1.95, 1.59, 2.26, 1.84}) do
            local last
            for i = 0, n do
                local u = i/n
                local t = -0.905 + reach*u
                local a = side*(0.39 + 0.30*k - 0.41*u + 0.105*sin(2*pi*u))
                local width = 0.156*(1-u)^0.72
                local core = shell(a, t, 2)
                local left = i == n and core or shell(a-width, t, 1.8)
                local right = i == n and core or shell(a+width, t, 1.8)
                if last then
                    mesh:strip({last[1], last[2]}, {left, core}, side > 0 and 0xe34610 or 0xffae22)
                    mesh:strip({last[2], last[3]}, {core, right}, side < 0 and 0xe34610 or 0xffae22)
                end
                last = {left, core, right}
            end
        end
    end
end

local function helmet(raised)
    return function(mesh, far, dye, lining, seam)
        body(mesh, far, dye, lining, seam)
        if raised then flames(mesh, far) else intake(mesh, far, lining) end
        shield(mesh, far, raised)
        for side = -1, 1, 2 do
            local function pivot(x, depth, radius, color)
                mesh:tube({side*x, 2, -15}, {side*(x+depth), 2, -15}, radius, color, radius-1, far and 10 or 20)
            end
            pivot(109, 7, 18, rubber)
            pivot(116, 2, 14, alloy)
            pivot(118, 2, 12, rubber)
            if not far then pivot(120, 1, 4, seam) end
        end
    end
end

return {road = helmet(false), flame = helmet(true)}
