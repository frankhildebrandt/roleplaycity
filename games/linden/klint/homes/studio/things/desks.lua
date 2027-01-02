local Form = require("games.linden.klint.homes.studio.things.form")
local M = require("games.linden.scenery.materials")
-- Consoles, recorders and racks. The engineer sits on the side +Z.
local Desks = {}
local panel,strip,ink = 0x8f9a9b,0x6f7a7c,0x1a1f21
local caps = {0xd6d2c4,0x3f6f8f,0xc2503c,0xd9a63f,0x4f7f5d}
local green,amber,cold = 0x0165e08a,0x01ffb347,0x0179b6cc

local function meter(k,x,y,z)
    k:box(x,y,z,0.1,0.07,0.014,0x01f2dfae)
    k:rod(x,y-0.028,z+0.01,x+0.025,y+0.022,z+0.01,0.0025,ink,3)
end

-- One bay of eight channels on the sloping top.
local function bay(k,x,w,seed)
    local step = w/8
    for i=0,7 do
        local u = x-w/2+(i+0.5)*step
        for j=0,5 do
            local t = j/5
            k:box(u,0.855+t*0.1,0.13-t*0.37,0.026,0.026,0.026,caps[(j+math.floor(seed/3))%5+1])
        end
        k:box(u,0.803,0.36,0.008,0.012,0.2,ink)
        k:box(u,0.818,0.3+((i*5+seed*3)%7)*0.022,0.024,0.024,0.045,i==7 and 0xc2503c or 0xe6e1d3)
        k:box(u+0.014,0.846,0.19,0.01,0.012,0.012,(i+seed)%3==0 and green or 0x01ff5b45)
    end
end

-- A large-format console with a meter bridge between two wooden cheeks. Screens stand behind it on request.
function Desks.console(pen,x,z,yaw,w,wood,screens)
    pen:block(x,z,w+0.1,1.08,0.95,yaw)
    local k = pen:at(x,0,z,yaw)
    local half = w/2-0.06
    Form.slope(k,half,0.52,0.8,-0.3,0.96,0.14,panel)
    k:box(0,0.38,-0.12,w-0.3,0.62,0.44,0x2b3134)
    k:box(0,1.07,-0.42,w-0.12,0.24,0.18,strip)
    k:bevel(0,0.775,0.55,w-0.12,0.07,0.09,M.velvet+0x1e2224,0.03)
    for side=-1,1,2 do
        k:bevel(side*(w/2-0.03),0.62,0.02,0.07,1.24,1.12,wood,0.03)
    end
    local bays = math.floor((w-0.2)/0.42)
    for i=1,bays do
        local u = -half+(i-0.5)*2*half/bays
        bay(k,u,2*half/bays-0.03,i)
        for j=-1,1 do meter(k,u+j*0.125,1.08,-0.326) end
    end
    if screens then
        for side=-1,1,2 do
            k:box(side*0.34,1.44,-0.5,0.64,0.4,0.035,ink)
            k:box(side*0.34,1.44,-0.48,0.6,0.35,0.004,cold)
            for i=0,5 do k:box(side*0.34-0.02+(i%3)*0.05,1.58-i*0.05,-0.477,0.3+(i*37%19)*0.01,0.022,0.003,i%2==0 and green or amber) end
        end
    end
end

-- Near monitors on stands, turned to the chair, and wide ones in the wall on both sides of a window.
function Desks.monitor(pen,x,z,yaw,lift)
    if not lift then pen:block(x,z,0.34,0.34,1.5,yaw) end
    local k = pen:at(x,0,z,yaw)
    local y = lift or 1.18
    if not lift then
        k:box(0,0.02,0,0.34,0.04,0.34,ink)
        k:post(0,0.03,0,0.035,y-0.05,0x2b3134)
    end
    k:bevel(0,y+0.24,0,0.3,0.48,0.3,0x1d2022,0.03)
    k:tube(0,y+0.15,0.14,0,y+0.15,0.157,0.11,0.1,12,0xd8d4c8)
    k:tube(0,y+0.15,0.156,0,y+0.15,0.162,0.04,0.02,10,0x2a2f31)
    k:tube(0,y+0.36,0.14,0,y+0.36,0.156,0.04,0.035,10,0xd8b45a)
end

-- A cabinet of outboard gear. Every second unit has lamps.
function Desks.rack(pen,x,z,yaw,units,seed)
    local h = 0.16+units*0.09
    pen:block(x,z,0.58,0.62,h,yaw)
    local k = pen:at(x,0,z,yaw)
    k:box(0,h/2,-0.02,0.58,h,0.58,0x3a2c24)
    for i=0,units-1 do
        local y,pick = 0.13+i*0.09,(i*3+seed)%5
        k:box(0,y,0.28,0.5,0.082,0.014,({0x2a2f31,0xb9b6aa,0x35586a,0x8c3e32,0x454c4e})[pick+1])
        for j=0,4 do k:tube(-0.2+j*0.07,y,0.285,-0.2+j*0.07,y,0.305,0.014,0.012,8,pick==1 and ink or 0xd6d0c0) end
        if i%2==0 then k:box(0.19,y,0.289,0.08,0.05,0.006,pick%2==0 and amber or green)
        else k:box(0.19,y,0.289,0.012,0.012,0.006,0x01ff5b45) end
    end
end

-- A multitrack recorder with two reels on a rolling cabinet.
function Desks.tape(pen,x,z,yaw)
    pen:block(x,z,0.78,0.66,1.1,yaw)
    local k = pen:at(x,0,z,yaw)
    k:bevel(0,0.46,0,0.74,0.78,0.6,0x6a4a32,0.02)
    for a=-1,1,2 do for b=-1,1,2 do k:ball(a*0.3,0.045,b*0.22,0.045,ink) end end
    local deck = k:at(0,0.98,0.04,0)
    Form.slope(deck,0.36,0.28,-0.1,-0.28,0.2,0.04,0xaeb3b0)
    for side=-1,1,2 do
        deck:tube(side*0.17,0.075,-0.035,side*0.17,0.1,-0.022,0.16,0.16,16,0xc9c4b4)
        deck:tube(side*0.17,0.1,-0.022,side*0.17,0.115,-0.014,0.1,0.1,16,0x4b2f22)
        deck:tube(side*0.17,0.1,-0.022,side*0.17,0.13,-0.008,0.035,0.03,10,0xd9a63f)
    end
    deck:box(0,0.02,0.15,0.2,0.06,0.1,0x2a2f31)
    for i=-2,2 do deck:box(i*0.09,-0.035,0.23,0.055,0.03,0.035,i==2 and 0xc2503c or 0xe6e1d3) end
    for i=-3,3 do meter(k,i*0.095,1.28,-0.26) end
    k:box(0,1.28,-0.29,0.76,0.13,0.05,strip)
end

-- A simple desk for one person with two monitors, a keyboard and small loudspeakers.
function Desks.station(pen,x,z,yaw,w,wood,seed)
    pen:block(x,z,w,0.78,0.95,yaw)
    local k = pen:at(x,0,z,yaw)
    k:box(0,0.74,0,w,0.045,0.76,wood)
    k:box(0,0.93,-0.25,w*0.94,0.03,0.24,wood)
    for side=-1,1,2 do
        k:box(side*(w/2-0.05),0.36,0,0.06,0.72,0.7,0x2b3134)
        k:box(side*(w*0.36),0.84,-0.25,0.03,0.16,0.22,wood)
        k:bevel(side*(w*0.39),1.11,-0.25,0.2,0.32,0.22,0x1d2022,0.02)
        k:tube(side*(w*0.39),1.06,-0.14,side*(w*0.39),1.06,-0.128,0.07,0.06,10,0xd8b45a)
    end
    k:box(0,1.2,-0.3,0.7,0.42,0.03,ink)
    k:box(0,1.2,-0.283,0.66,0.38,0.004,cold)
    for i=0,7 do k:box(-0.06+(i*13%5)*0.05,1.35-i*0.043,-0.28,0.2+(i*29%23)*0.012,0.026,0.003,({green,amber,0x01ff7a5a})[(i+seed)%3+1]) end
    k:box(-0.05,0.775,0.14,0.44,0.02,0.15,0xd6d2c4)
    k:box(0.3,0.78,0.15,0.06,0.025,0.1,ink)
    k:box(0,0.64,0.22,w*0.66,0.05,0.28,0x1f2426)
    k:box(0,0.67,0.28,w*0.62,0.012,0.13,0xeee8d8)
    local turn = math.rad(yaw or 0)
    pen:put("polizei_drehstuhl",x+math.sin(turn)*0.95,z+math.cos(turn)*0.95,(yaw or 0)+180)
end

return Desks
