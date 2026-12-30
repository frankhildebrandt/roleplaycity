local bill = require("games.linden.character.accessories.hat_bill")
local trim = require("games.linden.character.accessories.hat_trim")
local sin, cos, pi = math.sin, math.cos, math.pi
local abs, max, sqrt = math.abs, math.max, math.sqrt

-- Sample the same curved panels for the crown, eyelets and embroidery.
local function surface(cut, far)
    local sign = cut.reverse and -1 or 1
    return function(angle, t, offset)
        local h = sin(max(0, t)*pi/2)
        if cut.strap then
            local arch = sqrt(max(0, 1-((pi-abs(angle))/0.42)^2))
            h = h + 36*arch*(1-h)^2/(cut.height-34)
        end
        local front = max(0, cos(angle))
        local fullness = cut.fullness + (cut.buckram or 0)*front*front
        local r = sqrt(1-h*h)*(1 + fullness*h*h)
        if cut.cord and not far then r = r*(1 + 0.008*cos(36*angle)) end
        if t < 0 then r = r*(t == -1 and 0.98 or 0.77) end
        local x = sign*(cut.radius*r + (offset or 0))*sin(angle)
        local z = -sign*(118*r + (offset or 0))*cos(angle)
        local y = (t < 0 and 30 or 34) + (cut.height-34)*h - 0.095*z
        return {x, y + (offset or 0)*h, z}
    end
end

-- Divide the surface at the seams. The front of a five-panel cap has no central stitch.
local function panels(cut, far, cloth, seam, accent)
    local width = far and 5 or cut.cord and 24 or 12
    local columns = {}
    local function add(angle, color)
        columns[#columns+1] = {angle, color}
    end
    for i = -3*width, 3*width do
        local a = i*pi/(3*width)
        local face = i > -width and i <= width
        local color = cut.trucker and face and accent or cloth
        local join = i%width == 0 and not (i == 0 and cut.five)
        if not far and join then
            local stripe = cut.sport and abs(i) == width
            local half = stripe and 0.055 or 0.011
            if i > -3*width then add(a-half, color) end
            if i < 3*width then add(a+half, stripe and accent or seam) end
        else
            add(a, color)
        end
    end
    if not far then add(columns[1][1], seam) end
    return columns
end

-- Two inner rows turn the hem under. All panels share one pole above the last full ring.
local function crown(mesh, cut, far, at, cloth, shade, seam, accent)
    local columns = panels(cut, far, cloth, seam, accent)
    local steps = far and 7 or 15
    local previous
    local pole = {0, cut.height, 0}
    for j = -2, steps do
        local row, t = {}, j < 0 and j or j/steps
        for i, column in ipairs(columns) do
            local a, color = unpack(column)
            if cut.sport then a = a + 0.45*sin(a)*max(0, t) end
            row[i] = j == steps and pole or at(a, t)
            if previous and i > 1 then
                if j == -1 then color = shade end
                if j == 0 then color = seam end
                if j < steps then mesh:triangle(previous[i-1], row[i-1], row[i], color) end
                mesh:triangle(previous[i-1], row[i], previous[i], color)
            end
        end
        previous = row
    end
end

local function cap(cut)
    return function(mesh, far, cloth, shade, seam, accent)
        local at = surface(cut, far)
        crown(mesh, cut, far, at, cloth, shade, seam, accent)
        bill(mesh, far, cut, cloth, cut.sport and accent or cloth, shade, seam)
        if cut.strap then trim.strap(mesh, cut.reverse, far, cloth, shade) end
        if far then return end
        if not cut.five and not cut.sport then
            mesh:oval(0, cut.height, 0, 8, 4, 8, cloth, 16)
            trim.eyelets(mesh, at, seam, shade)
        end
        if cut.trucker then trim.net(mesh, at, shade) end
        if cut.wave then trim.wave(mesh, at, accent) end
        if cut.camp then trim.yoke(mesh, at, shade, seam) end
    end
end

return {
    studio = cap({radius = 96, height = 145, fullness = 0.26, buckram = 0.13, strap = true, wave = true,
                  width = 87, reach = 76, rise = -3, drop = 4, square = 0.38}),
    hood = cap({radius = 90, height = 131, fullness = 0.18,
                width = 79, reach = 95, base = 22, rise = -15, drop = 9}),
    classic = cap({radius = 92, height = 141, fullness = 0.21, buckram = 0.08,
                   width = 81, reach = 73, base = 40, rise = -6, drop = 14}),
    dad = cap({radius = 93, height = 134, fullness = 0.22, strap = true, wave = true,
               width = 78, reach = 68, base = 38, rise = -7, drop = 11}),
    snap = cap({radius = 94, height = 152, fullness = 0.34, buckram = 0.12, strap = true,
                width = 88, reach = 77, rise = -3, drop = 2, square = 0.45}),
    trucker = cap({radius = 92, height = 157, fullness = 0.22, buckram = 0.24, five = true,
                   width = 83, reach = 70, base = 39, rise = -6, drop = 10, strap = true, trucker = true}),
    sport = cap({radius = 91, height = 136, fullness = 0.26, sport = true,
                 width = 79, reach = 81, base = 41, rise = -7, drop = 14}),
    camp = cap({radius = 94, height = 138, fullness = 0.35, five = true, camp = true,
                width = 85, reach = 60, rise = -3, drop = 3, square = 0.4}),
    cord = cap({radius = 95, height = 146, fullness = 0.29, cord = true,
                width = 82, reach = 64, base = 38, rise = -6, drop = 9}),
    reverse = cap({radius = 92, height = 144, fullness = 0.25, strap = true, reverse = true,
                   width = 80, reach = 72, base = 39, rise = -6, drop = 10, slope = -0.095}),
}
