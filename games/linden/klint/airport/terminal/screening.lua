local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local bevel = require("games.linden.scenery.city.bevel")
local S = {}
local shadow, rubber, steel = 0x141b1d, 0x262f30, 0x8e9997
local shell, trim, lamp = 0xadafa4, M.iron+0x30444a, 0x0154ce8c

-- Rotate the standard rolled box so its round corners face the passenger.
function S.fascia(k,x,y,z,w,h,d,color,r)
    if k.detail>0 then return k:box(x,y,z,w,h,d,color) end
    local face={g=k.g,detail=0}
    function face:tri(a,b,c,e,f,g,i,j,l,paint)
        k:tri(x+a,y-c,z+b,x+e,y-g,z+f,x+i,y-l,z+j,paint)
    end
    bevel(face,0,0,0,w,d,h,color,r,math.min(0.018,d*0.25),true)
end

-- Recess the longitudinal edge strips beside the detector feet.
local function mat(k)
    k:bevel(0,0.033,0,2.1,0.017,3.6,rubber,k.detail==0 and 0.058 or 0,0.007)
    if k.detail>0 then return end
    Paint.sheet(k,0,0.043,0,1.873,3.46,0x151d1d)
    for i=-20,20 do
        Paint.sheet(k,0,0.045,i*0.083,1.85,0.061,0x2a3434)
        Paint.sheet(k,0,0.046,i*0.083+0.026,1.85,0.008,0x394342)
    end
    for s=-1,1,2 do
        Paint.sheet(k,s*0.965,0.044,0,0.019,3.45,0x77705a)
        Paint.sheet(k,0,0.044,s*1.759,1.83,0.016,0x586161)
    end
end

local function column(k,s)
    local x=s*1.14
    local r=k.detail==0 and 0.058 or 0
    k:bevel(x,1.39,0,0.27,2.28,0.86,shell,r,0.022,true)
    k:bevel(x,0.17,0,0.35,0.288,1.01,trim,r,0.021,true)
    k:bevel(x,0.347,0,0.315,0.105,0.948,rubber,r,0.017)
    if k.detail>0 then return end
    k:bevel(x,0.083,0,0.347,0.026,1.008,steel,0.063,0.005)
    local inner=k:at(x,0,0,-s*90)
    Paint.face(inner,0,1.426,0.137,0.622,1.966,0x777f79)
    Paint.face(inner,0,1.426,0.139,0.603,1.95,0xbfc0b6)
    for i=0,4 do
        local y=0.59+0.412*i
        Paint.face(inner,0,y,0.141,0.58,0.012,0x909893)
        for t=-1,1,2 do
            Paint.face(inner,t*0.261,y+0.046,0.142,0.014,0.014,trim)
        end
    end
    for t=-1,1,2 do
        Paint.face(inner,t*0.347,1.429,0.137,0.034,1.96,trim)
        for _,y in ipairs({0.697,1.186,1.675,2.164}) do
            Paint.face(inner,t*0.347,y,0.139,0.022,0.087,shadow)
        end
    end
end

local function controls(k)
    S.fascia(k,0,2.627,0.446,1.86,0.221,0.072,trim,0.044)
    Paint.face(k,0,2.627,0.484,0.52,0.086,shadow)
    for i=-3,3 do Paint.face(k,i*0.066,2.627,0.486,0.052,0.049,lamp) end
    if k.detail>0 then return end
    for i=0,6 do Paint.face(k,-0.746+i*0.032,2.627,0.484,0.013,0.098,shadow) end
    Paint.face(k,0.527,2.627,0.484,0.392,0.148,shadow)
    Paint.face(k,0.448,2.627,0.486,0.192,0.102,0x01416860)
    for i=0,4 do Paint.face(k,0.38+i*0.031,2.617,0.488,0.02,0.024+i*0.008,0x01a0cdb8) end
    for i=0,2 do
        for s=-1,1,2 do Paint.face(k,0.583+i*0.047,2.627+s*0.026,0.486,0.032,0.035,steel) end
    end
    for s=-1,1,2 do k:rod(s*0.83,2.627,0.481,s*0.83,2.627,0.487,0.014,steel,6) end
end

local function sensors(k,x)
    k:box(x,1.427,0.428,0.157,1.981,0.054,trim)
    Paint.face(k,x,2.163,0.457,0.081,0.105,lamp)
    if k.detail>0 then return end
    Paint.face(k,x,1.381,0.457,0.075,1.272,shadow)
    for i=0,12 do
        Paint.face(k,x,0.798+i*0.097,0.46,0.049,0.071,0x354849)
    end
    for _,y in ipairs({0.591,2.321}) do
        Paint.face(k,x,y,0.457,0.096,0.084,shadow)
        k:rod(x,y,0.456,x,y,0.461,0.028,0x384950,8)
        Paint.face(k,x-0.007,y+0.009,0.463,0.012,0.012,steel)
    end
    Paint.face(k,x,0.19,0.507,0.196,0.112,shadow)
    for i=-1,1 do Paint.face(k,x,0.19+i*0.03,0.51,0.17,0.012,steel) end
end

function S.detector(k)
    if k.detail>1 then return end
    mat(k)
    S.fascia(k,0,2.63,0,2.56,0.32,0.89,shell,0.086)
    for s=-1,1,2 do
        column(k,s)
        local face=k:at(0,0,0,s==1 and 0 or 180)
        controls(face)
        for t=-1,1,2 do sensors(face,t*1.14) end
    end
end

return S
