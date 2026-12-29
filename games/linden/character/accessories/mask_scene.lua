local Straps = require("games.linden.character.accessories.mask_straps")
local Scene = {}
local abs, sin, pi = math.abs, math.sin, math.pi
local nickel, brass = 0xc3c7c9, 0xf2bc68

-- A hardened oxblood panel carries two arcs of studs and shorter punched eyelets.
function Scene.studs(p)
    local edge = 0x271e26
    p:sew(0x692f39, edge, function(x, y, z, u, v)
        local ridge = math.max(0, 1-abs(u)*3)
        local cut = (1-v)^3*(14-12*ridge-8*abs(u))
        local bridge = 3*math.max(0, 1-2*v)*math.max(0, 1-1.5*abs(u))
        return x, y-9*ridge*v*v-cut, z-(5+8*ridge)*sin(pi*v)-bridge
    end)
    Straps.harness(p, edge, 4)
    p:scuff(0.59, 0.33, 0.18, 0x98605d)
    p:scuff(-0.27, 0.85, 0.13, 0x83484d)
    p:band(-1, 1, edge, function(u) return 0.41-0.18*u*u, 0.66-0.18*u*u end, 2)
    for sign = -1, 1, 2 do
        for i = 1, 4 do
            local u = sign*(0.1+0.20*i)
            local v = 0.54-0.18*u*u
            if not p.far then p:pin(u, v, 6, 4, 0x797575, 5.5) end
            p:pin(u, v, 5.4, 23-10*abs(u), nickel, 0.8)
            if not p.far then
                p:pin(u, v+0.23, 3.8, 3, brass, 3.3)
                p:pin(u, v+0.23, 2.2, 3.6, edge)
            end
        end
    end
end

-- Offset tape and interlocking metal teeth follow the chin. The slider hangs from one end.
function Scene.zip(p)
    local edge, tape = 0x5c4d48, 0x17171e
    p:sew(0x32313a, edge, function(x, y, z, u, v)
        local slope = 8*(1+u)*(1-v)^2
        return x, y-4*v*u-slope, z-(6+4*u)*sin(pi*v)-slope*0.5
    end)
    p:loops(tape)
    p:scuff(-0.71, 0.39, 0.13, 0x5c5350)
    local function path(u) return 0.52-0.22*u end
    p:band(-0.88, 0.88, tape, function(u) return path(u)-0.081, path(u)+0.081 end, 1.8)
    p:band(-0.88, 0.88, brass, function(u) return path(u)-0.012, path(u)+0.012 end, 2.7)
    if p.far then return end
    for i = -22, 22 do
        local u, sign = i*0.038, i%2 == 0 and 1 or -1
        local v = path(u)
        local tooth = i%7 == 2 and 0xbf8e56 or brass
        p.mesh:tube(p:at(u, v, 3.4), p:at(u, v+0.038*sign, 3.4), 1.16, tooth, 1.3, 5)
    end
    local a = p:at(0.75, path(0.75), 5)
    p.mesh:oval(a[1], a[2], a[3], 6, 8, 5, brass)
    local b = {a[1]+4, a[2]-22, a[3]-3}
    p.mesh:tube(a, b, 2.3, brass, 4.1, 8)
    p.mesh:oval(b[1], b[2], b[3], 4.2, 4.5, 3, brass)
    p.mesh:oval(b[1], b[2], b[3]-2.4, 1.6, 2, 1.3, tape)
end

-- The coloured bars are enamel inlays. Alternate the raised cheeks and the recessed centre.
function Scene.pulse(p)
    local night, violet, mint = 0x211c38, 0x9e63e4, 0x69f2dc
    p:sew(night, 0x5b4689, function(x, y, z, u, v)
        local wing = math.max(0, 1-math.abs(abs(u)-0.63)*4)
        local bevel = 9*(1-v)^3*(1-wing)
        return x*(1+0.055*wing), y+12*wing*v-bevel, z-11*wing-8*sin(pi*v)-0.55*bevel
    end)
    p:loops(violet)
    for _, v in ipairs({0.14, 0.84}) do
        p:band(-1, 1, violet, function(u)
            local y = v-0.1*u*u
            return y, y+0.035
        end, 1.6)
    end
    for i, size in ipairs({1, 3, 5, 3, 1, 4, 7, 5, 2, 3, 6, 3, 1, 2, 4, 2, 1}) do
        local u = (i-9)/10
        local v = 0.53-0.15*u*u
        p:band(u-0.031, u+0.031, size > 4 and 0xf76aaf or mint, function()
            return v-size*0.038, v+size*0.038
        end, 2.6)
    end
end

-- Fine chains are supported by the satin rather than penetrating it in side view.
function Scene.chains(p)
    local satin = 0x243849
    p:sew(satin, 0x886538, function(x, y, z, u, v)
        local drape = v*v*(1-u*u)
        local drop = (1-v)^2*(10+5*sin(pi*u*2)^2)
        return x*(1+0.035*v), y-17*drape-drop, z-21*drape-4*sin(pi*v)-0.65*drop
    end)
    p:loops(0x795b35)
    local steps = p.far and 12 or 24
    for line = 1, 3 do
        local last
        for i = 0, steps do
            local u = 1.84*i/steps-0.92
            local v = 0.19+0.20*line - 0.25*u*u
            local point = p:at(u, v, p.far and 5 or 3.5)
            if last then p.mesh:tube(last, point, 1.25, brass, nil, 5) end
            if not p.far and i%2 == 0 then
                p.mesh:oval(point[1], point[2], point[3], 2.1, 2.1, 2.1, 0xffe6aa, 6)
            end
            last = point
            if line == 3 and i%(steps/6) == 0 then
                local tip = {point[1], point[2]-14-20*(1-abs(u)), point[3]-1}
                p.mesh:tube(point, tip, 0.87, brass, nil, 5)
                p.mesh:oval(tip[1], tip[2], tip[3], 3.5, 6, 3.5, 0x66c9bf, p.far and 5 or 8)
            end
        end
    end
end

return Scene
