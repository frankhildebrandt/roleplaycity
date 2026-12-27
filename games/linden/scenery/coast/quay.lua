local Quay = {}
local navy, brass = 0x20485a, 0xf3b24e

function Quay.board(k)
    for sign = -1, 1, 2 do
        k:box(sign * 1.62, 1.24, 0, 0.16, 2.69, 0.22, k.timber)
        k:box(sign * 1.62, 0.23, 0, 0.2, 0.58, 0.26, k.iron)
    end
    k:box(0, 1.9, 0, 3.9, 1.53, 0.23, navy)
    k:box(0, 2.66, 0, 3.98, 0.12, 0.28, k.cream)
    k:box(0, 1.17, 0, 3.9, 0.08, 0.24, brass)
    if k.detail > 1 then return end
    k:box(0, 0.65, 0, 3.22, 0.13, 0.14, k.timber)
    k:lifeRing(0, 0.65, 0.14)
    for side = -1, 1, 2 do
        k:box(side * 1.82, 1.9, 0, 0.055, 1.38, 0.24, k.cream)
    end
end

function Quay.label(fonts, site)
    for face = -1, 1, 2 do
        local a = site.yaw + (face == 1 and 0 or math.pi)
        local x, z = site.x + math.sin(a) * 0.13, site.z + math.cos(a) * 0.13
        fonts.serif:sign(site.title, x, site.y + 2.22, z, 0.54, a, 0xffefd0, 0.03)
        fonts.bold:sign("Fähre " .. site.route .. "  ·  geplant", x, site.y + 1.58, z, 0.29, a, brass, 0.015)
    end
end

function Quay.bollard(k)
    k:tube(0, -0.15, 0, 0, 0.14, 0, 0.22, 0.22, 7, k.iron)
    k:tube(0, 0.12, 0, 0, 0.68, 0, 0.153, 0.136, 7, navy)
    k:tube(0, 0.57, 0, 0, 0.72, 0, 0.2, 0.21, 7, brass)
end

function Quay.flag(k, site)
    k:tube(0, -0.16, 0, 0, 7.6, 0, 0.097, 0.048, 7, k.cream)
    k:tube(0, -0.14, 0, 0, 0.83, 0, 0.128, 0.104, 7, navy)
    k:tube(0, 7.56, 0, 0, 7.73, 0, 0.11, 0.067, 6, brass)
    local x, y, z = 0, 7.35, 0
    for i = 1, 5 do
        local u, v, w = i * 0.55, 7.35 - i * 0.063, math.sin(i * 1.65) * 0.23
        for j, color in ipairs({site.color, k.cream, navy}) do
            local a, b = y - (j - 1) * 0.48, v - (j - 1) * 0.48
            k:tri(x,a,z, x,a-0.48,z, u,b,w, color)
            k:tri(u,b,w, x,a-0.48,z, u,b-0.48,w, color)
            k:tri(x,a,z, u,b,w, x,a-0.48,z, color)
            k:tri(u,b,w, u,b-0.48,w, x,a-0.48,z, color)
        end
        x, y, z = u, v, w
    end
end

local function container(k, bottom, color)
    local y = bottom + 1.3
    k:box(0, y, 0, 6.04, 2.6, 2.38, color)
    if k.detail == 2 then return end
    for side = -1, 1, 2 do
        for edge = -1, 1, 2 do
            k:box(0, y + edge * 1.24, side * 1.2, 6.1, 0.117, 0.06, k.iron)
            k:box(side * 3, y, edge * 1.2, 0.11, 2.55, 0.08, k.iron)
        end
        k:box(side * 3.04, y, 0, 0.07, 2.51, 0.047, k.iron)
        if k.detail == 0 then
            for i = -10, 10 do k:box(i * 0.275, y, side * 1.2, 0.075, 2.4, 0.052, color) end
            for i = -3, 3, 2 do k:box(side * 3.05, y, i * 0.27, 0.038, 2.31, 0.036, k.cream) end
        end
    end
end

function Quay.container(k, site)
    container(k, 0, site.color)
    if site.top then container(k, 2.6, site.top) end
end

return Quay
