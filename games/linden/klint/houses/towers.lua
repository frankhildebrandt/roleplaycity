local M = require("games.linden.scenery.materials")
local brass, metal, stone = 0xb49765, M.iron+0x353b3d, M.concrete+0xa79e89

-- Long piers keep vertical lines readable when the island lies across the water.
local function fins(k, b, low, top, scale, count, color)
    local w, d = (b.w-0.24)*scale, (b.d-0.24)*scale
    local h = top-low
    for s = -1, 1, 2 do
        for i = 0, count do
            local u = i/count-0.5
            -- Each end gives the perpendicular fin its full depth at the corner.
            k:box(u*(w-1.17),low+h/2,s*d/2, 0.53,h,0.64, color)
            k:box(s*w/2,low+h/2,u*(d-1.17), 0.64,h,0.53, color)
        end
    end
end

local function mast(k, x, h, z, rise)
    k:tube(x,h,z, x,h+rise*0.52,z, 0.67,0.42,5,metal)
    k:tube(x,h+rise*0.52,z, x,h+rise,z, 0.27,0.09,5,stone)
    k:box(x,h+rise,z, 0.36,0.46,0.36, 0x01ff3b22)
end

local function crown(k, b, w, d, h)
    for i = 1, 4 do
        local scale = 0.46-i*0.07
        k:box(0,h+(i-0.5)*2.9,0, w*scale,2.9,d*scale, stone)
        k:box(0,h+i*2.9-0.33,0, w*scale+0.29,0.64,d*scale+0.29, brass)
    end
    k:spire(w*0.18,d*0.18,h+11.6,h+17, M.roof+0x48574d)
    mast(k,0,h+16,0,19)
end

return function(k, b, color, tier)
    local w, d, h = b.w, b.d, b.h
    local kind = b.seed%7
    local base = 9+b.seed%10
    if h >= 150 then
        tier(k,b,1,0,20,stone)
        tier(k,b,0.87,20,h*0.72,stone)
        fins(k,b,20,h*0.72+1.6,0.87,6,stone)
        tier(k,b,0.68,h*0.72,h*0.87,stone)
        fins(k,b,h*0.72,h*0.87+1.4,0.68,5,stone)
        tier(k,b,0.49,h*0.87,h,stone)
        fins(k,b,h*0.87,h+1.2,0.49,4,brass)
        crown(k,b,w,d,h)
        return
    end
    if kind == 0 or kind == 4 then
        tier(k,b,1,0,h,color)
        k:box(0,h+1.85,0, w*0.71,3.7,d*0.44, metal)
        if kind == 0 then
            fins(k,b,4.12,h+0.82,1,4,metal)
            mast(k,-w*0.28,h+3.7,0,12)
        else
            for s = -1, 1, 2 do
                k:box(s*(w/2-0.03),h*0.51,0, 0.68,h*1.02,d*0.21, metal)
            end
        end
    elseif kind == 1 or kind == 3 then
        tier(k,b,1,0,base,color)
        tier(k,b,0.85,base,h*0.67,color)
        tier(k,b,0.66,h*0.67,h*0.9,color)
        tier(k,b,0.46,h*0.9,h,color)
        fins(k,b,base,h*0.67+1,0.85,4,color)
        if kind == 1 then
            k:spire(w*0.46,d*0.46,h,h+7,M.roof+0x435b55)
            mast(k,0,h+6,0,10)
        else
            k:box(0,h+2.6,0, w*0.32,5.2,d*0.28, metal)
        end
    else
        local scale = kind == 5 and 0.69 or 0.87
        tier(k,b,1,0,base,color)
        tier(k,b,scale,base,h,color)
        if kind == 6 then
            for s = -1, 1, 2 do
                k:box(s*w*0.33,h+2.8,0, 2.25,5.6,d*0.84, color)
                mast(k,s*w*0.33,h+5.6,0,12)
            end
        else
            fins(k,b,base,h+1.4,scale,kind == 5 and 3 or 6,kind == 5 and stone or metal)
            k:box(0,h+1.48,0, w*0.52,2.96,d*0.53, metal)
        end
    end
end
