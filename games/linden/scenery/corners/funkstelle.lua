local Props = require("games.linden.scenery.corners.props")
local chart = require("games.linden.scenery.corners.chart")
local Plants = require("games.linden.scenery.nature.plants")
local chalk, red, blue, steel = 0xc3bba4, 0x9f4333, 0x355766, 0x3c4748
local Radio = {
    wood = 0x91816a, base = 0x4e6361,
    sign = {text = "KÜSTENFUNK N4", x = 1.32, y = 3.09, z = 1.155, w = 4.65, paint = 0x33505c, ink = 0xe7dcbf},
    lamp = {x = 0.53, y = 2.8, z = -0.81, radius = 5.3, power = 0.98, color = 0xb9e2d5},
}

-- A loose feeder sags between the mast and the last porcelain insulator on the roof.
function Radio.yard(k)
    if k.detail > 1 then return end
    k:box(1.32,-0.05,-1.34, 8.19,0.148,6.1,0x14868779)
    k:box(0.13,-0.05,2.77, 3.22,0.148,2.08,0x14767970)
    Props.spill(k,2.57,0.89,0.87,0.44,0x14656359)
    Props.spill(k,-0.97,3.06,0.23,0.56,0x14616153)
    chart(k)
    local l = Radio.lamp
    k:box(l.x,2.971,l.z, 1.48,0.235,0.26,steel)
    k:box(l.x,l.y+0.039,l.z, 1.34,0.092,0.167,0x18cdece3)
    k:tube(-1.95,3.3,-2.62, -1.95,4.14,-2.62, 0.074,0.074,6,steel)
    for i = 1, 3 do
        local y = 3.79 + i*0.085
        k:tube(-1.95,y,-2.62, -1.95,y+0.053,-2.62, 0.14,0.14,6,chalk)
    end
    k:box(-4.42,5.31,-2.62, 0.104,0.087,0.9,steel)
    local x, y = -4.39, 5.31
    for i = 1, 7 do
        local t = i/7
        local u, v = -4.39+2.44*t, 5.31-1.19*t-2.65*t*(1-t)
        k:tube(x,y,-2.62, u,v,-2.62, 0.026,0.026,4,0x2a3336)
        x, y = u, v
    end
    if k.detail > 0 then return end
    for i, t in ipairs({{-4.21,-1.6}, {-3.82,-1.94}, {-3.05,-2.19}, {2.47,4.14}, {5.38,4.12}, {5.56,1.2}}) do
        Plants.patch(k.g, k.b.x+t[1], k.b.y, k.b.z+t[2], "grass", i*0.153)
    end
end

-- Keep the taper and signal colours at distance. Only the near mast needs lattice braces.
function Radio.mast(k, p)
    k:box(0,0.227,0, p.w,0.65,p.d,0x79786d)
    for i = 0, 5 do
        local half, y = 0.666 - i*0.092, 0.54 + i*1.41
        local color = i%2 == 0 and red or chalk
        for side = -1, 1, 2 do
            for corner = -1, 1, 2 do
                local x, z = side*half, corner*half
                local u, v = side*(half-0.092), corner*(half-0.092)
                k:tube(x,y,z, u,y+1.41,v, 0.062,0.062,4,color)
                if k.detail == 0 then
                    if side == corner then
                        k:tube(x,y,z, -u,y+1.41,v, 0.033,0.033,4,color)
                    else
                        k:tube(x,y,z, u,y+1.41,-v, 0.033,0.033,4,color)
                    end
                end
            end
            if k.detail < 2 then
                k:box(side*half,y,0, 0.092,0.082,2*half,steel)
                k:box(0,y,side*half, 2*half,0.076,0.092,steel)
            end
        end
    end
    k:box(0,9,0, 0.54,0.14,0.54,steel)
    k:tube(0,9,0, 0.15,p.h,0, 0.072,0.036,5,steel)
    k:box(0,7.22,0, 0.536,0.154,0.536,steel)
    k:box(0,7.22,0, 2.86,0.108,0.11,red)
    for side = -1, 1, 2 do
        k:box(side*1.35,7.28,0, 0.076,1.58,0.076,chalk)
    end
end

function Radio.station(k, p)
    k:box(0,p.h/2-0.056,0, p.w,p.h+0.112,p.d,chalk)
    if k.detail > 1 then return end
    local edge = p.d > p.w and -1 or 1
    k:box(0,0.237,0, p.w+0.046,0.65,p.d+edge*0.046,0x6e766b)
    k:box(0,1.94,0, p.w+0.032,0.29,p.d+edge*0.032,blue)
    Props.stains(k,0,3.03,p.d/2+0.013,p.w*0.91,math.floor(p.w*3),0x998e7c)
end

function Radio.vent(k, p)
    Radio.station(k, p)
    if k.detail > 1 then return end
    k:box(0,1.55,0.24, 1.59,1.08,0.12,steel)
    if k.detail > 0 then return end
    for i = -3, 3 do
        k:box(0,1.55+i*0.137,0.303, 1.45,0.067,0.126,0x687777, i == -2 and -0.049 or 0, 0.45)
    end
    k:box(0,0.451,0.237, 0.66,0.13,0.055,0xae9e7a)
end

function Radio.roof(k, p)
    k:box(0,p.h/2,0, p.w,p.h,p.d,0x505857)
    if k.detail > 1 then return end
    k:box(0,0.053,0, p.w+0.072,0.12,p.d+0.061,blue)
    for i = -1, 1 do k:box(i*2.33,-0.065,0, 0.18,0.15,5.27,steel) end
end

-- Leave the middle bay empty, with cut cables below the two surviving meters.
function Radio.receiver(k, p)
    k:box(0,1.04,0, p.w,2.2,p.d-0.08,0x465958)
    if k.detail == 2 then return end
    k:box(0,1.08,0.393, 1.72,1.91,0.038,0x1e2d32)
    for side = -1, 1, 2 do
        k:box(side*0.43,1.67,0.417, 0.822,0.65,0.044,0x837f6c)
        k:box(side*0.43,1.764,0.447, 0.57,0.225,0.036,0xcbc3a6)
        k:box(side*0.43,0.52,0.422, 0.79,0.7,0.047,0x5c7069)
        if k.detail == 0 then
            k:box(side*0.43,1.74,0.472, 0.021,0.17,0.018,0x543122,side*0.42)
            for i = -1, 1 do
                local x = side*0.43+i*0.23
                k:tube(x,1.48,0.432, x,1.48,0.517, 0.072,0.062,7,steel)
                k:box(side*0.43,0.614+i*0.067,0.452, 0.49,0.028,0.023,steel)
                k:tube(x,1.342,0.428, x-0.07,1.1+0.077*i,0.488, 0.014,0.011,4,i == 0 and red or chalk)
            end
        end
    end
end

function Radio.spool(k, p)
    local n = k.detail == 0 and 14 or 8
    k:tube(0,0.06,0, 0,p.h-0.06,0, 0.545,0.545,n,steel)
    for _, y in ipairs({-0.02, p.h-0.12}) do k:tube(0,y,0, 0,y+0.12,0, p.w/2,p.w/2,n,0x9d7850) end
    if k.detail > 0 then return end
    for i = 1, 8 do
        local y = 0.048 + i*0.083
        k:tube(0,y,0, 0,y+0.064,0, 0.574,0.574,n,0x272d2c)
    end
    k:tube(0,0.9,0, 0,0.922,0, 0.116,0.116,n,0x453526)
    Props.cup(k,0.27,p.h,0.21,0x94543b)
end

function Radio.barrier(k, p)
    k:box(0,0.073,0, p.w,0.36,p.d,0x82806f)
    k:box(0,0.514,0, p.w-0.01,0.572,0.321,0x9d9985)
    if k.detail ~= 0 then return end
    for i = -2, 2 do k:box(i*0.56,0.531,0.162, 0.18,0.46,0.042,0x9a5841,0.45) end
end

return Radio
