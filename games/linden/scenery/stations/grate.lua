local reach, bed, top = 0.21, 0.018, 0.03

-- Leave both ends open against the crossbars. Each flank rises from the exposed slot bed.
local function rib(k, x, color)
    local function face(a, y, b, h, shade)
        k:tri(a,y,-reach, a,y,reach, b,h,reach, shade)
        k:tri(a,y,-reach, b,h,reach, b,h,-reach, shade)
    end
    face(x-0.017,bed,x-0.012,top,0x405054)
    face(x-0.012,top,x+0.012,top,color)
    face(x+0.012,top,x+0.017,bed,0x405054)
end

-- The flat tops of the bevelled crossbars start exactly where the ribs end.
return function(k, side)
    k:bevel(0,bed-0.005,0,0.89,0.01,0.59,0x222e30,0.033,0.004,true)
    local width, bevel = 0.053, 0.006
    local offset = reach+width/2-bevel
    for s = -1, 1, 2 do
        k:bevel(0,top-0.008,s*offset,0.812,0.016,width,0x5b686a,bevel,0.004)
    end
    for i = -11, 11, 2 do
        rib(k,i*0.035,i == side*11 and 0x98a49f or 0x687476)
    end
end
