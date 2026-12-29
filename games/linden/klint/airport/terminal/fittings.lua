local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local steel,brass,enamel = M.iron+0x293838,0xbd965b,0x24514d

local function sconce(k)
    if k.detail>1 then return end
    k:bevel(0,2.52,0,0.245,0.9,0.113,steel,0.026)
    k:post(0,2.22,0.131,0.086,0.6,0x01ffdda3,nil,16)
    for s=-1,1,2 do
        local y=2.515+s*0.303
        k:post(0,y-0.049,0.131,0.11,0.098,steel,nil,16)
        k:post(0,y-0.021,0.131,0.113,0.038,brass,nil,16)
        if k.detail==0 then
            k:rod(s*0.064,2.21,0.211,s*0.064,2.82,0.211,0.009,steel,6)
            k:rod(0,y+0.078*s,0.05,0,y+0.078*s,0.07,0.014,brass,8)
            for _,x in ipairs({-0.088,0.088}) do
                k:rod(x,2.515+s*0.392,0.051,x,2.515+s*0.392,0.061,0.011,brass,6)
            end
        end
    end
    if k.detail==0 then
        for i=-1,1 do k:post(0,2.51+i*0.143,0.131,0.105,0.013,steel,nil,16) end
    end
end

-- A pendant and a matching tiled floor join each pair of seats to the café table.
local function cafe(k)
    if k.detail>1 then return end
    Paint.sheet(k,0,0.032,0,4.84,3.54,steel)
    Paint.sheet(k,0,0.034,0,4.74,3.44,brass)
    Paint.sheet(k,0,0.036,0,4.69,3.39,M.concrete+0xb3a38b)
    for i=-5,5 do
        for j=-4,4 do
            if (i+j)%2==0 then Paint.sheet(k,i*0.413,0.039,j*0.36,0.413,0.36,M.concrete+0x53463f) end
        end
    end
    k:post(0,2.92,0,0.018,3.34,steel)
    k:post(0,6.16,0,0.143,0.1,steel)
    k:post(0,2.78,0,0.106,0.2,brass)
    k:post(0,2.49,0,0.426,0.33,enamel,0.11,18)
    k:post(0,2.445,0,0.43,0.054,brass,nil,18)
    k:post(0,2.428,0,0.383,0.018,0x01ffda94,nil,18)
    k:ball(0,2.425,0,0.089,0x01fff2c1)
end

local function cabinet(k)
    if k.detail>1 then return end
    k:box(0,0.57,0,2.29,1.08,0.64,M.planks+0x604538)
    k:box(0,1.126,0,2.35,0.093,0.72,0x95836f)
    k:box(0,0.091,0,2.3,0.135,0.65,steel)
    for i=-1,1 do
        k:box(i*0.746,0.6,0.324,0.717,0.87,0.03,enamel)
        k:box(i*0.746+0.259,0.792,0.367,0.024,0.19,0.05,brass)
    end
end

local function intercom(k)
    if k.detail>1 then return end
    k:post(0,1.14,0,0.099,0.055,steel)
    k:cord(0.014,steel,{0,1.19,0,0,1.36,0,0,1.44,0.08})
    k:ball(0,1.44,0.08,0.036,steel)
    k:box(0,1.18,0.089,0.042,0.018,0.012,0x0191c991)
end

return function(site)
    for _,x in ipairs({55.97,65}) do
        site.part(cafe,x,5.8,0)
        site.light(x,2.34,5.8,3.7,0xffd194,1.18)
    end
    for _,v in ipairs({{57.18,22.64,90},{57.18,27.7,90},{57.18,32.96,90},
                      {58.3,34.81,180},{70.59,17.334,0},{78.81,17.334,0},
                      {73.24,16.666,180},{80.76,16.666,180},{91.71,8.76,-90},
                      {91.71,14.68,-90},{94.24,6.33,180},{104.43,6.33,180}}) do
        site.part(sconce,unpack(v))
    end
    site.part(cabinet,58.8,47.41,180)
    site.solid(58.8,47.41,2.35,0.72,1.17)
    site.part(cabinet,105.27,13.13,-90)
    site.solid(105.27,13.13,0.72,2.35,1.17)
    site.part(intercom,90.59,23.39,-90)
end
