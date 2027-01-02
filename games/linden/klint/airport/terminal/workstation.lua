local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local walnut, edge = M.planks+0x704c36, 0x482f24
local enamel, steel, recess = 0x28434b, M.iron+0x303a3d, 0x142129
local brass, silver, paper = 0xc3a36b, 0xa2aba8, 0xede4cc

local function slab(k,w,d)
    if k.detail>1 then
        k:box(0,0.736,0,w,0.106,d,walnut)
        return
    end
    k:bevel(0,0.758,0,w,0.062,d,walnut,0.017,0.008,true)
    k:bevel(0,0.706,0,w-0.032,0.046,d-0.032,edge,0.018,0.005)
    k:box(0,0.715,0,w-0.028,0.008,d-0.028,brass)
end

-- A deep file drawer and two shallow drawers, facing into the knee space.
local function pedestal(k)
    k:box(0,0.068,0,0.59,0.081,0.57,steel)
    k:bevel(0,0.391,0,0.66,0.584,0.64,enamel,0.014)
    if k.detail>1 then return end
    k:box(0,0.39,0.32,0.612,0.556,0.01,recess)
    local bottom=0.119
    for _,h in ipairs({0.232,0.146,0.146}) do
        local y=bottom+h-0.056
        k:bevel(0,bottom+h/2,0.34,0.6,h,0.034,walnut,0.006)
        if k.detail==0 then
            k:box(0,y,0.391,0.221,0.016,0.017,brass)
            for s=-1,1,2 do k:box(s*0.1,y,0.374,0.018,0.019,0.035,brass) end
            k:box(-0.207,y,0.36,0.112,0.048,0.007,brass)
            Paint.face(k,-0.207,y,0.365,0.099,0.032,paper)
            Paint.face(k,-0.216,y,0.366,0.063,0.006,edge)
        else
            k:box(0,y,0.375,0.221,0.016,0.04,brass)
        end
        bottom=bottom+h+0.009
    end
    k:rod(0.223,0.603,0.354,0.223,0.603,0.37,0.019,silver,10)
    Paint.face(k,0.223,0.603,0.371,0.005,0.022,recess)
end

-- Cast wing badge on the public face of the steel apron.
local function wings(k)
    k:rod(0,0,0,0,0,0.016,0.158,brass,24)
    k:rod(0,0,0.016,0,0,0.022,0.14,recess,24)
    for s=-1,1,2 do
        for i=0,2 do
            local w=0.31-i*0.062
            Paint.face(k,s*(0.175+w/2),0.065-i*0.064,0.004,w,0.039,brass)
        end
        Paint.face(k,s*0.053,0.017,0.024,0.12,0.03,brass,-s*21)
        Paint.face(k,s*0.019,-0.082,0.024,0.05,0.019,brass,-s*24)
    end
    Paint.face(k,0,0.004,0.025,0.031,0.208,brass)
end

local function apron(k,w,front)
    k:box(0,0.41,0,w,0.55,0.064,recess)
    if k.detail>1 then return end
    k:box(0,0.167,0.032,w+0.01,0.076,0.042,steel)
    k:box(0,0.638,0.034,w+0.01,0.021,0.027,brass)
    k:box(0,0.416,0.037,w-1.42,0.404,0.032,enamel)
    for s=-1,1,2 do
        local x=s*(w/2-0.348)
        k:box(x,0.416,0.037,0.674,0.404,0.032,enamel)
        if k.detail==0 then
            for i=-2,2 do
                Paint.face(k,x,0.41+i*0.047,0.055,0.41,0.019,recess)
                k:box(x,0.42+i*0.047,0.058,0.416,0.012,0.016,0x4a6267)
            end
        end
    end
    if front then wings(k:at(0,0.416,0.053)) end
end

-- Visitor side. Keep the centre of the mat open for handing over documents.
local function documents(k)
    k:bevel(0,0.004,0,0.84,0.008,0.336,0x1d3430,0.022)
    Paint.sheet(k,0,0.009,0,0.8,0.297,0x907954)
    Paint.sheet(k,0,0.01,0,0.794,0.291,0x26453f)
    local book=k:at(-0.219,0.011,0.012,-17)
    book:box(0,0.005,0,0.091,0.01,0.128,0x632930)
    Paint.sheet(book,0,0.011,-0.041,0.055,0.006,brass)
    book:post(0,0.01,0.007,0.017,0.002,brass,nil,10)
    Paint.sheet(book,0,0.013,0.007,0.039,0.003,0x632930)
    k:post(0.339,0.01,0.035,0.041,0.014,brass,0.035,12)
    k:tube(0.339,0.023,0.035,0.32,0.071,0.049,0.02,0.012,8,recess)
    k:rod(0.32,0.07,0.049,0.278,0.175,0.08,0.007,brass,6)
    k:cord(0.003,recess,{0.278,0.175,0.08,0.22,0.074,0.086,0.217,0.025,0.084,
        0.235,0.014,0.072,0.27,0.014,0.042,0.332,0.023,0.034})
end

local function reader(k)
    k:bevel(0,0.048,0,0.306,0.096,0.283,recess,0.028,0.014,true)
    k:bevel(0,0.101,0,0.297,0.025,0.272,0x6a7779,0.016)
    Paint.sheet(k,0,0.115,0,0.246,0.2,0x112630)
    Paint.sheet(k,0,0.116,0,0.215,0.163,M.glass+0x335361)
    k:box(0,0.133,0.096,0.241,0.039,0.023,recess)
    k:box(0,0.127,0.082,0.213,0.009,0.007,0x018be2d3)
    for i=0,5 do Paint.face(k,0,0.029+i*0.009,0.142,0.135,0.004,0x425057) end
    k:box(0.098,0.069,-0.142,0.019,0.008,0.003,0x0193ddab)
end

local function files(k)
    k:bevel(0,0.018,0,0.43,0.036,0.33,steel,0.012)
    for i=0,3 do
        k:box(0,0.107,0.15-i*0.1,0.406,0.15,0.012,enamel)
    end
    for i,color in ipairs({0xd0a76e,0x7f9e99,0xb17e53}) do
        local z=0.2-i*0.1
        local h=0.241+i*0.011
        k:box(0,h/2+0.036,z,0.359,h,0.033,color)
        k:box(0,h+0.036,z,0.345,0.005,0.024,paper)
        k:box((i-2)*0.111,h+0.046,z+0.014,0.099,0.032,0.006,color)
        Paint.face(k,(i-2)*0.111,h+0.051,z+0.018,0.078,0.014,paper)
    end
end

-- Route the lamp, notebook, radio and reader leads through two cable ports.
local function cables(k)
    for _,p in ipairs({{-0.657,0.348},{1.571,-0.332}}) do
        k:post(p[1],0,p[2],0.042,0.004,silver,nil,12)
        k:post(p[1],0.004,p[2],0.035,0.002,recess,nil,12)
    end
    k:box(-0.33,0.013,-0.039,0.032,0.014,0.016,recess)
    k:cord(0.004,recess,{-0.34,0.013,-0.039,-0.379,0.008,-0.037,-0.4,0.006,-0.021,
        -0.445,0.005,0.064,-0.51,0.005,0.273,-0.536,0.005,0.32,-0.565,0.005,0.344,
        -0.602,0.005,0.35,-0.655,0.009,0.348})
    k:cord(0.004,recess,{-1.36,0.014,0.245,-1.397,0.007,0.282,-1.412,0.005,0.321,
        -1.408,0.005,0.355,-1.39,0.005,0.384,-1.359,0.005,0.4,-1.3,0.005,0.418,
        -1.205,0.005,0.425,-0.895,0.005,0.363,-0.765,0.005,0.348,-0.674,0.009,0.348})
    k:cord(0.005,recess,{1.428,0.055,-0.72,1.56,0.008,-0.689,1.615,0.006,-0.53,1.57,0.009,-0.333})
    k:cord(0.005,recess,{0.947,0.039,-0.113,1.024,0.006,-0.117,1.129,0.006,-0.228,
        1.382,0.006,-0.317,1.555,0.009,-0.333})
end

-- The existing notebook lid leans back fourteen degrees. Follow its face with the asset label.
local function notebook(k)
    for s=-1,1,2 do k:rod(s*0.134,0.022,0.135,s*0.181,0.022,0.135,0.017,silver,10) end
    local function strip(x,y,w,h,depth,color)
        local z=0.178+(y-0.143)*math.tan(math.rad(14))+depth
        local u,v=x+w,y+h
        local edgeZ=z+h*math.tan(math.rad(14))
        k:tri(x,y,z,u,y,z,u,v,edgeZ,color)
        k:tri(x,y,z,u,v,edgeZ,x,v,edgeZ,color)
    end
    strip(0.092,0.059,0.086,0.035,0,0xccc6ae)
    for i=0,11 do strip(0.098+i*0.006,0.066,0.002+i%3*0.001,0.021,0.001,recess) end
end

local function accessories(k)
    files(k:at(1.379,0,0.208,-90))
    reader(k:at(0.804,0,-0.113))
    documents(k:at(0.087,0,0.295))
    if k.detail>0 then return end
    cables(k)
    notebook(k:at(-0.11,0,-0.12))
    local lamp=k:at(-1.28,0,0.19,134)
    lamp:post(0,0.498,0.158,0.022,0.013,brass,0.019,10)
    lamp:post(0,0.51,0.158,0.013,0.019,recess,nil,8)
    lamp:rod(-0.037,0.298,-0.032,0.037,0.298,-0.032,0.009,steel,6)
    k:bevel(-0.442,0.002,-0.206,0.198,0.004,0.236,recess,0.018)
    k:oval(-0.441,0.016,-0.221,0.034,0.019,0.057,10,0x566268)
    k:box(-0.441,0.034,-0.201,0.008,0.009,0.021,recess)
    k:box(0.389,0.012,-0.298,0.117,0.024,0.077,steel)
    Paint.sheet(k,0.389,0.025,-0.298,0.102,0.063,0x642e35)
    k:bevel(0.401,0.013,-0.196,0.084,0.026,0.054,edge,0.007)
    k:post(0.401,0.026,-0.196,0.014,0.052,brass,0.011,8)
    k:post(0.401,0.077,-0.196,0.019,0.036,0x672c25,0.027,10)
    k:loop(-0.972,0.001,-0.317,0.047,0.048,0.002,edge,false,12)
end

local function chair(k)
    k:post(0,0.155,0,0.058,0.06,recess,nil,12)
    k:post(0,0.294,0,0.056,0.032,steel,0.084,10)
    k:box(0,0.331,0,0.23,0.041,0.247,recess)
    k:rod(-0.071,0.333,0.039,-0.246,0.288,0.119,0.009,silver,6)
    k:bevel(-0.25,0.287,0.119,0.056,0.023,0.086,steel,0.009)
    for s=-1,1,2 do
        k:box(s*0.295,0.485,0,0.054,0.096,0.061,silver)
        k:box(s*0.295,0.578,0,0.058,0.093,0.066,recess)
        k:box(s*0.295,0.596,0.038,0.023,0.018,0.015,brass)
    end
end

local function workstation(k)
    slab(k,3.54,1.04)
    slab(k:at(1.34,0,-1.34,90),1.64,0.86)
    apron(k:at(0,0,0.404),3.37,true)
    apron(k:at(1.66,0,-0.85,90),2.44,false)
    pedestal(k:at(-1.36,0,0,180))
    pedestal(k:at(1.324,0,-1.78,-90))
    k:box(1.48,0.358,0.23,0.11,0.65,0.12,steel)
    if k.detail<2 then accessories(k:at(0,0.789,0)) end
    if k.detail==0 then chair(k:at(-0.10,0,-1.19)) end
end

return workstation
