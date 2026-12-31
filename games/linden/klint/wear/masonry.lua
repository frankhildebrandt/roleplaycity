local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local mortar = M.concrete+0x988875
local brick = M.palette(M.concrete,{0x854d38,0x714437,0x955841,0x663c32})
local faded = M.palette(M.concrete,{0x805646,0x9b7360,0x764735,0x8e6650})

-- Follow the broken bond with short courses of salvaged brick and a chipped corner.
local function infill(k,x,y,z,seed,rows,colors)
    for row=0,rows-1 do
        local n = row==1 and 4 or 2+math.floor(seed/7+row/2)%2
        local u,v = x+(n==2 and 0 or 0.12),y+row*0.096
        Paint.face(k,u,v,z,n*0.24,0.096,mortar)
        for i=1,n do
            local color = colors[(seed+row*3+i)%#colors+1]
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

-- A trowel leaves a sloped stop and a ridge of fresh mortar on the old coat.
local function skim(k,x,y,z,seed,rows,plaster)
    local w,h = 0.24+math.floor(seed/5)%5*0.042,rows*0.062
    local mix = plaster and M.plaster+0x9b8e79 or M.concrete+0x81796f
    local a,b = x-w,x+w
    k:tri(a,y,z, b-0.05,y-0.035,z, b,y+h-0.044,z,mix)
    k:tri(a,y,z, b,y+h-0.044,z, x+0.07,y+h,z,mix)
    k:tri(a,y,z, x+0.07,y+h,z, a+0.042,y+h,z,mix)
    k:tri(a+0.042,y+h,z, x+0.07,y+h,z, a+0.096,y+h+0.014,z,mortar)
    Paint.face(k,x+0.013,y+0.033,z+0.004,w,0.015,M.concrete+0x716757,3)
end

-- Only rust and the plugged fixing holes remain below a removed steel bracket.
local function plugs(k,x,y,z,seed)
    local gap = 0.11+math.floor(seed/3)%4*0.032
    for s=-1,1,2 do
        local u,h = x+s*gap,0.079+(seed+s)%4*0.018
        k:tri(u-0.032,y+0.071,z, u+0.013,y+0.071-h,z, u+0.027,y+0.071,z,M.iron+0x714734)
        Paint.face(k,u,y+0.068,z+0.004,0.061,0.061,M.concrete+0x887968,27*s)
        Paint.face(k,u,y+0.068,z+0.008,0.031,0.031,0x423e37,45)
    end
end

-- Preserve the existing bond on brickwork. Render and steel have different repairs.
return function(k,x,y,z,seed,rows,finish)
    local layer = finish and finish-finish%0x1000000
    local plaster = layer==M.plaster or layer==M.exterior(M.plaster)
    if layer==M.iron then
        plugs(k,x,y,z,seed)
    elseif plaster or layer==M.concrete or layer==M.exterior(M.concrete) then
        skim(k,x,y,z,seed,rows,plaster)
    elseif seed%5<2 then
        infill(k,x,y,z,seed,rows,layer==M.salt and faded or brick)
    else
        split(k,x,y,z,seed,rows)
    end
end
