local Brims = {}
local sin, cos, abs, max = math.sin, math.cos, math.abs, math.max
local ink, brass, tape = 0x222c36, 0xd8a961, 0xffe6ad
local straw, reed, braid = 0xe7be77, 0xb48852, 0xf6d894

local function eyelets(mesh, x, y)
    for side = -1, 1, 2 do
        for z = -13, 13, 26 do
            mesh:tube({(x-5)*side, y, z}, {x*side, y, z}, 6, brass, nil, 12)
            mesh:tube({x*side, y, z}, {(x+1)*side, y, z}, 3.5, ink, nil, 10)
        end
    end
end

-- Turn the front up and extend the rain flap behind the neck.
function Brims.oilskin(mesh, far, cloth, shade, seam)
    mesh:loft({
        {31, 68, 87}, {31, 94, 120, shade}, {21, 119, 152, shade}, {25, 143, 181, shade},
        {29, 144, 182, ink}, {29, 139, 176, ink}, {25, 119, 152, cloth}, {37, 95, 121, cloth},
        {41, 94, 120, seam}, {47, 93, 119, tape}, {72, 92, 116, cloth}, {95, 84, 105, cloth},
        {116, 72, 90, cloth}, {132, 53, 65, cloth}, {140, 27, 32, cloth}, {142, 0, 0, cloth},
    }, far and 24 or 48, function(x, y, z, angle)
        local flap = max(0, math.sqrt((x/94)^2 + (z/120)^2) - 1) * 1.9
        return {x, y - z*0.09 + flap*(51*cos(angle) - 25), z + 24*flap}
    end)
    if not far then eyelets(mesh, 94, 61) end
end

-- A soft, stitched rim slopes down on all sides of the straight canvas crown.
function Brims.bucket(mesh, far, cloth, shade, seam)
    mesh:loft({
        {30, 67, 87}, {30, 91, 116, shade}, {4, 125, 150, shade}, {6, 129, 154, shade},
        {10, 128, 153, seam}, {15, 122, 147, cloth}, {16, 121, 146, seam},
        {22, 113, 138, cloth}, {23, 112, 137, seam}, {36, 95, 120, cloth}, {39, 95, 120, shade},
        {53, 94, 119, cloth}, {55, 94, 119, seam}, {124, 81, 103, cloth}, {130, 80, 102, seam},
        {134, 73, 95, cloth}, {132, 0, 0, cloth},
    }, far and 20 or 40, function(x, y, z, angle)
        local wave = max(0, 34-y) * (0.14*sin(5*angle) + 0.56*max(0, cos(angle)))
        return {x, y - z*0.105 + wave, z}
    end)
    if not far then eyelets(mesh, 91, 78) end
end

-- The two loops open along the band on the wearer's right.
local function bow(mesh, color, seam)
    for side = -1, 1, 2 do
        mesh:loft({
            {0, 0, 0}, {5, 6, 9, color}, {27, 10, 18, color},
            {31, 10, 17, seam}, {33, 7, 14, color}, {33, 0, 0, color},
        }, 12, function(x, y, z)
            return {97+x, 60-z*side, y*side}
        end)
    end
    mesh:box(100, 60, 0, 16, 23, 13, seam)
end

function Brims.sun(mesh, far, ribbon, shade, seam)
    mesh:loft({
        {31, 68, 90}, {31, 93, 118, reed}, {28, 148, 166, straw}, {23, 205, 218, straw},
        {22, 212, 225, shade}, {27, 213, 226, ribbon}, {28, 205, 218, ribbon},
        {29, 192, 206, straw}, {30, 188, 202, braid}, {32, 167, 182, straw}, {33, 163, 178, braid},
        {36, 94, 119, straw}, {41, 94, 119, reed}, {44, 94, 119, seam}, {73, 92, 116, ribbon},
        {76, 91, 115, seam}, {87, 88, 110, straw}, {90, 87, 109, braid}, {108, 78, 98, straw},
        {111, 76, 96, braid}, {130, 57, 72, straw}, {141, 33, 43, straw}, {145, 0, 0, braid},
    }, far and 24 or 56, function(x, y, z, angle)
        local width = max(0, math.sqrt(x*x + z*z) - 118) / 100
        return {x, y - z*0.05 + width*(15*sin(3*angle + 0.6) + 10*sin(2*angle)), z}
    end)
    if not far then bow(mesh, ribbon, seam) end
end

-- Roll the sidewalls of the brim almost upright and hollow the centre of the crown.
function Brims.western(mesh, far, felt, shade, seam)
    local leather = 0x553326
    mesh:loft({
        {31, 67, 88}, {31, 98, 122, shade}, {29, 132, 155, shade}, {28, 159, 181, shade},
        {29, 178, 200, shade}, {35, 179, 201, seam}, {36, 174, 196, seam}, {35, 159, 181, felt},
        {36, 132, 155, felt}, {38, 98, 122, felt}, {43, 97, 121, felt}, {46, 97, 121, brass},
        {66, 96, 120, leather}, {69, 96, 120, brass}, {112, 88, 110, felt}, {162, 77, 98, felt},
        {174, 70, 90, felt}, {179, 53, 75, felt}, {173, 36, 58, felt}, {162, 0, 0, shade},
    }, far and 24 or 48, function(x, y, z)
        local curl = max(0, (abs(x)-98)/81)
        local dent = max(0, (y-100)/79) * max(0, 1-(x/51)^2)
        local rise = 75*curl^2 - 18*dent - 16*(z/200)^4
        return {x*(1-0.085*curl^3), y + rise - z*0.055, z}
    end)
    if far then return end
    for i = 0, 15 do
        local angle = math.pi*i/8
        local z = -121*cos(angle)
        mesh:oval(97*sin(angle), 56-z*0.055-16*(z/200)^4, z, 4, 5, 4, brass, 6)
    end
end

function Brims.cloche(mesh, far, felt, shade, seam)
    mesh:loft({
        {31, 68, 87}, {31, 91, 116, shade}, {7, 107, 129, shade}, {2, 118, 135, shade},
        {7, 119, 136, seam}, {14, 109, 130, felt}, {41, 96, 120, felt},
        {44, 96, 120, brass}, {66, 92, 116, shade}, {69, 91, 115, brass},
        {98, 86, 108, felt}, {119, 76, 95, felt}, {137, 61, 76, felt},
        {151, 40, 50, felt}, {156, 0, 0, felt},
    }, far and 24 or 48, function(x, y, z)
        local turn = max(0, 34-y)/32
        local side = 0.25*x*math.min(1, max(0, 1+z/100))
        return {x, y - z*0.105 + turn*(side - 0.18*z), z}
    end)
    mesh:oval(93, 55, -14, 8, 21, 21, shade, far and 8 or 16)
    mesh:oval(99, 55, -14, 5, 13, 13, brass, far and 6 or 12)
    if not far then mesh:oval(103, 55, -14, 4, 9, 9, felt) end
end

function Brims.boater(mesh, far, ribbon, shade)
    mesh:loft({
        {31, 67, 89}, {31, 159, 178, reed}, {33, 163, 182, braid}, {39, 163, 182, reed},
        {42, 159, 178, braid}, {42, 97, 120, straw}, {48, 97, 120, reed}, {51, 97, 120, shade},
        {65, 97, 120, ribbon}, {70, 97, 120, tape}, {84, 97, 120, ribbon}, {87, 97, 120, shade},
        {112, 95, 118, straw}, {115, 95, 118, braid}, {130, 94, 117, straw},
        {135, 91, 114, braid}, {135, 83, 106, reed}, {135, 0, 0, straw},
    }, far and 24 or 48)
end

return Brims
