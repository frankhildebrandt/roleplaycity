local iron = require("games.linden.scenery.materials").iron
local paint, steel = iron + 0xd18c35, iron + 0x49575a

local function boom(k, b)
    local x, y = -b.w * 0.145, b.h * 0.431
    local dx, dy = b.w * 0.56, b.h * 0.549
    local length = math.sqrt(dx * dx + dy * dy)
    local angle = math.atan(dy / dx)
    for s = -1, 1, 2 do
        local z = s * b.d * 0.07
        k:box(x + dx / 2, y + dy / 2, z, length, 0.51, 0.34, paint, angle)
    end
    k:box(x + dx, y + dy, 0, 0.76, 0.63, b.d * 0.19, steel)
    k:box(x + dx, b.h * 0.647, 0, 0.105, b.h * 0.66, 0.105, k.iron)
    k:box(x + dx, b.h * 0.327, 0, 0.72, 0.88, 0.49, paint)
    local mast = -b.w * 0.375
    k:tube(mast, y, 0, mast, b.h * 0.775, 0, 0.28, 0.21, 5, paint)
    k:tube(mast, b.h * 0.775, 0, x + dx, y + dy, 0, 0.087, 0.087, 4, k.iron)
    if k.detail > 1 then return end
    k:tube(mast, b.h * 0.775, 0, x, y, 0, 0.18, 0.18, 5, paint)
    for i = 0, 7 do
        local z = (i % 2 == 1 and -1 or 1) * b.d * 0.07
        k:tube(x + dx * i / 8, y + dy * i / 8, z, x + dx * (i + 1) / 8, y + dy * (i + 1) / 8, -z,
               0.097, 0.097, 4, paint)
    end
    if k.detail == 1 then return end
    local tx, ty = x + dx, b.h * 0.327
    k:tube(tx, ty, 0, tx, ty - 1.02, 0, 0.1, 0.1, 6, k.iron)
    k:tube(tx, ty - 1.02, 0, tx - 0.34, ty - 1.14, 0, 0.1, 0.1, 6, k.iron)
    k:tube(tx - 0.34, ty - 1.14, 0, tx - 0.51, ty - 0.76, 0, 0.1, 0.04, 6, k.iron)
end

return function(k, b)
    local w, d, deck = b.w, b.d, b.h * 0.362
    for s = -1, 1, 2 do
        local z = s * d * 0.31
        k:box(0, -0.22, z, w * 0.71, 2.56, 1.04, steel)
        for t = -1, 1, 2 do
            k:tube(t * w * 0.269, 0.77, z, t * w * 0.148, deck, z * 0.54, 0.61, 0.54, 4, paint)
        end
    end
    k:box(-w * 0.11, deck, 0, w * 0.73, 1.21, d * 0.67, steel)
    k:box(-w * 0.29, deck + 1.71, 0, w * 0.37, 2.34, d * 0.59, paint)
    k:box(w * 0.066, deck + 1.8, d * 0.17, w * 0.28, 2.55, d * 0.26, 0xe9dcc1)
    boom(k, b)
    if k.detail >= 3 then return end
    k:box(w * 0.066, deck + 2.18, d * 0.17, w * 0.287, 1.22, d * 0.269, k.glass)
    if k.detail == 2 then return end
    k:box(w * 0.066, deck + 3.12, d * 0.17, w * 0.313, 0.21, d * 0.29, steel)
    for i = 1, 5 do
        k:panel(-w * 0.29, deck + 0.92 + i * 0.26, d * 0.298, w * 0.25, 0.12, steel)
    end
end
