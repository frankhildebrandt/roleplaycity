local Acoustics = require("games.linden.klint.kcpd.lobby.acoustics")
local Loudspeaker = require("games.linden.klint.kcpd.lobby.loudspeaker")
local F = require("games.linden.klint.kcpd.lobby.fittings")
local x = -13.35

-- The reflective side faces the interview table. Only the frame and sill are opaque.
local function window(b, z, side)
    F.wall(b, -16.725, z, 2.55, 0.2)
    F.wall(b, -10.125, z, 2.25, 0.2)
    b:wall(x, 0.47, z, 4.2, 0.94, 0.2, F.navy)
    b:wall(x, 3.415, z, 4.2, 1.67, 0.2, F.chalk)
    b:solid(x, 1.76, z, 4.2, 1.64, 0.06)
    b:mirror(x, 1.76, z, 4.2, 1.64, side == 1 and 180 or 0)
    for s = -1, 1, 2 do
        b:box(x + s * 2.1, 1.76, z, 0.09, 1.74, 0.27, F.steel)
        b:box(x, 1.76 + s * 0.82, z, 4.2, 0.1, 0.27, F.steel)
    end
    b:box(x, 0.874, z, 4.51, 0.065, 0.4, F.oak)
end

local function interview(b, z, side)
    local rear = z - side * 2.88
    local yaw = side == 1 and 0 or 180
    b:box(-17.75, 1.28, z, 0.1, 2.56, 5.82, F.chalk)
    b:box(-17.66, 2.55, z, 0.1, 0.08, 5.82, F.oak)
    b:prop("kcpd_clock", -10.57, rear, yaw, 1.91)
    b:prop("polizei_stuhl", -16.38, rear + side * 0.53, yaw)
    F.table(b, x, z, true)
    F.lamp(b, x, z)
    for i = -2, 2 do
        b:box(x + i * 0.74, 1.96, rear + side * 0.05, 0.68, 1.64, 0.12, 0x485c62)
    end
    b:box(-16.24, 2.93, z + side * 2.74, 0.34, 0.24, 0.36, F.navy)
    b:box(-16.24, 2.93, z + side * 2.54, 0.14, 0.14, 0.05, 0x15172126)
    b:box(-16.13, 2.99, z + side * 2.55, 0.025, 0.025, 0.02, 0x01ff6657)
end

-- Rack-mounted monitoring equipment sits outside the mirror's sight line.
local function receiver(b, z, side)
    local u = -16.3
    b:wall(u, 0.53, z, 0.67, 1.06, 0.67, F.steel)
    b:box(u, 1.082, z, 0.69, 0.044, 0.69, F.oak)
    for i = 1, 4 do
        local y = 0.21 + i * 0.18
        b:box(u, y, z + side * 0.34, 0.57, 0.16, 0.02, F.navy)
        b:box(u - 0.13, y, z + side * 0.354, 0.22, 0.052, 0.012, 0x162224)
        b:box(u - 0.18, y, z + side * 0.362, 0.12, 0.026, 0.01, 0x0180c8b3)
        for j = 0, 2 do
            b:box(u + 0.06 + j * 0.08, y, z + side * 0.36, 0.048, 0.048, 0.046, 0x8d948f)
        end
    end
    b:prop("kcpd_radio", u, z, side == 1 and 0 or 180, 1.104)
end

-- Keep the passage behind both operators open to the shared connecting door.
local function observation(b, z, side)
    local yaw = side == 1 and 0 or 180
    b:box(-17.75, 2.125, z + side * 2.25, 0.12, 4.25, 4.32, F.navy)
    b:box(x, 4.17, z + side * 3.64, 3.86, 0.16, 0.31, F.steel)
    b:box(x, 4.08, z + side * 3.64, 3.65, 0.036, 0.16, 0x0191afbc)
    b:light(x, F.lampHeight, z + side * 3.64, 4.3, 0xc3deed, 0.48)
    b:prop("polizei_regal", -17.41, z + side * 2.25, 90)
    local desk = z + side * 0.64
    receiver(b, desk, side)
    for s = -1, 1, 2 do
        local u = x + s * 0.94
        b:prop("polizei_schreibtisch", u, desk, yaw)
        b:prop("polizei_drehstuhl", u, z + side * 1.68, 180 - yaw)
        b:prop("polizei_becher", u + s * 0.69, desk, yaw, 0.77)
    end
    b:prop("kcpd_laptop", x - 0.94, desk, yaw, 0.77)
    b:prop("polizei_aufnahmegeraet", x - 0.35, desk, yaw, 0.77)
    b:prop("kcpd_report", x + 0.94, desk, yaw + 7, 0.77)
    b:prop("kcpd_files", x + 0.3, desk, yaw, 0.77)
end

return function(b)
    F.wall(b, -12.5, 19, 11, 0.2)
    local link = F.partition(b, 0, 29.5, -18, -9, -10.95, 1.5, "privacy")
    for i, side in ipairs({1, -1}) do
        local z = 29.5 - side * 4.5
        local tableZ = z - 3 * side
        local entry = F.partition(b, 1, -9, tableZ - 3, tableZ + 3, tableZ, 1.6, "privacy", "INTERVIEW 0" .. i)
        local monitor = F.partition(b, 1, -9, math.min(z, 29.5), math.max(z, 29.5), z + side * 2.25, 1.6, "steel", "OBSERVATION 0" .. i)
        local source = Acoustics.room(b, -18, -9, tableZ - 3, tableZ + 3, entry)
        local room = Acoustics.room(b, -18, -9, math.min(z, 29.5), math.max(z, 29.5), monitor, true)
        Loudspeaker.fit(b, source, room, -16.3, z, side)
        window(b, z, side)
        interview(b, tableZ, side)
        observation(b, z, side)
    end
    b.rooms.link = link
end
