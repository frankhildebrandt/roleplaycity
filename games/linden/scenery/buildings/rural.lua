local Materials = require("games.linden.scenery.materials")
local Timber = require("games.linden.scenery.buildings.timber")
local dark = Materials.glass + 0x31464b
local Rural = {lookout = require("games.linden.scenery.buildings.lookout")}

function Rural.barn(k, b)
    local w, d, y = b.w * 0.95, b.d * 0.92, b.h * 0.59
    local red = Materials.exterior(Materials.planks + (b.seed % 2 == 0 and 0x9f4338 or 0xab5644))
    k:body(w, d, y, red)
    k:gable(0, 0, b.w - 0.1, b.d, y, b.h * 0.89, red, k.slate, true)
    k:box(0, b.h * 0.87, 0, w * 0.41, b.h * 0.18, 2.76, Materials.planks + 0x6a4840)
    k:box(0, b.h * 0.972, 0, w * 0.43, b.h * 0.056, 3.26, k.slate)
    if k.detail == 3 then return end
    local height, gate = y * 0.82, w * 0.28
    local frame = k.detail == 0 and Materials.planks + k.frame or k.frame
    Timber.gate(k, gate, height, d / 2 + 0.095)
    for s = -1, 1, 2 do
        k:window(s * w * 0.33, y * 0.56, d / 2, 2.16, 1.45, dark)
        if k.detail < 2 then
            k:window(s * w * 0.33, y * 0.56, -d / 2, 2.16, 1.45, dark)
            k:window(s * w * 0.12, y * 0.56, -d / 2, 2.16, 1.45, dark)
            k:panel(s * (b.w / 2 - 0.02), y + 0.88, 0, 1.56, 1.1, k.iron, true)
            Timber.post(k, s * w * 0.487, y / 2 - 0.1, d / 2, 0.25, y, 0.28, frame)
        end
    end
    if k.detail == 2 then return end
    k:box(0, height, d / 2 + 0.17, gate + 1.1, 0.29, 0.28, frame)
    for i = -1, 1 do
        Timber.post(k, i * gate / 2, height / 2, d / 2 + 0.13, 0.22, height, 0.17, frame)
    end
    if k.detail == 1 then return end
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            k:box(s * gate / 4, height / 2, d / 2 + 0.14, math.sqrt(height ^ 2 + (gate / 2) ^ 2),
                  0.16, 0.09, frame, t * math.atan(2 * height / gate))
        end
        for j = -2, 2 do
            k:panel(s * (w / 2 + 0.04), y * 0.69, j * d * 0.18, 1.17, 1.47, k.glass, true)
        end
    end
end

return Rural
