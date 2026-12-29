local Shops = {}
local abs, sin, pi = math.abs, math.sin, math.pi

-- Three pressed folds narrow into the side bindings. The pale wave runs over the lowest fold.
function Shops.wash(p)
    local teal, edge, foam = 0x238b90, 0x114952, 0xb6f8e6
    p:sew(teal, edge, function(x, y, z, u, v)
        local gather = (1-u*u)*sin(pi*v)
        local fold = math.max(0, sin(6*pi*v)) * gather
        return x, y-3*fold-6*(1-v)^3*u*u, z-2-4*fold-3*gather
    end)
    p:loops(edge)
    for i = 1, 3 do
        local v = (i-0.55)/3
        p:band(-0.88, 0.88, 0x145a63, function(u)
            return v, v+0.026-0.011*u*u
        end)
        if not p.far then
            p:band(-0.84, 0.84, 0x3aa5a7, function(u)
                return v-0.015+0.01*u*u, v
            end)
        end
    end
    p:band(-1, 1, foam, function(u)
        local v = 0.76+0.048*sin(2*pi*u)
        return v, v+0.045
    end, 2)
    if p.far then return end
    for _, bubble in ipairs({{-0.57, 0.58, 5}, {-0.41, 0.49, 3.3}, {-0.62, 0.35, 2.4}}) do
        local u, v, r = unpack(bubble)
        p:pin(u, v, r, 2.2, foam)
        p:pin(u, v, r*0.56, 2.6, teal)
    end
end

-- Piece together a pale selvedge and two scraps with a visible herringbone repair.
function Shops.denim(p)
    local navy, blue, rust, thread = 0x263957, 0x54779a, 0xa9452b, 0xffdda2
    p:sew(navy, 0x162134, function(x, y, z, u, v)
        local dart = math.max(0, 1-4*abs(u))
        return x, y-8*(1-v)^3*sin(pi*u)^2, z-2-3*dart-4*sin(pi*v)
    end)
    p:loops(navy)
    p:band(-1, 0, blue, function(u) return 0.038, 0.965 end, 1.4)
    p:band(0.27, 0.77, rust, function(u) return 0.42-0.19*u, 0.82-0.19*u end, 2)
    p:band(-1, 0, thread, function(u) return 0.69+0.23*u, 0.72+0.23*u end, 2.4)
    if p.far then return end
    for i = 0, 9 do
        local v = 0.06+i*0.087
        p.mesh:tube(p:at(-0.055, v, 2.7), p:at(0.055, v+0.073, 2.7), 0.8, thread, nil, 5)
        p.mesh:tube(p:at(0.055, v, 2.8), p:at(-0.055, v+0.073, 2.8), 0.8, thread, nil, 5)
    end
    for _, v in ipairs({0.44, 0.80}) do
        for i = 0, 4 do
            local u = 0.29+0.10*i
            p.mesh:tube(p:at(u, v-0.19*u, 2.8), p:at(u+0.06, v-0.19*u-0.01, 2.8), 0.74, thread, nil, 5)
        end
    end
end

return Shops
