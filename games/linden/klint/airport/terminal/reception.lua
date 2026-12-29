local F=require("games.linden.klint.airport.terminal.fixtures")
local M=require("games.linden.scenery.materials")

local function planter(k)
    if k.detail>1 then return end
    k:post(0,0.04,0,0.43,0.66,M.concrete+0x9c9484,0.54,12)
    k:post(0,0.7,0,0.49,0.02,0x423629,nil,12)
    for i=1,13 do
        local f=k:at(0,0,0,i*137)
        local y=1.46+i%4*0.23
        f:rod(0,0.73,0,0,y,0.35,0.021,0x596441)
        local color = i%2==0 and 0x345443 or 0x597053
        for s=-1,1,2 do
            f:tri(0,1.1,0.15,s*0.19,y,0.41,0,y+0.12,0.79,color)
            f:tri(0,1.1,0.15,0,y+0.12,0.79,s*0.19,y,0.41,color)
        end
    end
end

local function tableTop(k)
    k:post(0,0.05,0,0.35,0.09,0x353c3a)
    k:post(0,0.14,0,0.07,0.61,0x707975)
    k:post(0,0.75,0,0.66,0.08,M.planks+0x805a40,nil,16)
    k:post(0.25,0.83,0.14,0.052,0.15,0x254244,0.07)
    k:post(0.25,0.98,0.14,0.075,0.021,0xe5decf)
end

return function(site)
    F.sign(site,"MEETING POINT",77,3.55,13.8,180,6.6)
    F.sign(site,"INFORMATION",88.16,4.12,11.4,180,4.87)
    F.desk(site,88.16,11.8,4.24)
    F.seats(site,89.3,5.5,180,5)
    for _,z in ipairs({5.5,10.5}) do F.seats(site,77,z,180,6) end
    for _,x in ipairs({73.5,80.5}) do
        site.part(planter,x,9.28,0)
        site.solid(x,9.28,1.04,1.04,0.74)
    end
    for _,x in ipairs({55.97,65}) do
        site.part(tableTop,x,5.8,0)
        site.solid(x,5.8,1.32,1.32,0.83)
        for s=-1,1,2 do F.seats(site,x+s*1.35,5.8,s*90,2,site.pads) end
    end
end
