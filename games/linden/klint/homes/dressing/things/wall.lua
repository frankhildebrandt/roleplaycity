local M = require("games.linden.scenery.materials")
local P = require("games.linden.scenery.traces.paint")
local Table = require("games.linden.klint.homes.dressing.things.table")
-- Belongings that hang. The origin lies on the face of the wall at floor height, +Z points into the room.
local Wall = {}
local covers = {0x7a2f2b,0x2f4b5c,0xc9b48a,0x3f5a45,0xd8cfbd,0x8a6a3c,0x46424e,0xa8553a}
local steel,brass,dark,wood = M.lacquer+0xa9afae,M.lacquer+0xb8965c,0x24292b,0x8a6242
local cloth = {M.wool+0x3d4a5c,M.wool+0x7a4a38,M.wool+0x55624c,M.wool+0xa58a5c,M.wool+0x2f3336,M.wool+0x8c3d38}
local mirror = M.lacquer+0x9fb3b6

function Wall.clock(k,dice)
    local face,rim = 0xece5d4,dice:pick({dark,wood,brass,M.lacquer+0xa84a37})
    k:rod(0,1.95,0,0,1.95,0.035,0.16,rim,18)
    k:rod(0,1.95,0.035,0,1.95,0.037,0.14,face,18)
    for i=1,12 do
        local a = i*math.pi/6
        P.face(k,0.115*math.sin(a),1.95+0.115*math.cos(a),0.039,0.01,i%3==0 and 0.032 or 0.018,dark,-math.deg(a))
    end
    for _,hand in ipairs({{dice:between(0,360),0.07,0.014},{dice:between(0,360),0.1,0.008}}) do
        local a = math.rad(hand[1])
        P.face(k,hand[2]/2*math.sin(a),1.95+hand[2]/2*math.cos(a),0.041,hand[3],hand[2],dark,-hand[1])
    end
end

function Wall.calendar(k,dice)
    k:box(0,1.56,0.006,0.28,0.42,0.008,0xeae3d3)
    P.face(k,0,1.67,0.011,0.26,0.17,dice:pick({0x5f8aa0,0x8fa066,0xc98a55}))
    k:tri(-0.13,1.6,0.012,0.02,1.6,0.012,-0.05,1.71,0.012,0x4f6b55)
    k:tri(-0.03,1.6,0.012,0.13,1.6,0.012,0.07,1.69,0.012,0x3f5a4c)
    for row=1,4 do for col=1,7 do P.face(k,(col-4)*0.034,1.55-row*0.038,0.011,0.017,0.017,col==7 and 0xb5513c or 0x6b675e) end end
end

-- Two boards with books and keepsakes.
function Wall.shelf(k,dice)
    for board=1,2 do
        local y = 1.15+board*0.38
        k:box(0,y,0.1,0.86,0.025,0.19,wood)
        for s=-1,1,2 do
            k:box(s*0.34,y-0.06,0.01,0.025,0.1,0.02,dark)
            k:tri(s*0.34,y-0.012,0.16,s*0.34,y-0.012,0.01,s*0.34,y-0.11,0.01,dark)
            k:tri(s*0.34,y-0.012,0.01,s*0.34,y-0.012,0.16,s*0.34,y-0.11,0.01,dark)
        end
        local x,stop = -0.41,-0.41+dice:between(0.28,0.52)
        while x<stop do
            local w,h = dice:between(0.02,0.045),dice:between(0.19,0.27)
            k:box(x+w/2,y+0.0125+h/2,0.09,w-0.002,h,0.15,dice:pick(covers))
            x = x+w
        end
        local thing = dice:pick({"plant","photo","radio","candle","plant"})
        Table[thing](k:at(0.27,y+0.0125,0.1),dice)
    end
end

-- One deep board with jars above the worktop.
function Wall.larder(k,dice)
    k:box(0,1.72,0.09,0.82,0.022,0.17,wood)
    for s=-1,1,2 do k:box(s*0.33,1.67,0.02,0.022,0.09,0.03,dark) end
    Table.jars(k:at(-0.22,1.731,0.09),dice)
    Table[dice:pick({"utensils","plant","jars"})](k:at(0.2,1.731,0.09),dice)
    for i=1,4 do
        local x = -0.3+i*0.12
        k:cord(0.004,steel,{x,1.71,0.1,x,1.66,0.1})
        k:post(x,1.575,0.1,0.036,0.085,covers[dice:roll(#covers)],0.04,8)
    end
end

-- Pans and spoons on a rail.
function Wall.rail(k,dice)
    k:rod(-0.36,1.72,0.05,0.36,1.72,0.05,0.008,steel,6)
    for s=-1,1,2 do k:box(s*0.33,1.72,0.025,0.02,0.02,0.05,steel) end
    for i=1,5 do
        local x = (i-3)*0.145
        if i%2==1 then
            k:rod(x,1.45,0.02,x,1.45,0.045,0.07+i*0.006,dark,14)
            k:rod(x,1.52,0.035,x,1.71,0.05,0.009,dark,5)
        else
            k:rod(x,1.5,0.045,x,1.71,0.05,0.006,wood,4)
            k:oval(x,1.47,0.045,0.026,0.045,0.012,6,wood)
        end
    end
end

-- A coat on its hook: shoulders, sleeves and a hem that falls a little wider.
local function coat(k,x,long,color,line)
    k:tube(x,1.71,0.07,x,1.6,0.08,0.03,0.08,10,color)
    k:tube(x,1.6,0.08,x,1.35,0.085,0.08,0.07,10,color)
    k:tube(x,1.35,0.085,x,1.66-long,0.09,0.07,0.1,10,color)
    for s=-1,1,2 do
        k:tube(x+s*0.045,1.63,0.08,x+s*0.088,1.53,0.085,0.04,0.045,7,color)
        k:tube(x+s*0.088,1.53,0.085,x+s*0.1,1.08,0.1,0.045,0.033,7,line)
    end
    k:rod(x,1.58,0.162,x,1.7-long,0.188,0.005,line,4)
end

-- Coats of different length, a hat and a scarf.
function Wall.coats(k,dice)
    k:box(0,1.72,0.012,0.96,0.1,0.024,wood)
    k:box(0,1.84,0.1,0.96,0.02,0.19,wood)
    for s=-1,1,2 do k:box(s*0.44,1.79,0.06,0.02,0.1,0.12,wood) end
    for i=1,4 do
        local x = (i-2.5)*0.25
        k:rod(x,1.7,0.02,x,1.74,0.08,0.009,brass,5)
        if i==1 or dice:chance(75) then
            local color = dice:pick(cloth)
            coat(k,x,dice:between(0.6,0.95),color,color-0x0a0a0a)
        end
    end
    k:post(0.28,1.85,0.1,0.13,0.012,0x6b543c,0.13,12)
    k:post(0.28,1.862,0.1,0.08,0.075,0x6b543c,0.07,12)
    k:box(-0.24,1.885,0.1,0.3,0.07,0.15,dice:pick(cloth))
end

function Wall.mirror(k,dice)
    local w,h,rim = 0.42,1.05,dice:pick({wood,brass,dark,M.lacquer+0xe6dfcf})
    k:box(0,1.3,0.012,w+0.07,h+0.07,0.024,rim)
    k:box(0,1.3,0.026,w,h,0.004,mirror)
    P.face(k,-0.06,1.45,0.0295,0.035,0.5,0xd9e4e4,-28)
    P.face(k,0.01,1.43,0.0295,0.014,0.44,0xd9e4e4,-28)
end

-- Framed pictures in several sizes around a common line.
function Wall.gallery(k,dice)
    local rim = dice:pick({wood,dark,brass})
    for _,p in ipairs({{-0.3,1.62,0.3,0.38},{0.04,1.72,0.24,0.18},{0.04,1.47,0.24,0.24},{0.34,1.58,0.26,0.34}}) do
        local x,y,w,h = unpack(p)
        k:box(x,y,0.011,w,h,0.022,rim)
        P.face(k,x,y,0.0225,w-0.03,h-0.03,0xebe5d6)
        P.face(k,x,y,0.0235,w-0.1,h-0.1,dice:pick({0x8aa3ad,0xc09a6b,0x7d8f6d,0xa8705c}))
        P.face(k,x+dice:between(-0.03,0.03),y-h*0.1,0.0245,w*0.28,h*0.3,dice:pick(covers),dice:between(-20,20))
    end
end

-- A print on four strips of tape.
function Wall.poster(k,dice)
    local back,turn = dice:pick({0xd9a441,0x35566b,0xb5513c,0x2b2f36,0x56705f}),dice:between(-2.5,2.5)
    P.face(k,0,1.55,0.004,0.6,0.84,0xe4dcc8,turn)
    P.face(k,0,1.57,0.006,0.55,0.74,back,turn)
    local shape,front = dice:roll(3),dice:pick({0xe9dcb8,0xc9543f,0x6fa59b})
    if shape==1 then
        for i=1,14 do
            local a,b = i*math.pi/7,(i+1)*math.pi/7
            k:tri(0,1.66,0.008,0.17*math.cos(a),1.66+0.17*math.sin(a),0.008,0.17*math.cos(b),1.66+0.17*math.sin(b),0.008,front)
        end
        for i=1,3 do P.face(k,0,1.44-i*0.05,0.008,0.5,0.018,front,turn) end
    elseif shape==2 then
        for i=1,6 do P.face(k,-0.24+i*0.07,1.56,0.008,0.03,0.2+i%3*0.13,i%2==0 and front or 0xe9dcb8,turn) end
    else
        k:tri(-0.24,1.35,0.008,0.24,1.35,0.008,0.03,1.82,0.008,front)
        k:tri(-0.05,1.35,0.009,0.25,1.35,0.009,0.16,1.66,0.009,0xe9dcb8)
    end
    P.face(k,0,1.255,0.008,0.4,0.05,0xefe8d8,turn)
    for x=-1,1,2 do for y=-1,1,2 do P.face(k,x*0.28,1.55+y*0.4,0.0085,0.1,0.035,0xd5c89f,x*y*45) end end
end

-- A woven hanging with fringes on a rod.
function Wall.weaving(k,dice)
    local base,band,line = dice:pick(cloth),dice:pick(cloth),M.wool+0xd9ccae
    k:rod(-0.4,1.95,0.03,0.4,1.95,0.03,0.012,wood,6)
    k:box(0,1.55,0.022,0.7,0.78,0.012,base)
    for i=1,5 do k:box(0,1.9-i*0.125,0.029,0.7,i%2==0 and 0.05 or 0.02,0.004,i%2==0 and band or line) end
    for i=1,14 do k:box(-0.35+(i-0.5)*0.05,1.1,0.022,0.018,0.12,0.008,line) end
end

function Wall.towel(k,dice)
    local color = M.wool+dice:pick({0xd8d0bd,0x7c9a95,0xb5745c,0x54708a})
    k:rod(-0.3,1.3,0.07,0.3,1.3,0.07,0.011,steel,6)
    for s=-1,1,2 do k:box(s*0.28,1.3,0.035,0.022,0.022,0.07,steel) end
    k:box(-0.06,1.05,0.088,0.36,0.52,0.014,color)
    k:box(-0.06,1.12,0.052,0.36,0.38,0.014,color)
    k:box(-0.06,1.31,0.07,0.36,0.014,0.05,color)
    k:box(-0.06,0.86,0.096,0.36,0.035,0.004,M.wool+0xe6dfcf)
end

-- A mirrored cabinet with a light above it.
function Wall.cabinet(k)
    k:box(0,1.62,0.055,0.54,0.58,0.11,M.lacquer+0xd9d4c7)
    for s=-1,1,2 do
        k:box(s*0.134,1.62,0.112,0.256,0.55,0.006,mirror)
        P.face(k,s*0.134-0.03,1.68,0.116,0.02,0.3,0xd9e4e4,-28)
    end
    k:box(0,1.945,0.05,0.42,0.05,0.07,steel)
    k:box(0,1.93,0.088,0.38,0.03,0.012,0x01fff0d2)
end

function Wall.paper(k)
    k:box(0,0.72,0.03,0.03,0.03,0.06,steel)
    k:rod(-0.065,0.72,0.06,0.065,0.72,0.06,0.052,0xe9e4d8,10)
    k:box(0,0.63,0.106,0.11,0.1,0.003,0xe9e4d8)
end

-- A plate with one or two rockers.
function Wall.switch(k,worn)
    k:box(0,1.08,0.006,0.085,0.085,0.012,worn and 0xc9bd9d or 0xe9e5da)
    k:box(0,1.08,0.014,0.05,0.055,0.006,worn and 0xb8ab89 or 0xf4f1e8)
end

function Wall.socket(k,worn)
    k:box(0,0.3,0.006,0.085,0.085,0.012,worn and 0xc9bd9d or 0xe9e5da)
    k:rod(0,0.3,0.012,0,0.3,0.0135,0.026,0xa9a497,10)
    for s=-1,1,2 do k:box(s*0.011,0.3,0.014,0.006,0.006,0.002,dark) end
end

function Wall.keyboard(k,dice)
    k:box(0,1.5,0.012,0.34,0.14,0.024,wood)
    for i=1,4 do
        local x = (i-2.5)*0.075
        k:rod(x,1.48,0.02,x,1.48,0.05,0.005,brass,5)
        if dice:chance(65) then
            k:loop(x,1.455,0.04,0.014,0.016,0.003,steel,true,6)
            k:box(x,1.4,0.04,0.012,0.07,0.004,dice:pick({steel,brass}))
        end
    end
end

-- Notices of the house and its tenants under a small lamp.
function Wall.board(k,dice)
    k:box(0,1.5,0.014,1.05,0.72,0.028,wood)
    k:box(0,1.5,0.03,0.97,0.64,0.006,M.soil+0xa57a4c)
    for i=1,8 do
        local x,y,turn = -0.36+(i-1)%4*0.24+dice:between(-0.03,0.03),i<5 and 1.65 or 1.36,dice:between(-7,7)
        P.face(k,x,y,0.035+i%2*0.001,0.17,0.23,dice:pick({0xefe8d8,0xe6d9a5,0xcfdcd8,0xeac9b5}),turn)
        for line=1,4 do P.face(k,x,y+0.07-line*0.032,0.0375,line==1 and 0.11 or 0.13,line==1 and 0.016 or 0.007,0x5c5a55,turn) end
        k:ball(x,y+0.1,0.04,0.008,dice:pick({0xc9543f,0x3f7f95,0xd99a35}))
    end
end

function Wall.extinguisher(k)
    k:box(0,1.02,0.012,0.12,0.2,0.024,steel)
    k:post(0,0.72,0.1,0.072,0.4,M.lacquer+0xb32d25,0.072,12)
    k:post(0,1.12,0.1,0.072,0.05,M.lacquer+0xb32d25,0.025,12)
    k:box(0,1.2,0.1,0.04,0.07,0.1,dark)
    k:cord(0.01,dark,{0.03,1.19,0.13,0.1,1.12,0.14,0.095,0.86,0.13})
    k:post(0,0.86,0.1,0.0735,0.13,0xe6e0d0,0.0735,12)
end

-- Electricity meters in a shallow cupboard, with the pipe that feeds them.
function Wall.meters(k)
    k:box(0,1.55,0.05,0.8,0.9,0.1,M.iron+0x77796b)
    k:box(0.395,1.55,0.102,0.012,0.8,0.006,0x3a3d38)
    for row=0,1 do for col=-1,1 do
        local x,y = col*0.245,1.36+row*0.4
        k:box(x,y,0.11,0.17,0.27,0.025,dark)
        k:box(x,y+0.05,0.124,0.12,0.09,0.004,0xd9d4c4)
        k:box(x,y+0.05,0.127,0.09,0.02,0.003,dark)
        k:box(x,y-0.07,0.124,0.05,0.02,0.004,M.backlit+0xd98a3c)
    end end
    k:rod(-0.3,2,0.05,-0.3,2.5,0.05,0.022,M.iron+0x6a6c60,6)
end

-- Somebody signed the wall with a marker.
function Wall.tag(k,dice)
    local color,y = dice:pick({0x2b2f36,0x7a2f3b,0x2f4f6b}),1.35
    local x = -0.3
    for _=1,5 do
        local a,b = dice:between(-75,75),dice:between(0.1,0.2)
        P.face(k,x,y+dice:between(-0.06,0.06),0.004,b,0.022,color,a)
        P.face(k,x+0.05,y+dice:between(-0.06,0.06),0.005,b,0.02,color,a+90)
        x = x+0.13
    end
    P.face(k,0,y-0.17,0.004,0.66,0.016,color,4)
end

return Wall
