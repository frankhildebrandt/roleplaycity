local M = require("games.linden.scenery.materials")
local P = require("games.linden.scenery.traces.paint")
-- Small belongings for the tops of furniture. Each one stands on its origin and faces +Z.
local Table = {}
local glaze = {M.lacquer+0xd9d3c4,M.lacquer+0x7b9a94,M.lacquer+0xb5573f,M.lacquer+0x3f5870,M.lacquer+0xd2a24c}
local covers = {0x7a2f2b,0x2f4b5c,0xc9b48a,0x3f5a45,0xd8cfbd,0x8a6a3c,0x46424e,0xa8553a}
local steel,dark,wood,paper = M.lacquer+0xa9afae,0x24292b,0x8a6242,0xe6dfce

function Table.mug(k,dice)
    local color = dice:pick(glaze)
    k:post(0,0,0,0.038,0.092,color,0.042,8)
    k:post(0,0.088,0,0.034,0.005,0x3b2517,0.034,8)
    k:loop(0.052,0.047,0,0.022,0.028,0.006,color,true,6)
end

function Table.glass(k)
    k:post(0,0,0,0.03,0.11,M.pane+0xdfeaea,0.035,8)
    k:post(0,0.006,0,0.027,0.05,M.pane+0xb9d3d8,0.03,8)
end

function Table.plate(k,dice)
    local color = dice:pick(glaze)
    k:post(0,0,0,0.08,0.014,color,0.128,12)
    k:post(0,0.0145,0,0.085,0.002,M.lacquer+0xe8e2d3,0.085,12)
end

-- A place with a plate, cutlery and a glass.
function Table.setting(k,dice)
    Table.plate(k,dice)
    k:box(-0.165,0.004,0,0.016,0.005,0.19,steel)
    k:box(0.165,0.004,0,0.014,0.005,0.2,steel)
    Table.glass(k:at(0.16,0,-0.17))
end

function Table.meal(k,dice)
    Table.plate(k,dice)
    k:ball(0.02,0.03,0.01,0.045,M.soil+0x9a6a35,0.022)
    k:ball(-0.045,0.027,-0.02,0.035,M.leaves+0x6f8a3d,0.02)
    k:box(0.1,0.022,0.05,0.016,0.005,0.17,steel,35)
    Table.mug(k:at(0.19,0,-0.1,140),dice)
end

function Table.fruit(k,dice)
    local color = dice:pick(glaze)
    k:post(0,0,0,0.07,0.07,color,0.15,12)
    for i=1,6 do
        local a = i*1.05
        k:ball(0.07*math.cos(a),0.088,0.07*math.sin(a),0.038,({0xc34a33,0xd99a35,0x8fa63f})[i%3+1])
    end
    k:cord(0.014,0xe0bd4a,{-0.09,0.12,-0.03,0,0.15,0,0.09,0.12,0.03})
end

function Table.flowers(k,dice)
    local color,bloom = dice:pick(glaze),dice:pick({0xd76a5c,0xe2b84e,0xe9e2d6,0xb07fae})
    k:post(0,0,0,0.035,0.11,color,0.055,8)
    k:post(0,0.11,0,0.055,0.06,color,0.028,8)
    for i=1,6 do
        local a,out = i*1.05,0.05+i%3*0.035
        local x,y,z = out*math.cos(a),0.29+i%3*0.045,out*math.sin(a)
        k:rod(0,0.16,0,x,y,z,0.004,0x5b7a3e,3)
        k:ball(x,y,z,0.028,bloom)
    end
end

function Table.plant(k,dice)
    k:post(0,0,0,0.055,0.1,dice:pick({M.soil+0xa9613f,glaze[1],glaze[4]}),0.075,10)
    k:post(0,0.095,0,0.066,0.008,M.soil+0x3b2a1d,0.066,10)
    local green = dice:pick({0x4d7a42,0x6f8f4b,0x3c6650})
    for i=1,9 do
        local a,r,y = i*2.4,0.05+i%3*0.045,0.16+i%4*0.05
        local x,z = r*math.cos(a),r*math.sin(a)
        k:rod(0,0.1,0,x,y,z,0.004,0x56703c,3)
        k:tri(x-0.028*math.sin(a),y-0.01,z+0.028*math.cos(a),x+0.028*math.sin(a),y-0.01,z-0.028*math.cos(a),x*1.9,y-0.045,z*1.9,M.leaves+green)
        k:tri(x+0.028*math.sin(a),y-0.01,z-0.028*math.cos(a),x-0.028*math.sin(a),y-0.01,z+0.028*math.cos(a),x*1.9,y-0.045,z*1.9,M.leaves+green)
    end
end

function Table.candle(k)
    k:post(0,0,0,0.05,0.012,steel,0.055,10)
    k:post(0,0.012,0,0.026,0.1,0xe9dfc8,0.026,8)
    k:post(0,0.112,0,0.006,0.03,0x01ffcf7a,0.001,5)
end

function Table.books(k,dice)
    local y = 0
    for _=1,1+dice:roll(3) do
        local h,turn = dice:between(0.018,0.036),dice:between(-14,14)
        local color = dice:pick(covers)
        k:box(0,y+h/2,0,0.15,h,0.21,color,turn)
        k:box(0.004,y+h/2,0.003,0.148,h-0.008,0.209,paper,turn)
        y = y+h
    end
end

function Table.open(k)
    for s=-1,1,2 do
        k:box(s*0.073,0.008,0,0.14,0.016,0.2,paper,0)
        for i=1,6 do k:box(s*0.073,0.0165,-0.075+i*0.021,0.1,0.001,0.006,0x8c877b) end
    end
end

function Table.magazines(k,dice)
    for i=1,2+dice:roll(2) do
        local turn,color = dice:between(-28,28),dice:pick(covers)
        P.sheet(k,dice:between(-0.02,0.02),i*0.005,0,0.21,0.28,color,turn)
        P.sheet(k,0,i*0.005+0.001,0.03,0.15,0.12,dice:pick(covers),turn)
        k:box(0,i*0.005-0.003,0,0.2,0.004,0.27,paper,turn)
    end
end

function Table.letters(k,dice)
    for i=1,3 do
        local turn,x = dice:between(-40,40),dice:between(-0.05,0.05)
        k:box(x,i*0.003,0,0.22,0.002,0.11,i==2 and 0xd9c9a0 or paper,turn)
        P.sheet(k,x,i*0.003+0.0015,0.01,0.09,0.02,0x59616b,turn)
    end
end

function Table.remote(k)
    k:box(0,0.01,0,0.045,0.02,0.17,dark,18)
    for i=1,4 do k:box((i-2.5)*0.012,0.0205,(i-2.5)*-0.035,0.022,0.003,0.014,0x8f9696,18) end
end

-- A framed photograph that leans on its stand.
function Table.photo(k,dice)
    local w,h = 0.13,0.18
    if dice:chance(40) then w,h = h,w end
    k:box(0,h/2+0.004,0,w,h,0.016,dice:pick({wood,M.lacquer+0xb8965c,0x2c3133}))
    P.face(k,0,h/2+0.004,0.009,w-0.03,h-0.03,0xe8e1d1)
    P.face(k,0,h/2+0.02,0.01,w-0.055,h-0.08,dice:pick({0x7f9db0,0xa9855f,0x6f8467}))
    for s=-1,1,2 do P.face(k,s*0.018,h*0.38,0.011,0.026,0.045,dice:pick(covers)) end
    k:box(0,0.05,-0.04,0.03,0.1,0.012,wood)
end

function Table.radio(k,dice)
    local color = dice:pick({M.lacquer+0x9a4734,M.lacquer+0x3f6660,wood})
    k:box(0,0.085,0,0.27,0.16,0.09,color)
    k:box(-0.055,0.085,0.047,0.13,0.115,0.004,0xcbbd9c)
    for i=1,5 do k:box(-0.055,0.04+i*0.016,0.05,0.12,0.004,0.002,0x6c6450) end
    k:box(0.075,0.115,0.047,0.09,0.035,0.004,M.backlit+0xe6c070)
    for s=-1,1,2 do k:rod(0.075+s*0.025,0.06,0.045,0.075+s*0.025,0.06,0.06,0.014,steel,8) end
    k:rod(0.11,0.16,-0.03,0.19,0.37,-0.03,0.003,steel,3)
end

function Table.clock(k)
    k:box(0,0.045,0,0.16,0.08,0.07,dark)
    k:box(0,0.045,0.036,0.13,0.05,0.002,0x160806)
    for i,x in ipairs({-0.045,-0.018,0.018,0.045}) do
        k:box(x,0.045,0.038,0.005,0.034,0.002,0x01ff5a3c)
        if i%2==0 then k:box(x-0.008,0.045,0.038,0.014,0.005,0.002,0x01ff5a3c) end
    end
end

function Table.laptop(k)
    k:box(0,0.009,0,0.33,0.016,0.23,M.lacquer+0x8f9697)
    k:box(0,0.0175,-0.02,0.28,0.002,0.1,dark)
    k:box(0,0.018,0.075,0.09,0.002,0.055,0x7b8283)
    local top = k:at(0,0.016,-0.115)
    top:box(0,0.105,-0.03,0.33,0.215,0.01,M.lacquer+0x8f9697)
    top:box(0,0.105,-0.0235,0.31,0.19,0.003,0x0131485c)
    top:box(-0.05,0.13,-0.0215,0.16,0.09,0.002,0x01a9bcc4)
    top:box(0.09,0.12,-0.0215,0.07,0.13,0.002,0x016f8b98)
end

function Table.pens(k,dice)
    k:post(0,0,0,0.036,0.1,dice:pick(glaze),0.036,8)
    for i=1,5 do k:rod(0,0.03,0,0.045*math.cos(i*1.26),0.17+i%2*0.02,0.045*math.sin(i*1.26),0.004,dice:pick(covers),4) end
end

function Table.papers(k,dice)
    for i=1,4 do k:box(dice:between(-0.03,0.03),i*0.002,0,0.21,0.0018,0.29,i%2==0 and 0xefe9da or paper,dice:between(-20,20)) end
    for i=1,7 do k:box(-0.01,0.0095,-0.1+i*0.024,0.13,0.001,0.006,0x77736a) end
end

function Table.bottle(k,dice)
    local color = dice:pick({M.pane+0x5d8a55,M.pane+0x8a5b35,M.pane+0x9fb8b4})
    k:post(0,0,0,0.036,0.17,color,0.036,8)
    k:post(0,0.17,0,0.036,0.05,color,0.013,8)
    k:post(0,0.22,0,0.013,0.06,color,0.013,6)
    k:post(0,0.05,0,0.037,0.075,dice:pick({0xe2d8be,0xb5513c,0x35566b}),0.037,8)
end

function Table.bottles(k,dice)
    for i=1,3 do Table.bottle(k:at((i-2)*0.095,0,(i%2)*0.05),dice) end
end

function Table.cans(k,dice)
    for i=1,4 do
        k:post((i%2)*0.08-0.04,i>2 and 0.11 or 0,i==2 and 0.03 or 0,0.036,0.105,dice:pick(glaze),0.036,8)
    end
end

function Table.pizza(k)
    k:box(0,0.02,0,0.36,0.036,0.36,0xc7ab7c,12)
    k:box(0,0.039,0,0.2,0.003,0.2,0xa8452f,12)
    k:box(0.05,0.06,0.02,0.34,0.036,0.34,0xbfa274,-9)
end

function Table.kettle(k,dice)
    local color = dice:pick({steel,M.lacquer+0xb5573f,M.lacquer+0x3f5f5a})
    k:post(0,0,0,0.095,0.02,dark,0.09,12)
    k:post(0,0.02,0,0.09,0.14,color,0.062,12)
    k:post(0,0.16,0,0.05,0.016,color,0.03,10)
    k:ball(0,0.187,0,0.014,dark)
    k:cord(0.012,dark,{-0.055,0.15,0,-0.07,0.235,0,0.05,0.235,0,0.06,0.15,0})
    k:tube(0.07,0.1,0,0.13,0.155,0,0.02,0.012,6,color)
end

function Table.board(k,dice)
    k:box(0,0.01,0,0.34,0.02,0.22,wood,6)
    k:oval(-0.03,0.055,0,0.1,0.045,0.055,8,M.soil+0xb8823f)
    for i=1,2 do k:box(0.07+i*0.03,0.05,0.005*i,0.014,0.07,0.09,0xe3c08a,8*i) end
    k:box(0.06,0.024,0.085,0.19,0.003,0.022,steel,-8)
    k:box(-0.07,0.026,0.1,0.09,0.015,0.02,dark,-8)
end

function Table.jars(k,dice)
    for i=1,3 do
        local x,h = (i-2)*0.11,0.1+i%3*0.028
        k:post(x,0,0,0.046,h,M.pane+0xd9e3df,0.046,10)
        k:post(x,0.004,0,0.041,h*dice:between(0.35,0.8),dice:pick({0xc99a56,0x6b4024,0xe2d3ac,0x9a5a3a}),0.041,8)
        k:post(x,h,0,0.049,0.022,wood,0.049,10)
    end
end

function Table.toaster(k,dice)
    local color = dice:pick({steel,M.lacquer+0xb5573f,M.lacquer+0xd9d0b8})
    k:box(0,0.1,0,0.28,0.17,0.16,color)
    k:box(0,0.008,0,0.25,0.016,0.14,dark)
    for s=-1,1,2 do k:box(0,0.187,s*0.032,0.2,0.004,0.024,dark) end
    k:box(0.146,0.13,0,0.016,0.02,0.045,dark)
    if dice:chance(50) then k:box(0,0.2,0.032,0.12,0.05,0.014,M.soil+0xc28b48) end
end

function Table.utensils(k,dice)
    k:post(0,0,0,0.055,0.14,dice:pick(glaze),0.062,10)
    for i=1,5 do
        local a = i*1.3
        local x,y,z = 0.07*math.cos(a),0.27+i%3*0.025,0.05*math.sin(a)
        k:rod(0,0.04,0,x,y,z,0.006,i%2==0 and steel or wood,4)
        k:oval(x*1.06,y+0.02,z,0.022,0.035,0.01,6,i%2==0 and steel or wood)
    end
end

function Table.coffee(k)
    k:box(0,0.015,0.02,0.19,0.03,0.25,dark)
    k:box(0,0.17,-0.065,0.19,0.3,0.08,dark)
    k:box(0,0.29,0.02,0.19,0.07,0.24,0x33393b)
    k:post(0,0.035,0.05,0.062,0.11,M.pane+0xcfd9d9,0.05,10)
    k:post(0,0.037,0.05,0.057,0.05,0x38200f,0.055,10)
    k:cord(0.009,dark,{0.06,0.13,0.07,0.115,0.12,0.09,0.06,0.055,0.08})
    k:box(0.06,0.29,0.142,0.02,0.014,0.004,0x01ff6a3c)
end

-- Washed plates in a rack of wire.
function Table.rack(k,dice)
    k:box(0,0.012,0,0.36,0.016,0.26,M.lacquer+0xc9cdc8)
    for s=-1,1,2 do k:cord(0.005,steel,{-0.17,0.08,s*0.12,0.17,0.08,s*0.12}) end
    for i=1,5 do
        local color = dice:pick(glaze)
        k:rod(-0.15+i*0.042,0.125,-0.02,-0.138+i*0.042,0.128,-0.02,0.105,color,12)
    end
    k:post(0.12,0.02,0.04,0.036,0.09,M.pane+0xdfeaea,0.03,8)
end

function Table.pot(k,dice)
    local color = dice:pick({steel,M.lacquer+0xa84a37,M.lacquer+0x35504c})
    k:post(0,0,0,0.1,0.12,color,0.104,14)
    k:post(0,0.12,0,0.107,0.012,color,0.06,14)
    k:ball(0,0.145,0,0.016,dark)
    for s=-1,1,2 do k:box(s*0.12,0.095,0,0.04,0.014,0.05,dark) end
end

function Table.pan(k)
    k:post(0,0,0,0.1,0.042,dark,0.125,14)
    k:post(0,0.036,0,0.108,0.004,0x3b3027,0.112,14)
    k:tube(0.11,0.036,0.05,0.27,0.066,0.14,0.012,0.014,6,dark)
end

function Table.toothbrush(k,dice)
    k:post(0,0,0,0.033,0.095,dice:pick(glaze),0.038,8)
    for s=-1,1,2 do
        local color = s<0 and 0xc9543f or 0x3f7f95
        k:rod(0,0.02,0,s*0.03,0.185,0.01,0.005,color,4)
        k:box(s*0.03,0.185,0.016,0.012,0.028,0.014,0xe9e6dc)
    end
end

function Table.soap(k,dice)
    k:post(0,0,0,0.033,0.11,dice:pick(glaze),0.03,8)
    k:post(0,0.11,0,0.01,0.03,dark,0.01,5)
    k:box(0,0.145,0.014,0.022,0.01,0.05,dark)
end

function Table.towels(k,dice)
    local color = M.wool+dice:pick({0xd8d0bd,0x7c9a95,0xb5745c})
    for i=1,3 do k:box(0,(i-0.5)*0.05,0,0.27-i*0.006,0.046,0.19,color) end
end

function Table.roll(k)
    k:post(0,0,0,0.055,0.1,0xe9e4d8,0.055,10)
    k:post(0,0.0985,0,0.02,0.003,0x8a7455,0.02,8)
end

function Table.medicine(k,dice)
    for i=1,3 do
        k:post((i-2)*0.06,0,(i%2)*0.03,0.02,0.05+i%2*0.02,M.pane+0xb56a2f,0.02,8)
        k:post((i-2)*0.06,0.05+i%2*0.02,(i%2)*0.03,0.021,0.014,0xe6e2d8,0.021,8)
    end
    k:box(0.03,0.02,0.1,0.1,0.04,0.05,dice:pick({0xd5d9d6,0x6f9fae}),14)
end

function Table.keys(k,dice)
    k:post(0,0,0,0.06,0.03,dice:pick(glaze),0.095,10)
    for i=1,3 do k:box(0.02*i-0.04,0.034,0.01*i-0.02,0.012,0.004,0.06,i==2 and M.lacquer+0xb8965c or steel,i*50) end
end

function Table.ashtray(k)
    k:post(0,0,0,0.055,0.022,M.pane+0x8b8f78,0.07,8)
    for i=1,3 do k:rod(0.02*math.cos(i*2),0.02,0.02*math.sin(i*2),0.055*math.cos(i*2),0.034,0.055*math.sin(i*2),0.004,i==1 and 0xd99a55 or 0xe9e4d8,4) end
end

function Table.game(k)
    k:box(0,0.008,0,0.36,0.016,0.36,wood)
    for x=0,7 do for z=0,7 do
        if (x+z)%2==0 then P.sheet(k,(x-3.5)*0.04,0.0168,(z-3.5)*0.04,0.04,0.04,0x3a2a20) end
    end end
    for i=1,9 do k:post((i*3%8-3.5)*0.04,0.017,(i*5%8-3.5)*0.04,0.012,0.045,i%2==0 and 0xe3d6b8 or 0x2b2320,0.007,6) end
end

function Table.record(k,dice)
    k:box(0,0.055,0,0.42,0.1,0.34,wood)
    k:post(-0.04,0.105,0,0.145,0.012,0x17191b,0.145,18)
    k:post(-0.04,0.1175,0,0.045,0.002,dice:pick(covers),0.045,10)
    k:cord(0.006,steel,{0.16,0.15,-0.11,0.15,0.15,0.03,0.06,0.13,0.06})
    k:post(0.16,0.105,-0.11,0.022,0.045,steel,0.022,8)
end

-- Cases and cartons for the top of a wardrobe.
function Table.luggage(k,dice)
    local color = dice:pick({M.soil+0x8a5b39,M.lacquer+0x40585c,M.soil+0x6b3b2f})
    k:box(0,0.1,0,0.62,0.2,0.36,color)
    for s=-1,1,2 do k:box(s*0.2,0.1,0,0.035,0.204,0.366,0x3a2c20) end
    k:box(0,0.1,0.19,0.14,0.022,0.02,0x3a2c20)
    if dice:chance(50) then k:box(-0.05,0.27,0,0.42,0.14,0.3,0xb89566,7) end
end

return Table
