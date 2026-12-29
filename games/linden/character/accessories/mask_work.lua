local Straps = require("games.linden.character.accessories.mask_straps")
local Work = {}
local abs, sin, cos, pi = math.abs, math.sin, math.cos, math.pi
local rubber, slot = 0x253337, 0x101c22

-- A socket points away from the cheek. Build the barrel, gasket and louvres on one axis.
local function socket(p, u, v, angle)
    local center = p:at(u, v)
    local s, c = sin(angle), cos(angle)
    local function point(z, x, y)
        return {center[1]+z*s+x*c, center[2]+y, center[3]-z*c+x*s}
    end
    local function ring(back, front, radius, color, tip)
        p.mesh:tube(point(back, 0, 0), point(front, 0, 0), radius, color, tip, p.far and 10 or 24)
    end
    local function vent(depth, radius, trim)
        ring(depth-1, depth+1, radius, slot)
        if p.far then return end
        for i = -2, 2 do
            local y = radius*i*0.335
            local x = math.sqrt(radius^2-y*y)
            p.mesh:tube(point(depth+1.4, -x, y), point(depth+1.4, x, y), radius*0.085, trim, nil, 6)
        end
    end
    return ring, vent
end

-- A pressed fibre cup with a rolled edge, nose clip and a small offset valve.
function Work.cup(p)
    local fibre, rim, amber = 0xf2eee0, 0xcac8ba, 0xea9e2f
    p:sew(fibre, rim, function(x, y, z, u, v)
        local bulge = sin(pi*v)*(1-u*u)
        local curve = 9*u*u*math.abs(u)
        return x*(1+0.07*bulge-0.02*u*u), y-curve*(1-2*v), z-27*bulge-3*(1-v)
    end)
    Straps.harness(p, amber, 2.4)
    p:scuff(0.62, 0.71, 0.13, 0xd4cbb4)
    local ring, vent = socket(p, -0.29, 0.55, -0.38)
    ring(-8, 3, 18, rim)
    ring(2, 10, 17, amber, 15)
    vent(10, 11, 0xffcc66)
    if p.far then return end
    p:band(-0.41, 0.41, 0x929996, function() return 0.05, 0.13 end, 2)
    for sign = -1, 1, 2 do
        for _, v in ipairs({0.18, 0.79}) do p:pin(sign*0.94, v, 3, 1.8, 0xb4b6aa) end
    end
end

-- Rubber face seal with two stepped cartridges and a separate central outlet.
function Work.filters(p)
    local casing, lid, band = 0x236270, 0xe9dfbd, 0xd87934
    p:sew(casing, rubber, function(x, y, z, u, v)
        local cheek = sin(pi*v)*(1-abs(u)^3)
        local notch = 12*sin(pi*u)^2*(1-v)^2
        return x*(1+0.045*cheek), y-5*cheek-notch, z-16*cheek-3*(1-u*u)
    end)
    Straps.harness(p, rubber, 5)
    p:scuff(0.16, 0.31, 0.10, 0x4b7981)
    p:scuff(-0.49, 0.84, 0.12, 0x538089)
    for sign = -1, 1, 2 do
        local ring, vent = socket(p, sign*0.60, 0.56, sign*0.72)
        ring(-12, 12, 23, rubber, 26)
        ring(10, 19, 29, casing, 32)
        ring(18, 32, 32, lid)
        ring(31, 39, 32, band)
        ring(38, 43, 32, lid, 29)
        vent(43, 23, lid)
        if not p.far then
            ring(44, 46, 5, casing, 4)
            p:pin(0.94*sign, 0.2, 5, 3, rubber)
        end
    end
    local ring, vent = socket(p, 0, 0.61, 0)
    ring(-6, 6, 20, rubber)
    ring(5, 12, 18, 0x689398, 16)
    vent(12, 12, casing)
end

-- Three folded panels, compressed along two wide welded seams.
function Work.fold(p)
    local paper, seam = 0xb6d9db, 0x749eac
    p:sew(paper, seam, function(x, y, z, u, v)
        local fold = math.min(v*3.5, (1-v)*3.5, 1)
        local ridge = math.max(0, 1-abs(v-0.57)*4.5)
        return x, y-4*v*(1-u*u)-7*abs(u)*(1-v), z-(16*fold+13*ridge)*(1-u*u)
    end)
    p:loops(seam)
    p:band(-1, 1, 0xe0f3eb, function(u) return 0.04, 0.30+0.13*u*u end, 1.5)
    p:band(-1, 1, 0x88afba, function(u) return 0.74-0.12*u*u, 0.96 end, 1.6)
    if p.far then return end
    for i = -9, 9 do
        local u = i/10
        p:pin(u, 0.34+0.13*u*u, 1.15, 1.6, seam)
        p:pin(u, 0.70-0.12*u*u, 1.15, 1.6, seam)
    end
end

-- A sprung wire cage over a dark liner, with the grid recessed behind the edge.
function Work.grid(p)
    local shell, steel = 0x5c664f, 0x99a59c
    p:sew(shell, 0x2d3e31, function(x, y, z, u, v)
        local flare = v*(1-u*u)
        local scoop = (1-v)^3*(7+11*sin(pi*u)^2)
        return x*(1+v*0.08), y-9*flare-scoop, z-14*flare-12*sin(pi*v)-0.58*scoop
    end)
    Straps.harness(p, 0x383e32, 5)
    p:scuff(0.48, 0.22, 0.13, 0x929176)
    p:scuff(-0.85, 0.66, 0.09, 0x838470)
    p:band(-0.74, 0.74, slot, function(u) return 0.20+0.30*u*u, 0.86-0.27*u*u end, 1.6)
    if p.far then return end
    for i = -7, 7 do
        local u = i/10
        local a, b = 0.20+0.30*u*u, 0.86-0.27*u*u
        local left, right = {}, {}
        for j = 0, 9 do
            local v = a+(b-a)*j/9
            left[j+1], right[j+1] = p:at(u-0.009, v, 3), p:at(u+0.009, v, 3)
        end
        p.mesh:strip(left, right, steel)
    end
    for i = 0, 8 do
        p:band(-0.74, 0.74, steel, function(u)
            local v = 0.20+0.30*u*u + i*(0.66-0.57*u*u)/8
            return v-0.007, v+0.007
        end, 3.8)
    end
    for sign = -1, 1, 2 do
        for _, v in ipairs({0.20, 0.8}) do p:pin(0.86*sign, v, 4.5, 2.7, 0xcbac73, 3.7) end
    end
end

return Work
