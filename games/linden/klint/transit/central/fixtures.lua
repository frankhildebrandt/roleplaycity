local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local F = require("games.linden.klint.airport.terminal.fixtures")
local iron, zinc = M.iron+0x29302f, M.iron+0x79817e
local green, amber = M.iron+0x2d4d47, M.iron+0xbd8434
local lamp, glass = 0x18ffedbd, M.glass+0x455357

local function airport(k)
    Paint.face(k,0,0,0,1.14,1.14,amber)
    Paint.face(k,0,0,0.008,0.119,0.93,iron)
    for s = -1,1,2 do
        Paint.face(k,s*0.24,0.072,0.008,0.49,0.112,iron,-23*s)
        Paint.face(k,s*0.11,-0.36,0.008,0.23,0.071,iron,-17*s)
    end
end

local function board(k,main)
    if main then
        k:bevel(0,5.91,0.18,10.06,1.36,0.39,green,0.042)
        k:box(0,6.58,0.21,10.46,0.13,0.51,zinc)
        k:box(0,5.27,0.35,10.16,0.094,0.104,amber)
    end
    k:bevel(0,3.98,0,7.63,1.47,0.31,iron,0.038)
    k:box(0,4.35,0.16,7.52,0.61,0.089,amber)
    if k.detail < 2 then airport(k:at(3.05,3.98,-0.175,180)) end
    for s = -1,1,2 do
        k:box(3.21*s,4.89,0,0.117,0.76,0.15,zinc)
        k:box(1.87*s,3.64,0.15,3.67,0.62,0.079,0x141b1d)
        if k.detail < 2 then
            k:box(3.72*s,3.63,0.17,0.066,0.55,0.075,lamp)
            k:box(2.26*s,3.23,0,2.52,0.053,0.134,lamp)
        end
    end
end

local function cabinet(k)
    if k.detail > 1 then return end
    k:bevel(0,1.46,0,1.35,1.97,0.2,iron,0.027)
    k:bevel(0,2.47,0,1.44,0.096,0.43,zinc,0.021)
    k:box(0,2.409,0.156,1.2,0.048,0.071,lamp)
    for s = -1,1,2 do
        k:box(s*0.49,0.32,0,0.11,0.58,0.12,zinc)
        k:bevel(s*0.49,0.16,0,0.28,0.118,0.43,iron,0.018)
    end
    local back = k:at(0,0,-0.1,180)
    Paint.face(back,0,1.45,0.013,1.12,1.71,M.flags+0xbfb8a4)
    for i = 1,6 do
        local y = 2.43-i*0.268
        Paint.face(back,-0.39,y,0.025,0.16,0.16,i < 4 and green or amber)
        for j = 1,3 do
            Paint.face(back,0.061,y+0.125-j*0.061,0.025,0.69-0.017*((i+j)%5),0.027,iron)
        end
    end
end

local function validator(k)
    if k.detail > 1 then return end
    k:bevel(0,1.13,0,1.32,2.26,0.75,green,0.041,nil,true)
    k:bevel(0,0.26,0,1.35,0.31,0.77,iron,0.038,nil,true)
    k:bevel(0,2.17,0,1.37,0.19,0.81,amber,0.037,nil,true)
    for s = -1,1,2 do
        local front = k:at(0,0,0.38*s,s==1 and 0 or 180)
        front:bevel(0,1.62,0,1.21,0.68,0.092,iron,0.016)
        front:box(-0.177,1.62,0.05,0.712,0.51,0.054,0x01648682)
        front:bevel(0,0.84,0,0.82,0.32,0.14,zinc,0.018)
        front:box(0,0.86,0.057,0.69,0.187,0.079,iron)
        front:box(0.39,1.57,0.079,0.25,0.21,0.14,zinc)
        front:box(0.39,1.57,0.147,0.182,0.041,0.046,iron)
        front:box(0.39,1.77,0.063,0.13,0.029,0.034,0x0188df88)
        if k.detail == 0 then
            for i = 1,3 do
                Paint.face(front,-0.22,1.89-i*0.12,0.089,0.64-i*0.085,0.035,0x01fff3ca)
            end
        end
    end
end

local function screen(k)
    if k.detail > 1 then return end
    k:box(0,1.22,0,0.084,1.62,3.46,glass)
    k:box(0,1.44,0,0.1,0.071,3.45,amber)
    for s = -1,1,2 do
        k:box(0,1.09,s*1.74,0.14,2.18,0.13,iron)
        k:box(0,1.22+s*0.85,0,0.13,0.1,3.49,zinc)
    end
end

return function(site,x,bay,west,east)
    for s = -1,1,2 do
        local yaw = s==1 and 0 or 180
        local z = 12024+s*18.31
        site.part(board,x,z,yaw,bay==2)
        if bay == 2 then site.sign("KLINT CENTRAL",x,5.91,z+s*0.406,yaw,0.95) end
        site.sign("TO IRONHOOK FIELD",x-0.64*s,3.98,z-s*0.193,180-yaw,0.55,0xffdb94)
        site.sign("BAY "..bay,x,4.35,z+s*0.226,yaw,0.472,0x16292b)
        site.sign(west,x-1.87,3.64,z+s*0.223,yaw,0.332,0xffbb60)
        site.sign(east,x+1.87,3.64,z+s*0.223,yaw,0.332,0xffbb60)
        local row = 12024+s*3.59
        site.part(screen,x,row,0)
        site.solid(x,row,0.12,3.63,2.13)
        for side = -1,1,2 do F.seats(site,x+side*0.56,row,-90*side,4,0.11) end
    end
    site.part(cabinet,x,12032,0)
    site.solid(x,12032,1.36,0.27,2.45)
    site.part(validator,x,12016,0)
    site.solid(x,12016,1.35,0.96,2.21)
end
