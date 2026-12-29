local Street = {}
local abs, sin, cos, pi = math.abs, math.sin, math.cos, math.pi

-- A well-washed square of cotton with an off-grain repair on one cheek.
function Street.scarf(p)
    local linen, hem, twill = 0xb19166, 0x826042, 0xe2c194
    p:sew(linen, hem, function(x, y, z, u, v)
        local fall = v^2*(1-u*u)
        local fold = sin(6*pi*v + 2*u + 3*u*u) + 0.6*cos(10*pi*v - 3*u)
        local crease = (1-v)^2 * (7+4*sin(5*u))
        return x*(1+0.07*v), y-36*fall-5*u*v-crease, z-27*fall-(3+fold*2.7)*sin(pi*v)-crease*0.5
    end)
    p:wrap(linen, hem)
    p:band(-1, 1, twill, function(u)
        local v = 0.85+0.03*u
        return v, v+0.03
    end)
    if p.far then return end
    p:band(-0.74, -0.46, 0x9c7951, function(u) return 0.42-0.18*u, 0.56-0.18*u end, 2)
    for i = 1, 5 do
        local u = -0.76 + 0.05*i
        p.mesh:tube(p:at(u, 0.40-0.18*u, 2.5), p:at(u+0.024, 0.45-0.18*u, 2.5), 0.65, twill, nil, 4)
    end
end

-- Two dark stretch panels meet at a slightly raised flatlock seam.
function Street.jersey(p)
    local thread = 0x393e46
    p:sew(0x23252b, 0x15161c, function(x, y, z, u, v)
        local dart = math.max(0, 1-abs(u)*4)
        return x, y+5*v*u*u-8*(1-v)^3*sin(pi*u)^2, z-2*dart-2*sin(pi*v)
    end)
    p:loops(0x20212a)
    if p.far then return end
    for _, u in ipairs({-0.025, 0.025}) do
        for i = 1, 14 do
            p.mesh:tube(p:at(u, (i-1)/14, 0.8), p:at(u, (i-0.18)/14, 0.8), 0.63, thread, nil, 4)
        end
    end
end

-- The continuous neck warmer flares over the shirt collar below the perforated mouthpiece.
function Street.courier(p)
    local cloth, rubber, piping = 0x23575a, 0x152931, 0xcadd65
    p:sew(cloth, rubber, function(x, y, z, u, v)
        local fall = v^3
        local cut = 12*(1-v)^3*abs(sin(pi*u))
        return x*(1+0.10*fall), y-(34+24*u*u)*fall-cut, z-5*sin(pi*v)-12*fall-0.55*cut
    end)
    p:wrap(cloth, rubber, true)
    p:scuff(-0.78, 0.45, 0.12, 0x4e7977)
    p:band(-0.58, 0.58, rubber, function(u) return 0.35+0.34*u*u, 0.68-0.38*u*u end, 2)
    for _, v in ipairs({0.77, 0.815}) do
        p:band(-1, 1, piping, function(u) return v-0.17*u*u, v+0.019-0.17*u*u end, 1.8)
    end
    if p.far then return end
    for j = -1, 1 do
        for i = -3+abs(j), 3-abs(j) do
            p:pin(i*0.115, 0.51+0.073*j, 2.35, 3.2, 0x081317, 2.15)
        end
    end
end

-- The bias cut puts the tip off centre. The two tape stripes follow the same fold.
function Street.crew(p)
    local cotton, hem = 0x902f38, 0x532836
    p:sew(cotton, hem, function(x, y, z, u, v)
        local bias = v^2*math.max(0, 1-abs(u-0.17))
        local gather = 4+3*sin(7*pi*v+3*u*u)
        local slant = (11-9*u)*(1-v)^2
        return x+6*bias, y-61*bias-slant, z-32*bias-gather*v-0.6*slant
    end)
    p:wrap(cotton, hem)
    p:scuff(0.49, 0.34, 0.15, 0xb15b54)
    local function tape(start, width, color)
        p:band(-1, 1, color, function(u)
            local v = start + 0.14*u - 0.22*abs(u-0.17)
            return v, v+width
        end, 2)
    end
    tape(0.52, 0.05, 0x263346)
    tape(0.57, 0.032, 0xffdba0)
    tape(0.602, 0.158, 0x263346)
    tape(0.79, 0.054, 0xeebf86)
end

return Street
