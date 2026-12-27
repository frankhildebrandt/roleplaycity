local Props = require("games.linden.scenery.props")
local oak, walnut, brass = 0xc98d52, 0x684538, 0xd3994e

local function shelves(g, x, index)
    g:box(x, 1.65, -10.53, 8.5, 3.26, 0.53, walnut)
    g:box(x, 1.65, -10.22, 8.17, 3.06, 0.09, 0x412f2e)
    for row = 1, 4 do
        local y = 0.56 + row * 0.56
        g:box(x, y, -10.1, 8.32, 0.08, 0.49, oak)
        if index == 2 then
            for i = 1, 12 do
                local px = x - 3.6 + (i - 1) * 0.65
                local height = 0.23 + 0.055 * ((i + row) % 4)
                g:tube(px, y + 0.04, -10.06, px, y + height, -10.06, 0.12, 0.12, 8,
                       ({0xb26c43, 0xe9d5a5, 0x6a8f80})[(i + row) % 3 + 1])
                g:box(px, y + height + 0.009, -10.06, 0.21, 0.04, 0.2, 0x4c3b32)
            end
        else
            local colors = {0xda8648, 0x7d9ca5, 0xe0c582, 0xab5644, 0x4b7863}
            for i = 1, 36 do
                local height = 0.25 + 0.04 * ((i + row) % 6)
                g:box(x - 4.12 + i * 0.22, y + height / 2 + 0.04, -10.02, 0.195, height, 0.25,
                      colors[(i * 3 + row) % 5 + 1])
            end
        end
    end
    for i = -2, 2 do g:box(x + i * 2.06, 1.85, -9.98, 0.09, 2.65, 0.38, walnut) end
end

local function counter(g, x, index)
    g:box(x, 0.52, -7.65, 6.24, 1.04, 0.98, walnut)
    for i = -17, 17 do g:box(x + i * 0.175, 0.52, -7.14, 0.14, 0.92, 0.06, 0xb8764b) end
    g:box(x, 1.07, -7.65, 6.48, 0.12, 1.15, 0xf3d6a5)
    g:box(x - 1.95, 1.29, -7.65, 0.44, 0.32, 0.25, 0x303134)
    g:box(x - 1.95, 1.29, -7.51, 0.36, 0.23, 0.04, 0x0173c0ad)
    if index == 2 then
        g:box(x + 1.6, 1.39, -7.87, 1.66, 0.53, 0.65, 0x9c4940)
        g:box(x + 1.6, 1.61, -7.57, 1.68, 0.18, 0.35, 0xdedbc8)
        g:box(x + 1.6, 1.15, -7.45, 1.66, 0.06, 0.41, 0x3f4540)
        for i = 1, 4 do
            local px = x + 0.78 + 0.32 * i
            g:tube(px, 1.19, -7.42, px, 1.34, -7.42, 0.07, 0.1, 8, 0xf6ecd5)
            g:tube(px, 1.43, -7.44, px, 1.53, -7.44, 0.035, 0.035, 6, 0x494142)
        end
    end
    Props.plant(g, x + 2.8, 1.13, -7.6, 0.56)
end

local function pendant(g, x, z)
    g:tube(x, 2.64, z, x, 3.94, z, 0.024, 0.024, 6, 0x4c3f32)
    g:oval(x, 2.59, z, 0.19, 0.21, 0.19, 8, 0x01ffdf8a)
    g:tube(x, 2.66, z, x, 2.96, z, 0.39, 0.106, 12, brass)
end

return function(g, shop, accent)
    local x = shop.x
    g:box(x, -0.035, -5.5, 12.35, 0.08, 10.96, 0xcc996e)
    for i = -16, 16 do g:box(x + i * 0.37, 0.007, -5.5, 0.013, 0.006, 10.88, 0xa27855) end
    g:box(x, 3.93, -5.5, 12.6, 0.16, 11, 0xf0cd99)
    for i = 1, 4 do g:box(x, 3.75, -i * 2.42, 12.4, 0.24, 0.2, walnut) end
    g:box(x, 0.015, -2.25, 2.64, 0.02, 3.28, accent)
    g:box(x, 0.029, -2.25, 2.47, 0.01, 3.11, 0xe4b77a)
    g:box(x, 0.036, -2.25, 2.38, 0.01, 3.01, accent)
    for _, sign in ipairs({-1, 1}) do
        g:box(x + 6.115 * sign, 0.62, -5.5, 0.15, 1.24, 10.88, accent)
        g:box(x + 6 * sign, 1.25, -5.5, 0.23, 0.09, 10.88, oak)
        for i = 1, 3 do
            local z = -i * 2.8
            g:box(x + 6.05 * sign, 2.42, z, 0.095, 1.56, 1.3, walnut)
            g:box(x + 5.99 * sign, 2.42, z, 0.045, 1.34, 1.13, 0xf5e2c2)
            g:oval(x + 5.955 * sign, 2.42, z, 0.02, 0.49, 0.39, 12, i % 2 == 0 and accent or 0xd28255)
        end
    end
    shelves(g, x + 0.95, shop.index)
    counter(g, x + 1.5, shop.index)
    Props.table(g, x - 3.75, -2.6, accent)
    Props.table(g, x - 3.75, -6.5, accent)
    Props.table(g, x + 4.35, -3, accent)
    for _, dx in ipairs({-3.75, 0, 3.75}) do
        pendant(g, x + dx, -2.85)
        pendant(g, x + dx, -6.85)
    end
end
