local Straps = require("games.linden.character.accessories.mask_straps")
local sin, cos, pi = math.sin, math.cos, math.pi
local rubber, slate, lilac, icing, mint = 0x18202d, 0x39435c, 0xc65389, 0xf3ddd4, 0x80e6ce

-- Cant each capsule outwards and tilt its long axis towards the jaw.
local function filter(p, sign)
    local mesh = p.mesh
    local center = p:at(sign*0.64, 0.55)
    local s, c = sin(sign*0.86), cos(0.86)
    local function at(x, y, z)
        x = x-0.18*sign*y
        return {center[1]+x*c+z*s, center[2]+y, center[3]+x*s-z*c}
    end
    mesh:loft({
        {-11, 0, 0}, {-11, 17, 35, rubber}, {6, 25, 43, slate}, {13, 26, 44, rubber},
        {16, 25, 43, lilac}, {19, 25, 42, lilac}, {21, 24, 41, icing}, {23, 21, 38, slate},
        {24, 18, 35, rubber}, {24, 0, 0, rubber},
    }, p.far and 14 or 32, function(x, y, z) return at(x, z, y) end)
    if p.far then return end
    for i = -4, 4 do
        local y = i*7.3
        local w = 18.5*math.sqrt(1-(y/36)^2)
        mesh:tube(at(-w, y, 24.7), at(w, y, 24.7), 1.65, icing, nil, 5)
    end
    for x = -6, 6, 12 do
        mesh:tube(at(x, -33, 25.3), at(x, 33, 25.3), 1.45, slate)
    end
    p:pin(sign*0.93, 0.2, 4, 3.2, mint)
end

-- A soft skirt stays against the face. The central release valve and housings project from it.
return function(p)
    p:sew(slate, rubber, function(x, y, z, u, v)
        local curve = sin(pi*v)*(1-u*u)
        local slope = 11*sin(pi*u)^2*(1-v)^2
        return x*(1+0.07*curve), y-3*curve-slope, z-22*curve-4*(1-u*u)
    end)
    Straps.harness(p, rubber, 6)
    for sign = -1, 1, 2 do filter(p, sign) end
    local a = p:at(0, 0.63)
    local function hub(x, y, z) return {a[1]+x, a[2]+y, a[3]-z} end
    p.mesh:tube(hub(0, 0, -6), hub(0, 0, 8), 20, rubber, 17, p.far and 10 or 24)
    p.mesh:tube(hub(0, 0, 8), hub(0, 0, 11), 16, mint, 15, p.far and 10 or 24)
    if p.far then return end
    p.mesh:tube(hub(0, 0, 11), hub(0, 0, 12), 12, rubber, nil, 24)
    for i = 0, 5 do
        local a = pi*i/3
        p.mesh:tube(hub(0, 0, 13), hub(12*sin(a), 12*cos(a), 13), 1.55, slate)
    end
    p.mesh:tube(hub(0, 0, 12), hub(0, 0, 15), 4, mint, 3, 10)
    p:pin(-0.18, 0.29, 2.8, 1.6, lilac)
    p:pin(-0.11, 0.23, 1.25, 1.5, lilac)
    p:pin(-0.13, 0.34, 1.2, 1.4, mint)
end
