local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local key = require("games.linden.klint.rental.key")
local steel,iron,zinc = M.iron+0x293337,M.iron+0x454947,0x939892
local ochre,brass,paper = M.iron+0x9d672f,0xbd9a63,0xe3dbc6
local walnut = M.planks+0x684a39

-- Keep the tagged sets inside the booth and leave empty hooks for cars already out.
local function keys(k)
    k:bevel(0,0,0,1.26,1.08,0.125,steel,0.026)
    Paint.face(k,0,0,0.064,1.18,1,0x8c8271)
    for row=0,2 do
        local y=0.4-row*0.308
        k:box(0,y,0.078,1.13,0.04,0.021,iron)
        for col=-2,2 do
            local x=col*0.223
            k:rod(x,y,0.09,x,y,0.146,0.013,brass,8)
            if (row+col*2)%5~=1 then
                k:box(x,y-0.123,0.121,0.052,0.084,0.024,steel)
                k:box(x,y-0.183,0.12,0.018,0.051,0.016,zinc)
                k:box(x+0.052,y-0.124,0.128,0.046,0.097,0.012,row==1 and 0x4c6a65 or 0xc98a3b)
                if k.detail==0 then
                    k:loop(x+0.013,y-0.046,0.121,0.042,0.042,0.006,zinc,true,12)
                    Paint.face(k,x+0.052,y-0.131,0.136,0.031,0.052,paper)
                end
            end
        end
    end
end

local function office(k)
    k:box(0,0.45,-0.884,4.27,0.81,0.49,steel)
    k:bevel(0,0.896,-0.88,4.31,0.078,0.56,walnut,0.02)
    keys(k:at(-1.22,1.67,-1.03))
    for j=0,2 do
        k:box(1.34,0.94+j*0.44,-0.903,1.34,0.036,0.41,iron)
        if j<2 then
            for i=-4,4-j do
                local x,y = 1.34+i*0.128,1.148+j*0.44
                k:box(x,y,-0.904,0.114,0.38,0.37,(i+j)%3==0 and 0x6a4830 or 0x30414a)
                Paint.face(k,x,y+0.061,-0.716,0.084,0.154,paper)
                if k.detail==0 then k:rod(x,y-0.107,-0.72,x,y-0.107,-0.71,0.023,steel,10) end
            end
        end
    end
    for s=-1,1,2 do k:box(1.34+s*0.67,1.38,-0.903,0.035,0.94,0.42,steel) end
    k:bevel(0.03,1.07,-0.865,0.56,0.27,0.445,iron,0.026)
    k:box(0.03,1.099,-0.628,0.47,0.089,0.04,steel)
    Paint.sheet(k,0.03,1.065,-0.597,0.33,0.155,paper)
end

local function window(k)
    k:bevel(-0.834,1.12,1.211,0.31,0.039,0.201,steel,0.013)
    k:box(-0.834,1.276,1.222,0.087,0.285,0.072,iron)
    k:bevel(-0.834,1.421,1.237,0.603,0.364,0.053,steel,0.012)
    k:box(-0.834,1.4,1.267,0.26,0.17,0.033,iron)
    k:box(-0.834,1.424,1.209,0.579,0.337,0.006,0x0159868b)
    k:bevel(0.137,1.106,1.39,0.83,0.012,0.481,0x223d3d,0.029)
    k:bevel(0.786,1.175,1.435,0.268,0.15,0.269,steel,0.032,0.018,true)
    Paint.sheet(k,0.786,1.251,1.37,0.207,0.095,0x0177bfb1)
    if k.detail>0 then return end
    for i=-1,1 do
        for j=-1,1 do
            k:box(0.786+i*0.058,1.257,1.484+j*0.035,0.044,0.013,0.024,j==1 and brass or zinc)
        end
        Paint.face(k,-0.834,1.424+i*0.032,1.286,0.175,0.015,steel)
    end
    local form=k:at(0.136,1.112,1.39,-9)
    form:box(0,0.006,0,0.244,0.012,0.331,walnut)
    Paint.sheet(form,0,0.013,0,0.222,0.305,paper)
    form:box(0,0.017,-0.142,0.107,0.01,0.034,zinc)
    for j=-3,3 do Paint.sheet(form,0,0.015,j*0.032,0.18,0.005,steel) end
    form:rod(0.149,0.007,-0.041,0.165,0.007,0.109,0.007,brass,8)
    Coffee.pappbecher(k:at(-0.41,1.1,1.127))
    Coffee.kassenbon(k:at(0.566,1.1,1.511,15))
end

local function booth(k)
    k:box(0,0.046,0,4.54,0.048,2.55,iron)
    k:box(0,1.34,-1.2,4.52,2.56,0.14,M.planks+0x755238)
    k:box(0,0.535,1.15,4.52,0.998,0.26,steel)
    k:bevel(0,1.06,1.303,4.58,0.08,0.754,M.concrete+0x968673,0.022,0.011,true)
    k:bevel(0,2.81,0,4.96,0.38,3.17,ochre,0.052,0.019,true)
    for s=-1,1,2 do
        k:box(s*2.195,1.34,0,0.14,2.56,2.46,iron)
        k:box(s*1.903,1.83,1.215,0.59,1.59,0.105,M.glass+0x405253)
        k:box(s*1.58,1.83,1.241,0.07,1.59,0.131,steel)
    end
    if k.detail>1 then return end
    key(k:at(-1.91,2.81,1.623))
    k:box(0,2.599,0,4.76,0.044,3.035,steel)
    k:box(0,2.547,0.914,2.36,0.071,0.2,0x01ffdeaf)
    k:box(0,0.971,1.29,4.41,0.019,0.048,brass)
    k:box(0,0.122,1.3,4.48,0.128,0.056,iron)
    for i=-2,2 do
        k:bevel(i*0.87,0.563,1.29,0.851,0.724,0.04,iron,0.012)
    end
    for s=-1,1,2 do
        k:box(2.208*s,1.83,1.257,0.095,1.59,0.125,steel)
        for i=1,5 do Paint.face(k,1.903*s,1.45+0.073*i,1.271,0.45,0.029,zinc) end
    end
    office(k)
    window(k)
end

return function(site)
    site.part(booth,131,13040,180)
    site.solid(131,13040,4.52,2.54,1.05)
    site.solid(131,13038.697,4.58,0.754,0.08,1.02)
    site.solid(131,13041.2,4.52,0.14,2.56,0.06)
    site.solid(131,13040,4.96,3.17,0.42,2.58)
    for s=-1,1,2 do
        site.solid(131+s*2.19,13040,0.14,2.46,2.56,0.06)
        site.solid(131+s*1.91,13038.77,0.71,0.15,1.59,1.035)
    end
    site.light(131,2.39,13038.79,4.5,0xffdeba,1.5)
    site.sign("CONWAY CAR RENTAL",130.74,2.81,13038.39,180,0.22,0xffedcb)
end
