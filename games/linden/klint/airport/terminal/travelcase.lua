local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local hide,grain,strap = M.plaster+0x5c3628, M.plaster+0x724431, 0x36241e
local brass,edge,welt = M.iron+0xa28658, 0xc3ac78, 0x211c1a

local function fold(k,x,w,y,z,h,d,color)
    local l,r=x-w/2,x+w/2
    k:tri(l,y,z,l,h,d,r,h,d,color)
    k:tri(l,y,z,r,h,d,r,y,z,color)
end

local function tag(k)
    local paper=0xdecfab
    k:cord(0.005,strap,{0.145,1.365,0, 0.181,1.345,0.068, 0.102,1.344,0.225,
        0.135,1.345,0.081, 0.151,1.36,-0.02})
    k:post(0.102,1.342,0.225,0.012,0.004,brass)
    fold(k,0.102,0.128,1.341,0.197,1.341,0.274,paper)
    fold(k,0.102,0.128,1.341,0.274,1.304,0.369,paper)
    fold(k,0.102,0.128,1.304,0.369,1.146,0.369,paper)
    Paint.face(k,0.102,1.272,0.371,0.128,0.026,0xa13d2a)
    Paint.face(k,0.091,1.237,0.371,0.078,0.009,strap)
    for i=-5,5 do
        Paint.face(k,0.102+i*0.009,1.193,0.371,i%3==0 and 0.007 or 0.003,0.049,welt)
    end
end

local function hardware(k,s)
    k:bevel(0.167*s,1.336,0,0.066,0.024,0.097,brass,0.012)
    k:rod(0.159*s,1.348,0,0.128*s,1.398,0,0.014,brass,7)
    local face=k:at(0,0,0,s==1 and 0 or 180)
    for t=-1,1,2 do
        local x=0.278*t
        fold(face,x,0.067,1.343,0.272,1.302,0.362,strap)
        fold(face,x,0.067,1.302,0.362,0.921,0.362,strap)
        fold(face,x,0.067,0.921,0.362,0.891,0.276,strap)
        face:box(x,1.111,0.369,0.084,0.108,0.025,brass)
        Paint.face(face,x,1.111,0.384,0.056,0.076,welt)
        face:box(x,1.122,0.389,0.042,0.059,0.014,edge)
        for _,y in ipairs({0.98,1.26}) do
            Paint.face(face,x,y,0.364,0.015,0.015,edge,45)
        end
        for _,y in ipairs({0.95,1.27}) do
            k:bevel(t*0.381,y,s*0.302,0.101,0.069,0.11,brass,0.043,0.01,true)
        end
    end
    Paint.sheet(k,s*0.278,1.343,0,0.067,0.544,strap)
    for i=-7,7 do Paint.sheet(k,s*0.256,1.345,i*0.034,0.004,0.017,0x99775a) end
end

-- The case lies on the rollers. Two shells close against one continuous gasket.
return function(k)
    if k.detail>1 then return end
    if k.detail>0 then
        k:box(0,1.11,0,0.86,0.45,0.71,hide)
        k:box(0,1.12,0,0.865,0.025,0.716,welt)
        return
    end
    k:bevel(0,0.998,0,0.86,0.226,0.71,hide,0.083,0.036,true)
    k:bevel(0,1.22,0,0.86,0.23,0.71,grain,0.083,0.034,true)
    k:bevel(0,1.11,0,0.871,0.042,0.72,welt,0.085,0.007,true)
    k:bevel(0,1.115,0,0.874,0.009,0.723,brass,0.086,0.003)
    k:rod(-0.141,1.398,0,0.141,1.398,0,0.026,strap,10)
    for s=-1,1,2 do hardware(k,s) end
    tag(k)
end
