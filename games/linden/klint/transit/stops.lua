local Seating = require("games.linden.scenery.city.seating")
local Paint = require("games.linden.scenery.traces.paint")
local Routes = require("games.linden.klint.transit.routes")
local M = require("games.linden.scenery.materials")
local evergreens = require("games.linden.scenery.planter.evergreens")
local leaves = M.palette(M.leaves,{0x22341f,0x2c4029,0x354932,0x4a6240,0x5f7850})
local iron,steel,navy = M.iron+0x353838,M.iron+0x848786,M.iron+0x193342
local amber,ivory = M.iron+0xc4822d,0xe5dcc7

local extension,roofDepth = 0.36,2.28

-- A short steel arm carries the board past the eaves without moving the timetable or foot.
local function drawPole(k,offset)
    if k.detail > 2 then return end
    local simple = offset>0 and k.detail>0
    k:post(0,0,0,0.062,offset>0 and 2.39 or 3.35,iron,nil,simple and 4 or 6)
    k:post(0,0,0,0.134,0.22,steel,nil,simple and 6 or 8)
    if offset>0 then k:rod(0,2.34,0,offset,2.55,0,0.052,steel,simple and 4 or 8) end
    k:bevel(offset,2.88,0,1.14,0.79,0.14,navy,0.027,nil,true)
    k:bevel(offset,3.32,0,1.14,0.111,0.155,amber,0.021,nil,true)
    if k.detail > 1 then return end
    k:bevel(0,1.59,0,0.41,0.68,0.14,steel,0.016)
    k:box(0,1.59,0.078,0.36,0.63,0.02,0xcac5b9)
    for i=0,5 do k:box(0,1.812-0.085*i,0.095,0.295,0.023,0.009,i==0 and amber or navy) end
end

local function pole(k) drawPole(k,0) end
local function offsetPole(k) drawPole(k,extension) end

local function landing(k)
    k:box(0,0.014,0.14,8.2,0.16,3.54,M.flags+0x837d70)
    if k.detail > 1 then return end
    local near = k.detail == 0
    for i=-3,3 do k:box(i*1.065,0.096,0.14,0.025,0.006,3.54,iron) end
    for s=-1,1,2 do
        k:bevel(s*3.39,0.36,-1.16,1.14,0.57,0.81,M.concrete+0x756e63,0.045)
        k:box(s*3.39,0.644,-1.16,0.99,0.028,0.68,M.soil+0x372c23)
        evergreens(k:at(s*3.39,0.658,-1.16),1.08,2,0.3,0.38,leaves,near and 5 or 8,near and 13 or nil)
    end
end

local function seatX(i)
    return -1.7+0.76*i
end

local rub = {1,0.83,1.08,0.79,0.92,0.66,0.94}

-- Heels rub the slabs as riders stand. More seats show wear at interchanges.
local function scuffs(k,y,p)
    local seed = math.floor(p.x*17+p.z*31)
    for i=0,#p.lines-1 do
        local x = seatX((seed+i)%4)
        local turn = (seed+7*i)%23-11
        for side=-1,1,2 do
            local reach = (seed+5*side+3*i)%9
            local sole = k:at(x+side*0.13,y+0.007,0.145+reach*0.016,turn+side*14)
            Paint.spot(sole,0,0,0,0.088,0.13+reach*0.006,M.flags+0x918b7d,rub)
            local heel = side*0.024
            sole:tri(heel-0.023,0.003,-0.06,heel,0.003,0.057,heel+0.026,0.003,-0.041,M.wear+0x615e56)
        end
    end
end

local function shelter(k,y,p)
    if k.detail == 3 then return end
    k:bevel(0,2.93,0,5.83,0.18,roofDepth,navy,0.033)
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
    for x=-2.7,2.7,5.4 do k:rod(x,2.29,-0.96,x,2.83,0.66,0.044,steel) end
    Seating.bench(k:at(-0.56,y,-0.397,180),true)
    k:box(0,y+0.017,1.24,5.71,0.03,0.207,M.chalk+0xbd8f3d)
    if k.detail > 0 then return end
    for i=-4,4 do k:box(i*0.65,3.034,0,0.042,0.041,2.19,steel) end
    scuffs(k,y,p)
end

local function build(site,p)
    local c,s = math.cos(p.yaw),math.sin(p.yaw)
    local function pos(u,v)
        return p.x+c*u+s*v,p.z-s*u+c*v
    end
    local side = p.kind=="bay" and -1.42 or p.kind and 1.14 or 3.18
    local depth = p.kind and 0 or p.id=="breakers" and 1.48 or 0.74
    local besideRoof = not p.kind and depth<roofDepth/2
    local x,z = pos(side,depth)
    local post = site.post(besideRoof and offsetPole or pole,x,z,p.degrees,0.24,3.33,60)
    if besideRoof then x,z = pos(side+extension,depth) end
    local label = #p.lines > 3 and "01 - 06" or "0"..table.concat(p.lines,"  0")
    for d=-1,1,2 do
        local angle = p.degrees+(d==1 and 0 or 180)
        site.sign(p.kind=="bay" and ("BAY "..p.platform) or "BUS",x+s*d*0.081,3.042,z+c*d*0.081,angle,0.239,ivory,post)
        site.sign(label,x+s*d*0.081,2.69,z+c*d*0.081,angle,0.211,0xffbb4e,post)
    end
    if p.kind then return end
    if p.id == "breakers" then
        site.part(landing,p.x,p.z,p.degrees)
        for d=-1,1,2 do
            x,z = pos(d*3.39,-1.16)
            site.solid(x,z,1.14,0.81,0.92,0,p.degrees)
        end
    end
    local floor = p.id=="breakers" and 0.094 or 0.15
    site.part(shelter,p.x,p.z,p.degrees,floor,p)
    x,z = pos(0,-0.97)
    site.solid(x,z,5.5,0.14,2.94,0,p.degrees)
    x,z = pos(-0.56,-0.43)
    site.solid(x,z,3.19,0.61,0.95,floor,p.degrees)
    for i=0,3 do
        x,z = pos(seatX(i),-0.397)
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
