local Form = require("games.linden.klint.homes.studio.things.form")
local M = require("games.linden.scenery.materials")
-- Instruments with keys. Whoever plays sits on the side +Z.
local Keys = {}
local ivory,ebony,brass = 0xeee8d8,0x141517,M.lacquer+0xb08d4c
local black,graphite,steel = M.lacquer+0x15171a,0x24282b,M.iron+0x7d8584
-- The outline of a grand from the tail to the keys: depth, left and right edge.
local body = {{-1.24,-0.72,-0.34},{-1.2,-0.74,-0.18},{-1.02,-0.75,-0.02},{-0.72,-0.75,0.12},{-0.42,-0.75,0.34},{-0.16,-0.75,0.62},{0.12,-0.75,0.74},{0.5,-0.75,0.75}}

local function row(k,x,y,z,w)
    k:box(x,y,z,w,0.022,0.15,ivory)
    local count = math.floor(w/0.047)
    for i=1,count do
        if i%7~=3 and i%7~=0 then k:box(x-w/2+(i+0.02)*w/count,y+0.016,z-0.025,0.011*w/count/0.022,0.014,0.094,ebony) end
    end
end

-- A concert grand with its lid up on the long prop, and a bench. The lid opens away from the straight side.
function Keys.grand(pen,x,z,yaw,wood)
    local turn = math.rad(yaw or 0)
    local color = wood or black
    pen:block(x-math.sin(turn)*0.05,z-math.cos(turn)*0.05,1.52,1.2,1,yaw)
    pen:block(x-0.28*math.cos(turn)-0.9*math.sin(turn),z+0.28*math.sin(turn)-0.9*math.cos(turn),0.94,0.7,1,yaw)
    local k = pen:at(x,0,z,yaw)
    Form.plate(k,body,0.66,0.98,color)
    local harp = {}
    for i=1,7 do harp[i] = {body[i][1]+(i==1 and 0.06 or 0),body[i][2]+0.05,body[i][3]-0.05} end
    Form.plate(k,harp,0.975,0.984,brass)
    for i=-9,9 do k:rod(i*0.06+0.02,0.99,0.1,-0.45+(i+9)*0.014,0.99,-0.3-(9-i)*0.045,0.0025,0xd9cfae,3) end
    k:box(0,0.83,0.34,1.5,0.32,0.03,color)
    k:box(0,0.7,0.6,1.5,0.09,0.36,color)
    for side=-1,1,2 do k:bevel(side*0.69,0.82,0.58,0.12,0.24,0.36,color,0.04) end
    row(k,0,0.765,0.63,1.24)
    k:box(0,0.96,0.38,0.9,0.02,0.1,color)
    k:box(0,1.08,0.32,0.72,0.26,0.02,color)
    k:box(-0.16,1.09,0.34,0.24,0.31,0.004,0xe9e2cf)
    k:box(0.1,1.09,0.34,0.24,0.31,0.004,0xded6c2)
    Form.plate(k,{body[1],body[2],body[3],body[4],body[5],body[6],{0.12,-0.75,0.74}},0.995,1.02,color,0.72)
    k:rod(0.56,0.98,-0.02,0.32,1.76,-0.1,0.012,color,6)
    for _,p in ipairs({{-0.62,0.28},{0.62,0.28},{-0.5,-1}}) do
        k:tube(p[1],0.08,p[2],p[1],0.68,p[2],0.045,0.075,8,color)
        k:box(p[1],0.045,p[2],0.07,0.07,0.1,brass)
    end
    k:box(0,0.38,0.24,0.14,0.56,0.04,color)
    for i=-1,1 do k:box(i*0.07,0.09,0.36,0.035,0.014,0.2,brass) end
    pen:put("krankenhaus_hocker",x+math.sin(turn)*1.12,z+math.cos(turn)*1.12,(yaw or 0)+180)
end

-- An upright with an open top, its felts show.
function Keys.upright(pen,x,z,yaw,wood)
    pen:block(x,z,1.5,0.62,1.2,yaw)
    local k = pen:at(x,0,z,yaw)
    k:bevel(0,0.62,-0.13,1.48,1.2,0.34,wood,0.02)
    k:box(0,0.68,0.16,1.46,0.1,0.3,wood)
    for side=-1,1,2 do
        k:bevel(side*0.7,0.5,0.14,0.07,0.9,0.36,wood,0.02)
        k:rod(side*0.45,0.95,0.06,side*0.45,0.95,0.17,0.012,brass,6)
        k:ball(side*0.45,1,0.17,0.035,0x01ffdca0,0.045)
    end
    row(k,0,0.745,0.2,1.24)
    k:box(0,1.02,0.055,0.66,0.3,0.02,wood)
    k:box(0,1.05,0.07,0.44,0.28,0.004,0xe7dfc9)
    for i=-1,1 do k:box(i*0.07,0.08,0.1,0.035,0.014,0.16,brass) end
    local turn = math.rad(yaw or 0)
    pen:put("krankenhaus_hocker",x+math.sin(turn)*0.78,z+math.cos(turn)*0.78,(yaw or 0)+180)
end

local function synth(k,y,z,w,seed)
    local shell = ({graphite,0x3a2c25,0x565c60,0x1d2226})[seed%4+1]
    k:box(0,y+0.045,z,w,0.09,0.34,shell)
    for side=-1,1,2 do k:box(side*(w/2+0.01),y+0.05,z,0.022,0.11,0.35,seed%2==0 and 0x7a4c2c or graphite) end
    row(k,0.04,y+0.095,z+0.085,w-0.16)
    for i=0,math.floor(w/0.085)-1 do
        local u = -w/2+0.07+i*0.085
        k:box(u,y+0.1,z-0.05,0.024,0.024,0.024,i%5==0 and 0xd9a441 or 0xb9bcb8)
        k:box(u,y+0.095,z-0.1,0.012,0.012,0.05,i%3==0 and 0x01ff6a4d or 0x10171b)
    end
end

-- Two or three synthesizers on a steel rack, the upper ones set back.
function Keys.stack(pen,x,z,yaw,tiers,seed)
    pen:block(x,z,1.3,0.55,1,yaw)
    local k = pen:at(x,0,z,yaw)
    for side=-1,1,2 do
        k:rod(side*0.56,0,0.24,side*0.56,0.68,0.1,0.018,steel,6)
        k:rod(side*0.56,0,-0.28,side*0.56,0.7+(tiers-1)*0.22,-0.14,0.018,steel,6)
        for i=0,tiers-1 do k:rod(side*0.56,0.69+i*0.22,-0.24-i*0.02,side*0.56,0.69+i*0.22,0.22-i*0.13,0.014,steel,6) end
    end
    for i=0,tiers-1 do synth(k,0.7+i*0.22,-i*0.13,1.22-i*0.18,seed+i) end
end

-- A cabinet of modules with patch cords, as tall as somebody who stands before it.
function Keys.modular(pen,x,z,yaw,w,rows)
    pen:block(x,z,w,0.4,0.8+rows*0.3,yaw)
    local k = pen:at(x,0,z,yaw)
    local cords = {0xd94f3d,0xe2b03f,0x3f8f7c,0x5a78b8,0xd8d3c6}
    k:box(0,0.4,0,w,0.06,0.42,0x6f4a2f)
    for side=-1,1,2 do k:box(side*(w/2-0.03),0.2,0,0.05,0.4,0.4,0x6f4a2f) end
    for r=0,rows-1 do
        local y = 0.6+r*0.3
        k:box(0,y,-0.05,w,0.29,0.24,0x5b3a26)
        local count = math.floor((w-0.06)/0.13)
        for i=0,count-1 do
            local u,pick = -w/2+0.095+i*0.13,(i*7+r*5)%4
            k:box(u,y,0.075,0.122,0.262,0.012,({0xc9c7bd,0x2b3033,0xaeb4b2,0x394148})[pick+1])
            for j=0,2 do k:box(u+(j%2-0.5)*0.05,y+0.08-j*0.045,0.088,0.022,0.022,0.02,pick%2==0 and 0x23282b or 0xd6d0c0) end
            k:box(u,y-0.09,0.084,0.08,0.03,0.006,0x14181a)
            if (i+r)%4==0 then k:box(u,y+0.115,0.084,0.012,0.012,0.008,0x01ff5a44) end
        end
        for i=0,math.floor(w*2) do
            local u,v = -w/2+0.1+(i*0.37)%(w-0.5),0.15+(i%3)*0.13
            k:cord(0.006,cords[(i+r)%5+1],{u,y-0.09,0.1,u+v*0.3,y-0.19,0.17,u+v,y-0.11,0.1})
        end
    end
end

return Keys
