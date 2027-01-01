local P = require("games.linden.klint.motors.highside.palette")
local M = require("games.linden.scenery.materials")
local Mount = require("games.linden.klint.motors.highside.mount")
local Forms = require("games.linden.vehicles.cycles.forms")
local loft = require("games.linden.scenery.city.loft")
local pi = math.pi
local Gear = {}
local gloss,leather = M.lacquer,M.wear

local shell = {
    {0,0.088,0.108},{0.03,0.112,0.137},{0.085,0.126,0.157},{0.14,0.127,0.157},
    {0.19,0.112,0.139},{0.23,0.08,0.1},{0.252,0.042,0.053},{0.258,0.004,0.005},
}

-- The shell a little larger, to lay a visor or a stripe over it.
local function over(from,to,grow)
    local rings = {}
    for i=from,to do
        local r = shell[i]
        rings[#rings+1] = {r[1],r[2]+grow,r[3]+grow}
    end
    return rings
end

-- A full-face helmet, the visor towards local +Z. Its origin is the middle of the lower edge.
function Gear.helmet(k,color,accent)
    if k.detail>0 then return k:oval(0,0.13,0,0.126,0.13,0.155,8,color) end
    loft(k,shell,gloss+color,14)
    loft(k,{{0.098,0.131,0.163},{0.135,0.1315,0.1625},{0.172,0.124,0.1535}},gloss+0x12181d,8,pi*0.14,pi*0.86)
    loft(k,over(5,7,0.0025),gloss+accent,2,pi*0.4,pi*0.6)
    loft(k,over(4,7,0.0025),gloss+accent,2,pi*1.38,pi*1.62)
    loft(k,over(2,3,0.003),gloss+accent,4,pi*0.3,pi*0.7)
    for s=-1,1,2 do
        k:rod(s*0.124,0.135,0.045,s*0.136,0.135,0.045,0.02,P.black,8)
        k:box(s*0.045,0.055,0.146,0.04,0.014,0.02,P.black,s*16)
    end
    k:box(0,0.222,0.09,0.05,0.014,0.03,P.black)
    k:box(0,0.205,-0.13,0.12,0.018,0.05,gloss+accent)
end

-- Sleeves hang from the shoulder with a pad on the elbow.
local function sleeve(k,s,color,accent)
    k:tube(s*0.19,0.585,0,s*0.285,0.34,0.02,0.066,0.056,8,color)
    k:tube(s*0.285,0.34,0.02,s*0.27,0.06,0.07,0.057,0.042,8,color)
    k:tube(s*0.27,0.065,0.07,s*0.268,0.02,0.077,0.045,0.043,8,P.black)
    k:oval(s*0.18,0.585,0,0.076,0.062,0.08,8,color)
    k:tube(s*0.2075,0.54,0.004,s*0.2335,0.473,0.0095,0.0675,0.065,8,accent)
    k:oval(s*0.292,0.34,0.012,0.056,0.085,0.056,8,color)
end

-- A padded riding jacket. The origin is the hem, the collar ends at 0.76 m.
function Gear.jacket(k,color,accent)
    local hide = leather+color
    if k.detail>0 then
        k:box(0,0.33,0,0.44,0.64,0.14,hide)
        return
    end
    loft(k,{{0,0.185,0.098},{0.07,0.19,0.1},{0.24,0.178,0.092},{0.44,0.212,0.112},{0.58,0.205,0.1},{0.66,0.12,0.076},{0.7,0.066,0.062}},hide,12)
    loft(k,{{0.69,0.07,0.066},{0.76,0.078,0.07}},hide,10)
    k:post(0,0.746,0,0.064,0.006,P.black,0.064,8)
    k:oval(0,0.004,0,0.178,0.004,0.092,10,P.black)
    loft(k,{{0.38,0.206,0.109},{0.46,0.216,0.1155},{0.5,0.2155,0.1115}},leather+accent,12)
    loft(k,{{0.35,0.2005,0.106},{0.367,0.203,0.1075}},leather+P.cream,12)
    for s=-1,1,2 do sleeve(k,s,hide,leather+accent) end
    k:cord(0.005,P.chrome,{0,0.01,0.101,0,0.24,0.095,0,0.44,0.1165,0,0.58,0.104,0,0.68,0.072})
    for s=-1,1,2 do k:cord(0.004,P.chrome,{s*0.13,0.1,0.072,s*0.085,0.17,0.084}) end
end

-- One riding boot, the toe towards local +Z.
function Gear.boot(k,color)
    if k.detail>0 then return k:box(0,0.15,-0.02,0.09,0.3,0.16,leather+color) end
    local hide = leather+color
    loft(k,{{0.085,0.044,0.06,0,-0.05},{0.15,0.045,0.056,0,-0.055},{0.25,0.056,0.067,0,-0.058},{0.31,0.06,0.07,0,-0.058}},hide,10)
    k:oval(0,0.307,-0.058,0.054,0.004,0.063,8,P.black)
    Forms.hull(Mount.new(k,0,0,0,180),{
        {-0.16,0.03,0.018,0.06},{-0.12,0.044,0.016,0.085},{-0.04,0.043,0.016,0.125},{0.05,0.04,0.016,0.14},{0.105,0.034,0.016,0.11},
    },hide,P.black)
    k:box(0,0.009,0.075,0.088,0.018,0.17,P.black)
    k:box(0,0.014,-0.06,0.082,0.028,0.09,P.black)
    for i=0,2 do k:box(0,0.13+i*0.055,-0.012+i*0.002,0.09+i*0.008,0.016,0.05,P.chrome) end
    k:oval(0,0.215,0.004,0.036,0.07,0.014,8,leather+0x33393e)
end

-- Jackets hang side by side on a rail, seen from the shoulder.
function Gear.rail(k,w,colors)
    for s=-1,1,2 do
        k:post(s*w/2,0.03,0,0.022,1.68,P.iron,0.022,10)
        k:box(s*w/2,0.03,0,0.06,0.05,0.62,P.iron)
    end
    k:rod(-w/2,1.7,0,w/2,1.7,0,0.02,P.chrome,10)
    k:box(0,0.24,0,w,0.03,0.4,P.oak)
    local n = #colors
    for i,pair in ipairs(colors) do
        local x = (i-(n+1)/2)*(w-0.3)/n
        local h = k:at(x,0.86,0,i%5==0 and 78 or 90)
        Gear.jacket(h,pair[1],pair[2])
        if k.detail==0 then
            k:cord(0.005,P.chrome,{x,1.61,0,x,1.69,0,x+0.02,1.725,0,x,1.745,0,x-0.02,1.725,0})
        end
    end
    if k.detail>0 then return end
    for i=-2,2 do Gear.boot(k:at(i*w/5.6-0.05,0.255,0,8),i%2==0 and 0x23272b or 0x5a3524) Gear.boot(k:at(i*w/5.6+0.08,0.255,0.01,-4),i%2==0 and 0x23272b or 0x5a3524) end
end

-- A pair of gloves pinned to the board by the cuffs, the fingers hang down.
function Gear.gloves(k,x,y,color,accent)
    for s=-1,1,2 do
        local u = x+s*0.065
        k:tube(u,y,0.03,u,y-0.09,0.03,0.045,0.034,8,leather+color)
        k:box(u,y-0.07,0.045,0.075,0.018,0.035,accent)
        k:oval(u,y-0.13,0.03,0.045,0.055,0.022,6,leather+color)
        for i=0,3 do
            k:tube(u+(i-1.5)*0.021,y-0.165,0.03,u+(i-1.5)*0.026,y-0.235+math.abs(i-1.5)*0.012,0.036,0.0115,0.009,4,leather+color)
        end
        k:box(u,y-0.16,0.046,0.08,0.02,0.014,accent)
        k:tube(u-s*0.035,y-0.115,0.03,u-s*0.068,y-0.17,0.04,0.014,0.01,6,leather+color)
    end
end

local shells = {
    {0xe9e3d2,0xd9561f},{0xb8321f,0xe9e3d2},{0x1d2328,0xd9a21f},{0xd9a21f,0x1d2328},{0x2f5d73,0xe9e3d2},{0x40464b,0xff6b2c},{0xd9561f,0x1d2328},
}

-- Lit boards for helmets with a row of gloves underneath. The wall stands at local Z 0.
function Gear.wall(k,w)
    k:box(0,1.42,0.02,w,2.36,0.04,P.boards)
    for s=-1,1,2 do k:box(s*w/2,1.42,0.045,0.05,2.4,0.09,P.iron) end
    k:box(0,2.62,0.06,w+0.05,0.05,0.12,P.iron)
    local n = math.floor((w-0.3)/0.5)
    for row=0,2 do
        local y = 1.1+row*0.48
        k:bevel(0,y,0.19,w-0.1,0.035,0.34,P.iron,0.005)
        k:box(0,y+0.44,0.06,w-0.14,0.014,0.03,0x01ffe6c0,1)
        for i=1,n do
            local pair = shells[(i+row*3)%#shells+1]
            Gear.helmet(k:at((i-(n+1)/2)*0.5,y+0.018,0.19,((i*37+row*53)%5-2)*7),pair[1],pair[2])
        end
    end
    if k.detail>0 then return end
    for i=1,n,2 do
        local pair = shells[(i*2)%#shells+1]
        Gear.gloves(k,(i-(n+1)/2)*0.5,0.86,i%3==0 and 0x6a3d28 or 0x22272b,pair[2])
    end
end

-- A faceless figure in a racing suit on a round plinth.
function Gear.suit(k,color,accent)
    local hide,trim = leather+color,leather+accent
    k:post(0,0,0,0.44,0.16,P.slate,0.44,28)
    k:post(0,0.16,0,0.44,0.02,P.orange,0.43,28)
    for s=-1,1,2 do
        Gear.boot(k:at(s*0.125,0.18,0.06,s*9),color)
        loft(k,{{0.46,0.06,0.066,s*0.125},{0.58,0.066,0.076,s*0.12},{0.7,0.062,0.07,s*0.112,0.02},{0.86,0.08,0.09,s*0.1,0.01},{1.06,0.098,0.112,s*0.09}},hide,14)
        loft(k,{{0.62,0.072,0.08,s*0.117,0.008},{0.76,0.073,0.082,s*0.108,0.018}},trim,8,pi*0.12,pi*0.88)
        k:rod(s*0.186,0.69,0.035,s*0.2,0.69,0.04,0.034,P.cream,10)
    end
    Gear.jacket(k:at(0,1.0,0),color,accent)
    for s=-1,1,2 do
        k:oval(s*0.268,0.98,0.085,0.042,0.055,0.04,8,hide)
        for i=0,3 do k:tube(s*0.27+(i-1.5)*0.018,0.955,0.09,s*0.266+(i-1.5)*0.016,0.885,0.1,0.011,0.009,6,hide) end
    end
    Gear.helmet(k:at(0,1.715,0.01),color,accent)
end

return Gear
