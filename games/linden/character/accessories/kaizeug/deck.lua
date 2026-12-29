local loft = require("games.linden.character.accessories.hat_loft")
local chin = require("games.linden.character.accessories.kaizeug.chin")
local Deck = {}
local pi, sin, cos, abs, max = math.pi, math.sin, math.cos, math.abs, math.max
local ink, rust, chalk = 0x12354a, 0xff8137, 0xfff0d7

-- Press three strengthening ribs into the crown above a flared gutter and clip sockets.
function Deck.hardhat(mesh, far, dye, shade, seam)
    local function shell(x, y, z)
        local d = max(0, 1-abs(x)/13) + 0.74*max(0, 1-abs(abs(x)-33)/9)
        local rib = d*math.min(11, max(0, y-75)*0.27)
        local bill = max(0, -z-128)*0.42
        return {x, y-z*0.072+rib, z-bill}
    end
    loft(mesh, {
        {34, 74, 91}, {34, 97, 122, ink}, {29, 128, 150, shade}, {28, 132, 155, shade},
        {33, 133, 156, dye}, {35, 132, 155, seam}, {34, 124, 147, dye}, {40, 105, 129, dye},
        {43, 105, 129, shade}, {48, 104, 128, seam}, {56, 103, 127, dye}, {64, 102, 126, chalk},
        {84, 99, 123, dye}, {108, 91, 114, dye}, {128, 79, 99, dye}, {141, 63, 81, dye},
        {149, 43, 55, dye}, {152, 21, 28, dye}, {153, 0, 0, dye},
    }, far, shell, far and 32 or 88)
    for sign = -1, 1, 2 do
        mesh:box(104*sign, 59, -1, 12, 35, 39, dye)
        mesh:box(111*sign, 73, -1, 5, 6, 42, shade)
        mesh:box(105*sign, 77, -1, 6, 1.8, 28, ink)
        if not far then
            for z = -12, 12, 8 do mesh:box(110*sign, 56, z, 4, 22, 3.4, seam) end
        end
    end
    mesh:box(0, 91, -124, 46, 26, 4, ink)
    mesh:box(0, 97, -127, 34, 3.5, 3, chalk)
    mesh:box(-9, 90, -127, 3.5, 13, 3, chalk)
    mesh:tube({9, 96, -127}, {9, 88, -127}, 1.6, rust)
    mesh:box(9, 86, -127, 9, 6, 3, rust)
end

-- Turn a stiff canvas band back on itself, keeping the inside visible above the seam.
function Deck.sailor(mesh, far, cloth, shade, seam)
    local function roll(x, y, z, a)
        local wave = max(0, 1-abs(y-96)/58)*sin(3*a+0.5)
        return {x*(1+0.024*wave), y-z*0.096+5*wave, z*(1+0.028*wave)}
    end
    local rows = loft(mesh, {
        {32, 71, 92}, {32, 90, 116, shade}, {34, 94, 120, seam}, {39, 96, 122, cloth},
        {41, 96, 122, shade}, {48, 99, 125, cloth}, {49, 99, 125, seam}, {69, 107, 133, cloth},
        {70, 107, 133, seam}, {86, 113, 139, cloth}, {88, 114, 140, shade}, {92, 115, 141, cloth},
        {95, 114, 140, seam}, {95, 110, 136, shade}, {50, 92, 118, shade}, {66, 89, 115, cloth},
        {94, 81, 103, cloth}, {115, 67, 87, cloth}, {132, 45, 59, cloth}, {140, 23, 30, cloth},
        {142, 0, 0, cloth},
    }, far, roll)
    if far then return end
    for i = 0, 5 do
        local a, last = (i+0.5)*pi/3
        for j = #rows, 1, -1 do
            local y, w, d = unpack(rows[j])
            if y < 66 then break end
            local p = roll(w*sin(a), y, -d*cos(a), a)
            if last then mesh:tube(last, p, 0.96, shade, nil, 4) end
            last = p
        end
    end
end

-- Lower the cap only at the ears and the nape, leaving the foreground clear of the tallest frames.
function Deck.polo(mesh, far, cloth, shade, seam, contrast, look)
    local function skull(x, y, z, a)
        local flap = 34*max(0, -cos(a)) + 89*abs(sin(a))^12 - 22*max(0, cos(a))
        local round = 1+0.053*sin(2*a)^2
        return {x*round, y-flap*max(0, (122-y)/89)^2, z*round}
    end
    local rows = loft(mesh, {
        {36, 85, 104}, {33, 89, 116, shade}, {37, 91, 118, contrast}, {40, 91, 118, seam},
        {55, 90, 117, cloth}, {73, 88, 114, cloth}, {92, 82, 106, cloth}, {109, 72, 94, cloth},
        {125, 53, 70, cloth}, {133, 33, 45, cloth}, {137, 13, 18, cloth}, {137, 0, 0, cloth},
    }, far, skull)
    chin(mesh, look, far, true, contrast)
    for sign = -1, 1, 2 do
        local function guard(x, y, z, radius, length, color)
            mesh:tube({x*sign, y, z}, {(x+length)*sign, y, z}, radius, color, radius*0.90, far and 10 or 24)
        end
        guard(82, -19, 0, 36, 10, shade)
        guard(92, -19, 0, 33, 8, contrast)
        guard(100, -19, 0, 26, 4, cloth)
        if not far then
            for i = 0, 6 do
                local a, r = pi*i/3, i == 6 and 0 or 14
                mesh:tube({103*sign, -19+r*sin(a), r*cos(a)}, {105*sign, -19+r*sin(a), r*cos(a)}, 4, ink)
            end
            local line = {}
            for _, row in ipairs(rows) do
                local y, w, d = unpack(row)
                local a = sign*0.87
                local p = skull(w*sin(a), y, -d*cos(a), a)
                if line[1] then mesh:tube(line, p, 1.4, contrast, nil, 5) end
                line = p
            end
        end
        mesh:tube({90*sign, 58, 15*sign}, {90*sign, 58, -13*sign}, 3, contrast)
        mesh:tube({90*sign, 58, -13*sign}, {91*sign, 25, 4*sign}, 3, contrast)
    end
end

-- Pin one wing to the crown. The opposite side stays flat and shades the riverbank.
function Deck.bush(mesh, far, felt, shade, seam)
    local function fold(x, y, z)
        local wing = max(0, (x-92)/90)
        local curl = max(0, (-x-94)/88)
        local dent = max(0, 1-(x/52)^2)*max(0, (y-100)/65)
        return {x-79*wing^1.64, y-z*0.075+84*wing^1.37-12*curl^2-17*dent, z}
    end
    loft(mesh, {
        {35, 70, 96}, {35, 93, 119, shade}, {34, 117, 143, shade}, {33, 139, 165, shade},
        {31, 166, 192, shade}, {29, 181, 207, shade}, {33, 182, 208, seam}, {36, 178, 204, seam},
        {37, 167, 193, felt}, {39, 139, 165, felt}, {40, 117, 143, felt}, {41, 96, 122, felt},
        {44, 97, 123, shade}, {54, 96, 122, 0x694534}, {56, 96, 122, rust},
        {65, 95, 121, 0x694534}, {68, 93, 119, shade}, {112, 90, 115, felt},
        {144, 82, 107, felt}, {156, 74, 97, felt}, {160, 57, 78, felt}, {162, 0, 0, felt},
    }, far, fold)
    mesh:tube({86, 105, 0}, {115, 105, 0}, 6, 0x694534, 8, 10)
    mesh:tube({115, 105, 0}, {119, 105, 0}, 8.5, 0xe7be77, 7, 12)
    if far then return end
    for z = -20, 20, 40 do
        mesh:tube({-86, 88, z}, {-94, 88, z}, 6, 0xd7b379, 5.2, 12)
        mesh:tube({-94, 88, z}, {-95, 88, z}, 3.3, ink, nil, 10)
    end
end

return Deck
