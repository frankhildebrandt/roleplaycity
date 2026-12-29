local B = require("games.linden.scenery.stations.brand")
local Paint = require("games.linden.scenery.traces.paint")
local Stations = require("games.linden.island.stations")
local Canopy = {}
local titles = {fuel = "TANKEN", electric = "LADEN", service = "SERVICE"}
local profile = {
    {-4.2, 1.65}, {-2.7, 1.78}, {2.98, 1.04}, {5.62, 1.64},
    {8.98, 1.04}, {14.89, 1.78}, {19.8, 1.21},
}

-- A folded zinc skin over a timber soffit. The fascia follows each ridge exactly.
local function fold(k, a, b, d)
    local x, y, u, v = a[1], a[2], b[1], b[2]
    k:tri(x,y,-d, x,y,d, u,v,d, 0x29566669)
    k:tri(x,y,-d, u,v,d, u,v,-d, 0x29566669)
    for sign = -1, 1, 2 do
        local face = k:at(0,0,0,sign == 1 and 0 or 180)
        local l, r, h, t = x, u, y, v
        if sign < 0 then l, r, h, t = -u, -x, v, y end
        face:tri(l,0.16,d, r,0.16,d, r,t,d, B.ink)
        face:tri(l,0.16,d, r,t,d, l,h,d, B.ink)
        face:tri(l,h-0.13,d+0.009, r,t-0.13,d+0.009, r,t,d+0.009, B.teal)
        face:tri(l,h-0.13,d+0.009, r,t,d+0.009, l,h,d+0.009, B.teal)
    end
end

local function fascia(k, d)
    for side = -1, 1, 2 do
        local face = k:at(0,0,0,side == 1 and 0 or 180)
        for i, kind in ipairs(Stations.lanes) do
            local x = side*(i-1)*Stations.spacing
            Paint.face(face, x, 0.235, d+0.017, 5.86, 0.121, B[kind]+0x1000000)
            if k.detail < 2 then
                Paint.face(face, x-1.69, 0.71, d+0.018, 0.632, 0.637, B[kind]+0x1000000)
            end
        end
        Paint.face(face, -side*3.58, 0.24, d+0.016, 1.24, 0.129, B.warm)
        B.mark(face, side*17.42, 0.816, d+0.015, 0.96)
    end
end

function Canopy.roof(frame, p)
    local k, d = frame:at(-p.x,0,0), p.d/2
    for i = 2, #profile do fold(k, profile[i-1], profile[i], d) end
    k:box(p.x, 0.237, 0, p.w-0.086, 0.159, p.d-0.066, B.wood)
    k:box(-4.135, 0.902, 0, 0.13, 1.485, p.d-0.014, B.ink)
    k:box(19.735, 0.68, 0, 0.13, 1.036, p.d-0.014, B.teal)
    k:box(-4.18, 0.248, 0, 0.074, 0.154, p.d, B.glow)
    if k.detail > 2 then return end
    local front = k:at(-4.219,0,0,-90)
    B.mark(front, -4.66, 0.94, 0, 1.13)
    fascia(k,d)
    if k.detail > 1 then return end
    for i = 0, 2 do
        local x = Stations.spacing*i
        for side = -1, 1, 2 do
            k:box(x, 0.088, side*2.85, 6, 0.166, 0.229, B.deep)
            k:box(x, 0.112, side*2.04, 3.75, 0.096, 0.423, B.ink)
            k:box(x, 0.071, side*2.04, 3.46, 0.08, 0.33, 0x18fff2c7)
        end
    end
    if k.detail ~= 0 then return end
    for i = 0, 27 do k:box(-3.85+i*0.855, 0.153, 0, 0.06, 0.038, 13.41, 0x53392d) end
end

function Canopy.post(k, p)
    k:box(0, p.h/2, 0, 0.382, p.h+0.3, 0.382, B.deep)
    if k.detail > 1 then return end
    k:box(0, 0.42, 0, p.w, 0.84, p.d, B.metal)
    for _, h in ipairs({0.52, 0.705}) do k:box(0, h, 0, 0.49, 0.09, 0.49, B.fuel) end
    for s = -1, 1, 2 do
        k:box(s*0.19, 2.507, 0, 0.03, 3.08, 0.126, B.wood)
        k:rod(0, 3.42, 0, 0, p.h+0.172, s*1.674, 0.107, B.deep)
    end
end

function Canopy.label(sign)
    sign("FJORDFUNKE", -4.24, 5.34, 0.73, 0.876, -90, B.ice)
    for s = -1, 1, 2 do
        for i, kind in ipairs(Stations.lanes) do
            sign(tostring(i), (i-1)*Stations.spacing-s*1.69, 5.11, s*6.837,
                0.644, s == 1 and 0 or 180, B.ink)
            sign(titles[kind], (i-1)*Stations.spacing+s*0.368, 5.1, s*6.837,
                0.437, s == 1 and 0 or 180, B.ice)
        end
    end
end

return Canopy
