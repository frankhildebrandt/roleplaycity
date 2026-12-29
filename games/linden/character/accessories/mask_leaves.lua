local sin, cos, pi = math.sin, math.cos, math.pi
local pine, leaf, reed, gold, amber = 0x103934, 0x187564, 0x49a477, 0xf3bd59, 0xe77837

-- Curve the carved leather around the temples while leaving room over the bridge of the nose.
local function surface(look)
    local female = look.body == 2
    local depth = female and (look.profile == 2 and 145 or 156) or 170
    local width = 1+0.012*math.max(0, 5-look.shape)
    local bridge = 8+1.4*(look.depth-4)+look.bridge-4
    return function(x, y, lift)
        local d = depth-0.0037*x*x-0.00000065*x^4
        d = d+math.max(0, 1-math.abs(x)/23)*(bridge+0.74*math.max(0, -y))
        return {x*width, y, -d-(lift or 0)}
    end
end

-- Sweep the bevels outwards from a genuine almond-shaped opening, joining the halves at x = 0.
local function eye(mesh, far, at, sign)
    local last
    local steps = far and 22 or 48
    for _, row in ipairs({
        {0, -2}, {0, 0, pine}, {0.09, 1, gold}, {0.16, 0, pine}, {0.84, 0.8, leaf},
        {0.93, 1.2, pine}, {1, 0, gold}, {1, -2, pine},
    }) do
        local t, lift, color = unpack(row)
        local line = {}
        for i = 0, steps do
            local a = 2*pi*sign*i/steps
            local c, s = cos(a), sin(a)
            local x = math.max(0, 32+(21+15*t)*c)
            local y = s*((11.8-2.2*c*c)*(1-t)+28*t) + (3+4*t)*c
            line[i+1] = at(sign*x, y, lift)
        end
        if last then mesh:strip(line, last, color) end
        last = line
    end
end

-- Fold each leaf at its central vein. Side veins branch from that ridge and end below the tips.
local function blade(mesh, far, at, x, y, dx, dy, width, lift, dark, light)
    local length = math.sqrt(dx*dx+dy*dy)
    local function point(t, u)
        local crest = sin(pi*t)
        local span = width*u*(0.05+crest^0.8)*(1.12-0.33*t)
        local relief = lift + crest*(4.4-3.4*math.abs(u))+t*t*3
        return at(x+t*dx-dy*span/length, y+t*dy+dx*span/length, relief)
    end
    local left, mid, right = {}, {}, {}
    local steps = far and 4 or 9
    for i = 0, steps do
        left[i+1], mid[i+1], right[i+1] = point(i/steps, 1), point(i/steps, 0), point(i/steps, -1)
    end
    mesh:strip(right, mid, dark)
    mesh:strip(mid, left, light)
    mesh:strip(mid, right, pine)
    mesh:strip(left, mid, pine)
    if far then return end
    for i = 1, steps do mesh:tube(mid[i], mid[i+1], 0.72, gold, 0.57, 4) end
    for _, t in ipairs({0.26, 0.48}) do
        for sign = -1, 1, 2 do mesh:tube(point(t, 0), point(t+0.22, sign*0.79), 0.59, gold, 0.2, 4) end
    end
end

local function ribbon(mesh, at, look, far)
    local w = (look.body == 1 and 79 or 76)+1.8*math.max(0, 5-look.shape)
    local lower, upper = {at(66, -1)}, {at(66, 10)}
    local n = far and 14 or 32
    for i = 0, n do
        local a = (1-2*i/n)*2.02
        local x, z = (w+8*sin(2*a)^2)*sin(a), 101*cos(a)-45
        lower[#lower+1], upper[#upper+1] = {x, 6, z}, {x, 17, z}
    end
    lower[#lower+1], upper[#upper+1] = at(-66, -1), at(-66, 10)
    mesh:strip(lower, upper, pine)
    mesh:strip(upper, lower, pine)
end

return function(mesh, look, far)
    local at = surface(look)
    ribbon(mesh, at, look, far)
    for sign = -1, 1, 2 do
        eye(mesh, far, at, sign)
        blade(mesh, far, at, 40*sign, -16, 13*sign, -31, 8, 2, pine, leaf)
        blade(mesh, far, at, 53*sign, 1, 29*sign, -17, 8, 3, leaf, pine)
        blade(mesh, far, at, 57*sign, 10, 34*sign, 18, 12, 4, leaf, reed)
        blade(mesh, far, at, 38*sign, 16, 24*sign, 33, 11, 6, pine, leaf)
        blade(mesh, far, at, 10*sign, 12, 24*sign, 27, 8, 5, reed, leaf)
        local p = at(58*sign, 6, 8)
        mesh:oval(p[1], p[2], p[3], 5, 6, 4, amber, far and 6 or 12)
    end
    blade(mesh, far, at, 0, 0, 0, 53, 12, 2.5, leaf, reed)
    local p = at(0, 3, 5)
    mesh:oval(0, p[2], p[3], 5, 8, 3, gold, far and 6 or 12)
end
