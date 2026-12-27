local Rural = {}
local oak, pine = 0x694633, 0xb07c4d

local function stairs(k, y, rise, run, s)
    local x = s * 0.73
    local pitch = -s * math.atan(rise / run)
    k:box(x, y + rise / 2, 0, 1.4, 0.24, math.sqrt(run * run + rise * rise), oak, 0, pitch)
    k:box(0, y + rise, s * run / 2, 3.17, 0.25, 1.2, pine)
    if k.detail > 0 then return end
    for i = 1, 13 do
        k:box(x, y + rise * i / 13, s * run * (i / 13 - 0.5), 1.36, 0.16, run / 12, pine)
    end
    k:box(x * 2, y + rise / 2 + 0.94, 0, 0.11, 0.13, math.sqrt(run * run + rise * rise), oak, 0, pitch)
    for i = -1, 1 do
        k:box(x * 2, y + (i + 1) * rise / 2 + 0.47, s * run * i / 2, 0.1, 0.94, 0.1, oak)
    end
end

function Rural.lookout(k, b)
    local deck, x, z = b.h * 0.73, b.w * 0.36, b.d * 0.36
    local rise = deck / 4
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            k:box(s * x, (deck - 1.5) / 2, t * z, 0.43, deck + 1.5, 0.43, oak)
            if k.detail <= 1 then k:box(s * x, -0.3, t * z, 0.86, 2.4, 0.86, 0x938776) end
        end
        if k.detail <= 2 then
            for i = 0, 1 do
                local u = 1 - i * 2
                k:tube(-u * x, 2 * rise * i, s * z, u * x, 2 * rise * (i + 1), s * z, 0.18, 0.18, 4, pine)
                k:tube(s * x, 2 * rise * i, u * z, s * x, 2 * rise * (i + 1), -u * z, 0.18, 0.18, 4, pine)
            end
        end
    end
    k:box(0, deck, 0, b.w * 0.97, 0.42, b.d * 0.97, oak)
    k:box(0, deck + 0.65, 0, b.w * 0.89, 1.15, b.d * 0.89, pine)
    k:box(0, b.h * 0.827 + 0.5, 0, x * 2, b.h * 0.20 - 1, z * 2, k.glass)
    k:spire(b.w, b.d, b.h * 0.92, b.h, 0x3a645b)
    if k.detail >= 2 then return end
    for i = 0, 3 do stairs(k, rise * i, rise, z * 1.24, (i % 2 == 0) and 1 or -1) end
    k:box(0, b.h * 0.92, 0, b.w, 0.21, b.d, oak)
    for s = -1, 1, 2 do
        for i = -1, 1 do
            k:box(i * x, b.h * 0.825, s * z, 0.23, b.h * 0.19, 0.23, oak)
        end
        k:box(s * x, b.h * 0.825, 0, 0.23, b.h * 0.19, 0.23, oak)
    end
end

function Rural.barn(k, b)
    local w, d, y = b.w * 0.95, b.d * 0.92, b.h * 0.59
    local red = b.seed % 2 == 0 and 0x9f4338 or 0xab5644
    k:body(w, d, y, red)
    k:gable(0, 0, b.w - 0.1, b.d, y, b.h * 0.89, red, k.slate, true)
    k:box(0, b.h * 0.87, 0, w * 0.41, b.h * 0.18, 2.76, 0x6a4840)
    k:box(0, b.h * 0.972, 0, w * 0.43, b.h * 0.056, 3.26, k.slate)
    if k.detail == 3 then return end
    local height, gate = y * 0.82, w * 0.28
    k:panel(0, height / 2, d / 2 + 0.095, gate, height, 0x75392e)
    for s = -1, 1, 2 do
        k:window(s * w * 0.33, y * 0.56, d / 2, 2.16, 1.45, k.iron)
        if k.detail < 2 then
            k:window(s * w * 0.33, y * 0.56, -d / 2, 2.16, 1.45, k.iron)
            k:window(s * w * 0.12, y * 0.56, -d / 2, 2.16, 1.45, k.iron)
            k:panel(s * (b.w / 2 - 0.02), y + 0.88, 0, 1.56, 1.1, k.iron, true)
            k:box(s * w * 0.487, y / 2, d / 2, 0.25, y, 0.28, k.trim)
        end
    end
    if k.detail == 2 then return end
    k:box(0, height, d / 2 + 0.17, gate + 1.1, 0.29, 0.28, k.trim)
    for i = -1, 1 do
        k:box(i * gate / 2, height / 2, d / 2 + 0.13, 0.22, height, 0.17, k.trim)
    end
    if k.detail == 1 then return end
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            k:box(s * gate / 4, height / 2, d / 2 + 0.14, math.sqrt(height ^ 2 + (gate / 2) ^ 2),
                  0.16, 0.09, k.trim, t * math.atan(2 * height / gate))
        end
        for j = -2, 2 do
            k:panel(s * (w / 2 + 0.04), y * 0.69, j * d * 0.18, 1.17, 1.47, k.glass, true)
        end
    end
end

return Rural
