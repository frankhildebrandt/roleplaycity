local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local steel,teal,white = 0x87908d,0x345551,0xe2dfd2

local function basin(k)
    k:post(0,0.96,0.05,0.238,0.009,steel,nil,16)
    k:post(0,0.969,0.05,0.216,0.006,0xaab3ac,nil,16)
    k:post(0,0.975,0.05,0.032,0.005,0x454947)
    k:post(0,0.96,-0.22,0.026,0.23,steel)
    k:rod(0,1.19,-0.22,0,1.19,0.03,0.026,steel)
    k:post(0,1.14,0.03,0.028,0.061,steel)
    k:box(0,1.71,-0.32,0.954,1.15,0.07,M.glass+0x839d9d)
    k:box(0,1.71,-0.357,0.99,1.19,0.038,steel)
    k:rod(-0.4,1.84,-0.279,-0.14,2.2,-0.279,0.009,0xc0d3ca)
    k:box(0,0.48,0.316,0.981,0.69,0.033,M.plaster+0x496b66)
    k:box(0,0.693,0.351,0.191,0.025,0.054,steel)
end

local function soap(k)
    k:box(0,1.28,-0.21,0.147,0.266,0.153,white)
    k:box(0,1.28,-0.128,0.056,0.125,0.015,0x46635d)
    k:box(0,1.17,-0.117,0.126,0.058,0.066,steel)
    k:post(0,1.113,-0.11,0.018,0.042,0x343a3b)
end

return function(k)
    k:box(0,0.87,0,3.15,0.18,0.73,white)
    k:box(0,0.41,0,3,0.82,0.62,teal)
    k:box(0,1.6,-0.409,3.34,2,0.133,M.plaster+0x73968c)
    if k.detail>1 then return end
    for i=-5,5 do Paint.face(k,i*0.302,1.74,-0.34,0.009,1.69,0xced0ba) end
    for i=0,8 do Paint.face(k,0,0.976+i*0.2,-0.339,3.34,0.009,0xced0ba) end
    k:box(0,2.38,-0.25,3.22,0.099,0.19,0x243b3d)
    k:box(0,2.354,-0.2,3.11,0.083,0.15,0x01fff3dd)
    for i=-1,1 do basin(k:at(i,0,0)) end
    for s=-1,1,2 do soap(k:at(s*0.5,0,0)) end
end
