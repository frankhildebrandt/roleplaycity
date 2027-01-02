local M = require("games.linden.scenery.materials")
local F = {
    smoked = M.pane+0x82949d,
    navy = 0x182d3e, brass = 0xb59961, oak = M.planks + 0x75513c,
    chalk = 0xdbd6c9, steel = 0x415159, light = 0x01ffebcc,
}
local height = 4.25
-- Underside of the slab and of the panels hung below it.
F.slab, F.ceiling = 4.222, 4.18
local standard = {wall = F.chalk, trim = F.brass, panel = 0x455b62, base = F.navy}

-- Skirting, panel, crash rail and plaster in the colours of the building.
function F.cover(b, x, z, w, d)
    local c = b.finish or standard
    b:box(x, (height + 0.99) / 2, z, w, height - 0.99, d, c.wall)
    b:box(x, 0.975, z, w + 0.032, 0.03, d + 0.032, c.trim)
    b:box(x, 0.555, z, w + 0.024, 0.81, d + 0.024, c.panel)
    b:box(x, 0.0775, z, w + 0.038, 0.155, d + 0.038, c.base)
end

-- Cover both faces of one continuous collider.
function F.wall(b, x, z, w, d)
    b:solid(x, height / 2, z, w, height, d)
    F.cover(b, x, z, w, d)
end

-- Apertures face the front lobby or the spine between the two wings.
function F.partition(b, side, axis, from, to, at, width, style, text)
    local function segment(a, c)
        local middle, span = (a + c) / 2, c - a
        if side == 0 then F.wall(b, middle, axis, span, 0.2)
        else F.wall(b, axis, middle, 0.2, span) end
    end
    local x, z = at, axis
    local w, d, yaw, dx, dz = width, 0.2, 180, 0, -1
    if side ~= 0 then
        x, z, w, d, yaw, dx, dz = axis, at, d, w, side * 90, side, 0
    end
    segment(from, at - width / 2)
    segment(at + width / 2, to)
    b:wall(x, 3.35, z, w, 1.8, d, (b.finish or standard).wall)
    local door = b:door(x, z, width, yaw, style)
    if not text then return door end
    b:box(x, 2.91, z, 2.45, 0.55, 0.26, F.navy, yaw)
    b:box(x, 2.68, z, 2.46, 0.035, 0.27, F.brass, yaw)
    b:sign(text, x + dx * 0.14, 2.93, z + dz * 0.14, 0.185, yaw, 0xffe6b7)
    return door
end

-- Half a metre below the slab, or the light passes through to the next floor. See LampShadows::nearClip.
F.lampHeight = 3.91

function F.lamp(b, x, z)
    b:box(x, 4.17, z, 2.48, 0.16, 0.38, F.steel)
    b:box(x, 4.074, z, 2.36, 0.043, 0.31, F.light)
    b:light(x, F.lampHeight, z, 6.8, 0xffefd6, 0.94)
end

function F.plant(b, x, z)
    b:prop("polizei_topf", x, z, 0)
    b:prop("polizei_gruenlilie", x, z, 0, 0.532)
end

function F.table(b, x, z, recorded)
    b:prop("polizei_besprechungstisch", x, z, 0)
    for side = -1, 1, 2 do
        b:prop("polizei_stuhl", x + side * 1.06, z, -90 * side)
        b:prop("polizei_becher", x + side * 0.27, z + side * 0.57, side * 90, 0.764)
    end
    b:prop("kcpd_report", x + 0.33, z - 0.16, 85, 0.764)
    if recorded then b:prop("polizei_aufnahmegeraet", x - 0.08, z, 0, 0.764) end
end

return F
