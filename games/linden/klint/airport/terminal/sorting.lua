local M = require("games.linden.scenery.materials")
local iron, trim, amber = M.iron+0x293437,0x89908d,0xc99343

local function tunnel(k,inbound)
    k:box(0,1.31,-0.79,1.81,1.52,0.12,0x101616)
    k:box(0,1.99,0,2.18,0.31,1.55,iron)
    k:box(0,1.88,0.79,2.12,0.077,0.055,amber)
    k:box(0,2.06,0.8,0.34,0.066,0.045,inbound and 0x0199e698 or 0x01ff9a34)
    for s=-1,1,2 do
        k:box(s*1,1.16,0,0.16,1.55,1.51,trim)
        k:box(s*1,0.49,0.73,0.2,0.96,0.18,iron)
    end
    for i=-6,6 do k:box(i*0.136,1.26,-0.04,0.131,1.18,0.042,0x1e2525) end
end

-- Both conveyor ports face the hall. The return run is enclosed all the way to the service wall.
return function(k,run,r)
    local half=run/2+r
    local depth=run+2*r+2.32
    k:box(-2,3.15,0,3.68,6.3,depth,M.iron+0x485153)
    k:box(-0.09,2.21,0,0.23,4.42,2*half-1.92,M.iron+0x596364)
    k:box(-0.09,3.25,0,0.23,2.39,depth-0.01,M.iron+0x596364)
    k:box(0.06,2.32,0,0.12,0.12,depth,amber)
    k:box(0.48,3.73,0,1.26,0.16,depth,iron)
    k:box(0.92,3.63,0,0.23,0.045,depth-0.65,0x01fff2c8)
    for _,y in ipairs({4.21,5.51}) do k:box(-0.02,y,0,0.3,0.122,5.49,iron) end
    for i=-4,4 do
        local z=i*1.65
        k:box(0.042,1.49,z,0.065,1.65,0.053,trim)
        if i%2==0 then
            for j=0,4 do k:box(0.063,1.1+j*0.094,z+0.78,0.058,0.052,1.07,iron) end
        end
    end
    for s=-1,1,2 do tunnel(k:at(0.13,0,half*s,90),s==-1) end
end
