local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local mortar = M.concrete+0x988875
local brick = M.palette(M.concrete,{0x854d38,0x714437,0x955841,0x663c32})

-- Follow the broken bond with short courses of salvaged brick and a chipped corner.
local function infill(k,x,y,z,seed,rows)
    for row=0,rows-1 do
        local n = row==1 and 4 or 2+math.floor(seed/7+row/2)%2
        local u,v = x+(n==2 and 0 or 0.12),y+row*0.096
        Paint.face(k,u,v,z,n*0.24,0.096,mortar)
        for i=1,n do
            local color = brick[(seed+row*3+i)%#brick+1]
            Paint.face(k,u+(i-(n+1)/2)*0.24,v,z+0.003,0.226,0.082,color)
        end
    end
    k:tri(x+0.49,y+0.137,z+0.005,x+0.593,y+0.092,z+0.005,x+0.593,y+0.137,z+0.005,0x483a30)
end

-- The open joint runs up the plinth, then sideways along the mortar bed.
local function split(k,x,y,z,seed,rows)
    local s = seed%2==0 and 1 or -1
    for i=0,rows-1 do
        local u,v = x+i*0.13*s,y+i*0.082
        Paint.face(k,u,v,z,0.021,0.094,0x362f27,7*s)
        Paint.face(k,u+0.065*s,v+0.04,z,0.148,0.016,0x362f27)
    end
    Paint.face(k,x+(rows*0.13-0.01)*s,y+rows*0.082-0.013,z,0.014,0.075,0x362f27,-19*s)
end

return function(k,x,y,z,seed,rows)
    if seed%5<2 then
        infill(k,x,y,z,seed,rows)
    else
        split(k,x,y,z,seed,rows)
    end
end
