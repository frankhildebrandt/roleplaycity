local M = require("games.linden.scenery.materials")
local gold, red = M.iron+0xbe8132,M.iron+0x9a4935
local iron, cable = M.iron+0x343432,0x262727

-- Four vertical chords, diagonal webbing and a triangular jib above the unfinished core.
return function(k,y,short)
    local color = short and red or gold
    local h,length = y+18,short and 28 or 40
    local step = k.detail == 3 and 8 or 4
    for s = -1,1,2 do
        for t = -1,1,2 do
            k:box(s,h/2,t,0.22,h,0.22,color)
            for i = 0,h-1,step do
                local top = math.min(h,i+step)
                k:rod(s,i,t, s,top,-t,0.082,color)
                k:rod(s,i,t,-s,top,t,0.082,color)
            end
        end
        k:box((length-12)/2,h,s*0.84,length+12,0.23,0.21,color)
        k:rod(0,h+7,0,-11,h,s*0.84,0.12,iron)
        k:rod(0,h+7,0,length*0.72,h,s*0.84,0.085,iron)
        k:rod(0,h+7,0,s*1.14,h,0,0.19,color)
        for x = -12,length-2,2 do
            k:rod(x,h,0.84*s,x+1,h+1.6,0,0.089,color)
            k:rod(x+1,h+1.6,0,x+2,h,0.84*s,0.089,color)
        end
    end
    k:box((length-12)/2,h+1.6,0,length+12,0.22,0.22,color)
    k:post(0,h-2.1,0,1.68,1.07,iron)
    k:box(-10,h-1.08,0,4.2,2.4,2.24,M.concrete+0x67675f)
    k:box(1.86,h-1.08,1.24,2.05,2.25,1.56,0xcac0a6)
    k:box(1.86,h-0.8,1.24,2.1,1.28,1.6,M.glass+0x343e43)
    k:box(0,h+7.13,0,0.32,0.38,0.32,0x01ff3523)
    local x = length*0.46
    k:box(x,h-0.36,0,1.6,0.5,2.14,iron)
    for s = -1,1,2 do k:rod(x+s*0.62,h,0,x+s*0.18,y+6,0,0.043,cable) end
    k:box(x,y+5.73,0,0.83,0.91,0.48,color)
    k:loop(x,y+5,0,0.3,0.36,0.087,iron,true)
end
