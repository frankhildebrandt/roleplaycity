local Material = require("games.linden.scenery.materials")
local Bed = require("games.linden.scenery.dives.bed")
local Reef = {}
local sin,cos = math.sin,math.cos
local sandstone = Material.palette(Material.rock, {0xbb4726, 0xe75923, 0x923624, 0xee7743})

Reef.solids = {
    {-3.4,-3.3, 2.45,2.1,1.8}, {-1.3,-5.7, 2.2,2.3,1.16}, {2.1,-5.8, 2,1.9,1.7},
    {3.8,-2.4, 1.45,1.35,1.36}, {-4.3,1.3, 1.9,1.4,0.91}, {4.7,1.6, 1.8,1.9,0.89},
}

local function anemones(k,x,y,z)
    for i=1,5 do
        local a = i*2.4+x
        local u,v = x+0.16*cos(a),z+0.16*sin(a)
        local h = y+0.21+0.09*sin(i*7.54+z)
        k:tube(u,y-0.04,v, u,h,v, 0.033,0.063,5, 0xf03c1a)
        k:tube(u,h-0.029,v, u,h+0.02,v, 0.069,0.084,5, 0xffb746)
    end
end

-- Broken ledges, rust-coloured strata and dense long blades leave narrow passages between them.
function Reef.draw(k)
    for i, block in ipairs(Reef.solids) do
        local x,z,w,_,h = unpack(block)
        for j=0,3 do
            local r = w*(0.59-0.06*j)
            local a = (x*2.3+j)*0.12
            local u,v = x+0.18*sin(a*8), z+0.16*cos(a*7)
            k:tube(u,j*h*0.25-0.11,v, u+0.06,(j+1)*h*0.25,v-0.02, r,r*0.96,7,sandstone[(i+j)%4+1])
        end
        Bed.kelp(k,x+0.04,h-0.1,z-0.08, math.min(1.33,3.2-h),i+5)
        if k.detail == 0 then
            anemones(k,x+0.07,h,z+0.29)
            Bed.mussels(k,x-0.34,h,z+0.1,i)
        end
    end
    for i=1,27 do
        local a = i*2.4
        local r = 3.1+(i%6)*0.82
        local x,z = cos(a)*r, sin(a)*r-0.4
        if z < -1.5 or math.abs(x)>3.15 then
            Bed.kelp(k,x,-0.08,z,2.6+0.66*sin(i*1.5),i)
            if k.detail == 0 then
                Bed.kelp(k,x+0.53,0,z-0.27,1.46+0.6*cos(i),i+3)
                Bed.rock(k,x-0.14,z,0.85,0.42,0.74,i)
                anemones(k,x+0.38,0,z+0.31)
            end
        end
    end
end

return Reef
