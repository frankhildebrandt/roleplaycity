local F = require("games.linden.klint.kcpd.lobby.fittings")
local press = require("games.linden.klint.kcpd.lobby.press")

-- Three service positions share a ribbed oak counter with a low writing shelf.
local function desk(b)
    local x, z = 9, 7
    b:wall(x, 0.5, z, 7.8, 1, 0.82, F.navy)
    b:box(x, 1.01, z, 7.94, 0.1, 0.96, F.oak)
    b:box(x, 0.93, z - 0.43, 7.82, 0.046, 0.08, F.brass)
    for i = -22, 22 do
        b:box(x + i * 0.17, 0.51, z - 0.421, 0.095, 0.78, 0.045, F.oak)
    end
    b:wall(4.41, 0.38, z, 1.38, 0.76, 0.8, F.navy)
    b:box(4.4, 0.79, z, 1.46, 0.066, 0.96, F.oak)
    b:prop("kcpd_report", 4.4, 7, 178, 0.823)
    for i = -1, 1 do
        local u = x + i * 2.6
        b:prop("polizei_drehstuhl", u, z + 1.14, 180)
        b:prop("kcpd_laptop", u, z + 0.075, 0, 1.06)
        b:prop("kcpd_files", u + 0.7, z + 0.06, -6, 1.06)
        b:prop("kcpd_radio", u - 0.56, z + 0.14, 7, 1.06)
        b:prop("kcpd_report", u - 0.83, z - 0.13, 184, 1.06)
        b:box(u, 3.18, z, 2.25, 0.036, 0.28, F.light)
        b:light(u, 3.04, z, 4.65, 0xffe6c6, 0.78)
    end
    b:box(x, 3.33, z, 8.44, 0.27, 1.84, F.navy)
    b:box(x, 3.22, z, 8.46, 0.043, 1.854, F.brass)
    for _, u in ipairs({5.62, 12.38}) do
        for _, v in ipairs({6.4, 7.6}) do b:post(u, 3.46, v, 0.057, 0.79, F.steel) end
    end
    b:box(x, 2.125, 11.84, 9.5, 4.25, 0.16, F.navy)
    for i = -1, 1, 2 do
        for j = 0, 8 do
            b:box(x + i * (3.4 + j * 0.15), 2.125, 11.72, 0.071, 4.25, 0.12, F.oak)
        end
    end
    b:sign("KCPD", x, 2.33, 11.738, 0.71, 180, 0xe9c690)
    b:box(x, 1.84, 11.731, 4.04, 0.033, 0.068, F.brass)
    b:sign("PUBLIC SERVICES", x, 1.56, 11.738, 0.205, 180, 0xf1dfbf)
    b:prop("kcpd_clock", 15.58, 11.89, 180, 1.94)
    F.plant(b, 14.2, 6.98)
    F.plant(b, 16.9, 2.84)
end

-- Brass and dark stone pick up the five rays of the bronze badge on the facade.
local function medallion(b)
    b:post(0, 0.003, 7, 3.26, 0.004, F.brass, nil, 48)
    b:post(0, 0.007, 7, 3.12, 0.003, F.navy, nil, 48)
end

local function waiting(b)
    for _, z in ipairs({3.04, 7.54}) do b:prop("polizei_wartebank", -6.18, z, 90) end
    for _, x in ipairs({5.95, 8.12, 10.29}) do b:prop("polizei_wartebank", x, 2.46, 0) end
    b:prop("krankenhaus_wasserspender", -17.32, 9.84, 90)
    b:prop("kcpd_notices", -12.02, 10.89, 180, 1.26)
    b:prop("kcpd_map", -6.89, 13.25, 90, 1.26)
    F.plant(b, 12.26, 2.84)
    F.lamp(b, -12.09, 9.84)
    F.lamp(b, -4.13, 5.25)
    F.lamp(b, 0, 4.2)
    F.lamp(b, 0, 13.45)
    F.lamp(b, 15.5, 5.8)
    b:prop("kcpd_mat", 0, 2.89, 180)
    for _, side in ipairs({-1, 1}) do
        b:box(side * 1.87, 0.011, 10.8, 0.044, 0.01, 17.9, F.brass)
    end
end

return function(b)
    medallion(b)
    desk(b)
    waiting(b)
    press(b)
end
