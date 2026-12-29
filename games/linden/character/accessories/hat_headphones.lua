local sin, cos, pi = math.sin, math.cos, math.pi
local rubber, nap, steel, aqua, copper = 0x141b27, 0x303641, 0xa2bac3, 0x7ce1d2, 0xeb8557

-- Two sprung bows meet above the slider. A softer pad lines the underside of each bow.
local function bow(mesh, far, side, dye)
    local section = {
        {4, 5}, {4, -5, dye}, {2, -7, dye}, {-1, -7, rubber}, {-6, -7, nap},
        {-9, -4, nap}, {-9, 4, nap}, {-6, 7, nap}, {-1, 7, nap}, {2, 7, rubber}, {4, 5, dye},
    }
    if far then section = {{4, 7}, {4, -7, dye}, {-8, -7, nap}, {-8, 7, nap}, {4, 7, dye}} end
    local steps = far and 14 or 36
    local last
    for i = 0, steps do
        local a = pi*(i/steps-0.5)
        local row = {}
        for j, vertex in ipairs(section) do
            local r, z, color = unpack(vertex)
            row[j] = {(99+r)*sin(a), 23+(102+r)*cos(a), side*(8+13*cos(a))+z}
            if last and j > 1 then
                mesh:strip({last[j-1], last[j]}, {row[j-1], row[j]}, color)
            end
        end
        last = row
    end
end

-- Sweep from the inner opening out across the earpad, bezel and recessed speaker cover.
local function cup(mesh, far, sign, dye, seam)
    local profile = {
        {94, 0, 0}, {93, 30, 25, rubber}, {84, 35, 29, nap}, {81, 41, 34, nap},
        {82, 47, 39, nap}, {86, 50, 42, nap}, {93, 51, 43, nap}, {97, 49, 41, rubber},
        {99, 46, 39, rubber}, {101, 48, 41, seam}, {106, 49, 41, dye}, {111, 48, 40, dye},
        {118, 42, 35, dye}, {122, 34, 29, dye}, {123, 32, 27, aqua}, {123, 29, 24, rubber},
        {121, 26, 22, rubber}, {123, 0, 0, nap},
    }
    if far then
        profile = {{94, 0, 0}, {81, 44, 37, rubber}, {87, 51, 43, nap}, {98, 47, 39, rubber},
                   {108, 48, 40, dye}, {120, 35, 29, dye}, {122, 29, 24, aqua}, {122, 0, 0, nap}}
    end
    mesh:loft(profile, far and 14 or 32, function(x, y, z)
        return {sign*y, -22-sign*x, z+0.11*sign*x}
    end)
    mesh:box(102*sign, 30, 0, 14, 21, 33, rubber)
    mesh:box(110*sign, 34, 0, 3, 4, 25, copper)
    for side = -1, 1, 2 do
        local joint = {sign*108, -12, side*39}
        mesh:tube({sign*105, 26, side*10}, {sign*108, 12, side*32}, 4, steel, 3.2)
        mesh:tube({sign*108, 12, side*32}, joint, 3.2, steel)
        mesh:tube({sign*104, -12, side*39}, {sign*114, -12, side*39}, 6, rubber, 5, 10)
    end
    if far then return end
    for i, amplitude in ipairs({5, 11, 17, 7, 12}) do
        local z = (i-3)*6
        mesh:tube({124*sign, -22-amplitude, z}, {124*sign, -22+amplitude, z}, 1.65,
                  i == 3 and copper or aqua)
    end
    local last
    for i = 0, 15 do
        local t = i/15
        local p = {sign*(98+sin(pi*t)*9), 13+41*t, 35+18*sin(pi*t)-20*t}
        if last then mesh:tube(last, p, 1.6, rubber, nil, 4) end
        last = p
    end
end

return function(mesh, far, dye, shade, seam)
    for sign = -1, 1, 2 do
        bow(mesh, far, sign, dye)
        cup(mesh, far, sign, dye, seam)
    end
end
