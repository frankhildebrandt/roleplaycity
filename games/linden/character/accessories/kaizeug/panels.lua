local Straps = require("games.linden.character.accessories.mask_straps")
local Panels = {}
local abs, sin, pi = math.abs, math.sin, math.pi
local ink, mint, ember = 0x182338, 0x54ddcd, 0xff8051
local iron, zinc, bone = 0x414157, 0xb9c2ce, 0xffedcd

-- Bend enamel teeth over the jaw, with the longer pair overlapping the opposite row.
local function tooth(p, u, half, upper, long)
    local low, crest, high, root = {}, {}, {}, {}
    local base = (upper and 0.438 or 0.696)-0.25*u*u
    local depth = (upper and 1 or -1)*(long and 0.29 or 0.117)
    local n = p.far and 2 or 5
    for i = 0, n do
        local t = i/n
        local center = u*(1-(long and 0.18 or 0.032)*t)
        local w = half*(1-(long and 0.94 or 0.42)*t^1.4)
        local y = base+depth*t
        local lift = (long and 6 or 3.2)+1.8*sin(pi*t)
        low[i+1] = p:at(center-w, y, lift)
        crest[i+1] = p:at(center, y, lift+3)
        high[i+1] = p:at(center+w, y, lift)
        root[i+1] = p:at(center, y, 0)
    end
    if not upper then low, high = high, low end
    local mesh = p.mesh
    mesh:strip(low, crest, long and bone or zinc)
    mesh:strip(crest, high, long and zinc or 0x70849a)
    mesh:strip(high, root, iron)
    mesh:strip(root, low, iron)
    mesh:strip({root[1], high[1]}, {low[1], crest[1]}, zinc)
    mesh:strip({low[n+1], crest[n+1]}, {root[n+1], high[n+1]}, iron)
end

function Panels.jaw(p)
    p:sew(iron, ink, function(x, y, z, u, v)
        local centre, bend = 1-u*u, sin(pi*v)
        local cheek = sin(pi*u)^2
        return x*(1+0.12*cheek*bend), y-12*cheek*(1-v)^2-10*v*v*centre,
               z-(5+24*bend)*centre-6*cheek
    end)
    Straps.harness(p, ink, 5)
    p:band(-0.74, 0.74, 0x100f19, function(u) return 0.40-0.18*u*u, 0.75-0.32*u*u end, 2)
    for sign = -1, 1, 2 do
        for i = 0, 3 do
            local u = sign*(0.059+0.118*i)
            tooth(p, u, 0.055, false, false)
            tooth(p, u, 0.055, true, i == 3)
        end
        p:pin(sign*0.81, 0.53, 12, 4, ink)
        p:pin(sign*0.81, 0.53, 8, 6, ember, 6.8)
        if not p.far then
            p:pin(sign*0.81, 0.53, 4, 7, ink)
            for _, v in ipairs({0.22, 0.28}) do
                local line = {}
                for i = 0, 7 do
                    local t = i/7
                    line[i+1] = p:at(sign*(0.42+t*0.39), v-0.14*t, 2)
                end
                Straps.bind(p.mesh, line, 1.65, zinc)
            end
        end
    end
end

-- Keep the breathing panel proud of the mouth and fold its visor back into the bridge.
function Panels.wind(p)
    p:sew(0x23586a, ink, function(x, y, z, u, v)
        local bib = v^3*(1-u*u)
        local fold = sin(4*pi*v+3*u*u)*v*v
        local pad = math.max(0, 1-abs(u)*2)*sin(pi*v)
        return x*(1+0.045*v), y-14*bib-5*abs(u)*(1-v), z+6*bib-7*pad-4+2*fold
    end)
    p:wrap(0x23586a, ink, true)
    p:band(-0.56, 0.56, ink, function(u) return 0.33+0.28*u*u, 0.69-0.42*u*u end, 2)
    p:band(-1, 1, mint, function(u)
        local line = 0.82-0.56*u*u
        return line, line+0.029
    end, 2)
    for i = -2, 2 do
        local u = 0.157*i
        local a, b = p:at(u, 0.434+u*u*0.26, 4), p:at(u, 0.62-u*u*0.62, 4)
        p.mesh:tube(a, b, 3.2, 0x48677a, nil, 6)
        if not p.far then p.mesh:tube(p:at(u, 0.46+u*u*0.26, 6), b, 2.4, 0x0d1523) end
    end
    local row, lip, inside = {}, {}, {}
    for i = -6, 6 do
        local u = i/18
        local w = 1-(3*u)^2
        row[#row+1] = p:at(u, 0.15+0.14*(1-w), 2)
        lip[#lip+1] = p:at(u, 0.31+0.043*w, 4+9*w)
        inside[#inside+1] = p:at(u, 0.34+0.04*w, 2)
    end
    p.mesh:strip(lip, row, 0x327789)
    p.mesh:strip(inside, lip, ink)
    if not p.far then Straps.bind(p.mesh, lip, 1.15, mint) end
end

return Panels
