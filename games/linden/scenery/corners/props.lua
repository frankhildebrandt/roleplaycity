local bevel = require("games.linden.scenery.city.bevel")
local Props = {}
local iron, oxide = 0x343b38, 0x86482f

-- Reclaimed boards rest on two capped sleepers. The open side faces the yard.
function Props.bench(k,p,style)
    if k.detail==2 then
        k:box(0,p.h-0.033,0,p.w,0.066,p.d,style.wood)
    else
        for i=-1,1 do
            local color = i==-1 and 0x776451 or style.wood
            bevel(k,0,p.h-0.033,i*0.214,p.w-(i+1)*0.024,0.066,0.201,color,0.009)
        end
    end
    for side=-1,1,2 do
        local x = side*0.86
        k:box(x,0.194,0,0.234,0.397,p.d-0.11,style.base)
        k:box(x,0.408,0,0.282,0.032,p.d-0.012,iron)
        if k.detail==0 then
            k:box(x,0.021,0,0.288,0.042,p.d-0.03,iron)
            for i=-1,1 do
                k:tube(x,p.h-0.002,i*0.214,x,p.h+0.003,i*0.214,0.013,0.009,6,iron)
            end
        end
    end
end

-- Painted enamel stands proud of its frame so the lettering clears the metal at distance.
function Props.sign(k, s)
    k:box(s.x, s.y, s.z, s.w, 0.65, 0.1, 0x524839)
    if k.detail > 1 then return end
    k:box(s.x, s.y, s.z + 0.058, s.w - 0.085, 0.566, 0.048, s.paint)
    if k.detail == 0 then
        for i = -1, 1, 2 do
            local x = s.x + i*(s.w/2 - 0.12)
            for j = -1, 1, 2 do k:box(x, s.y + j*0.21, s.z + 0.09, 0.044, 0.044, 0.038, iron) end
            local h = i == 1 and 0.26 or 0.13
            k:tri(x-0.023,s.y+0.21,s.z+0.09, x-0.01,s.y+0.21-h,s.z+0.09, x+0.01,s.y+0.21,s.z+0.09, oxide)
        end
    end
end

-- Leave short clusters of chipped paint and thin runoff below the exposed joints.
function Props.stains(k, x, y, z, width, count, color)
    if k.detail ~= 0 then return end
    for i = 1, count do
        local u = x + width*((math.sin(i*3.952)*51.7)%1 - 0.5)
        local w, h = 0.018 + i%4*0.026, 0.07 + (i*23%67)*0.005
        local top = y - (i*47%13)*0.009
        k:tri(u-w,top,z, u,top-h*0.3,z, u+w*0.8,top+0.028,z, color)
        k:tri(u,top,z, u-0.012,top-h,z, u+0.018,top-0.023,z, color)
        if i%3 == 1 then
            k:tri(u+w,top-0.06,z, u+w*0.82,top-h-0.08,z, u+w+0.014,top-0.094,z, color)
        end
    end
end

-- A ragged tide mark on the concrete, kept clear of the yard seams and paint.
function Props.spill(k, x, z, w, d, color)
    if k.detail ~= 0 then return end
    local u, v, y = x+w, z, 0.033
    for i = 1, 15 do
        local angle = i*math.pi*2/15
        local scale = i == 15 and 1 or 0.59 + (i*37%17)*0.029
        local a, b = x+w*scale*math.cos(angle), z+d*scale*math.sin(angle)
        k:tri(x,y,z, a,y,b, u,y,v, color)
        u, v = a, b
    end
end

-- Bent handles and dark interiors distinguish the cups from the surrounding hardware.
function Props.cup(k, x, y, z, color)
    if k.detail ~= 0 then return end
    k:tube(x,y,z, x,y+0.122,z, 0.051,0.06,9,color)
    k:tube(x,y+0.121,z, x,y+0.128,z, 0.05,0.05,9,0x423629)
    for _, h in ipairs({0.031, 0.094}) do k:box(x+0.076,y+h,z, 0.06,0.014,0.016,color) end
    k:box(x+0.102,y+0.062,z, 0.014,0.063,0.013,color)
end

return Props
