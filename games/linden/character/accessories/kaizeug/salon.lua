local loft = require("games.linden.character.accessories.hat_loft")
local bill = require("games.linden.character.accessories.hat_bill")
local Salon = {}
local pi, sin, cos, abs, max = math.pi, math.sin, math.cos, math.abs, math.max
local plum, brass, silk = 0x301c30, 0xe9bc70, 0xffedcd

-- Lay both pleated wings along the side of the crown and pinch the folds under a narrow keeper.
local function cockade(mesh, far, y, color, thread)
    for sign = -1, 1, 2 do
        local last
        for i = 0, (far and 3 or 8) do
            local t = i/(far and 3 or 8)
            local z = 36*t*sign
            local line = {}
            for j = -2, 2 do
                local x = 99 - z*z*0.003 + (j%2 == 1 and 4 or 1)*sin(pi*t)
                line[#line+1] = {x, y + j*(3+3.3*t) - z*0.09, z + 2.4*abs(j)*sign*t}
            end
            if last then
                if sign > 0 then mesh:strip(line, last, color) else mesh:strip(last, line, color) end
            end
            last = line
        end
        mesh:tube(last[1], last[#last], 1.4, thread, nil, 5)
    end
    mesh:box(100, y, 0, 12, 21, 12, color)
    mesh:oval(106, y, 0, 2.2, 4.5, 3.2, brass, far and 6 or 10)
end

-- Sweep the brim like a saddle. The slightly concave wall flares again just below the flat lid.
function Salon.top(mesh, far, cloth, shade, seam)
    loft(mesh, {
        {33, 72, 94}, {33, 91, 117, plum}, {31, 123, 151, shade}, {32, 132, 161, shade},
        {35, 134, 163, plum}, {39, 133, 161, seam}, {40, 125, 153, plum}, {39, 94, 120, cloth},
        {42, 94, 120, shade}, {44, 95, 121, brass}, {70, 94, 120, plum}, {72, 94, 120, seam},
        {74, 92, 118, plum}, {108, 91, 116, cloth}, {140, 92, 117, cloth}, {172, 96, 121, cloth},
        {202, 103, 128, cloth}, {207, 103, 128, shade}, {210, 101, 126, seam}, {210, 96, 121, cloth},
        {209, 0, 0, cloth},
    }, far, function(x, y, z)
        local curl = 18*max(0, (abs(x)-92)/42)^2
        return {x, y+curl-z*0.067*max(0, 1-y/170), z}
    end)
    cockade(mesh, far, 56, plum, brass)
end

-- Draw the long centre crease between two full sides, with a bound upturned lip all the way round.
function Salon.homburg(mesh, far, cloth, shade, seam, contrast)
    loft(mesh, {
        {32, 69, 89}, {32, 92, 116, shade}, {31, 125, 150, shade}, {33, 141, 166, shade},
        {42, 151, 174, shade}, {50, 153, 175, plum}, {54, 152, 174, plum}, {55, 149, 171, seam},
        {50, 147, 169, plum}, {40, 140, 163, cloth}, {37, 125, 149, cloth}, {38, 95, 120, cloth},
        {42, 95, 120, plum}, {44, 95, 120, seam}, {70, 93, 118, shade}, {72, 93, 118, plum},
        {74, 91, 116, cloth}, {123, 86, 109, cloth}, {151, 80, 102, cloth}, {161, 72, 93, cloth},
        {167, 58, 76, cloth}, {168, 43, 58, cloth}, {166, 25, 34, cloth}, {163, 0, 0, cloth},
    }, far, function(x, y, z)
        local groove = max(0, 1-(x/41)^2)^2 * max(0, 1-(z/104)^4)
        local turn = 11*max(0, (abs(x)-93)/60)^2
        return {x, y+turn-z*0.072-26*groove*max(0, (y-129)/39), z}
    end)
    cockade(mesh, far, 57, shade, seam)
    if far then return end
    local low, crest, high = {}, {}, {}
    for i = 0, 12 do
        local t = i/12
        local w = 0.3+6*sin(pi*t)^0.8
        local x, y, z = 95-18*t^2, 62+43*t, -7+57*t
        low[i+1], crest[i+1], high[i+1] = {x, y-w, z+w}, {x+2, y, z}, {x, y+w, z-w}
    end
    mesh:strip(low, crest, plum)
    mesh:strip(crest, high, contrast)
    for i = 1, 12 do mesh:tube(crest[i], crest[i+1], 0.85, brass, 0.58, 4) end
end

-- Gather eight individual gores into a covered button. The front overhang rests on a short peak.
function Salon.newsboy(mesh, far, cloth, shade, seam)
    local function gore(x, y, z, a)
        local bag = math.min(1, max(0, (y-46)/17))
        local puff = bag*(1-cos(a*8))*0.036
        local snap = 8*max(0, cos(a))^4*max(0, 1-abs(y-65)/24)
        return {x*(1+puff), y-z*(0.092-0.18*bag)+puff*35-snap, z*(1+puff)-bag*(20-(y-60)*0.27)}
    end
    local rows = loft(mesh, {
        {33, 68, 87}, {33, 90, 117, shade}, {37, 92, 120, shade}, {42, 92, 120, seam},
        {46, 92, 120, cloth}, {56, 103, 130, shade}, {65, 110, 139, cloth}, {81, 114, 139, cloth},
        {98, 109, 128, cloth}, {117, 95, 114, cloth}, {135, 72, 89, cloth}, {145, 44, 55, cloth},
        {150, 21, 25, cloth}, {151, 0, 0, cloth},
    }, far, gore, far and 32 or 80)
    bill(mesh, far, {width = 80, reach = 53, base = 37, rise = -1, drop = 6}, shade, seam, plum, seam)
    mesh:oval(0, 151, 4.6, 9, 5, 9, shade, far and 8 or 14)
    if far then return end
    for i = 0, 7 do
        local a, last = pi*i/4
        for _, row in ipairs(rows) do
            local y, w, d = unpack(row)
            if y >= 46 then
                local p = gore(w*sin(a), y, -d*cos(a), a)
                if last then mesh:tube(last, p, 1.16, seam, nil, 4) end
                last = p
            end
        end
    end
end

-- Put the house's two-door lift above the double braid, with a triangular floor indicator.
function Salon.page(mesh, far, cloth, shade, seam)
    loft(mesh, {
        {35, 69, 92}, {35, 90, 116, plum}, {37, 94, 120, shade}, {41, 95, 121, brass},
        {45, 95, 121, plum}, {47, 95, 121, brass}, {49, 94, 120, shade}, {106, 92, 117, cloth},
        {112, 93, 118, brass}, {114, 93, 118, plum}, {117, 92, 117, seam}, {121, 86, 111, cloth},
        {123, 75, 96, shade}, {131, 53, 70, cloth}, {136, 28, 37, cloth}, {137, 0, 0, cloth},
    }, far, function(x, y, z) return {x, y-z*0.072+x*0.068, z} end)
    mesh:tube({0, 86, -115}, {0, 86, -122}, 19, brass, 18, far and 10 or 24)
    mesh:tube({0, 86, -122}, {0, 86, -123}, 15, plum, nil, far and 10 or 24)
    for sign = -1, 1, 2 do mesh:box(sign*4.4, 83, -124, 6, 13, 2, brass) end
    mesh:triangle({-5, 92, -124}, {0, 98, -124}, {5, 92, -124}, silk)
    if far then return end
    for s = -1, 1, 2 do
        local prev
        for i = 0, 32 do
            local a = 1.54*i/32
            local x, z = s*95*sin(a), -122*cos(a)
            local p = {x, 50+21*(1-cos(a))^2-z*0.072+x*0.068, z}
            if prev then mesh:tube(prev, p, 1.75, brass, nil, 5) end
            prev = p
        end
        mesh:oval(prev[1], prev[2], prev[3], 5, 8, 8, brass)
    end
end

return Salon
