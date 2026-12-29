local M = require("games.linden.scenery.materials")
local navy, brass = 0x192f44,0xd5a45e

-- Leave a four-metre cross hall between the offices and the secure rear rooms.
return function(site,wall)
    local function room(id,name,left,right,z,x,access)
        local width=1.8
        local dir=z==6.5 and 1 or -1
        local a,b=x-width/2,x+width/2
        wall((left+a)/2,z,a-left,0.24)
        wall((b+right)/2,z,right-b,0.24)
        local door=site.door(id,x,z,0,width,"steel",0)
        door.automatic,door.teamOnly,door.access=true,false,access
        local w=math.max(2.07,#name*0.244)
        site.part(function(k)
            k:box(0,4.6,0,width,3.51,0.22,M.plaster+0xc1bdac)
            k:box(0,3.23,0.16,w,0.62,0.12,navy)
            k:box(0,2.966,0.23,w,0.041,0.03,brass)
            k:box(1.13,1.44,0.15,0.15,0.31,0.076,navy)
            k:box(1.13,1.5,0.196,0.11,0.04,0.022,0x016fbfa8)
        end,x,z,dir==1 and 0 or 180)
        site.sign(name,x,3.24,z+dir*0.24,dir==1 and 0 or 180,0.241,0xffe6b7)
    end
    for _,z in ipairs({3.25,13.75}) do wall(112.8,z,0.24,6.5) end
    room(28,"OFFICE",105.8,112.8,6.5,110.85,"staff")
    room(29,"LOCKER ROOM",112.8,120,6.5,114.65,"station")
    room(30,"INTERROGATION",105.8,112.8,10.5,107.82,"staff")
    room(31,"ARMORY",112.8,120,10.5,114.65,"staff")
    site.part(function(k)
        k:box(0,3.91,0,14.18,0.18,16.9,M.plaster+0xc5c1ae)
        for i=-2,2 do k:box(0,3.799,1.69*i,14.05,0.035,0.039,0x797d79) end
        for _,x in ipairs({-3.54,3.54}) do
            for _,z in ipairs({-5.19,0,5.19}) do
                k:box(x,3.74,z,2.97,0.09,0.57,navy)
                k:box(x,3.68,z,2.89,0.05,0.49,0x01fff4dd)
            end
        end
    end,112.9,8.5,0)
    site.solid(112.9,8.5,14.18,16.9,0.18,3.82)
    for _,x in ipairs({109.36,116.44}) do
        for _,z in ipairs({3.31,8.5,13.69}) do site.light(x,3.49,z,6,0xfff0d7,1.4) end
    end
end
