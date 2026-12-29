local bill = require("games.linden.character.accessories.hat_bill")
local loft = require("games.linden.character.accessories.hat_loft")
local Peaks = {}
local cos, sin, pi = math.cos, math.sin, math.pi
local ink, brass, sand, foam = 0x162632, 0xd9a254, 0xffdf96, 0xe7fff1

-- The two cords cross alternately in front of the cap band.
local function braid(mesh, far)
    local steps = far and 12 or 56
    for strand = 1, far and 1 or 2 do
        local last
        for i = 0, steps do
            local a = 1.33*(2*i/steps-1)
            local turn = pi*(strand+18*i/steps)
            local lift = far and 0 or 1.8*sin(turn)
            local x, z = (97+lift)*sin(a), -(122+lift)*cos(a)
            local point = {x, 59-4*cos(a)+(far and 0 or 1.8*cos(turn)), z}
            if last then mesh:tube(last, point, far and 3.2 or 1.95, strand == 1 and brass or sand, nil, 4) end
            if strand == 1 and (i == 0 or i == steps) then
                mesh:oval(x, point[2], z, 5, 8, 8, brass, far and 6 or 10)
            end
            last = point
        end
    end
end

-- A signal gate over two tide marks, struck into an octagonal brass plate.
local function seal(mesh, far)
    mesh:loft({
        {-6, 20, 19}, {6, 21, 20, brass}, {8, 19, 18, sand},
        {8, 16, 15, brass}, {7, 15, 14, ink}, {7, 0, 0, ink},
    }, 8, function(x, y, z) return {x, 96+z, -127-y-0.18*z} end)
    if far then return end
    local function stamp(x, y, dx, dy)
        mesh:tube({x, 96+y, -135-0.18*y}, {dx, 96+dy, -135-0.18*dy}, 1.45, sand, nil, 5)
    end
    stamp(-8, -1, 0, 9)
    stamp(0, 9, 8, -1)
    stamp(-9, -4, 9, -4)
    stamp(-5, -8, 5, -8)
end

function Peaks.control(mesh, far, cloth, shade, seam)
    loft(mesh, {
        {36, 72, 92}, {34, 91, 116, ink}, {36, 94, 119, ink}, {39, 94, 119, seam},
        {63, 94, 119, ink}, {66, 94, 119, brass}, {68, 96, 120, shade}, {78, 101, 125, cloth},
        {116, 105, 129, cloth}, {120, 106, 130, seam}, {123, 105, 129, seam},
        {126, 101, 125, cloth}, {128, 79, 98, cloth}, {130, 45, 54, cloth}, {131, 0, 0, cloth},
    }, far, function(x, y, z)
        local rise = math.max(0, y-65)/65
        return {x, y-z*(0.081+0.08*rise), z-rise*8}
    end, far and 24 or 56)
    bill(mesh, far, {width = 86, reach = 54, base = 37, slope = 0.081, rise = -3, drop = 4},
         0x192029, brass, 0x0d1520, 0x404550)
    braid(mesh, far)
    seal(mesh, far)
end

-- Roll the sweatband into the peak at the temples. The elastic narrows towards the rear slide.
function Peaks.surf(mesh, far, cloth, shade, seam)
    local function band(x, y, z, a)
        local front = math.max(0, math.min(1, 0.45+1.6*cos(a)))
        return {x*0.973, 32-0.095*z+(y-32)*(0.49+0.51*front), z-10*math.max(0, -cos(a))^2}
    end
    mesh:loft({
        {32, 80, 104}, {32, 94, 121, ink}, {35, 95, 122, ink}, {38, 95, 122, foam},
        {46, 94, 121, shade}, {71, 92, 116, cloth}, {74, 91, 115, seam},
        {74, 87, 111, foam}, {71, 84, 108, ink}, {32, 80, 104, ink},
    }, far and 28 or 64, band)
    bill(mesh, far, {width = 92, reach = 84, base = 37, rise = 3, drop = 13, square = 0.34},
         cloth, foam, ink, shade)
    mesh:box(0, 31, 110, 29, 21, 6, ink)
    mesh:box(0, 31, 114, 15, 16, 3, shade)
    mesh:oval(28, 73, -113, 9, 9, 4, 0xff8a4d, far and 6 or 12)
    if far then return end
    for wave = 1, 2 do
        local low, high = {}, {}
        for i = 1, 21 do
            local t = (i-1)/20
            local a = 0.02+0.52*t
            local h = 42+5*wave+2.2*sin(3*pi*t)
            low[i] = band(96*sin(a), h, -122*cos(a), a)
            high[i] = band(96*sin(a), h+2.8, -122*cos(a), a)
        end
        mesh:strip(low, high, wave == 1 and ink or foam)
    end
    for sign = -1, 1, 2 do
        for i = 0, 2 do
            local a = sign*(1.17+0.073*i)
            mesh:tube(band(96*sin(a), 43, -123*cos(a), a),
                      band(94*sin(a+0.08*sign), 67, -119*cos(a+0.08*sign), a), 1.75, ink)
        end
    end
end

return Peaks
