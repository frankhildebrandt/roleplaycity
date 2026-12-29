local loft = require("games.linden.character.accessories.hat_loft")
local Shops = {}
local pi, sin, cos = math.pi, math.sin, math.cos

-- A soft, flat cap with a narrow double welt. The two embroidered wings meet over a glowing coal.
function Shops.chef(mesh, far, cloth, shade, seam)
    local brick, orange = 0x9b2d26, 0xffae38
    local function fit(x, y, z, a)
        local gather = 0.013*cos(12*a)*math.max(0, 1-math.abs(y-88)/32)
        local ease = 0.966+0.036*sin(2*a)^2+gather
        return {x*ease, y-z*0.075, z*ease}
    end
    loft(mesh, {
        {36, 71, 92}, {36, 89, 115, shade}, {30, 91, 118, shade}, {32, 93, 120, cloth},
        {37, 93, 120, cloth}, {40, 93, 120, brick}, {66, 93, 120, cloth},
        {68, 94, 121, brick}, {71, 93, 120, brick}, {72, 90, 117, shade},
        {82, 91, 117, cloth}, {109, 88, 112, cloth}, {124, 84, 107, cloth},
        {128, 83, 106, seam}, {131, 80, 104, cloth}, {133, 71, 92, cloth},
        {133, 45, 59, cloth}, {132, 0, 0, cloth},
    }, far, fit)
    if far then return end
    local function crest(x, y)
        local a = math.asin(x/93)
        return fit(x, y, -122*cos(a), a)
    end
    for sign = -1, 1, 2 do
        local a = crest(0, 51)
        for i = 1, 10 do
            local t = i/10
            local b = crest(sign*24*t, 51+9*sin(2.5*t))
            mesh:tube(a, b, 2.4-1.6*t, brick, 2.4-1.6*t, 6)
            a = b
        end
    end
    local coal = crest(0, 45)
    mesh:oval(coal[1], coal[2], coal[3], 4, 3.2, 1.8, orange, 12)
end

-- Roll the brim up at the temples and draw the uninterrupted felt dome as a quarter ellipse.
function Shops.bowler(mesh, far, felt, shade, seam)
    local band, edge, brass = 0x492133, 0x76374a, 0xd7ac61
    local rows = {
        {36, 72, 94}, {36, 88, 115, shade}, {31, 91, 118, shade},
        {30, 119, 146, shade}, {31, 130, 157, shade}, {34, 137, 164, felt},
        {39, 140, 167, felt}, {44, 140, 167, seam}, {45, 138, 165, seam},
        {43, 136, 163, felt}, {38, 134, 161, felt}, {35, 128, 155, felt},
        {34, 117, 144, felt}, {35, 94, 121, felt}, {37, 95, 122, edge},
        {69, 95, 122, band}, {71, 95, 122, edge}, {72, 93, 120, shade},
        {80, 93, 120, felt},
    }
    local steps = far and 7 or 16
    for i = 1, steps-1 do
        local a = i*pi/(2*steps)
        rows[#rows+1] = {80+90*sin(a), 93*cos(a), 120*cos(a), felt}
    end
    rows[#rows+1] = {170, 0, 0, felt}
    mesh:loft(rows, far and 32 or 96, function(x, y, z)
        local curl = math.max(0, math.abs(x)-88)
        return {x, y-z*0.055+0.005*curl*curl, z}
    end)
    if far then return end
    local function at(a, y, lift)
        local z = -(122+lift)*cos(a)
        return {(95+lift)*sin(a), y-z*0.055, z}
    end
    local lo, hi, pin = {}, {}, 0.79
    for i = -10, 10 do
        local a, fold = pin+i*0.034, math.abs(i)/10
        local lift, w = 3+4*sin(fold*pi), 5+7*fold
        lo[i+11], hi[i+11] = at(a, 57-w, lift), at(a, 57+w, lift)
    end
    mesh:strip(lo, hi, edge)
    mesh:tube(at(pin, 57, 1), at(pin, 57, 7), 9, brass, 8, 20)
    mesh:tube(at(pin, 57, 7), at(pin, 57, 8), 6.4, band, nil, 16)
    for i = -1, 1, 2 do
        mesh:tube(at(pin+i*0.031, 54, 8), at(pin-i*0.031, 60, 8.5), 1.1, brass)
    end
end

return Shops
