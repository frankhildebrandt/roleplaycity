local Routes = require("games.linden.klint.transit.routes")
local M = require("games.linden.scenery.materials")
local iron,steel,navy = M.iron+0x353838,M.iron+0x848786,M.iron+0x193342
local amber,ivory = M.iron+0xc4822d,0xe5dcc7

local function pole(k)
    if k.detail > 2 then return end
    k:post(0,0,0,0.062,3.35,iron)
    k:post(0,0,0,0.134,0.22,steel)
    k:bevel(0,2.88,0,1.14,0.79,0.14,navy,0.027,nil,true)
    k:bevel(0,3.32,0,1.14,0.111,0.155,amber,0.021,nil,true)
    if k.detail > 1 then return end
    k:bevel(0,1.59,0,0.41,0.68,0.14,steel,0.016)
    k:box(0,1.59,0.078,0.36,0.63,0.02,0xcac5b9)
    for i=0,5 do k:box(0,1.812-0.085*i,0.095,0.295,0.023,0.009,i==0 and amber or navy) end
end

local function landing(k)
    k:box(0,0.014,0.14,8.2,0.16,3.54,M.flags+0x837d70)
    if k.detail > 1 then return end
    for i=-3,3 do k:box(i*1.065,0.096,0.14,0.025,0.006,3.54,iron) end
    for s=-1,1,2 do
        k:bevel(s*3.39,0.36,-1.16,1.14,0.57,0.81,M.concrete+0x756e63,0.045)
        k:box(s*3.39,0.644,-1.16,0.99,0.028,0.68,M.soil+0x372c23)
        for i=-1,1 do
            k:oval(s*3.39+i*0.28,0.79,-1.16,0.295,0.24,0.3,6,M.leaves+0x354932)
        end
    end
end

local function shelter(k,raised)
    if k.detail == 3 then return end
    k:bevel(0,2.93,0,5.83,0.18,2.28,navy,0.033)
    k:box(0,2.83,1.118,5.83,0.069,0.067,amber)
    for i=-2,2 do k:box(i*1.35,1.51,-0.97,0.087,2.86,0.118,iron) end
    if k.detail > 1 then return end
    for i=-2,1 do
        local x = (i+0.5)*1.35
        k:box(x,1.49,-0.99,1.282,2.38,0.04,M.glass+0x536064)
        k:box(x,1.03,-0.942,1.3,0.058,0.036,steel)
    end
    k:bevel(1.996,1.45,-0.876,1.25,1.84,0.13,iron,0.023)
    k:box(0,2.826,0.19,3.63,0.044,0.26,0x18fff0cd)
    for x=-2,2,4 do k:rod(x,2.29,-0.96,x,2.83,0.66,0.044,steel) end
    for i=0,4 do
        k:bevel(-0.56,0.541,-0.64+i*0.114,3.19,0.066,0.097,M.planks+0x624935,0.012)
        k:bevel(-0.56,0.703+i*0.104,-0.727,3.19,0.082,0.076,M.planks+0x71523a,0.012)
    end
    for i=-2,2 do
        local x = -0.56+0.76*i
        k:box(x,0.328,-0.43,0.07,0.48,0.32,iron)
        k:rod(x,0.48,-0.19,x,0.767,-0.19,0.028,steel)
        k:rod(x,0.767,-0.19,x,0.767,-0.72,0.028,steel)
    end
    local y = raised and 0.15 or 0.094
    k:box(0,y+0.018,1.24,5.71,0.02,0.207,M.chalk+0xbd8f3d)
    if k.detail > 0 then return end
    for i=-4,4 do k:box(i*0.65,3.034,0,0.042,0.041,2.19,steel) end
    for i=0,4 do k:box(-1.9+i*0.214,y+0.01,0.45,0.13,0.011,0.19,0xada58a,33*i) end
end

local function build(site,p)
    local c,s = math.cos(p.yaw),math.sin(p.yaw)
    local function pos(u,v)
        return p.x+c*u+s*v,p.z-s*u+c*v
    end
    local x,z = pos(p.kind=="bay" and -1.42 or p.kind and 1.14 or 3.18,p.kind and 0 or p.id=="breakers" and 1.48 or 0.74)
    site.part(pole,x,z,p.degrees)
    site.solid(x,z,0.24,0.24,3.33)
    local label = #p.lines > 3 and "01 - 06" or "0"..table.concat(p.lines,"  0")
    for d=-1,1,2 do
        local angle = p.degrees+(d==1 and 0 or 180)
        site.sign(p.kind=="bay" and ("BAY "..p.platform) or "BUS",x+s*d*0.081,3.042,z+c*d*0.081,angle,0.239,ivory)
        site.sign(label,x+s*d*0.081,2.69,z+c*d*0.081,angle,0.211,0xffbb4e)
    end
    if p.kind then return end
    if p.id == "breakers" then
        site.part(landing,p.x,p.z,p.degrees)
        for d=-1,1,2 do
            x,z = pos(d*3.39,-1.16)
            site.solid(x,z,1.14,0.81,0.92,0,p.degrees)
        end
    end
    site.part(shelter,p.x,p.z,p.degrees,p.id~="breakers")
    x,z = pos(0,-0.97)
    site.solid(x,z,5.5,0.14,2.94,0,p.degrees)
    x,z = pos(-0.56,-0.43)
    site.solid(x,z,3.18,0.52,0.56,0,p.degrees)
    for i=0,3 do
        x,z = pos(-1.7+0.76*i,-0.397)
        site.seat(x,z,p.degrees+180)
    end
    x,z = pos(0,1.16)
    site.sign(p.name:upper(),x,2.949,z,p.degrees,0.159,ivory)
    site.light(p.x,2.67,p.z,5.3,0xf7dfb0,1.23)
end

return function(site)
    for _,p in ipairs(Routes.points) do
        if p.kind ~= "island" and p ~= Routes.shelter then build(site,p) end
    end
end
